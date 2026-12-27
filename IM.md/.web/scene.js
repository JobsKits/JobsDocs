import * as T from 'three'
import land from 'world-atlas/land-110m.json'
import {feature} from 'topojson-client'

// Orthographic projection keeps the route, globe and folded paper legible at phone widths.
export function flight(canvas) {
  let renderer
  try { renderer = new T.WebGLRenderer({canvas,alpha:true,antialias:true,preserveDrawingBuffer:true}) }
  catch (e) { console.warn(e.message); return () => {} }
  const scene = new T.Scene(), cam = new T.OrthographicCamera(-400,400,280,-280,1,2000)
  cam.position.z=900
  const globe = new T.Group(), planet = new T.Group(), plane = new T.Group()
  scene.add(globe,plane)
  globe.add(planet)
  globe.position.set(22,-145,0)
  const radius=270, pi=Math.PI, vec=(...xyz)=>new T.Vector3(...xyz)
  const glow=(size,color,opacity)=>{
    const sheet=document.createElement('canvas')
    sheet.width=sheet.height=128
    const brush=sheet.getContext('2d'), grad=brush.createRadialGradient(64,64,0,64,64,64)
    for(const [k,a] of [[0,1],[.12,.65],[.38,.22],[1,0]]) grad.addColorStop(k,'rgba(255,255,255,'+a+')')
    brush.fillStyle=grad
    brush.fillRect(0,0,128,128)
    const glow=new T.Sprite(new T.SpriteMaterial({color,opacity,map:new T.CanvasTexture(sheet),depthWrite:false,transparent:true,blending:T.AdditiveBlending}))
    glow.scale.setScalar(size)
    return glow
  }
  const dot=(rad,color)=>new T.Mesh(new T.SphereGeometry(rad,12,8),new T.MeshBasicMaterial({color}))
  const tube=(group,points,r,color,opacity=1)=>{
    const curve = new T.CatmullRomCurve3(points)
    const mesh=new T.Mesh(new T.TubeGeometry(curve,84,r,5,false),new T.MeshBasicMaterial({color,opacity,transparent:true,depthWrite:false}))
    group.add(mesh)
    return curve
  }
  const earth = new T.Mesh(new T.SphereGeometry(radius,128,96),new T.ShaderMaterial({
    vertexShader:'varying vec3 n; void main(){n=normalMatrix*normal;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
    fragmentShader:`varying vec3 n;
    void main(){
      float d=1.-max(0.,normalize(n).z);
      float sun=clamp(dot(n,normalize(vec3(-.75,1.,.5))),0.,1.);
      vec3 c=mix(vec3(.008,.04,.119),vec3(.01,.19,.48),sun)*(.63+.37*d);
      c+=pow(d,2.4)*vec3(.02,.32,.8)+pow(d,10.)*vec3(.48,.58,.84);
      gl_FragColor=vec4(c,1.);
    }`
  }))
  globe.add(earth)
  const halo=glow(1030,0x006bff,1.6)
  halo.position.z=-15
  globe.add(halo)
  // Sample the public-domain Natural Earth land polygons on an equal-spacing sphere.
  const mask=document.createElement('canvas')
  mask.width=1440
  mask.height=720
  const brush=mask.getContext('2d')
  const {geometry}=feature(land,land.objects.land).features[0]
  for(const polygon of geometry.type==='Polygon'?[geometry.coordinates]:geometry.coordinates){
    brush.beginPath()
    for(const ring of polygon){
      ring.forEach(([x,y],i)=>brush[i?'lineTo':'moveTo']((x+180)*4,(90-y)*4))
      brush.closePath()
    }
    brush.fill('evenodd')
  }
  const pixels=brush.getImageData(0,0,1440,720).data
  const point=(x,y,r=radius+1)=>{
    const lat=y*pi/180,lon=(x-100)*pi/180
    return vec(r*Math.sin(lon)*Math.cos(lat),r*Math.sin(lat),r*Math.cos(lon)*Math.cos(lat))
  }
  const coords=[],colors=[]
  for(let y=-85;y<=85;y+=1.02){
    const inc=1.04/Math.cos(y*pi/180)
    for(let x=-180;x<180;x+=inc){
      if(pixels[4*(Math.floor((90-y)*4)*1440+Math.floor((180+x)*4))+3]<125) continue
      coords.push(...point(x,y).toArray())
      const i=.45+.55*Math.abs(Math.cos(x*.09+y*.05))
      colors.push(.15*i,.59*i,1*i)
    }
  }
  const dots=new T.BufferGeometry()
  dots.setAttribute('position',new T.Float32BufferAttribute(coords,3))
  dots.setAttribute('color',new T.Float32BufferAttribute(colors,3))
  const landMat=new T.PointsMaterial({size:2.5,vertexColors:true,transparent:true,opacity:.82})
  planet.add(new T.Points(dots, landMat))
  for(let x=0;x<180;x+=15){
    tube(planet,Array.from({length:91},(_,i)=>point(x,i*4,radius+.5)),.29,0x68caff,.22)
  }
  for(let y=-75;y<90;y+=15){
    tube(planet,Array.from({length:91},(_,i)=>point(i*4,y,radius+.5)),.28,0x68caff,.25)
  }
  const cities=[[18,48],[52,23],[77,29],[100,5],[116,40],[141,36],[124,62],[65,57],[112,-19],[45,-10]]
  const locations=cities.map(c=>point(...c,radius+2))
  for (const loc of locations){
    const pin=dot(2.7,0xffffff),shine=glow(40,0x56e3ff,1)
    pin.position.copy(loc)
    shine.position.copy(loc).multiplyScalar(1.013)
    planet.add(pin,shine)
  }
  const beacons=[]
  for(const [a,b,h] of [[0,4,74],[4,1,52],[4,5,41],[5,3,85],[0,2,63],[4,8,74],[5,6,39],[9,3,46],[7,4,45],[1,6,85],[0,5,124]]){
    const u=locations[a],v=locations[b],mid=u.clone().lerp(v,.5).normalize().multiplyScalar(radius+h)
    const path=tube(planet,[u,mid,v],.65,0x62deff,.65)
    const bead=dot(1.75,0xdaffff)
    bead.add(glow(18,0x4ee8ff,1))
    planet.add(bead)
    beacons.push({bead,path})
  }
  // The four folds have different normals and a shared nose.
  const nose=[115,78,12],a=[-134,4,4],b=[-54,-17,16],c=[-39,-79,2],d=[-17,-42,25],e=[53,-98,6]
  function fold(points,colors){
    const geo=new T.BufferGeometry()
    geo.setAttribute('position',new T.Float32BufferAttribute(points.flat(),3))
    geo.setAttribute('color',new T.Float32BufferAttribute(colors.flatMap(k=>new T.Color(k).toArray()),3))
    plane.add(new T.Mesh(geo,new T.MeshBasicMaterial({vertexColors:true,side:T.DoubleSide})))
  }
  fold([nose,a,b],[0xffffff,0x9edefd,0xf8ffff])
  fold([nose,b,c],[0x70dbff,0x1766c4,0x1979ee])
  fold([nose,c,d],[0x53c4ff,0x72cffb,0x2f8ae3])
  fold([nose,d,e],[0xffffff,0xeafaff,0x7cc6ff])
  const trail=[vec(-341,-120,300),vec(-258,-22,320),vec(-170,42,326),vec(-85,76,331),vec(-33,91,340)]
  const track=tube(scene,trail,1.5,0xc9faff,.91)
  tube(scene,trail,4.8,0x268eff,.24)
  for(let i=0;i<24;i++){
    const s=glow(26,0x3ac5ff,.32)
    s.position.copy(track.getPoint(i/24))
    scene.add(s)
  }
  const packet=dot(4,0xffffff)
  packet.add(glow(52,0x44ceff,1))
  scene.add(packet)
  const motion=matchMedia('(prefers-reduced-motion: reduce)')
  let visible=false,drag=null,angle=0,aim=0,t=0,frame=0,last=0,step=0
  const render=()=>{
    planet.rotation.set(.37,angle,-.13)
    plane.position.set(22+step*3,110+Math.sin(t*.85)*6+step*1.65,352)
    plane.rotation.set(.04*Math.sin(t),.08*Math.sin(t*.8),-.05+Math.sin(t*.73)*.055)
    packet.position.copy(track.getPoint((.55+t*.23+step*.15)%1))
    beacons.forEach(({bead,path},i)=>bead.position.copy(path.getPoint((.26+i*.313+t*(.13+.006*i)+step/7)%1)))
    renderer.render(scene,cam)
  }
  function loop(now){
    frame=0
    if(!visible||document.hidden||motion.matches)return
    if(now-last>32){
      const dt=Math.min((now-last)*.001,.05)
      t+=dt
      last=now
      if(!drag)aim+=dt*.026
      angle+=(aim-angle)*.14
      render()
    }
    frame=requestAnimationFrame(loop)
  }
  const wake=()=>{if(!frame)frame=requestAnimationFrame(loop)}
  new IntersectionObserver(([entry])=>{visible=entry.isIntersecting;wake()}).observe(canvas)
  document.addEventListener('visibilitychange',wake)
  motion.addEventListener('change',wake)
  canvas.addEventListener('pointerdown',ev=>{
    drag={x:ev.clientX,base:angle}
    canvas.setPointerCapture(ev.pointerId)
  })
  canvas.addEventListener('pointermove',ev=>{
    if(!drag)return
    angle=aim=drag.base+(ev.clientX-drag.x)/150
    render()
  })
  canvas.addEventListener('lostpointercapture',()=>{drag=null})
  new ResizeObserver(()=>{
    const width=canvas.clientWidth
    if(!width)return
    renderer.setPixelRatio(Math.min(2,devicePixelRatio))
    renderer.setSize(width,canvas.clientHeight,false)
    landMat.size=2.5*width/800
    render()
  }).observe(canvas)
  render()
  canvas.dataset.ready='yes'
  canvas.addEventListener('webglcontextlost',()=>{delete canvas.dataset.ready;visible=false})
  return n=>{step=n;angle=aim=(n-1)*.18;render()}
}
