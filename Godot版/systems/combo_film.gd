extends "res://systems/page.gd"
## The paintings are sampled, never played back as a video. Cast, contacts, pause,
## reduced motion and the return to the party all follow the duel's own clock.
const DIR="res://assets/combo/%d/"
const CINEMA_DIR="res://assets/combo_cinema/%d/"
const CELL=Vector2(720,324)
const MONTAGE_SIZE=CELL*3
const CINEMA_END=1.08
const DISSOLVE_HALF=0.04
const SHOT_END=0.90
const VIEWPORT=Rect2(0,71,1280,578)
const TINT=["ffd6b2","b3f6e9","f4d8ff","ffe3a7","e4ffbf","c7fff8","ffe3ac"]
const LEAD=[3,0,0,2,0,1,-1] # Forward lane. The seal instead uses all current slots.
const BRIDGE=[2,2,3,0,4,5,8]
const CUTS=[
 [0.0,0.28,0.54,SHOT_END],[0.0,0.24,0.52,SHOT_END],[0.0,0.26,0.54,SHOT_END],
 [0.0,0.29,0.55,SHOT_END],[0.0,0.30,0.56,SHOT_END],[0.0,0.23,0.49,SHOT_END],
 [0.0,0.25,0.52,SHOT_END]
]
# Initial and final normalized crop offsets, initial and final optical zoom.
const LENS=[
 [[-1,0,1,0,1.06,1.15],[-1,-0.8,1,-1,1.10,1.04],[-1,-1,1,0.45,1.02,1.16]],
 [[-1,0,1,-1,1.04,1.16],[1,-0.8,-1,-1,1.12,1.06],[1,0,1,0.5,1.0,1.20]],
 [[-1,0,1,0,1.12,1.04],[0,-0.4,0.6,-1,1.04,1.16],[0,-1,0,-0.25,1.03,1.12]],
 [[0,0,0,-0.6,1.04,1.17],[-1,-1,1,-1,1.04,1.08],[-1,-1,1,1,1.12,1.05]],
 [[0,0,0,0,1.03,1.10],[-1,0,1,0,1.11,1.04],[0,1,0,-1,1.1,1.0]],
 [[-1,0,1,0,1.16,1.07],[-1,-0.6,1,-1,1.12,1.08],[-1,0,1,0,1.2,1.07]],
 [[-1,0,1,0,1.12,1.04],[-1,-1,1,-1,1.1,1.0],[0,-1,0,1,1.0,1.14]]
]
var f: Dictionary:
 get: return g.fx
var arena:
 get: return g.modules.arena
var reduced: bool:
 get: return bool(g.prefs[3])
var catalog
var id=-1
var sheet: Dictionary={}
var actors: Texture2D
var fx: Texture2D
var montages: Array[Texture2D]=[]
var lettering: Texture2D
var shots: Array[Texture2D]=[]
var bindings: Array[Texture2D]=[]

func texture(path:String) -> Texture2D:
 if not ResourceLoader.exists(path,"Texture2D"): return null
 return load(path) as Texture2D

func valid_rows(rows,atlas:Texture2D,body:bool) -> bool:
 if not rows is Array or rows.is_empty(): return false
 for r in rows:
  if not r is Array or r.size()<(7 if body else 6): return false
  if r[0]<0 or r[1]<0 or r[2]<=0 or r[3]<=0 or r[0]+r[2]>atlas.get_width() or r[1]+r[3]>atlas.get_height(): return false
  if body and r[6]<=0: return false
 return true

