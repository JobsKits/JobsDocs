// 仅给已展开的纯文本示例着色。保留 textContent，复制时不带行号或额外空格。
const tokens =
  /(\/\/[^\n]*|\/\*[\s\S]*?\*\/)|(@?"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*'|`[^`\n]*`)|(@[a-zA-Z_]\w*|#(?:import|include|define)|\b(?:let|var|const|return|func|void|guard|class|struct|static|type|def|from|import|for|while|in|throw|try|catch|async|await|if|else|switch|case|default|private|public|final|override|init|self|nil|true|false|None|int|enum|actor|some|protocol|extension|export|new|function|as|is|do|break|continue|with)\b)|(\b[A-Z][A-Za-z0-9_]*\b)|(\b\d+(?:\.\d+)?\b)/g
const styles = ['comment', 'string', 'keyword', 'type', 'number']

export function tint(node) {
  if (!node || node.dataset.tinted || node.matches('.language-text,.language-mermaid')) return
  const fragment = document.createDocumentFragment()
  const source = node.textContent
  let start = 0
  for (const match of source.matchAll(tokens)) {
    fragment.append(source.slice(start, match.index))
    const part = document.createElement('span')
    part.className = 'token-' + styles[match.slice(1).findIndex(Boolean)]
    part.textContent = match[0]
    fragment.append(part)
    start = match.index + match[0].length
  }
  fragment.append(source.slice(start))
  node.replaceChildren(fragment)
  node.dataset.tinted = '1'
}
