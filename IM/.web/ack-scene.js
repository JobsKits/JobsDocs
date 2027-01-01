import * as T from 'three'
import {RoundedBoxGeometry} from 'three/addons/geometries/RoundedBoxGeometry.js'

// A seek must produce the same frame as playback, including the still-pending bubble.
export function createAckScene(canvas) {
  let renderer
  try {
    const context=canvas.getContext('webgl2',{alpha:true,antialias:true})
    if (!context) return null
    renderer=new T.WebGLRenderer({canvas,context,alpha:true,antialias:true})
  } catch { return null }
  const scene=new T.Scene(), camera=new T.OrthographicCamera(-1,1,1,-1,1,1600)
  camera.position.z=700
  const pi=Math.PI, ease=T.MathUtils.smoothstep
  const blue=0x42baff, jade=0x45f1cd, amber=0xffbd47, coral=0xff5663
  const basic=color=>new T.MeshBasicMaterial({color})
  const metal=color=>new T.MeshPhongMaterial({color,specular:0x98ccff,shininess:34})
  function put(parent,item,x=0,y=0,z=0) {
    parent.add(item)
    item.position.set(x,y,z)
    return item
  }
  const group=(parent,...p)=>put(parent,new T.Group(),...p)
  const mesh=(parent,shape,material,...p)=>put(parent,new T.Mesh(shape,material),...p)
  const slab=(parent,w,h,d,r,material,...p)=>mesh(parent,new RoundedBoxGeometry(w,h,d,3,r),material,...p)
  const disc=(parent,r,material,...p)=>mesh(parent,new T.CircleGeometry(r,40),material,...p)
  const stroke=(parent,w,h,material,x,y,z,angle=0)=>{
    const bar=mesh(parent,new T.PlaneGeometry(w,h),material,x,y,z)
    bar.rotation.z=angle
    return bar
  }
  put(scene,new T.HemisphereLight(0xe4f7ff,0x4d82ce,1.7))
  put(scene,new T.DirectionalLight(0xffffff,2.05),-3,6,4)
  put(scene,new T.DirectionalLight(0x59c9ff,2.2),4,2,-3)

  const sheet=document.createElement('canvas')
  sheet.width=sheet.height=128
  const ctx=sheet.getContext('2d'), radial=ctx.createRadialGradient(64,64,0,64,64,64)
  for(const [t,a] of [[0,1],[.2,.58],[.55,.15],[1,0]]) radial.addColorStop(t,'rgba(255,255,255,'+a+')')
  ctx.fillStyle=radial
  ctx.fillRect(0,0,128,128)
  const soft=new T.CanvasTexture(sheet)
  function halo(parent,color,size,opacity,...p) {
    const sprite=put(parent,new T.Sprite(new T.SpriteMaterial({color,map:soft,opacity,depthWrite:false})),...p)
    sprite.scale.setScalar(size)
    return sprite
  }
  function station() {
    const base=group(scene)
    const light=halo(base,0x167dff,274,.36,0,0,-98)
    const shadow=halo(base,0x177aff,178,.72,0,-86,-88)
    shadow.scale.y=40
    const rim=mesh(base,new T.RingGeometry(66,67.5,80),
      new T.MeshBasicMaterial({color:blue,transparent:true,opacity:.5,depthWrite:false}),0,-86,-77)
    rim.scale.y=.185
    return {base,light,rim,body:group(base)}
  }

  // Screen surfaces sit inside a bevelled chassis. Both handsets reuse the same glass.
  const surface=document.createElement('canvas')
  surface.width=336
  surface.height=648
  const glass=surface.getContext('2d')
  glass.scale(4,4)
  const wash=glass.createLinearGradient(0,0,60,162)
  wash.addColorStop(0,'#194578')
  wash.addColorStop(1,'#091b3a')
  glass.fillStyle=wash
  glass.beginPath()
  glass.roundRect(0,0,84,162,11)
  glass.fill()
  const pill=(x,y,w,h,color)=>{
    glass.fillStyle=color
    glass.beginPath()
    glass.roundRect(x,y,w,h,Math.min(w,h)/2)
    glass.fill()
  }
  pill(29,4,26,7,'#060f25')
  pill(49,6,3,3,'#234967')
  pill(7,17,15,15,'#4ebbff')
  pill(12,20,5,5,'white')
  pill(10,26,9,3,'white')
  pill(27,20,33,3,'#d2efff')
  pill(27,26,22,2,'#6fb9f5')
  pill(68,23,3,3,'#a5d8ff')
  pill(73,23,3,3,'#a5d8ff')
  pill(0,37,84,.6,'#426086')
  pill(6,135,53,13,'#243f64')
  pill(63,134,15,15,'#349ef7')
  pill(66.5,140.5,8,2,'white')
  pill(69.5,137.5,2,8,'white')
  pill(27,155,30,2,'#e4f0ff')
  const display=new T.CanvasTexture(surface)
  display.colorSpace=T.SRGBColorSpace
  const screen=new T.MeshBasicMaterial({map:display,alphaTest:.4})
  const pearl=basic(0xe4f6ff), dark=basic(0x09375b), shell=metal(0x85b7e8)
  function bubble(parent,outgoing,reply) {
    const side=outgoing?1:-1, w=reply?35:58, h=reply?23:31
    const item=group(parent,side*(36-w/2),reply?-24:18,8.4)
    const paint=basic(outgoing?reply?0x32d9bd:0x148ff8:0xd9f1ff)
    const ink=outgoing&&!reply?pearl:dark
    const shape=new T.Shape()
    shape.moveTo(-w/2+8,-h/2)
    shape.lineTo(w/2-8,-h/2)
    shape.quadraticCurveTo(w/2,-h/2,w/2,-h/2+8)
    shape.lineTo(w/2,h/2-8)
    shape.quadraticCurveTo(w/2,h/2,w/2-8,h/2)
    shape.lineTo(-w/2+8,h/2)
    shape.quadraticCurveTo(-w/2,h/2,-w/2,h/2-8)
    shape.lineTo(-w/2,-h/2+8)
    shape.quadraticCurveTo(-w/2,-h/2,-w/2+8,-h/2)
    mesh(item,new T.ShapeGeometry(shape),paint)
    const tail=new T.Shape()
    tail.moveTo(side*(w/2-12),-h/2+3)
    tail.lineTo(side*(w/2+1),-h/2-1)
    tail.lineTo(side*(w/2-3),-h/2+12)
    mesh(item,new T.ShapeGeometry(tail),paint,0,0,.1)
    stroke(item,w-16,3.5,ink,0,reply?0:5,.4)
    if(!reply) stroke(item,26,3.5,ink,-8,-4,.4)
    return item
  }
  function phone(side) {
    const node=station()
    const body=node.body
    body.rotation.set(.14,-side*.31,side*.048,'YXZ')
    slab(body,95,173,14,7,shell)
    slab(body,90,168,13,6, basic(0x040d1d),0,0,1)
    slab(body,3,29,5,1.4,shell,side*47,21,0)
    mesh(body,new T.PlaneGeometry(84,162),screen,0,0,8)
    node.first=bubble(body,side<0,false)
    node.reply=bubble(body,side>0,true)
    return node
  }
  const left=phone(-1), right=phone(1)
  const badge=group(left.first,21,-12,1)
  disc(badge,11,dark)
  const status=disc(badge,9.6,basic(amber),0,0,.3)
  const clock=group(badge,0,0,.6), tick=group(badge,0,0,.6)
  stroke(clock,2.3,6.8,dark,0,2.4,0)
  stroke(clock,5.8,2.3,dark,1.9,-1.2,.1,-.48)
  stroke(tick,6.4,2.6,dark,-3,-1.6,0,-.78)
  stroke(tick,11,2.6,dark,2,.3,.1,.85)

  const server=station(), rack=server.body
  rack.rotation.set(.35,-.39,0,'YXZ')
  const LEDs=[], rails=[]
  const steel=metal(0x4485c4), face=metal(0x092a57), vent=basic(0x031b37)
  for(let i=0;i<3;i++){
    const y=(i-1)*39
    slab(rack,108,33,84,6,steel,0,y,0)
    slab(rack,109,5,85,2,basic(0x369ef5),0,y+10,0)
    slab(rack,101,26,10,4,face,0,y,39)
    rails.push(stroke(rack,92,2,basic(blue),0,y-10,44.2))
    for(let n=0;n<3;n++){
      LEDs.push(disc(rack,3.2,basic(jade),-39+n*11,y+1,44.5))
    }
    for(let n=0;n<7;n++) stroke(rack,3,12,vent,4+n*6,y+1,44.5)
  }
  const top=group(rack,0,56,0)
  top.rotation.x=-pi/2
  disc(top,14,pearl,-16,-5,0)
  disc(top,19,pearl,0,5,0)
  disc(top,13,pearl,17,-6,0)
  stroke(top,34,17,pearl,0,-10,0)

  // Curved lanes share one local coordinate system, mirrored for the two directions.
  function lane(side) {
    const frame=group(scene,0,0,6)
    frame.scale.x=side
    const arc=new T.QuadraticBezierCurve3(new T.Vector3(0,0,0),new T.Vector3(.5,22,0),new T.Vector3(1,0,0))
    const path=group(frame)
    const outline=new T.BufferGeometry().setFromPoints(arc.getPoints(48))
    const line=new T.Line(outline,new T.LineBasicMaterial({color:blue,opacity:.6,transparent:true}))
    path.add(line)
    const guide=mesh(path,new T.PlaneGeometry(1,1,48,1),basic(blue))
    const positions=guide.geometry.attributes.position
    for(let i=0;i<positions.count;i++){
      const t=(i%49)/48
      positions.setXYZ(i,t,44*t*(1-t)+(i<49?1.35:-1.35),.2)
    }
    const packet=group(frame,0,0,4)
    const aura=halo(packet,blue,88,.9,0,0,-6)
    const plane=group(packet)
    const tip=[21,0,1], upper=[-18,16,0], fold=[-10,2,4], keel=[-7,-10,-4], lower=[-14,-15,0]
    for(const [a,b,color] of [[upper,fold,0xe3faff],[fold,keel,0x206bcc],[keel,lower,0x52b6ff],[lower,[-6,-2,5],0x94e5ff]]){
      const geo=new T.BufferGeometry()
      geo.setAttribute('position',new T.Float32BufferAttribute([...tip,...a,...b],3))
      mesh(plane,geo,new T.MeshBasicMaterial({color,side:T.DoubleSide}))
    }
    const ack=group(packet)
    ack.scale.x=side
    const seal=disc(ack,15,basic(amber))
    stroke(ack,9,3.1,dark,-5,-2,1,-.76)
    stroke(ack,16,3.1,dark,3,.5,1,.82)
    return {frame,path,guide,line,packet,aura,plane,ack,seal,arc,side}
  }
  const lanes=[lane(-1),lane(1)]
  const fault=group(scene,0,0,20)
  halo(fault,coral,90,.88,0,0,-2)
  disc(fault,17,basic(0xd93047))
  for(const sign of [-1,1]) stroke(fault,21,4,pearl,0,0,.5,sign*pi/4)
  const sparks=Array.from({length:10},(_,i)=>stroke(fault,6,2.2,basic(0xff867a),0,0,1,i*pi/5))

  let width=0,height=0,dpr=0
  // Horizontal separation follows the DOM columns. Device size is limited by both axes.
  function layout(w,h,ratio) {
    width=w
    height=h
    dpr=ratio
    renderer.setPixelRatio(ratio)
    renderer.setSize(w,h,false)
    const unit=Math.min(w/535,h/220)
    camera.left=-w/(2*unit)
    camera.right=-camera.left
    camera.top=h/(2*unit)
    camera.bottom=-camera.top
    camera.updateProjectionMatrix()
    const offset=.34*w/unit
    left.base.position.x=-offset
    right.base.position.x=offset
    for (const {frame,path,side} of lanes) {
      frame.position.x=side*61
      path.scale.x=offset-61-45
    }
    fault.position.set(-61-lanes[0].path.scale.x/2,11,20)
  }
  function render(step,progress) {
    const w=canvas.clientWidth,h=canvas.clientHeight,ratio=Math.min(2,window.devicePixelRatio||1)
    if(!w||!h)return
    if(w!==width||h!==height||ratio!==dpr) layout(w,h,ratio)
    const p=T.MathUtils.clamp(progress,0,1)
    const phase=step+p
    const saved=phase>=2.35, confirmed=phase>=8.78
    left.first.scale.setScalar(.7+.3*ease(phase,0,.32))
    right.first.scale.setScalar(ease(phase,4.68,4.9))
    right.reply.scale.setScalar(ease(phase,5,5.22))
    left.reply.scale.setScalar(ease(phase,7.68,7.9))
    clock.visible=!confirmed
    tick.visible=confirmed
    clock.rotation.z=-2*pi*phase
    status.material.color.setHex(confirmed?jade:amber)
    LEDs.forEach((led,i)=>led.material.color.setHex(saved||i%3===0?jade:0x256591))
    rails.forEach((bar,i)=>bar.material.color.setHex(saved&&phase>2.35+i*.12?jade:blue))
    const active=[left,server,server,left,right,server,server,left,left,left][step]
    for (const node of [left,server,right]) {
      const focus=active===node
      const flash=focus?Math.sin(pi*ease(p,.53,1)):0
      node.body.position.y=flash*5
      node.light.material.opacity=focus ? .54+.21*flash : .24
      node.rim.material.opacity=focus ? .96 : .32
      node.rim.material.color.setHex(step===3&&focus&&p>=.5?coral:confirmed&&focus?jade:blue)
    }
    const side=[0,-1,0,-1,1,1,-1,-1,-1,-1][step]
    const reverse=step===1||step===5||step===6
    const receipt=step===3||step>=8
    const color=receipt?(step===8?jade:amber):step===5||step===7?jade:blue
    const lost=phase>=3.5&&phase<6.2
    for(const lane of lanes) {
      const {packet,plane,path,ack,aura,seal,line,guide,arc}=lane
      const broken=lane.side===-1&&lost
      const moving=side===lane.side&&!broken
      packet.visible=guide.visible=moving
      line.material.color.setHex(broken?coral:blue)
      line.material.opacity=broken ? .45 : .65
      if(!moving) continue
      const t=ease(p,.08,.92)
      const travel=receipt?t:.1+.8*t
      const x=reverse?1-travel:travel
      const pos=arc.getPoint(x)
      packet.position.set(pos.x*path.scale.x,pos.y,20)
      packet.rotation.z=Math.atan2(44*(1-2*x),path.scale.x)
      plane.scale.x=reverse?-1:1
      plane.visible=!receipt
      ack.visible=receipt
      aura.material.color.setHex(color)
      seal.material.color.setHex(color)
      guide.material.color.setHex(color)
      const segments=Math.round(t*48)
      guide.geometry.setDrawRange(reverse?(48-segments)*6:0,segments*6)
      // Merge a returned receipt into the existing status mark. Two checks would imply a read receipt.
      const merge=receipt ? 1-ease(p,.66,.79) : 1
      packet.scale.setScalar((.65+.35*Math.sin(pi*t))*merge)
      packet.visible=merge>0
    }
    fault.visible=lost
    const burst=ease(phase,3.5,3.89)
    fault.scale.setScalar((.8+.26*Math.sin(pi*burst))*(1-ease(phase,6,6.2)))
    sparks.forEach((ray,i)=>{
      const radius=17+(21+i%3*4)*burst
      ray.position.set(radius*Math.cos(ray.rotation.z),radius*Math.sin(ray.rotation.z),1)
      ray.scale.setScalar(1-burst)
    })
    renderer.render(scene,camera)
  }

  function dispose() {
    const resources=new Set([display,soft])
    scene.traverse(node=>{
      if(node.geometry&&!node.isSprite)resources.add(node.geometry)
      if(node.material)resources.add(node.material)
    })
    for(const item of resources)item.dispose()
    renderer.dispose()
  }
  return {render,dispose}
}