# Bound memory to the current move; a missing shot never disables the fight itself.
func select_move(index:int):
 id=index
 sheet={}
 montages.clear()
 lettering=null
 shots.clear()
 bindings.clear()
 actors=null
 fx=null
 if catalog==null: catalog=g.read_data("res://data/combo.json")
 if not catalog is Array or index>=catalog.size(): return
 var data=catalog[index]
 if not data is Dictionary or not data.get("actors") is Dictionary or not data.get("poses") is Dictionary: return
 var path=DIR%id
 actors=texture(path+"actors.png")
 fx=texture(path+"fx.png")
 if actors==null or fx==null or not valid_rows(data.get("fx"),fx,false): return
 if data.fx.size()<(9 if id==6 else 6): return
 if not data.get("impacts") is Array or data.impacts.size()!=f.skill.hits: return
 for hero in data.actors:
  if not valid_rows(data.actors[hero],actors,true): return
  var track=data.poses.get(hero)
  if not track is Array or track.is_empty(): return
  for keyframe in track:
   if not keyframe is Array or keyframe.size()<2 or keyframe[1]<0 or keyframe[1]>=data.actors[hero].size(): return
 sheet=data
 if index==6:
  for name in ["bind_back","bind","chain"]:
   var layer=texture(path+name+".webp")
   if not layer or (name!="chain" and layer.get_size()!=Vector2(1536,864)):
    bindings.clear()
    break
   bindings.append(layer)
 var motion_path=CINEMA_DIR%id
 var title=texture(motion_path+"title.png")
 if title and title.get_size()==Vector2(600,130):
  for i in range(3):
   var strip=texture(motion_path+"m%d.webp"%i)
   if not strip or strip.get_size()!=MONTAGE_SIZE:
    montages.clear()
    break
   montages.append(strip)
  if montages.size()==3:
   lettering=title
   return
 for i in range(3):
  var picture=texture(path+"c%d.webp"%i)
  if picture==null:
   shots.clear()
   break
  shots.append(picture)

func available() -> bool:
 if not f or f.skip or not f.skill.has("duo"): return false
 var index: int=f.skill.duo
 if index<0 or index>=7: return false
 if index!=id: select_move(index)
 if sheet.is_empty() or sheet.impacts.size()!=f.skill.hits: return false
 for hero in f.skill.party:
  if not sheet.actors.has(str(hero)): return false
 return true

func cinema_alpha() -> float:
 if not available() or reduced: return 0.0
 if not montages.is_empty(): return pulse(f.time,0,0.15,0.85,CINEMA_END)
 if shots.is_empty(): return 0.0
 return arena.window(f.time,0,SHOT_END,0.15)

func lens_rect(index:int,source:Vector2,progress:float) -> Rect2:
 var lens=LENS[id][index]
 var zoom=lerpf(lens[4],lens[5],progress)
 var size=VIEWPORT.size/(maxf(VIEWPORT.size.x/source.x,VIEWPORT.size.y/source.y)*zoom)
 var offset=Vector2(lens[0],lens[1]).lerp(Vector2(lens[2],lens[3]),progress)
 var origin=(source-size)*0.5*(Vector2.ONE+offset*Vector2(0.86,0.62))
 return Rect2(origin,size)

func shot(index:int,progress:float,alpha:float):
 var img=shots[index]
 g.draw_texture_rect_region(img,VIEWPORT,lens_rect(index,img.get_size(),progress),Color(1,1,1,alpha))

# Source-over opacity for the bottom layer of a two-source dissolve. The field
# retains exactly (1-alpha) visibility across a cut, so it never flashes through.
func dissolve_under(alpha:float,mix:float) -> float:
 if mix>=1.0: return 0.0
 return alpha*(1.0-mix)/(1.0-alpha*mix)

func motion_cell(index:int,frame:int,source:Rect2,alpha:float):
 if alpha<=0.002: return
 source.position+=CELL*Vector2(frame%3,floori(frame/3.0))
 g.draw_texture_rect_region(montages[index],VIEWPORT,source,Color(1,1,1,alpha))

func motion_shot(index:int,t:float,start:float,end:float,alpha:float):
 if alpha<=0.002: return
 var progress=clampf(inverse_lerp(start,end,t),0.0,1.0)
 var crop=lens_rect(index,CELL,progress)
 var phase=8.0*progress
 var frame=floori(phase)
 var mix=smoothstep(0.50,1.0,phase-frame)
 motion_cell(index,frame,crop,dissolve_under(alpha,mix))
 if mix>0.0: motion_cell(index,frame+1,crop,alpha*mix)

