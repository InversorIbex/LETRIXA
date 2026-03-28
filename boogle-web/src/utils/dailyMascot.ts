const MASCOTS = [
  '/letri_happy.webp',
  '/avatars/Avatar_1.webp',
  '/avatars/Avatar_2.webp',
  '/avatars/Avatar_3.webp',
  '/avatars/Avatar_4.webp',
  '/avatars/Avatar_5.webp',
  '/avatars/Avatar_6.webp',
  '/avatars/Avatar_7.webp',
  '/avatars/Avatar_8.webp',
  '/avatars/Avatar_9.webp',
  '/avatars/Avatar_10.webp',
]

export function getDailyMascot(): string {
  const now = new Date()
  const start = new Date(now.getFullYear(), 0, 0)
  const dayOfYear = Math.floor((now.getTime() - start.getTime()) / 86400000)
  return MASCOTS[dayOfYear % MASCOTS.length]
}
