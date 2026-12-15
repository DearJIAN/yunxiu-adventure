extends "res://systems/page.gd"
## Presentation only. Follow the live action's clock, targets and confirmed hits.
## The 25 frames include the brush lettering. Only the last cast stays resident.
const NAMES=["天河落","莲华生","九霄劫","凤鸣天阙","百川归海","孤城落日","剑心无尘","天罚九重","万物生","还魂引",
 "千蝶乱","碧海潮生","千峰雪","日坠长河","神霄五殛","山河印","不动明王","浴火朝阳","八方归风","天枢列宿"]
const DIR="res://assets/solo_cinema/"
const CELL=Vector2(720,324)
const STAGE=Rect2(0,71,1280,578)
const END=1.08
const FEATHERED={"wave":0,"rain":1,"mist":2}
const BLADE="res://assets/combo/1/fx.png"
const ATTACKS={
 0:["rain","dew"], 2:["storm","bolt"], 3:["phoenix","ember"], 4:["rain","wave"],
 5:["ember","cut"], 6:["moon","cut"], 7:["rune","bolt"], 10:["wing","mist"],
 11:["wave","moon"], 12:["mist","ice"], 13:["ember","wave"], 14:["bolt","storm"],
 15:["seal","rock"], 17:["ember","phoenix"], 18:["gust","cut"], 19:["orbit","star"]
}
var id=-1
var sheet: Texture2D
var blades: Texture2D
var arena:
 get: return g.modules.arena

static func identify(skill: Dictionary) -> int:
 if not skill.get("ult",false) or skill.has("duo"): return -1
 return NAMES.find(skill.get("name",""))

func current() -> int:
 var f=g.fx
 if not f or f.skip or g.actor.foe: return -1
 return identify(f.skill)

func select_move(index:int):
 if id==index: return
 sheet=null
 id=index
 if id<0 or id>=NAMES.size(): return
 var path=DIR+("a/" if id<10 else "b/")+"%d.webp"%id
 if not ResourceLoader.exists(path,"Texture2D"): return
 var image=load(path) as Texture2D
 if image and image.get_size()==CELL*5: sheet=image

func cinema_alpha() -> float:
 var index=current()
 if index<0 or g.prefs[3] or g.fx.time>=END: return 0.0
 select_move(index)
 if not sheet: return 0.0
 var t:float=g.fx.time
 return smoothstep(0,0.15,t)*(1.0-smoothstep(0.85,END,t))

func cell(frame:int,alpha:float,band:Rect2):
 if alpha<=0.002 or band.size.y<=0.0: return
 var p=CELL*Vector2(frame%5,floori(frame/5.0))+Vector2.ONE*0.5
 var usable=CELL-Vector2.ONE
 var part=band.size/STAGE.size
 var start=(band.position-STAGE.position)/STAGE.size
 g.draw_texture_rect_region(sheet,band,Rect2(p+start*usable,part*usable),Color(1,1,1,alpha))

func dissolve(frame:int,blend:float,a:float,band:Rect2):
 if a<=0.002: return
 # Keep the total straight-alpha coverage equal to a during a frame dissolve.
 if blend<1.0: cell(frame,a*(1.0-blend)/(1.0-a*blend),band)
 if blend>0.0 and frame<24: cell(frame+1,a*blend,band)

func film_edges(frame:int,blend:float,alpha:float):
 # Preserve the settled cinematic framing. During the overlap with the
 # battlefield, soften the two joins instead of crossfading hard rectangles.
 var feather=32.0*(1.0-smoothstep(0.66,0.995,alpha))
 if feather<0.5:
  g.draw_rect(Rect2(0,0,1280,71),Color("04101a",alpha))
  g.draw_rect(Rect2(0,649,1280,71),Color("04101a",alpha))
  dissolve(frame,blend,alpha,STAGE)
  return
 var top=STAGE.position.y
 var bottom=STAGE.end.y
 g.draw_rect(Rect2(0,0,1280,top-feather),Color("04101a",alpha))
 g.draw_rect(Rect2(0,bottom+feather,1280,720-bottom-feather),Color("04101a",alpha))
 dissolve(frame,blend,alpha,Rect2(0,top+feather,1280,STAGE.size.y-2.0*feather))
 var strip=feather/12.0
 for i in range(12):
  var near_edge=i*strip
  var a=alpha*smoothstep(0.0,1.0,(i+0.5)/12.0)
  g.draw_rect(Rect2(0,top-near_edge-strip,1280,strip),Color("04101a",a))
  g.draw_rect(Rect2(0,bottom+near_edge,1280,strip),Color("04101a",a))
  dissolve(frame,blend,a,Rect2(0,top+near_edge,1280,strip))
  dissolve(frame,blend,a,Rect2(0,bottom-near_edge-strip,1280,strip))

## Atlas cells 4–20 are the original 30 fps beats 7–23. The outer four
## half-steps on either side ease through the fade without retiming the strike.
static func phase_at(t:float) -> float:
 var tick=clampf(30*t,0,30*END)
 if tick<7: return 4*pow(tick/7.0,4)
 if tick>23: return 24-4*pow((30*END-tick)/(30*END-23),5)
 return tick-3

func opener(alpha:float):
 var t:float=g.fx.time
 if t>=END: return
 if g.prefs[3] or not sheet:
  var a=arena.window(t,0,END,0.13)
  if a>0.003: arena.ink(g.fx.skill.name,Vector2(640,151),24,Color("ffecc2",a))
  return
 if alpha<=0.003: return
 var phase=phase_at(t)
 var frame=floori(phase)
 var blend=smoothstep(0.30,1.0,phase-frame)
 film_edges(frame,blend,alpha)