# Keep the first version's three camera compositions. Each plays nine painted
# atlas frames; the film itself dissolves in and out over the real battlefield.
func moving_opener(t:float,alpha:float):
 var rate=CINEMA_END/SHOT_END
 var cut_a: float=CUTS[id][1]*rate
 var cut_b: float=CUTS[id][2]*rate
 var into_mid=smoothstep(cut_a-DISSOLVE_HALF,cut_a+DISSOLVE_HALF,t)
 var into_wide=smoothstep(cut_b-DISSOLVE_HALF,cut_b+DISSOLVE_HALF,t)
 g.draw_rect(Rect2(0,0,1280,71),Color("04101a",alpha))
 g.draw_rect(Rect2(0,649,1280,71),Color("04101a",alpha))
 if into_wide>0.0:
  motion_shot(1,t,cut_a-DISSOLVE_HALF,cut_b+DISSOLVE_HALF,dissolve_under(alpha,into_wide))
  motion_shot(2,t,cut_b-DISSOLVE_HALF,CINEMA_END,alpha*into_wide)
 else:
  motion_shot(0,t,0.0,cut_a+DISSOLVE_HALF,dissolve_under(alpha,into_mid))
  motion_shot(1,t,cut_a-DISSOLVE_HALF,cut_b+DISSOLVE_HALF,alpha*into_mid)
 var ink_alpha=pulse(t,0.10,0.26,0.81,1.02)
 if ink_alpha>0.002:
  var rise=smoothstep(0.10,0.29,t)
  var size=lettering.get_size()*(0.79+0.05*rise)
  var mark=Vector2(640,643+7.0*(1.0-rise))
  g.draw_texture_rect(lettering,Rect2(mark-size*0.5,size),false,Color(1,1,1,ink_alpha))

func opener():
 if reduced or (montages.is_empty() and shots.is_empty()):
  var a=arena.window(f.time,0,SHOT_END,0.12)
  if a>0.003: arena.ink(f.skill.name,Vector2(640,151),23,Color(TINT[id],a))
  return
 var alpha=cinema_alpha()
 if alpha<=0.003: return
 var t: float=f.time
 if not montages.is_empty():
  moving_opener(t,alpha)
  return
 var cuts=CUTS[id]
 var n=0 if t<cuts[1] else (1 if t<cuts[2] else 2)
 var local=inverse_lerp(cuts[n],cuts[n+1],t)
 var blend=smoothstep(0.0,0.042,t-cuts[n]) if n>0 else 1.0
 g.draw_rect(Rect2(0,0,1280,71),Color("04101a",alpha))
 g.draw_rect(Rect2(0,649,1280,71),Color("04101a",alpha))
 if blend<1: shot(n-1,1.0,alpha)
 shot(n,local,blend*alpha)
 arena.ink("　".join(f.skill.name.split("")),Vector2(640,694),31,Color(TINT[id],alpha))
 # Carry a detail from the final painted image into the live caster's lane.
 var handoff=smoothstep(0.61,0.91,t)
 if handoff>0:
  var dest=Vector2(384,324) if id==4 else Vector2(570,308)
  var start: Vector2=[Vector2(821,354),Vector2(1050,392),Vector2(769,227),Vector2(860,330),Vector2(646,368),Vector2(322,403),Vector2(637,279)][id]
  effect(BRIDGE[id],start.lerp(dest,handoff),420-220*handoff,0.68*sin(PI*handoff))

# Retiming between contacts preserves every original pose cue without creating
# phantom hits. The final release ends exactly when the regular actor resumes.
func frame_number() -> float:
 var peaks: Array=sheet.impacts
 var time: float=f.time-f.hit
 if time<0:
  var start=0.72 if not reduced and (not montages.is_empty() or not shots.is_empty()) else 0.0
  return peaks[0]*clampf((f.time-start)/(f.hit-start),0.0,1.0)
 var n=mini(floori(time/0.16),peaks.size()-1)
 var age=time-0.16*n
 if n<peaks.size()-1: return lerpf(peaks[n],peaks[n+1],age/0.16)
 return lerpf(peaks[n],119.0,clampf(age/(f.len-f.hit-0.16*n),0.0,1.0))

func pulse(t:float,a:float,b:float,c:float,e:float) -> float:
 return smoothstep(a,b,t)*(1.0-smoothstep(c,e,t))

