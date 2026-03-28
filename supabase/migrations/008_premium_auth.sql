-- Migration 008: Integración de Supabase Auth con tabla profiles
-- Trigger para crear perfil automáticamente al registrarse + función activar_premium

-- ============================================================================
-- 1 — Trigger: al crear usuario en auth.users, crear su perfil en profiles
-- ============================================================================

CREATE OR REPLACE FUNCTION handle_new_auth_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO profiles (
    id,
    name,
    avatar,
    language,
    is_premium,
    premium_purchased_at,
    premium_expires_at,
    created_at,
    updated_at
  )
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'display_name', 'Usuario'),
    COALESCE(NEW.raw_user_meta_data->>'avatar', '🎮'),
    COALESCE(NEW.raw_user_meta_data->>'language', 'es'),
    FALSE,
    NULL,
    NULL,
    NOW(),
    NOW()
  )
  ON CONFLICT (id) DO NOTHING;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger sobre auth.users
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_auth_user();

-- ============================================================================
-- 2 — Función para activar premium de forma segura
-- ============================================================================

CREATE OR REPLACE FUNCTION activate_premium(
  p_user_id UUID,
  p_transaction_id TEXT
)
RETURNS void AS $$
BEGIN
  UPDATE profiles SET
    is_premium             = TRUE,
    premium_purchased_at   = NOW(),
    premium_expires_at     = NOW() + INTERVAL '5 years',
    premium_transaction_id = p_transaction_id,
    updated_at             = NOW()
  WHERE id = p_user_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
