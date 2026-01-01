-- Agregar columna is_host a room_players
ALTER TABLE room_players 
ADD COLUMN IF NOT EXISTS is_host BOOLEAN DEFAULT false;

-- Actualizar los registros existentes para marcar los hosts
UPDATE room_players rp
SET is_host = true
FROM game_rooms gr
WHERE rp.room_code = gr.code 
  AND rp.player_id = gr.host_id;