func position(v,home:Vector2) -> Vector2:
 if reduced or v.foe: return home
 var t=frame_number()
 var mark: Vector2
 if id==6:
  mark=[Vector2(410,530),Vector2(213,377),Vector2(475,326)][v.i]
 elif not v.id in f.skill.party:
  if v.i!=0: return home
  mark=Vector2(154,504)
 elif v.id==LEAD[id]:
  mark=Vector2(440,420) if id==4 else Vector2(435,513)
 else:
  mark=Vector2(264,341)
 # Keep the third slot clear even when the leader is not the initiating actor.
 if id!=6 and v.id in f.skill.party and v.id!=LEAD[id] and g.allies.size()==3 and not g.allies[1].id in f.skill.party:
  mark.x+=69
 var step=pulse(t,0,19,94,119)
 var p=home.lerp(mark,step)
 if not v.id in f.skill.party: return p
 var lead=v.id==LEAD[id]
 match id:
  0:
   p+=Vector2(83*pulse(t,33,54,69,86),-95*pulse(t,31,44,45,56)) if lead else Vector2(60*pulse(t,16,21,35,49),-39*pulse(t,6,14,16,23))
  1:
   p+=Vector2(59*pulse(t,26,41,82,99),-19*pulse(t,18,25,32,44)) if lead else Vector2(5,-42)*pulse(t,9,22,38,57)
  2:
   if lead: p+=Vector2(91,-15)*(pulse(t,36,44,50,64)+pulse(t,72,81,94,108))
  3:
   var a=t-(5 if lead else 0)
   p+=Vector2(57*(pulse(a,35,42,46,62)+pulse(a,76,82,92,106)),-47*(pulse(a,15,26,31,42)+0.76*pulse(a,63,72,75,82)))
  4:
   if not lead: p.y-=15*pulse(t,50,67,71,91)
  5:
   p+=Vector2(49,-15)*pulse(t,22,39,69,95) if lead else Vector2(13,-44)*pulse(t,11,25,37,51)
  6:
   p+=Vector2(15,-17)*pulse(t-v.i*3,9,17,24,34)
 return p

func person(v,p:Vector2,h:float):
 var hero=str(v.id)
 var t=frame_number()
 var index=0
 for keyframe in sheet.poses[hero]:
  if keyframe[0]>t: break
  index=keyframe[1]
 var box=sheet.actors[hero][index]
 var src=Rect2(box[0],box[1],box[2],box[3])
 var gain=0.0 if reduced else pulse(t,0,18,91,119)
 var size=src.size*h*(1.0+gain*(0.27 if v.id==LEAD[id] else 0.17))/float(box[6])
 g.draw_texture_rect_region(actors,Rect2(p-size*Vector2(box[4],box[5]),size),src)

func effect(index:int,at:Vector2,width:float,alpha:float,angle=0.0,stretch=1.0,pivot=Vector2(0.5,0.5)):
 if alpha<0.004 or width<1.0: return
 var box=sheet.fx[index]
 var src=Rect2(box[0],box[1],box[2],box[3])
 var size=Vector2(width,width*src.size.y/src.size.x*stretch)
 g.draw_set_transform(at,angle)
 g.draw_texture_rect_region(fx,Rect2(-size*pivot,size),src,Color(1,1,1,minf(alpha,1)))
 g.draw_set_transform(Vector2.ZERO)

func ribbon_fx(index:int,from:Vector2,to:Vector2,amount:float,alpha:float):
 var delta=to-from
 var width=delta.length()*amount
 effect(index,from+delta*amount*0.5,width,alpha,delta.angle(),0.62)

func feet(hero:int) -> Vector2:
 for v in g.allies:
  if v.id==hero: return arena.point(v)
 return Vector2.ZERO

func valid_target(v) -> bool:
 return v.hp>0 or (f.hits>0 and g.clock-v.hurt<0.15)

func strength(age:float) -> float:
 return 1.0-smoothstep(0.025,0.16 if f.hits<f.skill.hits else 0.41,age)

func draw_effects():
 var t=frame_number()
 var age: float=f.time-f.hit-maxi(0,f.hits-1)*0.16
 if reduced:
  if f.hits<1: return
  for v in f.targets:
   if valid_target(v):
    effect([4,5,5,4,1,4,8][id],arena.point(v)-Vector2(0,43),105,0.52*strength(age))
  return
 match id:
  0: frostfire(t,age)
  1: blade_rain(t,age)
  2: thunder(t,age)
  3: constellation(t,age)
  4: lotus(t)
  5: cyclone(t,age)
  6: spirits(t,age)

