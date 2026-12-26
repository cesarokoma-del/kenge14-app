-- Migration : connexion obligatoire sur les tables sensibles (Bloc N-1a)
-- Date      : 25/12/2026 - executee dans le SQL Editor de Supabase
-- Probleme  : les policies "Enable ... for all users" ciblaient le role public,
--             donc lecture et ecriture possibles sans connexion
-- Solution  : cibler le role authenticated
-- Exception : SELECT sur appartements reste public (formulaire /demande)
-- Rollback  : meme boucle, en remplacant authenticated par public
-- Suite     : N-1b, droits par role (bailleur / gerant / locataire)

begin;

do $$
declare r record;
begin
  for r in
    select tablename, policyname
    from pg_policies
    where schemaname = 'public'
      and tablename in ('locataires', 'contrats', 'paiements', 'appartements')
      and roles = '{public}'
      and not (tablename = 'appartements' and cmd = 'SELECT')
  loop
    execute format('alter policy %I on public.%I to authenticated',
                   r.policyname, r.tablename);
  end loop;
end $$;

commit;
