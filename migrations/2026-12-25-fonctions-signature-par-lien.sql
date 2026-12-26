-- Migration : fonctions de signature par lien public (Bloc N-1)
-- Date      : 25/12/2026 - executee dans le SQL Editor de Supabase
-- Probleme  : les pages /signature* lisaient et modifiaient les tables sans connexion ;
--             bloquees depuis 2026-12-25-rls-connexion-obligatoire.sql
-- Solution  : 2 fonctions security definer, limitees au document du lien ;
--             un document deja signe ne peut plus etre resigne
-- Rollback  : drop function public.get_signature_par_lien(text, text);
--             drop function public.signer_par_lien(text, text, text, text);

create or replace function public.get_signature_par_lien(p_type text, p_lien text)
returns jsonb
language sql
stable
security definer
set search_path = public
as $$
  with cible as (
    select c.id as contrat_id, null::jsonb as renouvellement
    from contrats c
    where length(p_lien) >= 10
      and p_lien = case p_type
        when 'bail'        then c.lien_signature_initial::text
        when 'decompte'    then c.lien_signature_decompte::text
        when 'resiliation' then c.lien_signature_resiliation::text
      end
    union all
    select r.contrat_id, to_jsonb(r)
    from renouvellements r
    where p_type = 'renouvellement'
      and length(p_lien) >= 10
      and right(r.lien_signature, length('/signature/' || p_lien)) = '/signature/' || p_lien
  ),
  complet as (
    select ci.renouvellement,
      (to_jsonb(c) - array['lien_signature_initial', 'lien_signature_decompte', 'lien_signature_resiliation'])
      || jsonb_build_object(
        'appartement', to_jsonb(a),
        'locataire', to_jsonb(l) - array['acces_token', 'acces_actif', 'notes'],
        'signature_bailleur_param', case when p_type = 'resiliation' then
          (select valeur from parametres where cle = 'signature_bailleur' limit 1) end
      ) as contrat
    from cible ci
    join contrats c on c.id = ci.contrat_id
    left join appartements a on a.id = c.appartement_id
    left join locataires l on l.id = c.locataire_id
  )
  select case when renouvellement is null then contrat
              else renouvellement || jsonb_build_object('contrat', contrat) end
  from complet
  limit 1;
$$;

create or replace function public.signer_par_lien(
  p_type text, p_lien text, p_signature text, p_nom text default null)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare n integer := 0;
begin
  if length(coalesce(p_lien, '')) < 10
     or coalesce(p_signature, '') not like 'data:image/%'
     or length(p_signature) > 3000000 then
    raise exception 'Lien ou signature invalide';
  end if;

  if p_type = 'bail' then
    update contrats set
      signature_locataire = p_signature,
      date_signature_locataire = now(),
      statut_signature = case when statut_signature = 'bailleur_signe'
                              then 'tous_signes' else 'locataire_signe' end
    where lien_signature_initial::text = p_lien and signature_locataire is null;
  elsif p_type = 'decompte' then
    update contrats set
      signature_decompte_locataire = p_signature,
      date_signature_decompte_locataire = now(),
      statut_signature_decompte = 'signe_complet'
    where lien_signature_decompte::text = p_lien and signature_decompte_locataire is null;
  elsif p_type = 'resiliation' then
    update contrats set
      signature_resiliation_locataire = p_signature,
      date_signature_resiliation_locataire = now(),
      statut_signature_resiliation = 'signe_complet'
    where lien_signature_resiliation::text = p_lien and signature_resiliation_locataire is null;
  elsif p_type = 'renouvellement' then
    update renouvellements set
      statut = 'active',
      date_signature = now(),
      nom_signataire = p_nom,
      signature_data = p_signature
    where right(lien_signature, length('/signature/' || p_lien)) = '/signature/' || p_lien
      and signature_data is null;
  end if;

  get diagnostics n = row_count;
  if n = 0 then
    raise exception 'Lien invalide ou document deja signe';
  end if;
  return jsonb_build_object('ok', true);
end;
$$;

revoke all on function public.get_signature_par_lien(text, text) from public;
revoke all on function public.signer_par_lien(text, text, text, text) from public;
grant execute on function public.get_signature_par_lien(text, text) to anon, authenticated;
grant execute on function public.signer_par_lien(text, text, text, text) to anon, authenticated;