func frostfire(t:float,age:float):
 var fan=feet(2)+Vector2(85,-94)
 var ring=feet(3)+Vector2(64,-126)
 for v in f.targets:
  if not valid_target(v): continue
  var p: Vector2=arena.point(v)
  var h: float=arena.height(v)
  var side=clampf(h*1.35,152,294)
  var center_pt=p-Vector2(0,h*0.46)
  var start=29.0+7.0*(v.i%2)
  var cold=smoothstep(start-14,start,t)
  var hot=smoothstep(54,62,t)
  var ignite=smoothstep(59,68,t)
  var rise=smoothstep(start-2,start+4,t)
  var hold=rise*(1.0-smoothstep(75,84,t))
  var wing=ring.lerp(center_pt,hot)-Vector2(0,87*sin(PI*hot))
  effect(0,fan.lerp(center_pt,cold),177,pulse(t,start-16,start-10,start,start+4))
  effect(1,p+Vector2(0,7),side,0.83*hold*(1-ignite),0,0.4+rise*0.6,Vector2(0.5,0.94))
  effect(3,p+Vector2(0,7),side,0.90*hold*ignite,0,1.0,Vector2(0.5,0.94))
  effect(2,wing,238,pulse(t,43,55,61,69),lerpf(-0.30,0.25,hot))
  if f.hits==4:
   effect(4,center_pt,side*(1.07+smoothstep(0,0.22,age)*0.65),strength(age))
   effect(5,center_pt-Vector2(-46,141)*age,side,pulse(t,80,85,96,116))

func blade_rain(t:float,age:float):
 var crest=Vector2(535,243)
 var hilt=feet(2)+Vector2(68,-115)
 var open=smoothstep(15,26,t)
 effect(1,hilt.lerp(crest,open)-Vector2(0,31*sin(PI*open)),154,pulse(t,12,18,22,29),-1.36)
 effect(2,crest,325*pulse(t,17,33,39,48),0.95,0.6*smoothstep(36,46,t),0.75)
 for v in f.targets:
  if not valid_target(v): continue
  var p: Vector2=arena.point(v)
  var side=clampf(arena.height(v)*1.4,162,285)
  var aim=p-Vector2(0,side*0.29)
  var rain=smoothstep(34,48,t)
  effect(0,p,side,0.72*pulse(t,33,47,86,101),0,0.68)
  for j in range(-1,2):
   var seed_at=crest+Vector2(j*62,-24)
   var fly=seed_at.lerp(aim+Vector2(j*25,0),rain)-Vector2(0,51*sin(PI*rain))
   effect(1,fly,135,pulse(t,34,41,48,52),-0.7+j*0.15)
  if f.hits in range(1,8):
   var at=aim+Vector2(-119,-103)*(1.0-smoothstep(0,0.16,age))
   effect(3,at,side*1.28,0.8,0.14*(f.hits%3))
  var drop=smoothstep(73,82,t)
  effect(4,p-Vector2(0,177*(1-drop)),side*1.38,pulse(t,71,78,88,99),0,1.0,Vector2(0.5,0.94))
  if f.hits>0:
   effect(5,p,side*(1.46 if f.hits==8 else 0.87),strength(age),0,0.84,Vector2(0.5,0.83))
  if t>87 and v==f.targets[0]:
   for j in range(4):
    var s1=smoothstep(87+j,105+j,t)
    var to=feet(0 if j%2 else 2)-Vector2(0,102)
    effect(1,aim.lerp(to,s1)-Vector2(0,(88+j*27)*sin(PI*s1)),106,pulse(t,87,92,100,108),2.6-2.1*s1)

func thunder(t:float,age:float):
 var target=f.targets[0]
 var p: Vector2=arena.point(target)
 var lu=feet(3)
 var shen=feet(0)
 var start=lu+Vector2(80,-100)
 var tip=shen+Vector2(65,-201)
 var amount=smoothstep(24,31,t)
 var link=pulse(t,23,29,36,42)
 effect(0,lu,227,0.90*pulse(t,5,19,86,106),0,1,Vector2(0.5,0.64))
 effect(0,shen,241,0.84*pulse(t,27,41,79,94),0,1,Vector2(0.5,0.64))
 effect(1,start.lerp(tip,amount*0.5),start.distance_to(tip)*1.06*amount,link,(tip-start).angle()+0.09122)
 effect(5,tip,137,pulse(t,28,32,38,42))
 if not valid_target(target): return
 var thrust=shen+Vector2(159,-93)
 var fire=pulse(t,41,44,45,50)+pulse(t,76,80,82,87)
 ribbon_fx(1,thrust,p-Vector2(0,arena.height(target)*0.5),fire,fire)
 if f.hits<1: return
 var final=f.hits==5
 var offset: float=[-48,25,-14,47,0][f.hits-1]
 var strike=p+Vector2(offset,0)
 var size=clampf(p.y-118,212,415)*(1.08 if final else 0.91)
 var alpha=strength(age)
 effect(4 if final else 2+(f.hits-1)%2,strike,size,alpha,0,1,Vector2(0.5,0.91))
 effect(5,strike,(318 if final else 192)+146*age,alpha,0,0.8,Vector2(0.5,0.83))

