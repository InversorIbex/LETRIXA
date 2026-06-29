import { useEffect, useState } from 'react'

/** Hook reactivo para media queries (SSR-safe). */
export function useMediaQuery(query: string): boolean {
  const [matches, setMatches] = useState(() =>
    typeof window !== 'undefined' ? window.matchMedia(query).matches : false,
  )

  useEffect(() => {
    const mql = window.matchMedia(query)
    const onChange = () => setMatches(mql.matches)
    onChange()
    mql.addEventListener('change', onChange)
    return () => mql.removeEventListener('change', onChange)
  }, [query])

  return matches
}

/** true en móviles (≤ 768px). */
export const useIsMobile = () => useMediaQuery('(max-width: 768px)')

/** true en pantallas muy pequeñas (≤ 480px). */
export const useIsSmall = () => useMediaQuery('(max-width: 480px)')
