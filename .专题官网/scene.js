import {
  Scene,
  Group,
  OrthographicCamera,
  WebGLRenderer,
  HemisphereLight,
  DirectionalLight,
  Mesh,
  MeshStandardMaterial,
  MeshBasicMaterial,
  PlaneGeometry,
  CylinderGeometry,
  CanvasTexture,
  SRGBColorSpace,
} from 'three'
import { drawEditor, editor } from './editor.js'
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js'

function texture(width, height, draw) {
  const canvas = document.createElement('canvas')
  canvas.width = width
  canvas.height = height
  draw(canvas.getContext('2d'))
  const map = new CanvasTexture(canvas)
  map.colorSpace = SRGBColorSpace
  map.anisotropy = 4
  return map
}
function block(group, w, h, d, x, y, z, color, r = 0.055) {
  const obj = new Mesh(
    new RoundedBoxGeometry(w, h, d, 2, r),
    new MeshStandardMaterial({ color, roughness: 0.63 }),
  )
  obj.position.set(x, y, z)
  group.add(obj)
  return obj
}
function label(group, w, h, map, x, y, z, flat = false) {
  const p = new Mesh(new PlaneGeometry(w, h), new MeshBasicMaterial({ map, transparent: true }))
  if (flat) p.rotation.x = -Math.PI / 2
  p.position.set(x, y, z)
  group.add(p)
  return p
}
function str(group, w, h, text, color, x, y, z, flat = false) {
  const map = texture(640, Math.round((640 * h) / w), (c) => {
    c.fillStyle = color
    c.font = 'bold ' + Math.min((520 * h) / w, 980 / text.length) + 'px monospace'
    c.textAlign = 'center'
    c.textBaseline = 'middle'
    c.fillText(text, 320, (320 * h) / w)
  })
  return label(group, w, h, map, x, y, z, flat)
}

