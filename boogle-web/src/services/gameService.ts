import { supabase } from './supabase'
import type { GameRoom, BoardSize, Language } from '../types/game'

function generateRoomCode(): string {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
  return Array.from({ length: 6 }, () => chars[Math.floor(Math.random() * chars.length)]).join('')
}

export async function createRoom(
  hostId: string,
  hostName: string,
  hostAvatar: string,
  boardSize: BoardSize,
  language: Language
): Promise<GameRoom> {
  let code = generateRoomCode()
  let attempts = 0

  while (attempts < 10) {
    const { data: existing } = await supabase
      .from('game_rooms')
      .select('code')
      .eq('code', code)
      .maybeSingle()
    if (!existing) break
    code = generateRoomCode()
    attempts++
  }

  await supabase.from('game_rooms').insert({
    code,
    host_id: hostId,
    board_size: boardSize,
    language,
    status: 'waiting',
    created_at: new Date().toISOString(),
  })

  await supabase.from('room_players').insert({
    room_code: code,
    player_id: hostId,
    player_name: hostName,
    player_avatar: hostAvatar,
    is_host: true,
  })

  return { code, hostId, boardSize, language, status: 'waiting' }
}

export async function joinRoom(
  code: string,
  playerId: string,
  playerName: string,
  avatar: string
): Promise<GameRoom> {
  const { data, error } = await supabase
    .from('game_rooms')
    .select()
    .eq('code', code.toUpperCase())
    .single()

  if (error || !data) throw new Error('Sala no encontrada')
  if (data.status === 'finished') throw new Error('La sala ya terminó')

  await supabase.from('room_players').insert({
    room_code: code.toUpperCase(),
    player_id: playerId,
    player_name: playerName,
    player_avatar: avatar,
    is_host: false,
  })

  return {
    code: data.code,
    hostId: data.host_id,
    boardSize: data.board_size,
    language: data.language,
    status: data.status,
  }
}

export async function checkDailyLimit(playerId: string): Promise<{ canPlay: boolean; used: number; remaining: number }> {
  const today = new Date().toISOString().substring(0, 10)
  try {
    const { data } = await supabase
      .from('daily_game_counts')
      .select('count')
      .eq('player_id', playerId)
      .eq('game_date', today)
      .maybeSingle()

    const used = data?.count ?? 0
    const remaining = Math.max(0, 10 - used)
    return { canPlay: used < 10, used, remaining }
  } catch {
    return { canPlay: true, used: 0, remaining: 10 }
  }
}

export async function incrementDailyCount(playerId: string): Promise<void> {
  const today = new Date().toISOString().substring(0, 10)
  try {
    await supabase.rpc('increment_game_count', {
      p_player_id: playerId,
      p_date: today,
    })
  } catch {
    // Fire-and-forget, ignore errors
  }
}
