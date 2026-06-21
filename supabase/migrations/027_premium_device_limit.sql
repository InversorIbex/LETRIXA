-- ============================================================================
-- 027_premium_device_limit.sql
-- Límite de dispositivos por compra premium (anti reparto masivo).
--
-- Una compra (identificada por su order_id de Google Play, estable y único)
-- puede activarse en hasta MAX_DEVICES dispositivos distintos. Esto permite el
-- uso legítimo multi-dispositivo (móvil + tablet) pero bloquea repartir una
-- sola compra entre mucha gente. El conteo y el rechazo se hacen en la edge
-- function `validate-google-play-receipt` (única que concede premium).
--
-- Solo el service_role (edge functions) accede a esta tabla: RLS activado y
-- SIN políticas para anon/authenticated.
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.premium_devices (
  order_id     TEXT        NOT NULL,   -- orderId de Google Play (estable/único)
  device_id    TEXT        NOT NULL,   -- device_id del dispositivo activado
  player_id    UUID,                   -- player_id (public_players) informativo
  activated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (order_id, device_id)
);

CREATE INDEX IF NOT EXISTS idx_premium_devices_order
  ON public.premium_devices(order_id);

ALTER TABLE public.premium_devices ENABLE ROW LEVEL SECURITY;
-- Sin políticas a propósito: solo el service_role (edge functions) puede leer/
-- escribir. El cliente nunca accede directamente.
