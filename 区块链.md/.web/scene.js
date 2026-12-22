import * as THREE from 'three';

// 玻璃外壳、金属切片和晶核共享同一个立方体。局部坐标保留每个面的刻度方向。
const vertex = `
  varying vec2 coord;
  varying vec3 local;
  varying vec3 face;
  varying vec3 eye;
  void main() {
    coord = uv;
    local = position;
    face = normal;
    eye = normalize(cameraPosition - (modelMatrix * vec4(position, 1.)).xyz);
    gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.);
  }
`;

const glass = `
  varying vec2 coord;
  varying vec3 local;
  varying vec3 face;
  varying vec3 eye;
  uniform float layer;
  uniform float tint;

  float stroke(float x, float halfWidth) {
    float aa = max(fwidth(x) * .66, .0001);
    return 1. - smoothstep(halfWidth - aa, halfWidth + aa, abs(x));
  }

  void main() {
    vec2 d = .5 - abs(coord - .5);
    float rim = min(d.x, d.y);
    float corner = max(d.x, d.y);
    float y = local.y + .5;
    vec3 ink = mix(vec3(.018,.39,.39), vec3(.02,.40,.61), tint);
    vec3 jade = mix(vec3(.03,.81,.68), vec3(.045,.72,.84), tint);
    vec3 ice = vec3(.90,1.,.99);
    float top = max(0.,face.y);
    float side = abs(face.x);
    float gleam = coord.x + coord.y * .54 + dot(eye, vec3(.64,.22,-.47));
    float flash = exp(-80. * pow(abs(gleam - 1.03), 2.));
    float edge = stroke(rim, .009);
    float etch = stroke(rim - .041, .004);
    float shade = smoothstep(.02, .91, y);
    vec3 color;
    float alpha = 1.;

    if (layer < .5) {
      // 透明内外表面分开着色，薄边和切角保持锐利。
      float fresnel = 1. - abs(dot(face, normalize(eye)));
      float bright = .12 + shade*.55 + top*.18 - side*.15;
      color = mix(ink, jade, .42 + .48*bright);
      color = mix(color, ice, clamp(bright*.71 + top*.31 + flash*.39, 0., 1.));
      alpha = .38 + .18*side - .16*top + .14*fresnel;
      float bevel = stroke(rim-.016,.007);
      float accent = 1. - smoothstep(.105, .112, corner);
      float ticks = stroke(fract(corner*25.)-.5,.08)
                  * (1. - smoothstep(.057,.067,rim)) * step(.16,corner);
      float trace = max(ticks, etch * (.35+.65*accent));
      color = mix(color, ink, .66*trace);
      alpha += .28*trace;
      color = mix(color, ice, bevel + .55*etch);
      alpha += .36*bevel;
      color = mix(color, mix(ink, jade, top*.52), edge);
      alpha += edge * (.30 + accent*.32);
      float fastener = stroke(length(d - .067), .012);
      color = mix(color, ice, fastener);
      alpha = min(1., alpha + fastener);
      #ifdef FLIP_SIDED
        alpha *= .51;
      #endif
    } else if (layer < 1.5) {
      color = mix(ink, jade, .23 + .57*shade - .22*side);
      color = mix(color, ice, .08 + .75*top + .24*flash);
      color = mix(color, ice, max(edge, etch*.45));
      float dotGrid = length(fract(coord*8.)-.5);
      float lights = stroke(dotGrid, .095) * step(.11, rim);
      color = mix(color, ice, lights*(.29 + top*.17));
    } else {
      color = mix(ink, jade, .24 + .51*top + .18*y);
      color = mix(color, ice, .8*etch + .49*top);
      alpha = .67 - top*.29;
    }
    gl_FragColor = vec4(color, alpha);
  }
`;

const grid = `
  varying vec2 coord;
  void main() {
    vec2 p = (coord - .5) * 10.;
    vec2 g = p / .41;
    vec2 d = abs(fract(g + .5) - .5) / max(fwidth(g), vec2(.001));
    float lines = 1. - smoothstep(.0,1.2,min(d.x,d.y));
    float dots = 1. - smoothstep(.8,2.5,length(d));
    float fade = 1. - smoothstep(1.2,4.5,length(p));
    gl_FragColor = vec4(.09,.57,.53,fade*(lines*.12+dots*.34));
  }
`;