func constellation(t:float,age:float):
 var chart=Vector2(628+76*smoothstep(20,36,t),207+9*sin(t*0.13))
 var ring=pulse(t,18,34,76,91)
 effect(1,chart,402*ring,0.92*ring,0.004*(t-33),0.54)
 for j in range(2):
  var a=t-j*53
  var start=feet(1)+Vector2(67,-85)
  effect(0,start.lerp(chart,smoothstep(11,27,a)),217,pulse(a,10,18,26,38),0.15)
 for v in f.targets:
  if not valid_target(v): continue
  var p: Vector2=arena.point(v)
  var side=clampf(arena.height(v)*1.39,162,281)
  if f.hits<f.skill.hits:
   var to_hit: float=f.hit+0.16*f.hits-f.time
   var travel=1.0-clampf(to_hit/0.22,0,1)
   var from=chart+Vector2(-41 if f.hits%2 else 41,0)
   var to=p+Vector2(0 if f.hits==4 else (17 if f.hits%2 else -17),-23)
   var pos=from.lerp(to,travel*travel)
   var size=side*(1.08 if f.hits==4 else 0.81)*travel
   effect(2 if travel<0.69 else 3,pos,size,travel,(to-from).angle()-0.755,1,Vector2(0.82,0.82))
  if f.hits>0:
   var size=side*(1.54 if f.hits==5 else 0.96)
   effect(4 if age<0.05 else 5,p,size,strength(age),0,1.0,Vector2(0.5,0.87))

func lotus(t:float):
 var sword=feet(0)+Vector2(37,-23)
 var hand=feet(1)+Vector2(54,-29)
 var heart=Vector2(608,456)
 ribbon_fx(3,sword,hand,smoothstep(19,27,t),pulse(t,20,27,37,46))
 for source in [sword,hand]:
  ribbon_fx(3,source,heart,smoothstep(29,39,t),pulse(t,29,35,51,60))
 for v in f.targets:
  var p: Vector2=arena.point(v)
  var release=pulse(t,40,55,77,103)
  effect(5,p,203,release*0.89,0,0.64)
  if not v.id in f.skill.party:
   ribbon_fx(3,heart,p,smoothstep(37,54,t),pulse(t,36,45,55,67))
   effect(0 if t<54 else 1,p,209,pulse(t,42,53,57,74),0,1,Vector2(0.5,0.81))
  effect(4,p-Vector2(0,107+58*smoothstep(52,101,t)),142,release*0.8)
 var bloom=pulse(t,28,48,81,104)
 var n=0 if t<42 else (1 if t<55 else 2)
 effect(n,heart,304*bloom,bloom,0,1,Vector2(0.5,0.78))
 effect(4,heart-Vector2(0,161),145,pulse(t,46,60,84,113))

func cyclone(t:float,age:float):
 var wind=feet(1)+Vector2(117,-33)
 var charge=feet(3)+Vector2(74,-104)
 var origin=Vector2(594,430)
 var sweep=smoothstep(44,79,t)
 var vortex=origin.lerp(Vector2(1114,371),sweep)
 effect(0,wind,341,pulse(t,6,21,43,55),0,0.69)
 effect(1,charge.lerp(origin,smoothstep(31,44,t)),174,pulse(t,11,25,42,53),-t*0.09)
 var strong=pulse(t,37,47,71,82)
 effect(2 if t<51 else 3,vortex,437*strong,strong,-0.06)
 effect(5,vortex-Vector2(118,-32),416,strong*0.65,-0.11)
 for v in f.targets:
  if not valid_target(v): continue
  var p: Vector2=arena.point(v)
  var aim=p-Vector2(0,arena.height(v)*0.46)
  var close=pulse(t,69,75,80,86)
  effect(1,aim,241*close,close*0.84,0.13*t)
  if f.hits>0:
   var final=f.hits==5
   var size=clampf(arena.height(v)*1.41,156,297)*(1.43 if final else 0.79)
   effect(4,aim,size,strength(age)*(1.0 if final else 0.52),0.18*age)
   if final: effect(5,aim-Vector2(0,128*age),size*1.1,pulse(t,82,91,95,114))

