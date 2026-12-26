-- Migration : fonction get_espace_locataire (Bloc N-1)
-- Date      : 25/12/2026 - executee dans le SQL Editor de Supabase
-- Probleme  : la page /locataire/[token] lisait les tables sans connexion ;
--             bloquee depuis 2026-12-25-rls-connexion-obligatoire.sql
-- Solution  : fonction security definer, renvoie les seules donnees du token
-- Rollback  : drop function public.get_espace_locataire(text);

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
        'mois_concerne', p.mois_concerne, 'methode', p.methode, 'statut', p.statut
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

revoke all on function public.get_espace_locataire(text) from public;
grant execute on function public.get_espace_locataire(text) to anon, authenticated;
