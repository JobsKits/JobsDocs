// 用同一份例子绘制工作台封面和无 WebGL 时的二维预览。
export function drawEditor(c, example, color) {
  c.fillStyle = '#111d35'
  c.fillRect(0, 0, 1120, 602)
  c.fillStyle = '#22304c'
  c.fillRect(0, 0, 1120, 92)
  ;['#ff826c', '#ffce67', '#60d8aa'].forEach((fill, i) => {
    c.fillStyle = fill
    c.beginPath()
    c.arc(50 + 42 * i, 46, 12, 0, 2 * Math.PI)
    c.fill()
  })
  c.textAlign = 'center'
  c.fillStyle = '#f4f7ff'
  c.font = 'bold 31px Menlo, monospace'
  c.fillText(example.file, 560, 58)
  c.textAlign = 'left'
  const lines = example.code.split('\n')
  const size = Math.min(44, Math.floor(1440 / Math.max(...lines.map((l) => l.length))))
  c.font = size + 'px Menlo, monospace'
  lines.forEach((line, i) => {
    const y = 194 + i * 63
    c.fillStyle = '#91a6ce'
    c.fillText('0' + (i + 1), 40, y)
    let x = 136
    for (const word of line.split(
      /("[^"]*"|\b(?:private|var|let|func|guard|return|struct|class|import|from|actor|const|int|void|type|in)\b|\b[A-Z]\w*)/g,
    )) {
      c.fillStyle = /^"/.test(word)
        ? '#ffcc8a'
        : /^[A-Z]/.test(word)
          ? '#73e3d7'
          : /^[a-z]+$/.test(word)
            ? '#ff92bc'
            : '#eef4ff'
      c.fillText(word, x, y)
      x += c.measureText(word).width
    }
  })
  c.fillStyle = color
  c.fillRect(0, 537, 1120, 65)
  c.fillStyle = '#fff'
  c.font = 'bold 29px Menlo, monospace'
  c.fillText('⟩  ' + example.api, 42, 581)
  c.textAlign = 'right'
  c.fillText('UTF-8', 1074, 581)
}

export function editor(group, guide, { texture, label, block }) {
  const maps = guide.examples.map((e) => texture(1120, 602, (c) => drawEditor(c, e, guide.color)))
  const back = block(group, 6.72, 3.72, 0.22, 0.64, 0.24, -0.72, 0x9ebcfa, 0.11)
  const mid = block(group, 6.72, 3.72, 0.22, 0.31, 0.12, -0.35, guide.color, 0.1)
  block(group, 6.81, 3.77, 0.24, 0, 0, 0, 0x172540, 0.1)
  const screen = label(group, 6.58, 3.54, maps[0], 0, 0, 0.125)
  group.position.x = -0.42
  return (step) => {
    screen.material.map = maps[step]
    group.rotation.set(-0.13, -0.29 + step * 0.09, -0.055 + step * 0.035)
    back.rotation.z = 0.1 - step * 0.05
    mid.rotation.z = 0.05 - step * 0.025
  }
}
