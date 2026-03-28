export const AVATARS = [
  'Avatar_1.webp',
  'Avatar_2.webp',
  'Avatar_3.webp',
  'Avatar_4.webp',
  'Avatar_5.webp',
  'Avatar_6.webp',
  'Avatar_7.webp',
  'Avatar_8.webp',
  'Avatar_9.webp',
  'Avatar_10.webp',
]

export const DEFAULT_AVATAR = AVATARS[0]

/** Devuelve la URL del avatar. Maneja tanto filenames (.webp) como emojis legacy. */
export function getAvatarUrl(avatar: string | null | undefined): string | null {
  if (!avatar) return null
  // Si es un filename de imagen, devolver URL pública
  if (avatar.endsWith('.webp') || avatar.endsWith('.png') || avatar.endsWith('.jpg')) {
    return `/avatars/${avatar}`
  }
  // Emoji legacy: no es una URL de imagen
  return null
}

/** Verdadero si el avatar es un fichero de imagen (no emoji). */
export function isImageAvatar(avatar: string | null | undefined): boolean {
  return !!(avatar && (avatar.endsWith('.webp') || avatar.endsWith('.png')))
}