// 同一画面随处理步骤呈现压缩包、像素、调色和封装。
function frame(index) {
  return texture(960, 580, (c) => {
    const colors =
      index === 2
        ? ['#9382fe', '#ffb79c', '#faf1c6', '#7169bf', '#43348c', '#292860', '#171c49']
        : ['#35bfa7', '#ffdc87', '#fff9c1', '#53ae96', '#1c8276', '#105255', '#082e37']
    const sky = c.createLinearGradient(0, 0, 0, 375)
    sky.addColorStop(0, colors[0])
    sky.addColorStop(1, colors[1])
    c.fillStyle = sky
    c.fillRect(0, 0, 960, 580)
    c.fillStyle = colors[2]
    c.beginPath()
    c.arc(615, 196, 88, 0, Math.PI * 2)
    c.fill()
    for (let i = 0; i < 4; i++) {
      c.beginPath()
      c.moveTo(0, 580)
      for (let x = 0; x <= 960; x += 3) {
        const y =
          214 +
          i * 75 +
          54 * Math.sin(x * 0.008 + i * 1.27) +
          23 * Math.cos(x * 0.018 + i * 2) +
          6 * Math.sin(x * 0.051) +
          Math.sin(x * 0.31) * 2
        c.lineTo(x, y)
      }
      c.lineTo(960, 580)
      c.closePath()
      c.fillStyle = colors[i + 3]
      c.fill()
    }
    for (let i = 0; i < 82; i++) {
      const x = i * 12,
        h = 20 + Math.pow(Math.abs(x - 555) / 555, 2) * 168 * (0.7 + 0.3 * Math.cos(i * 7))
      const y = 522 + 43 * Math.cos(x / 130)
      c.fillStyle = colors[6]
      for (let j = 0; j < 3; j++) {
        c.beginPath()
        c.moveTo(x, y - h + j * h * 0.21)
        c.lineTo(x - h * 0.16, y - h * 0.45 + j * h * 0.23)
        c.lineTo(x + h * 0.16, y - h * 0.45 + j * h * 0.23)
        c.fill()
      }
    }
    if (index === 0 || index === 3) {
      c.fillStyle = '#092a33b3'
      c.fillRect(0, 0, 960, 580)
      for (let i = 0; i < 11; i++)
        for (let j = 0; j < 21; j++) {
          c.fillStyle = (i + j) % 3 ? '#9bffcf' : '#fff3bc'
          c.fillRect(49 + j * 42, 65 + i * 44, (1 + ((i * 7 + j * 13) % 5)) * 6, 25)
        }
    } else if (index === 4) {
      c.fillStyle = '#fff'
      c.beginPath()
      c.moveTo(410, 180)
      c.lineTo(590, 287)
      c.lineTo(410, 390)
      c.fill()
    }
    c.font = 'bold 33px monospace'
    c.fillStyle = 'white'
    c.fillText(['AVPacket', 'AVFrame', 'scale', 'H.264', 'MP4'][index], 35, 545)
    c.fillText('00:00:02:14', 702, 545)
  })
}
function film(group) {
  group.rotation.set(-0.17, -0.35, -0.08)
  const colors = ['#1d7868', '#0bae81', '#102d30']
  const maps = Array.from({ length: 5 }, (_, i) => frame(i))
  const layers = colors.map((color, i) => {
    const g = new Group()
    group.add(g)
    g.position.set((i - 1) * 0.94, (1 - i) * 0.09, (i - 1) * 0.8)
    g.rotation.z = (2 - i) * 0.065
    block(g, 4.65, 3.04, 0.13, 0, 0, 0, color, 0.065)
    for (let k = 0; k < 15; k++)
      for (const side of [-1, 1]) {
        block(
          g,
          0.162,
          0.1,
          0.018,
          (k - 7) * 0.296,
          1.366 * side,
          0.07,
          i === 2 ? '#c3f5de' : '#b7e7d8',
          0.008,
        )
      }
    const plane = label(g, 4.34, 2.48, maps[1], 0, 0, 0.079)
    return { g, plane }
  })
  return (step) => {
    layers.forEach(({ g, plane }, i) => {
      plane.material.map = maps[(step + i + 3) % 5]
      g.rotation.z = (2 - i) * 0.07 + Math.sin(step * 1.57) * 0.046
    })
  }
}
function network(group) {
  group.rotation.set(0.72, -0.1, -0.03)
  const grid = new Group()
  group.add(grid)
  grid.rotation.y = -0.37
  const cubes = Array.from({ length: 32 }, (_, i) => {
    const unit = new Group()
    grid.add(unit)
    block(unit, 0.79, 0.64, 0.79, 0, 0, 0, '#306be3', 0.085)
    str(unit, 0.54, 0.32, '.' + i, 'white', 0, 0.326, 0, true)
    return unit
  })
  return (step) => {
    const per = 32 >> step
    cubes.forEach((unit, i) => {
      const part = Math.floor(i / per),
        row = Math.floor(i / 8),
        col = i % 8
      const active = i < per
      unit.position.set(
        (col - 3.5) * 0.852 + (step === 3 ? (col < 4 ? -0.1 : 0.1) : 0),
        active ? 0.22 : -0.13,
        (row - 1.5) * 0.852 + (step === 0 ? 0 : step === 1 ? (row < 2 ? -0.1 : 0.1) : (row - 1.5) * 0.13),
      )
      unit.children[0].material.color.set(
        ['#2264e2', '#50758e', '#009b9b', '#8259c3', '#128192', '#515b8e', '#336eb1', '#417f78'][part],
      )
    })
  }
}
function exchange(group) {
  group.rotation.set(0.54, -0.38, 0)
  const slabs = []
  for (const [i, color] of ['#254598', '#1a775e', '#cf5d12'].entries()) {
    const unit = new Group()
    group.add(unit)
    block(unit, 4.8, 0.55, 2.65, 0, 0, 0, color, 0.125)
    str(unit, 4.12, 0.29, ['03   LEDGER', '02   MATCH', '01   LIMIT'][i], '#ffffff', -0.15, 0, 1.329)
    slabs.push(unit)
  }
  const ticket = texture(1024, 490, (c) => {
    c.fillStyle = '#fff4d8'
    c.fillRect(0, 0, 1024, 490)
    c.fillStyle = '#2b302e'
    c.font = 'bold 72px monospace'
    c.fillText('DEMO / POINT', 70, 116)
    c.fillRect(70, 152, 870, 5)
    c.fillStyle = '#b14706'
    c.font = 'bold 58px monospace'
    c.fillText('SELL  3 × 100', 70, 264)
    c.fillStyle = '#145248'
    c.fillText('BUY   2 × 105', 70, 385)
    for (let i = 0; i < 20; i++) c.fillRect(717 + i * 11, 204, i % 3 === 0 ? 8 : 4, 190)
  })
  label(slabs[2], 4.45, 2.32, ticket, 0, 0.28, 0, true)
  const coins = []
  for (let i = 0; i < 5; i++) {
    const g = new Group()
    const coin = new Mesh(
      new CylinderGeometry(0.96, 0.96, 0.19, 64),
      new MeshStandardMaterial({ color: '#ffb02c', metalness: 0.25, roughness: 0.55 }),
    )
    g.add(coin)
    const map = texture(512, 512, (c) => {
      c.strokeStyle = '#9e5308'
      c.lineWidth = 10
      c.beginPath()
      c.arc(256, 256, 234, 0, 2 * Math.PI)
      c.stroke()
      c.fillStyle = '#814308'
      c.textAlign = 'center'
      c.font = '900 305px sans-serif'
      c.fillText('P', 256, 365)
    })
    label(g, 1.9, 1.9, map, 0, 0.1, 0, true)
    group.add(g)
    coins.push(g)
  }
  return (step) => {
    group.rotation.y = -0.3 + step * 0.065
    slabs.forEach((obj, i) =>
      obj.position.set(-1 + (2 - i) * 0.14, (i - 1) * 0.81 + (2 - i === step ? 0.15 : 0), 0),
    )
    coins.forEach((obj, i) => {
      obj.rotation.x = i === 4 ? 0.46 : 0
      obj.position.set(2.55, -1 + i * 0.21 + (i === 4 ? 0.7 + step * 0.14 : 0), 0.3)
    })
  }
}
// 无 WebGL 时仍可逐步查看各帧、子网分组和订单状态。
export function illustrate(kind, step, holder, guide) {
  holder.replaceChildren()
  if (guide) {
    const canvas = document.createElement('canvas')
    canvas.width = 1120
    canvas.height = 602
    drawEditor(canvas.getContext('2d'), guide.examples[step], guide.color)
    holder.append(canvas)
    return
  }
  if (kind === 'ff') {
    const map = frame(step)
    holder.append(map.image)
    map.dispose()
  } else if (kind === 'ip') {
    for (let i = 0; i < 32; i++) {
      const cell = document.createElement('span')
      cell.textContent = '.' + i
      cell.style.background = [
        '#235abf',
        '#466578',
        '#007f78',
        '#7041a0',
        '#136a7c',
        '#42517e',
        '#365382',
        '#24645e',
      ][Math.floor(i / (32 >> step))]
      holder.append(cell)
    }
  } else {
    for (const line of [
      'DEMO / POINT',
      ['SELL   3 × 100', 'BUY    2 × 100', 'CANCEL 1 × 100', '5 DEMO · 1,000 POINT'][step],
    ]) {
      const row = document.createElement('span')
      row.textContent = line
      holder.append(row)
    }
  }
}
export function scene(kind, canvas, fallback, guide) {
  try {
    const renderer = new WebGLRenderer({ canvas, alpha: true, antialias: true })
    renderer.setPixelRatio(Math.min(2, devicePixelRatio))
    renderer.setSize(800, 438, false)
    const world = new Scene(),
      group = new Group()
    const camera = new OrthographicCamera(-4.57, 4.57, 2.5, -2.5, 0.1, 60)
    camera.position.z = 15
    const key = new DirectionalLight(0xfff8ed, 2.18)
    key.position.set(4, 7, 6)
    world.add(new HemisphereLight(0xffffff, 0xb5c7e0, 1.93), key, group)
    const update = guide
      ? editor(group, guide, { texture, label, block })
      : { ff: film, ip: network, ex: exchange }[kind](group)
    let visible = true
    const paint = () => {
      if (visible && !document.hidden) renderer.render(world, camera)
    }
    new IntersectionObserver(([entry]) => {
      visible = entry.isIntersecting
      paint()
    }).observe(canvas)
    document.addEventListener('visibilitychange', paint)
    canvas.addEventListener('webglcontextlost', (event) => {
      event.preventDefault()
      fallback()
    })
    canvas.addEventListener('webglcontextrestored', () => {
      fallback(false)
      paint()
    })
    return (step) => {
      update(step)
      paint()
    }
  } catch {
    fallback()
    return () => {}
  }
}
