-- Migration : confirmation des paiements par le locataire (Bloc N-2)
-- Date      : 25/12/2026 - executee dans le SQL Editor de Supabase
-- Objet     : remplace la signature du cahier ; le locataire confirme via son lien.
--             Modifier montant, mois, date ou contrat annule la confirmation.
-- Rollback  : drop trigger trg_annuler_confirmation on public.paiements;
--             drop function public.confirmer_paiement(text, uuid);
--             (garder la colonne confirme_le pour ne pas perdre les confirmations)

begin;

alter table public.paiements add column if not exists confirme_le timestamptz;

create or replace function public.annuler_confirmation_si_modifie()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if old.confirme_le is not null and (
       new.montant is distinct from old.montant
    or new.mois_concerne is distinct from old.mois_concerne
    or new.date_paiement is distinct from old.date_paiement
    or new.contrat_id is distinct from old.contrat_id) then
    new.confirme_le := null;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_annuler_confirmation on public.paiements;
create trigger trg_annuler_confirmation
before update on public.paiements
for each row execute function public.annuler_confirmation_si_modifie();

create or replace function public.confirmer_paiement(p_token text, p_paiement_id uuid)
returns timestamptz
language plpgsql
security definer
set search_path = public
as $$
declare d timestamptz;
begin
  update paiements p set confirme_le = now()
  from contrats c, locataires l
  where p.id = p_paiement_id
    and c.id = p.contrat_id
    and l.id = c.locataire_id
    and l.acces_token::text = p_token
    and l.acces_actif = true
    and p.confirme_le is null
  returning p.confirme_le into d;

  if d is null then
    raise exception 'Paiement introuvable ou deja confirme';
  end if;
  return d;
end;
$$;

revoke all on function public.confirmer_paiement(text, uuid) from public;
grant execute on function public.confirmer_paiement(text, uuid) to anon, authenticated;

create or replace function public.get_espace_locataire(p_token text)
returns jsonb
language sql
stable
security definer
set search_path = public
as $$
  select jsonb_build_object(
    'locataire', to_jsonb(l) - array['acces_token', 'notes', 'piece_identite', 'numero_piece'],
    'contrat', (
      select (to_jsonb(c) - array['lien_signature_initial', 'lien_signature_decompte', 'lien_signature_resiliation'])
             || jsonb_build_object('appartement', to_jsonb(a))
      from contrats c
      left join appartements a on a.id = c.appartement_id
      where c.locataire_id = l.id and c.statut = 'actif'
      order by c.date_debut desc
      limit 1
    ),
    'paiements', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', p.id, 'montant', p.montant, 'date_paiement', p.date_paiement,
        'mois_concerne', p.mois_concerne, 'methode', p.methode, 'statut', p.statut,
        'confirme_le', p.confirme_le
      ) order by p.date_paiement desc)
      from paiements p
      where p.contrat_id = (
        select c2.id from contrats c2
        where c2.locataire_id = l.id and c2.statut = 'actif'
        order by c2.date_debut desc
        limit 1
      )
    ), '[]'::jsonb)
  )
  from locataires l
  where l.acces_token::text = p_token
    and l.acces_actif = true;
$$;

commit;