func motif(kind:String,p:Vector2,phase:float,side:float,alpha:float):
 if alpha<=0.003: return
 if FEATHERED.has(kind) and ResourceLoader.exists("res://assets/solo_feather.webp","Texture2D"):
  g.modules.action.water_frame("solo_feather",FEATHERED[kind],phase,p,side,alpha)
  return
 var framed=g.modules.action.FRAMED.find(kind)
 if framed<0: return
 var atlas="motif8" if framed<5 else ("motif8b" if framed<16 else "motif8c")
 var row=framed if framed<5 else (framed-5 if framed<16 else framed-16)
 g.modules.action.water_frame(atlas,row,phase,p,side,alpha)

func at(v) -> Vector2:
 return arena.point(v)-Vector2(0,arena.height(v)*0.44)

func ward(v,t:float):
 if not v.hp or not v.shield or t<0 or t>=0.5: return
 var k=smoothstep(0,0.18,t)
 var a=(1-smoothstep(0.18,0.50,t))*(0.34 if g.prefs[3] else 0.68)
 motif("wall",at(v),1+2*k,163 if g.prefs[3] else 117+71*k,a)

func support(v,index:int,t:float):
 var reduced=g.prefs[3]
 var feet:Vector2=arena.point(v)
 var k=clampf((t+0.28)/0.79,0.0,1.0)
 var strength=arena.window(t,-0.28,0.51,0.14)*(0.5 if reduced else 0.96)
 if strength<=0: return
 var y=34 if reduced else 15+50*k
 g.modules.action.pool(feet,125 if reduced else 85+111*sqrt(k),strength*0.83)
 match index:
  1: motif("bloom",feet-Vector2(0,y),7*k,145,strength)
  8: motif("vine",feet-Vector2(0,y),7*k,154,strength)
  9: motif("wing",feet-Vector2(0,y+18),7*k,122,strength)
  16: motif("seal",feet-Vector2(0,y+11),7*k,127,strength*0.84)
 if not g.fx.hits or not v.hp: return
 if g.fx.skill.get("shield",0): ward(v,t)
 if g.fx.skill.target=="revive" and g.clock-v.get("rose_at",-10.0)<0.49:
  var rise=smoothstep(0,0.48,t)
  for side in [-1,1]:
   var p=feet+Vector2(65*side,-85 if reduced else -12-143*rise)
   motif("dew",p,4+3*rise,89,strength)

func falling_blades(v,beat:int,dt:float,span:float):
 if dt< -0.23 or dt>=0.17 or g.prefs[3]: return
 if blades==null and ResourceLoader.exists(BLADE,"Texture2D"): blades=load(BLADE)
 if not blades: return
 var k=smoothstep(-0.22,0,dt)
 var last=beat==2
 var tilt:float=[-0.39,0.32,-0.04][beat]
 var size=span*(1.29 if last else 0.94)
 var tip=at(v)+Vector2(0,32)-Vector2(0,145*(1-k)).rotated(tilt)
 var src=Rect2(524,524 if last else 4,472,512)
 g.draw_set_transform(tip,tilt)
 g.draw_texture_rect_region(blades,Rect2(-size*0.46,-size*0.94,size*0.92,size),src,Color(1,1,1,arena.window(dt,-0.22,0.17,0.096)))
 g.draw_set_transform(Vector2.ZERO)

func attack(v,index:int,t:float):
 var f=g.fx
 if not v.hp and g.clock-v.hurt>0.38: return
 var reduced=g.prefs[3]
 var p=at(v)
 var reach=clampf(arena.height(v)*1.42,147,212)
 var track=ATTACKS[index]
 if t<0.11:
  var a=arena.window(t,-0.41,0.11,0.12)
  var u=smoothstep(-0.37,0.0,t)
  var path=p
  if not reduced:
   match index:
    0,2,7,12,14,15,19: path.y-=97*(1-u)
    5,13: path+=Vector2(-185,-173)*(1-u)
    _: path=at(g.actor).lerp(p,u)-Vector2(0,69*sin(PI*u))
  motif(track[0],path,4.6*u,reach,a*(0.39 if reduced else 0.84))
 if index==0 and v.hp and f.hits<3: falling_blades(v,f.hits,t-f.hits*0.16,reach)
 if not f.hits: return
 var age:float=g.clock-v.hurt
 var dt=t-(f.hits-1)*0.16
 if age>dt+0.02: return
 var last=f.hits==f.skill.hits
 var length=0.45 if last else 0.16
 var strength=(1-smoothstep(0.042,length,dt))*(0.48 if reduced else 0.91)
 if strength<=0.003: return
 var n=clampf(dt/length,0,1)
 if index==0: falling_blades(v,f.hits-1,dt,reach)
 var focus=p
 if index in [0,12,15]: focus.y+=reach*0.18
 if index in [2,7,14]: focus.y-=reach*0.21
 if not reduced and index in [3,4,10,17,18]:
  focus+=Vector2(35 if f.hits%2 else -35,-38)*n
 var side=reach*(1.13 if last and not reduced else 0.94)
 motif(track[1],focus,2.5+4.5*n,side,strength)
 if index==10 and not reduced: motif("wing",p+Vector2(54*sin(PI*n),-64*n),2+5*n,136,strength)
 if last and index==2 and v.status.get("seal",0): motif("seal",p,7*n,107,strength*0.76)

func field(index:int):
 var f=g.fx
 var t:float=f.time-f.hit
 if t< -0.41: return
 for v in f.targets:
  if f.skill.power: attack(v,index,t)
  else: support(v,index,t)
 if f.hits and f.skill.get("teamShield",0):
  for ally in g.allies: ward(ally,t)
 if index==6 and f.hits and g.actor.counter:
  motif("moon",at(g.actor),3+7*t,145,arena.window(t,0,0.47,0.11)*0.55)
