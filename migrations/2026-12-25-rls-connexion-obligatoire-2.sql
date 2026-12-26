-- Migration : connexion obligatoire, suite (Bloc N-1)
-- Date      : 25/12/2026 - executee dans le SQL Editor de Supabase
-- Probleme  : 5 autres tables lisibles et modifiables sans connexion
-- Solution  : cibler le role authenticated
-- Exception : INSERT sur demandes_location reste public (formulaire /demande)
-- Rollback  : meme boucle, en remplacant authenticated par public

begin;

do $$
declare r record;
begin
  for r in
    select tablename, policyname
    from pg_policies
    where schemaname = 'public'
      and tablename in ('demandes_location', 'depenses', 'parametres', 'renouvellements', 'solde_initial')
      and roles && array['public', 'anon']::name[]
      and (qual = 'true' or with_check = 'true')
      and not (tablename = 'demandes_location' and cmd = 'INSERT')
  loop
    execute format('alter policy %I on public.%I to authenticated',
                   r.policyname, r.tablename);
  end loop;
end $$;

commit;