# 后链从身后绕入，前链在第五次实际命中时合扣。只读取战斗时钟和已有的封印结果。
# 退场、未命中或封印被抵抗时不挂锁。动作短路、弱动效和缺图集均沿用原阵光。
func draw_binding_field():
 if not reduced and id==6 and not bindings.is_empty(): draw_links(frame_number(),true)

func lockable(v):
 return v.hp>0 and f.hits==5 and v.status.get("seal",0)>0

func draw_links(t:float,behind:bool):
 var opacity=pulse(t,69,74,98,112)
 if opacity<=0.002: return
 var frame=clampi(floori((t-69)*0.5) if t<81.0 else 6+floori((t-81)*0.25),0,11)
 var tex=bindings[0 if behind else 1]
 var cell=tex.get_size()/Vector2(4,3)
 var src=Rect2(cell*Vector2(frame%4,frame/4),cell)
 for v in f.targets:
  if not v.hp or (f.hits>=5 and not lockable(v)): continue
  var h=clampf(arena.height(v),105,218)
  var width=h*1.76
  var size=Vector2(width,width*0.75)
  var p=arena.point(v)-Vector2(0,h*0.43)
  # 受击帧的敌人会后仰，锁链也跟随同一段位移。
  var recoil=arena.window(g.clock-v.hurt,0,0.32,0.09)
  p+=Vector2(h*0.16,-h*0.14)*recoil
  g.draw_texture_rect_region(tex,Rect2(p-size*0.5,size),src,Color(1,1,1,opacity))
  if behind or not lockable(v): continue
  var beat=1.0-smoothstep(81,91,t)
  var clasp=Vector2(0.198,0.215)*h*(1.0+0.22*beat)
  g.draw_texture_rect(bindings[2],Rect2(p-clasp*Vector2(0.5,0.77),clasp),false,Color(1,1,1,opacity))

func spirits(t:float,age:float):
 var center_pt=Vector2.ZERO
 var living=0
 for v in f.targets:
  if not valid_target(v): continue
  center_pt+=arena.point(v)
  living+=1
 if not living: return
 center_pt/=living
 var size=403.0 if living==1 else 504.0
 var seal=pulse(t,33,57,90,107)
 var close=smoothstep(74,81,t)
 var aim=center_pt-Vector2(0,128)
 effect(5,center_pt,size*seal*(1-0.22*close),0.83*seal,0,0.53)
 for i in range(5):
  var a=t-42-6*i
  var source=feet(f.skill.party[(i+1)%f.skill.party.size()])+Vector2(75,-94)
  var orbit=Vector2.from_angle(i*TAU/5.0-PI/2.0)*Vector2(size*0.38,size*0.19)
  var dest=(center_pt+orbit-Vector2(0,107*pulse(t,66,72,76,82))).lerp(aim,close)
  var arc=smoothstep(-15,0,a)
  var pos=source.lerp(dest,arc)-Vector2(0,(148-14*i)*sin(PI*arc))
  if a<0:
   ribbon_fx(6,source,pos,1.0,0.71*pulse(a,-15,-11,-5,0))
  effect(i,pos,87*(1.0+0.32*sin(PI*arc)-0.57*close),smoothstep(-15,-11,a)*(1-smoothstep(79,82,t)))
 for v in f.targets:
  if not valid_target(v): continue
  var p: Vector2=arena.point(v)
  var cage=pulse(t,54,77,89,105)
  var width=clampf(arena.height(v)*1.1,139,247)
  effect(7,p+Vector2(0,11),width,cage*0.82,0,0.52+0.48*cage,Vector2(0.5,0.92))
  if f.hits>0:
   var locked=not bindings.is_empty() and lockable(v)
   var flare=0.88 if locked else (1.49 if f.hits==5 else 0.66)
   effect(8,p-Vector2(0,78),width*flare,strength(age)*(0.42 if locked else 1.0),age*0.87)
 effect(5,aim,162,pulse(t,80,86,91,106))
 if not bindings.is_empty(): draw_links(t,false)
