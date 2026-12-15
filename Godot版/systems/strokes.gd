extends "res://systems/page.gd"
## Presentation only. Use combat time, no random draws or timers in the turn queue.
var ui:
 get: return g.modules.arena

func bamboo():
 return not g.mobs.is_empty() and g.mobs[0].trait=="逆生竹王"

func bamboo_art(skill_name):
 return skill_name in ["逆竹生","裂竹穿云","百节回春","失势"]

func sprig(row,n,foot,w,h,a,angle=0.0,mirror=false,tone=Color.WHITE):
 if a<=0.002: return
 g.draw_set_transform(foot,angle,Vector2(-1 if mirror else 1,1))
 part("bamboo_motion",row*6+clampi(n,0,5),6,3,Rect2(-w*0.5,-h,w,h),Color(tone,a))
 g.draw_set_transform(Vector2.ZERO)

func crown(v,p,size):
 var late=v.hp*2<=v.max
 var t=0.0 if g.prefs[3] else g.clock
 var broken=v.get("broken",false) or (g.fx and g.actor==v and g.fx.skill.name=="失势")
 var charged=not broken and g.modules.clash.intent(v,true).get("heavy",false)
 var open=0.66 if broken else (1.04 if charged else 0.87)
 for side in [-1,1]:
  var angle=side*(0.16+0.05*sin(t*1.8+side)+(0.28 if broken else 0.0))
  var foot=p+Vector2(side*size*0.48,-size*0.25)
  sprig(2,3 if late else 0,foot,size*0.61,size*0.49*open,0.52 if broken else 0.89,angle,side<0)

func grove():
 var boss=g.mobs[0]
 var late=boss.hp*2<=boss.max
 if late: g.draw_rect(VIEW,Color("37204636"))
 if g.prefs[3] or not boss.hp: return
 var t=g.clock
 for i in range(13):
  var k=fposmod(i*0.47+t*(0.12 if late else 0.06),1)
  var pt=Vector2(fposmod(i*311+sin(t+i)*44+k*172,1280),110+438*(1-k if late else k))
  sprig(2,2 if late else 1,pt,14+i%4,11+i%4,sin(PI*k)*0.46,i+t*1.5)

func bamboo_cast(f,u):
 if g.prefs[3]: return
 var dt=f.time-f.hit
 if f.skill.name=="失势":
  var fall=smoothstep(-0.31,0.38,dt)
  var p=ui.point(u)
  for i in range(6):
   var side=1 if i%2 else -1
   var foot=p+Vector2(side*(66+i*9+34*fall),-(1-fall)*(54+i*9))
   sprig(2,3,foot,41,29,ui.window(dt,-0.33,0.46,0.13),side*(fall*1.4+i),side<0)
  return
 if f.skill.name=="百节回春":
  var k=smoothstep(-0.37,0.31,dt)
  var foot=ui.point(u)-Vector2(0,24*k)
  sprig(1,roundi(k*5),foot,253,207,0.88*ui.window(dt,-0.4,0.51,0.16),0.17*k)
 for v in f.targets:
  var p=ui.point(v)+Vector2(0,14)
  var h=ui.height(v)
  for beat in range(f.skill.hits):
   var t=dt-0.16*beat
   var a=ui.window(t,-0.20,0.39,0.16)
   if a<=0.002: continue
   var k=smoothstep(-0.20,0.19,t)
   var side=1 if beat else -1
   if f.skill.name=="百节回春":
    sprig(1,roundi(k*5),p,h*1.16,h*1.15,0.85*a,0.24*k)
   else:
    var size=h*(1.30 if f.skill.name=="裂竹穿云" else 1.09)
    sprig(0,roundi(k*5),p+Vector2(side*13,0),size*0.91,size,0.94*a,side*0.12,beat>0)
   if t>=0 and t<0.24:
    ui.tile_fx(1,p-Vector2(0,h*0.37),Vector2.ONE*h*0.8,0.53*(1-t/0.24),0,false,true)

func swing(p,size,id,when):
 if g.prefs[3]: return
 var strength=ui.window(when,-0.14,0.25,0.11)
 if strength<=0: return
 var k=smoothstep(-0.14,0.25,when)
 var pivot=p+Vector2(size*(0.47+0.26*k),-size*0.47)
 var hue=Color(["afffea","ffbbde","b5dcff","ffc488"][id])
 g.modules.action.water_frame("motif8",2,7*k,pivot,size*1.37,strength,hue)

func cast(f,u):
 if u.trait=="逆生竹王" and bamboo_art(f.skill.name): return bamboo_cast(f,u)
 if not u.foe and g.modules.action.lookup(f.skill): return
 if g.prefs[3] or f.skill.name=="普攻" or f.skill.get("guard",false): return
 var t=f.time-f.hit-maxi(0,f.hits-1)*0.16
 var a=ui.window(t,-0.42,0.49,0.17)
 if a<0.01: return
 for v in f.targets:
  var p=ui.point(v)-Vector2(0,ui.height(v)*0.47)
  if not f.skill.power and f.skill.el!=2: continue
  element(f.skill.el,p,t,a)

func element(el,p,t,a):
 if el<0 or el>4: return
 var k=smoothstep(-0.31,0.34,t)
 var kind=["bolt","gust","wave","ember","rock"][el]
 g.modules.action.motif(kind,p,k,a*0.84,ui.tint(el),1)
