/**
 * Marcas de texto del contenido: **negrita**, [texto](page:id) a una página del
 * sitio y [texto](wexel:home|crosswords|daily|forge) a la web de Wexel. Ver types.ts.
 */
export const TOKEN = /\*\*(.+?)\*\*|\[([^\]]+)\]\((page|wexel):([a-zA-Z]+)\)/g

/** El mismo texto sin marcas: para JSON-LD y atributos. */
export function plainText(text: string): string {
  return text.replace(TOKEN, (_m, bold, link) => bold ?? link)
}
