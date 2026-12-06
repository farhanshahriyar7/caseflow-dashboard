CREATE TYPE public.app_role AS ENUM ('doctor', 'admin');

CREATE TABLE public.profiles (
  user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  display_name text NOT NULL DEFAULT '',
  practice_name text NOT NULL DEFAULT '',
  phone text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT, UPDATE ON public.profiles TO authenticated;
GRANT ALL ON public.profiles TO service_role;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can read their own profile"
  ON public.profiles FOR SELECT TO authenticated
  USING ((select auth.uid()) = user_id);
CREATE POLICY "Users can update their own profile"
  ON public.profiles FOR UPDATE TO authenticated
  USING ((select auth.uid()) = user_id)
  WITH CHECK ((select auth.uid()) = user_id);

CREATE TABLE public.user_roles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  role public.app_role NOT NULL,
  UNIQUE (user_id, role)
);
GRANT SELECT ON public.user_roles TO authenticated;
GRANT ALL ON public.user_roles TO service_role;
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;
CREATE INDEX user_roles_user_id_idx ON public.user_roles (user_id);
CREATE POLICY "Users can read their own role assignments"
  ON public.user_roles FOR SELECT TO authenticated
  USING ((select auth.uid()) = user_id);

CREATE OR REPLACE FUNCTION public.assign_case_desk_account()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  assigned_role public.app_role;
  assigned_name text;
  assigned_practice text;
BEGIN
  CASE pg_catalog.lower(pg_catalog.coalesce(NEW.email, ''))
    WHEN 'amirulislam2027@gmail.com' THEN
      assigned_role := 'doctor';
      assigned_name := 'মো: আমিরুল ইসলাম প্রামানিক';
      assigned_practice := 'Popular Homeo Hall';
    WHEN 'admin2027@gmail.com' THEN
      assigned_role := 'admin';
      assigned_name := 'Md. Farhan Shahriyar';
      assigned_practice := 'Case Desk Workspace';
    ELSE
      RAISE EXCEPTION 'This account does not have a Case Desk role assignment.';
  END CASE;

  INSERT INTO public.profiles (user_id, display_name, practice_name)
  VALUES (NEW.id, assigned_name, assigned_practice)
  ON CONFLICT (user_id) DO NOTHING;

  INSERT INTO public.user_roles (user_id, role)
  VALUES (NEW.id, assigned_role)
  ON CONFLICT (user_id, role) DO NOTHING;

  RETURN NEW;
END;
$$;

CREATE TRIGGER case_desk_assign_account_after_auth_insert
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.assign_case_desk_account();