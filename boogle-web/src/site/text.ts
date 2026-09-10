/** Marcas de texto del contenido: **negrita** y [texto](page:id). Ver types.ts. */
export const TOKEN = /\*\*(.+?)\*\*|\[([^\]]+)\]\(page:([a-zA-Z]+)\)/g

/** El mismo texto sin marcas: para JSON-LD y atributos. */
export function plainText(text: string): string {
  return text.replace(TOKEN, (_m, bold, link) => bold ?? link)
}