function buildNetwork(scene) {
  const cube = new THREE.BoxGeometry();
  const plane = new THREE.PlaneGeometry();
  const bead = new THREE.SphereGeometry(1, 12, 8);
  const motion = new THREE.Group();
  scene.add(motion);

  function mesh(parent, geometry, material, position, size, order) {
    const part = new THREE.Mesh(geometry, material);
    part.position.fromArray(position);
    part.scale.fromArray(size);
    part.renderOrder = order;
    parent.add(part);
    return part;
  }

  function ground(fragmentShader, position, size, order) {
    const material = new THREE.ShaderMaterial({
      vertexShader: vertex, fragmentShader, transparent: true, depthWrite: false
    });
    const surface = mesh(scene, plane, material, position, [size, size, 1], order);
    surface.rotation.x = -Math.PI / 2;
    return surface;
  }

  ground(grid, [0, -1.11, 0], 10, -4);
  const nodes = [
    [0, 0, 0, 1.86, .18],
    [-1.02, -.30, 2.25, 1.09, .07],
    [1.02, .32, -2.25, 1.26, .78]
  ];

  for (const [x, y, z, size, tint] of nodes) {
    ground(`
      varying vec2 coord;
      void main() {
        vec2 p = (coord - .5) * 2.;
        float dist = dot(p,p);
        gl_FragColor = vec4(.02,.49,.43, exp(-dist*5.)*.22 + exp(-dist*15.)*.16);
      }`, [x, -1.09, z], size*2.04, -3);

    const block = new THREE.Group();
    block.position.set(x, y, z);
    block.scale.setScalar(size);
    motion.add(block);
    function layer(kind, side, level, scale, order) {
      const material = new THREE.ShaderMaterial({
        vertexShader: vertex, fragmentShader: glass, side,
        uniforms: { layer: {value: kind}, tint: {value: tint} },
        transparent: kind !== 1, depthWrite: kind === 1
      });
      mesh(block, cube, material, [0, level, 0], scale, order);
    }
    layer(0, THREE.BackSide, 0, [1, 1, 1], 1);
    layer(2, THREE.FrontSide, -.408, [.86, .033, .86], 2);
    layer(2, THREE.FrontSide, -.325, [.73, .024, .73], 3);
    layer(1, THREE.FrontSide, .014, [.49, .49, .49], 0);
    layer(2, THREE.FrontSide, .34, [.64, .013, .64], 4);
    layer(0, THREE.FrontSide, 0, [1, 1, 1], 5);
  }

  const mint = new THREE.MeshBasicMaterial({color: 0x14ae9b});
  const white = new THREE.MeshBasicMaterial({color: 0xeafffa});
  const aqua = new THREE.MeshBasicMaterial({color: 0x40c9c3});
  const flows = [];
  const vector = point => new THREE.Vector3(...point);
  function dot(point, radius, material = mint) {
    return mesh(motion, bead, material, point, [radius, radius, radius], 0);
  }

  // 两侧各三根错层导线。光点沿实际导线曲线移动，避免穿过区块表面。
  for (const sign of [-1, 1]) {
    for (const offset of [-1, 0, 1]) {
      const points = [
        [.39, 0, .90], [.39, 0, 1.15], [.54, .10, 1.33],
        [.88, .27, 1.33], [1.02, .31, 1.49], [1.02, .31, 1.80]
      ].map(([x,y,z]) => vector([sign*x, sign*y + offset*.105, -sign*z]));
      const curve = new THREE.CatmullRomCurve3(points);
      const tube = new THREE.TubeGeometry(curve, 28, offset ? .009 : .018, 6, false);
      mesh(motion, tube, offset ? aqua : mint, [0,0,0], [1,1,1], 0);
      if (!offset) flows.push({sign, curve, point: dot([0,0,0], .046, white)});
    }
  }

  const lines = [];
  function path(points) {
    for (let i = 1; i < points.length; i++) lines.push(...points[i-1], ...points[i]);
  }
  // 外围节点从两个卫星区块分叉，折线和晶体使用同一个空间坐标系。
  for (const sign of [-1, 1]) {
    const branches = [
      [[.89,.27,0],[1.59,.27,0],[2.17,.27,.57],[3.1,.27,.57]],
      [[1.59,.27,0],[1.59,.27,-.85],[2.45,.27,-.85]],
      [[.77,-.57,.56],[1.42,-.57,.56],[2.08,-.57,1.22],[2.84,-.57,1.22]],
      [[1.4,.39,-2.25],[2.03,.39,-2.25],[2.03,.39,-2.94]],
      [[.28,.73,-.86],[.28,.73,-1.69],[-.53,.73,-2.50],[-1.51,.73,-2.50]]
    ];
    for (const branch of branches) {
      const points = branch.map(([x,y,z]) => [x*sign, y, z*sign]);
      path(points);
      dot(points.at(-1), .04);
      dot(points[1], .024, aqua);
    }
  }
  const geometry = new THREE.BufferGeometry();
  geometry.setAttribute('position', new THREE.Float32BufferAttribute(lines, 3));
  motion.add(new THREE.LineSegments(geometry, new THREE.LineBasicMaterial({
    color: 0x169d92, transparent: true, opacity: .48, depthWrite: false
  })));

  return time => {
    motion.position.y = Math.sin(time*.83)*.046;
    for (const {sign, curve, point} of flows) {
      const t = (time*.34 + (sign > 0 ? .24 : .67)) % 1;
      curve.getPointAt(sign > 0 ? t : 1-t, point.position);
    }
  };
}

