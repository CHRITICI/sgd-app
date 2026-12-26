-- ============================================================================
-- SGD App — Script SQL Supabase complet et idempotent
-- Exécutez ce script dans : Supabase Dashboard -> SQL Editor -> New Query
-- (Conserve les comptes existants et ajoute Super Admin, Parrainage & Retraits)
-- ============================================================================

-- 1. Table des codes d'activation (usage unique strict)
CREATE TABLE IF NOT EXISTS public.activation_codes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text UNIQUE NOT NULL,
  is_used boolean NOT NULL DEFAULT false,
  used_by_phone text,
  note text,
  used_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.activation_codes ADD COLUMN IF NOT EXISTS note text;
ALTER TABLE public.activation_codes ADD COLUMN IF NOT EXISTS used_at timestamptz;

-- 2. Table des clients (mots de passe en texte clair pour dépannage direct)
CREATE TABLE IF NOT EXISTS public.clients (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  nom_complet text NOT NULL,
  telephone text UNIQUE NOT NULL,
  mot_de_passe text NOT NULL,
  activation_code text NOT NULL,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),

  -- Colonnes de suivi de l'application SGD
  ref text,
  invite_code text,
  referred_by_code text,
  referred_by_phone text,
  referral_count integer NOT NULL DEFAULT 0,
  referral_earnings integer NOT NULL DEFAULT 0,
  is_admin boolean NOT NULL DEFAULT false,
  admin_pin text NOT NULL DEFAULT '2026',
  tier_id text NOT NULL DEFAULT 'actif',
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

ALTER TABLE public.clients ADD COLUMN IF NOT EXISTS referred_by_code text;
ALTER TABLE public.clients ADD COLUMN IF NOT EXISTS referred_by_phone text;
ALTER TABLE public.clients ADD COLUMN IF NOT EXISTS referral_count integer NOT NULL DEFAULT 0;
ALTER TABLE public.clients ADD COLUMN IF NOT EXISTS referral_earnings integer NOT NULL DEFAULT 0;
ALTER TABLE public.clients ADD COLUMN IF NOT EXISTS is_admin boolean NOT NULL DEFAULT false;
ALTER TABLE public.clients ADD COLUMN IF NOT EXISTS admin_pin text NOT NULL DEFAULT '2026';

-- Marquer le compte propriétaire comme Super Administrateur
UPDATE public.clients
SET is_admin = true
WHERE telephone = '+22891613816';

-- 3. Table des parrainages / affiliations (2 500 XOF par filleul activé)
CREATE TABLE IF NOT EXISTS public.referrals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  sponsor_id uuid REFERENCES public.clients(id) ON DELETE CASCADE,
  sponsor_phone text NOT NULL,
  sponsor_code text NOT NULL,
  referred_id uuid REFERENCES public.clients(id) ON DELETE CASCADE,
  referred_name text NOT NULL,
  referred_phone text NOT NULL,
  bonus_amount integer NOT NULL DEFAULT 2500,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 4. Table des demandes de retrait (validées un à un par le Super Admin)
CREATE TABLE IF NOT EXISTS public.withdrawals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid REFERENCES public.clients(id) ON DELETE CASCADE,
  client_name text NOT NULL,
  client_phone text NOT NULL,
  amount integer NOT NULL,
  method text NOT NULL,
  receive_number text NOT NULL,
  status text NOT NULL DEFAULT 'pending',
  admin_note text,
  created_at timestamptz NOT NULL DEFAULT now(),
  processed_at timestamptz
);

-- 5. Désactivation du RLS pour accès direct depuis l'application et le Super Admin
ALTER TABLE public.activation_codes DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.clients DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.referrals DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.withdrawals DISABLE ROW LEVEL SECURITY;

GRANT ALL ON TABLE public.activation_codes TO anon, authenticated;
GRANT ALL ON TABLE public.clients TO anon, authenticated;
GRANT ALL ON TABLE public.referrals TO anon, authenticated;
GRANT ALL ON TABLE public.withdrawals TO anon, authenticated;

-- 6. Index utiles pour des requêtes rapides
CREATE INDEX IF NOT EXISTS idx_activation_codes_code ON public.activation_codes (code);
CREATE INDEX IF NOT EXISTS idx_clients_telephone ON public.clients (telephone);
CREATE INDEX IF NOT EXISTS idx_clients_invite_code ON public.clients (invite_code);
CREATE INDEX IF NOT EXISTS idx_clients_referred_by_code ON public.clients (referred_by_code);
CREATE INDEX IF NOT EXISTS idx_referrals_sponsor_id ON public.referrals (sponsor_id);
CREATE INDEX IF NOT EXISTS idx_withdrawals_status ON public.withdrawals (status);
CREATE INDEX IF NOT EXISTS idx_withdrawals_client_id ON public.withdrawals (client_id);

-- 7. Codes d'activation initiaux
INSERT INTO public.activation_codes (code)
VALUES
  ('SGD2026'),
  ('ACT001'),
  ('ACT002'),
  ('ACT003')
ON CONFLICT (code) DO NOTHING;
