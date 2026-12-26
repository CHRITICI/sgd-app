-- ============================================================================
-- SGD App — Script SQL Supabase complet et idempotent
-- Exécutez ce script dans : Supabase Dashboard -> SQL Editor -> New Query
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

-- 5. Table des ressources gratuites (Applications, PDF/Ebooks, Formations vidéo)
CREATE TABLE IF NOT EXISTS public.resources (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  category text NOT NULL DEFAULT 'app',
  description text,
  file_url text NOT NULL,
  file_size text,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 6. Table des paramètres de la plateforme (Numéro WhatsApp Admin, clé CallMeBot)
CREATE TABLE IF NOT EXISTS public.app_settings (
  key text PRIMARY KEY,
  value text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now()
);

INSERT INTO public.app_settings (key, value)
VALUES
  ('admin_whatsapp', '+4917639229879'),
  ('callmebot_apikey', '')
ON CONFLICT (key) DO UPDATE SET
  value = CASE
    WHEN public.app_settings.key = 'admin_whatsapp' AND public.app_settings.value = '+22891613816' THEN EXCLUDED.value
    ELSE public.app_settings.value
  END;

-- 7. Désactivation du RLS et permissions d'accès direct
ALTER TABLE public.activation_codes DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.clients DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.referrals DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.withdrawals DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.resources DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.app_settings DISABLE ROW LEVEL SECURITY;

GRANT ALL ON TABLE public.activation_codes TO anon, authenticated;
GRANT ALL ON TABLE public.clients TO anon, authenticated;
GRANT ALL ON TABLE public.referrals TO anon, authenticated;
GRANT ALL ON TABLE public.withdrawals TO anon, authenticated;
GRANT ALL ON TABLE public.resources TO anon, authenticated;
GRANT ALL ON TABLE public.app_settings TO anon, authenticated;

-- 8. Bucket Storage public pour uploader les applications (APK), PDF et vidéos
INSERT INTO storage.buckets (id, name, public)
VALUES ('sgd-resources', 'sgd-resources', true)
ON CONFLICT (id) DO NOTHING;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE schemaname = 'storage' AND tablename = 'objects' AND policyname = 'sgd_resources_public_all'
  ) THEN
    CREATE POLICY sgd_resources_public_all
      ON storage.objects
      FOR ALL
      TO anon, authenticated
      USING (bucket_id = 'sgd-resources')
      WITH CHECK (bucket_id = 'sgd-resources');
  END IF;
END $$;

-- 9. Index utiles
CREATE INDEX IF NOT EXISTS idx_activation_codes_code ON public.activation_codes (code);
CREATE INDEX IF NOT EXISTS idx_clients_telephone ON public.clients (telephone);
CREATE INDEX IF NOT EXISTS idx_clients_invite_code ON public.clients (invite_code);
CREATE INDEX IF NOT EXISTS idx_clients_referred_by_code ON public.clients (referred_by_code);
CREATE INDEX IF NOT EXISTS idx_referrals_sponsor_id ON public.referrals (sponsor_id);
CREATE INDEX IF NOT EXISTS idx_withdrawals_status ON public.withdrawals (status);
CREATE INDEX IF NOT EXISTS idx_withdrawals_client_id ON public.withdrawals (client_id);
CREATE INDEX IF NOT EXISTS idx_resources_category ON public.resources (category);

-- 10. Codes d'activation initiaux
INSERT INTO public.activation_codes (code)
VALUES
  ('SGD2026'),
  ('ACT001'),
  ('ACT002'),
  ('ACT003')
ON CONFLICT (code) DO NOTHING;