export function mountScene(container) {
  if (!container) return;
  const canvas = document.createElement('canvas');
  const context = canvas.getContext('webgl2', {alpha:true, antialias:true, powerPreference:'low-power'});
  if (!context) return;

  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(16, 1, .1, 60);
  const reduced = matchMedia('(prefers-reduced-motion: reduce)');
  const listeners = new AbortController();
  const on = (target, name, handler) => target.addEventListener(name, handler, {signal:listeners.signal});
  let renderer, resize, observer, update;
  let frame = 0, last = 0, time = 0, yaw = .675, tilt = .468;
  let pointer, visible = true, paused = false, dirty = true, disposed = false;

  function dispose() {
    if (disposed) return;
    disposed = true;
    cancelAnimationFrame(frame);
    listeners.abort();
    resize?.disconnect();
    observer?.disconnect();
    container.classList.remove('is-ready');
    canvas.remove();
    const resources = new Set();
    scene.traverse(object => {
      if (object.geometry) resources.add(object.geometry);
      if (object.material) resources.add(object.material);
    });
    for (const resource of resources) resource.dispose();
    renderer?.dispose();
  }

  function draw(now) {
    frame = 0;
    if (disposed || !visible || document.hidden) return;
    const animate = !paused && !pointer && !reduced.matches;
    if (dirty || now - last >= 1000/30 - 1) {
      if (animate && last) time += Math.min(.08, (now-last)/1000);
      last = now;
      dirty = false;
      const angle = yaw + Math.sin(time*.43)*.042;
      // 旋转到端视图时，近端区块在相机中的投影会变大。用最外角的投影留出边距。
      const x = Math.sin(angle), z = Math.cos(angle);
      const reach = Math.abs(1.02*x - 2.25*z) + .63*(Math.abs(x) + Math.abs(z));
      const span = 2*Math.tan(camera.fov*Math.PI/360);
      const extent = 2.2*(Math.cos(tilt) + reach*Math.sin(tilt));
      const height = Math.max(4.76, 7.38/camera.aspect,
        extent + span*(reach*Math.cos(tilt) - Math.sin(tilt)));
      const distance = height / span;
      camera.position.setFromSphericalCoords(distance, Math.PI/2-tilt, angle);
      camera.lookAt(0,0,0);
      update(time);
      renderer.render(scene, camera);
      if (!disposed && !context.isContextLost()) container.classList.add('is-ready');
    }
    if (animate && !disposed) frame = requestAnimationFrame(draw);
  }

  function refresh() {
    dirty = true;
    if (!disposed && !frame) frame = requestAnimationFrame(draw);
  }

  function measure() {
    const width = container.clientWidth, height = container.clientHeight;
    if (!width || !height) return;
    camera.aspect = width/height;
    camera.updateProjectionMatrix();
    renderer.setPixelRatio(Math.min(2, window.devicePixelRatio || 1));
    renderer.setSize(width,height,false);
    refresh();
  }

  function rotate(dx, dy) {
    yaw -= dx;
    tilt = THREE.MathUtils.clamp(tilt + dy, .22, .82);
    refresh();
  }

  function reset() {
    yaw = .675;
    tilt = .468;
    time = 0;
    refresh();
  }

  try {
    renderer = new THREE.WebGLRenderer({canvas,context,alpha:true,antialias:true});
    renderer.debug.onShaderError = () => queueMicrotask(dispose);
    update = buildNetwork(scene);
    canvas.tabIndex = 0;
    canvas.setAttribute('aria-label','区块链立体模型。拖动或按方向键旋转，空格暂停或继续，Home 复位。');
    canvas.setAttribute('aria-keyshortcuts','ArrowLeft ArrowRight ArrowUp ArrowDown Space Home');
    Object.assign(canvas.style, {display:'block',width:'100%',height:'100%',cursor:'grab',touchAction:'pan-y pinch-zoom'});
    container.append(canvas);
    on(canvas,'webglcontextlost', dispose);
    on(canvas,'pointerdown', event => {
      if (!event.isPrimary || event.button !== 0) return;
      pointer = {id:event.pointerId, x:event.clientX, y:event.clientY};
      canvas.setPointerCapture(pointer.id);
      canvas.style.cursor = 'grabbing';
    });
    on(canvas,'pointermove', event => {
      if (pointer?.id !== event.pointerId) return;
      rotate((event.clientX - pointer.x)*.009, (event.clientY - pointer.y)*.006);
      pointer.x = event.clientX;
      pointer.y = event.clientY;
    });
    on(canvas,'lostpointercapture', () => {
      pointer = null;
      canvas.style.cursor = 'grab';
      refresh();
    });
    on(canvas,'keydown', event => {
      if (event.altKey || event.ctrlKey || event.metaKey) return;
      switch (event.key) {
        case 'ArrowLeft': rotate(-.14,0); break;
        case 'ArrowRight': rotate(.14,0); break;
        case 'ArrowUp': rotate(0,.07); break;
        case 'ArrowDown': rotate(0,-.07); break;
        case ' ': paused = !paused; refresh(); break;
        case 'Home': reset(); break;
        default: return;
      }
      event.preventDefault();
    });
    on(canvas,'dblclick', reset);
    on(reduced,'change',refresh);
    on(document,'visibilitychange',refresh);
    resize = new ResizeObserver(measure);
    resize.observe(container);
    observer = new IntersectionObserver(([entry]) => {
      visible = entry.isIntersecting;
      if (visible) refresh();
    });
    observer.observe(container);
    measure();
    return dispose;
  } catch {
    dispose();
  }
}
