-- ============================================================================
-- SGD App — Script SQL Supabase (Authentification personnalisée sans Supabase Auth)
-- Exécutez ce script dans : Supabase Dashboard -> SQL Editor -> New Query
-- ============================================================================

-- 1. Table des codes d'activation
CREATE TABLE IF NOT EXISTS public.activation_codes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text UNIQUE NOT NULL,
  is_used boolean NOT NULL DEFAULT false,
  used_by_phone text,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 2. Table des clients (mots de passe enregistrés en texte clair pour dépannage direct)
CREATE TABLE IF NOT EXISTS public.clients (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  nom_complet text NOT NULL,
  telephone text UNIQUE NOT NULL,
  mot_de_passe text NOT NULL,
  activation_code text NOT NULL,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),

  -- Colonnes de suivi de l'application SGD (avec valeurs par défaut)
  ref text,
  invite_code text,
  tier_id text NOT NULL DEFAULT 'tmp',
  position text NOT NULL DEFAULT '',
  team_a integer NOT NULL DEFAULT 0,
  team_total integer NOT NULL DEFAULT 0,
  balance integer NOT NULL DEFAULT 0,
  profits integer NOT NULL DEFAULT 0,
  daily_revenue integer NOT NULL DEFAULT 0,
  monthly_revenue integer NOT NULL DEFAULT 0,
  total_withdraws integer NOT NULL DEFAULT 0,
  orders_done integer NOT NULL DEFAULT 0,
  transactions jsonb NOT NULL DEFAULT '[]'::jsonb
);

-- 3. Désactivation du RLS pour lecture/écriture directe depuis l'application
ALTER TABLE public.activation_codes DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.clients DISABLE ROW LEVEL SECURITY;

-- Accès explicite pour le rôle anon et authenticated
GRANT ALL ON TABLE public.activation_codes TO anon, authenticated;
GRANT ALL ON TABLE public.clients TO anon, authenticated;

-- 4. Index utiles pour des vérifications rapides
CREATE INDEX IF NOT EXISTS idx_activation_codes_code ON public.activation_codes (code);
CREATE INDEX IF NOT EXISTS idx_clients_telephone ON public.clients (telephone);

-- 5. Exemples de codes d'activation initiaux (vous pouvez en ajouter d'autres dans Table Editor)
INSERT INTO public.activation_codes (code)
VALUES
  ('SGD2026'),
  ('ACT001'),
  ('ACT002'),
  ('ACT003')
ON CONFLICT (code) DO NOTHING;
