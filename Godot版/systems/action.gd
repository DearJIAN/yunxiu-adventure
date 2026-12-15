extends "res://systems/page.gd"
## Each entry pairs a moving motif with a separate impact. Order matches catalog.
const BASE=[
 "cut:gust needle:bolt wall:seal gust:moon cut:ember rain:star",
 "dew:bloom vine:dew rain:wave mist:bloom wing:star bloom:wave",
 "ice:wave star:ember bolt:star gust:mist rock:wall storm:seal",
 "wing:phoenix seal:wall gust:wing rune:chain pearl:wave phoenix:star"]
const SCHOOL=[
 "wing:cut rain:cut wave:gust rock:cut cut:crack star:cut mirror:mist moon:wave seal:cut rune:bolt bolt:chain storm:bolt",
 "vine:bloom bloom:wing vine:wave needle:star dew:mist wing:vine snake:mist mist:dew wing:bloom pearl:dew mirror:wave wave:moon",
 "ice:cut rain:ice ice:mist ember:star snake:ember star:wave bolt:rune chain:needle storm:chain rock:crack crack:rock seal:rock",
 "wall:star chain:wall seal:moon ember:wing wing:ember phoenix:bloom vine:gust needle:gust gust:seal star:rock orbit:seal orbit:storm"]
const HEART=[
 "needle:cut seal:dew bolt:needle","rain:bloom wing:moon vine:chain",
 "ice:rock phoenix:ember storm:star","orbit:mist wave:needle phoenix:orbit"]
const MAGIC="bolt:crack chain:bolt storm:wall storm:rune gust:dew cut:wing gust:chain gust:wall dew:wave needle:ice ice:seal wave:rain ember:mist ember:wall rain:ember orbit:ember rock:mist crack:ice rock:storm wall:rock"
const SEASON=[
 "wing:gust wave:mirror","rain:dew gust:vine",
 "ice:bolt wave:ice","ember:bloom pearl:wall"]
var moves={}

func add_moves(list,codes,h,kind):
 var pairs=codes.split(" ")
 var i=0
 for m in list:
  if m.get("passive",false): continue
  var row=i if kind==0 else (i/3 if kind==1 else 4)
  if kind==4: row=[[3,0],[2,3],[2,0],[3,1]][h][i]
  if kind==2: row=[[4,2,3],[3,4,0],[0,1,4],[3,4,1]][h][i]
  moves[m.name]=[pairs[i].split(":"),h,row,kind,i]
  i+=1
 assert(i==pairs.size())

func prepare():
 if moves: return
 for h in range(4):
  add_moves(d.books[h],BASE[h],h,0)
  add_moves(d.scrolls9[h],SCHOOL[h],h,1)
  add_moves(d.heart22.slice(h*3,h*3+3),HEART[h],h,2)
  add_moves(d.skills14[h],SEASON[h],h,4)
 add_moves(d.artsList4,MAGIC,-1,3)

func lookup(skill):
 prepare()
 return moves.get(skill.name,[])

func actor(h,skill,t,p,size,alpha):
 var m=lookup(skill)
 if not m or (m[1]!=h and m[1]!=-1): return false
 var end=(skill.hits-1)*0.16
 var beat=clampi(roundi(t/0.16),0,skill.hits-1)
 var local=t-beat*0.16
 var dir=g.modules.direction
 var row=m[2] if m[3]!=3 else [3,2,0,1,4][skill.el]
 var offset=dir.TRAVEL[h][row]
 if m[3]:
  var style=m[4]%3
  offset=[Vector2(38,-3),Vector2(-12,-18),Vector2(12,-42)][style]+offset*0.4
 var amount=smoothstep(-0.4,-0.02,t)*(1-smoothstep(end+0.04,end+0.46,t))
 if not g.prefs[3]:
  p+=offset*amount+Vector2(9,-2)*exp(-local*local*650)
 var n=0
 if m[3] and local<0: local*=1.0+(m[4]%3-1)*0.19
 for mark in [-0.32,-0.17,-0.055,0.105,0.27]:
  if local>=mark: n+=1
 if t< -0.52 or t>end+0.47: n=0
 if m[3]==0: dir.pose("arts"+str(h),row,n,p,size,Color(1,1,1,alpha))
 else: pose("arts"+str(h),row,n,p,size,Color(1,1,1,alpha))
 return true

var boxes={}
func pose(key,row,n,p,size,tint):
 if not boxes: boxes=g.read_data("res://data/action373.json")
 var r=boxes[key][row][n]
 var dims=Vector2(r[2],r[3])*size/r[4]
 crop(key+"373",Rect2(r[0],r[1],r[2],r[3]),Rect2(p-dims*Vector2(0.5,1),dims),tint)

func stroke(points,c,a,w=2.0):
 g.draw_polyline(points,Color(c,a*0.24),w*3.3,true)
 g.draw_polyline(points,Color(c,a),w,true)
 g.draw_polyline(points,Color(c.lerp(Color.WHITE,0.72),a),w*0.36,true)

## All motifs use painted 8-frame sheets instead of the sigil overlay plus
## drawn strokes: assets/motif8.webp rows 0-4, motif8b.webp rows 0-10 and
## motif8c.webp rows 0-10, in FRAMED order.
const FRAMED=["needle","rock","cut","bolt","phoenix",
 "gust","moon","wave","storm","chain","crack","wall","seal","rune","mirror","orbit",
 "wing","bloom","snake","vine","dew","rain","ice","mist","pearl","star","ember"]
func motif(kind,p,k,a,_c,sign,phase=-1.0):
 var framed=FRAMED.find(kind)
 if framed>=0:
  if phase<0: phase=k
  var frame=clampi(int(phase*8),0,7)
  var size=150+70*sqrt(clampf(k,0,1))
  var at=p
  if kind in ["rock","crack","ice","rain"]: at.y-=size*0.3
  if kind=="wave": at.y-=size*0.12
  var dest=Rect2(at-Vector2.ONE*size*0.5,Vector2.ONE*size)
  if sign<0: dest=Rect2(at+Vector2(size*0.5,-size*0.5),Vector2(-size,size))
  var sheet="motif8" if framed<5 else ("motif8b" if framed<16 else "motif8c")
  var row=framed if framed<5 else (framed-5 if framed<16 else framed-16)
  crop(sheet,Rect2(frame*256,row*256,256,256),dest,Color(1,1,1,a))
  return

## Blend neighbouring cels, keeping alpha and position independent of the render rate.
func water_frame(sheet,row,frame,p,side,a,tint=Color.WHITE):
 if a<0.003: return
 var k=clampf(frame,0,7)
 var n=floori(k)
 var mix=smoothstep(0.15,0.85,k-n)
 var dest=Rect2(p-Vector2.ONE*side*0.5,Vector2.ONE*side)
 if mix<1.0: crop(sheet,Rect2(n*256,row*256,256,256).grow(-0.5),dest,Color(tint,a*(1-mix)))
 if mix>0.0: crop(sheet,Rect2((n+1)*256,row*256,256,256).grow(-0.5),dest,Color(tint,a*mix))

const POOL="res://assets/combo/5/fx.png"
# The complete transparent spiral lives here, with empty pixels at all four
# edges. Keep its entire fade, unlike the old thin cut out of a rain cel.
const POOL_CEL=Rect2(4,146,512,294)
var pool_sheet: Texture2D

func pool(feet,width,strength):
 if strength<=0.003: return
 if not pool_sheet: pool_sheet=load(POOL) as Texture2D
 if not pool_sheet: return
 var size=Vector2(width,width*0.28)
 g.draw_texture_rect_region(pool_sheet,Rect2(feet-size*0.5,size),POOL_CEL,Color("b6edff",strength*0.91))

func frost_river(source,p,t):
 var reduced=g.prefs[3]
 var k=smoothstep(-0.39,0,t)
 var a=g.modules.arena.window(t,-0.44,0.49,0.16)*(0.52 if reduced else 1.0)
 if not reduced and t<0:
  for i in [-1,0,1]:
   var at=source.lerp(p,k)+Vector2(i*24,-51+i*42)*sin(PI*k)
   water_frame("motif8c",8,1+4*k,at,64-16*abs(i),a*(1-smoothstep(-0.1,0,t)))
 var crack=clampf((t+0.12)/0.57,0,1)
 pool(p+Vector2(0,46),104+74*crack,a*0.86)
 water_frame("motif8c",6,7*crack,p-Vector2(0,13),143 if reduced else 110+72*smoothstep(-0.14,0.10,t),a)

const RAIN="res://assets/pure_rain.webp"
var rain_sheet: Texture2D

func rain_ready() -> bool:
 if not rain_sheet and ResourceLoader.exists(RAIN,"Texture2D"):
  rain_sheet=load(RAIN) as Texture2D
 return rain_sheet!=null and rain_sheet.get_size()==Vector2(1024,512)

## The isolated drops stay transparent between strokes; there is no rain plate.
func rain_cel(frame,p,side,a):
 if a<=0.003 or not rain_ready(): return
 var phase=clampf(frame,0,7)
 var n=floori(phase)
 var mix=smoothstep(0.15,0.85,phase-n)
 var dest=Rect2(p-Vector2.ONE*side*0.5,Vector2.ONE*side)
 for i in [n,n+1]:
  var opacity=a*(1-mix if i==n else mix)
  if opacity<=0.003: continue
  var source=Rect2((i%4)*256,(i/4)*256,256,256).grow(-0.5)
  g.draw_texture_rect_region(rain_sheet,dest,source,Color(1,1,1,opacity))

func pure_rain(p,t):
 var reduced=g.prefs[3]
 var a=g.modules.arena.window(t,-0.41,0.49,0.17)*(0.53 if reduced else 0.92)
 var k=clampf((t+0.41)/0.90,0,1)
 pool(p+Vector2(0,57),135 if reduced else 92+105*sqrt(k),a)
 rain_cel(k*7,p+Vector2(0,-24 if reduced else -39+39*k),179,a*0.83)
 water_frame("motif8c",1,7*smoothstep(-0.32,0.47,t),p+Vector2(0,28 if reduced else 47-45*k),116,a*0.9)
 if not reduced:
  water_frame("motif8c",4,4+3*k,p+Vector2(0,19-76*k),146,a*0.69)

func water_mirror(source,p,t):
 var reduced=g.prefs[3]
 var a=g.modules.arena.window(t,-0.42,0.51,0.17)*(0.50 if reduced else 0.94)
 var k=smoothstep(-0.4,0.0,t)
 if not reduced and t<0.05:
  var at=source.lerp(p,k)-Vector2(0,sin(PI*k)*35)
  water_frame("motif8c",8,1+3*k,at,104,a*(1-smoothstep(-0.11,0.05,t)))
 # Columns 0–3 only: a fresh 水月镜 must not play the cracked or broken cels.
 var settle=smoothstep(-0.22,0.05,t)
 pool(p+Vector2(0,57),114+54*settle,a)
 water_frame("motif8b",9,3*settle-smoothstep(0.1,0.42,t),p,155 if reduced else 75+100*settle,a*settle)

## Ward ownership and contact are presentation state, never copied to a save or fighter.
var mirror_battle={}
var mirror_wards={}
var mirror_contacts={}

func prune_mirrors():
 if mirror_wards.is_empty() and mirror_contacts.is_empty(): return
 if g.screen!="fight" or not is_same(mirror_battle,g.battle):
  mirror_wards.clear()
  mirror_contacts.clear()
 else:
  for id in mirror_wards.keys():
   var v=mirror_wards[id]
   if not v.hp or not v.shield: mirror_wards.erase(id)
  for id in mirror_contacts.keys():
   var hit=mirror_contacts[id]
   if not is_same(hit.cast,g.fx) or g.clock-hit.at>=0.46: mirror_contacts.erase(id)
 if mirror_wards.is_empty() and mirror_contacts.is_empty(): mirror_battle={}

func remember_mirror_ward(v):
 prune_mirrors()
 if v.foe or not v.hp or not v.shield: return
 mirror_battle=g.battle
 mirror_wards[v.id]=v

func mirror_shield_feedback(v,before,after):
 if v.foe or before<=after or not is_same(mirror_battle,g.battle): return
 if not is_same(mirror_wards.get(v.id),v): return
 if after==0: mirror_wards.erase(v.id)
 if not g.fx or g.fx.skip: return
 mirror_contacts[v.id]={"cast":g.fx,"at":g.clock,"broken":after==0}

func mirror_visible(v):
 var hit=mirror_contacts.get(v.id)
 return hit!=null and g.fx and not g.fx.skip and is_same(hit.cast,g.fx) and is_same(mirror_battle,g.battle) and g.clock-hit.at>=0 and g.clock-hit.at<0.46

func mirror_contact(v,p):
 if not mirror_visible(v): return
 var hit=mirror_contacts[v.id]
 var dt=g.clock-hit.at
 var k=clampf(dt/0.4,0,1)
 var a=(1-smoothstep(0.10,0.46,dt))*(0.38 if g.prefs[3] else 0.9)
 if hit.broken:
  water_frame("motif8b",9,4+3*k,p,161 if g.prefs[3] else 148+96*k,a)
 else:
  water_frame("motif8b",9,3-k,p,155 if g.prefs[3] else 143+44*sqrt(k),a)
  pool(p+Vector2(0,56),114+67*k,a*0.85)

const WIND="res://assets/return_wind.webp"
var wind_sheet: Texture2D
func wind_ready():
 if not wind_sheet and ResourceLoader.exists(WIND,"Texture2D"):
  wind_sheet=load(WIND) as Texture2D
 return wind_sheet!=null and wind_sheet.get_size()==Vector2(1024,512)

func wind_cel(frame,p,side,angle,reverse,a):
 if a<=0.003: return
 var k=clampf(frame,0,7)
 var n=floori(k)
 var mix=smoothstep(0.12,0.88,k-n)
 var dest=Rect2(-Vector2.ONE*side*0.5,Vector2.ONE*side)
 g.draw_set_transform(p,angle,Vector2(1 if reverse else -1,1))
 for i in [n,n+1]:
  var opacity=a*(1-mix if i==n else mix)
  if opacity<=0.003: continue
  var src=Rect2((i%4)*256,(i/4)*256,256,256).grow(-0.5)
  g.draw_texture_rect_region(wind_sheet,dest,src,Color(1,1,1,opacity))
 g.draw_set_transform(Vector2.ZERO)

func return_wind(source,p,t,recipient):
 var reduced=g.prefs[3]
 if t< -0.45 or t>0.62: return
 var span=158.0
 if recipient!=null: span=clampf(g.modules.arena.height(recipient)*1.29,129,203)
 if not reduced and t<0:
  var fly=smoothstep(-0.42,-0.025,t)
  var at=source.lerp(p,fly)-Vector2(0,37*sin(fly*PI))
  wind_cel(0.45+2*fly,at,span*0.81,-0.61+0.95*fly,false,g.modules.arena.window(t,-0.45,0,0.14)*0.87)
 for beat in [0,1]:
  var dt=t-beat*0.16
  if dt< -0.115 or dt>0.41: continue
  # A target lost to the outward cut gets the leaf tail but no returning strike.
  if beat==1 and recipient!=null and not recipient.hp and t-(g.clock-recipient.hurt)<0.1599: continue
  var rush=smoothstep(-0.115,0.035,dt)
  var tail=clampf((dt-0.015)/0.395,0,1)
  var fade=g.modules.arena.window(dt,-0.115,0.41,0.091)
  var sign=1 if beat==0 else -1
  var at=p if reduced else p+Vector2(sign*(rush-0.62)*31,12-24*rush-14*tail)
  var angle=0.0 if reduced else sign*(-0.64+0.86*rush+0.65*tail)
  var size=span if reduced else span*(0.76+0.29*rush+0.18*tail)
  wind_cel(1.8+2.2*rush+3*tail,at,size,angle,beat==1,fade*(0.56 if reduced else 0.98))

func effect(skill,source,p,t,recipient=null):
 var m=lookup(skill)
 if not m: return
 match skill.name:
  "回风舞":
   if wind_ready(): return return_wind(source,p,t,recipient)
  "霜河引": return frost_river(source,p,t)
  "净泉雨":
   if recipient==null or recipient.hp: pure_rain(p,t)
   return
  "水月镜": return water_mirror(source,p,t)
 var codes=m[0]
 var c=[Color("ae82ff"),Color("52ebbf"),Color("61ceff"),Color("ff683c"),Color("ffbf4f"),Color("ffcf89")][skill.el]
 if m[1]==1: c=c.lerp(Color("ff9cda"),0.46)
 var reduced=g.prefs[3]
 var travel=smoothstep(-0.43,0,t)
 if t<0.09 and t> -0.47:
  var at=source.lerp(p,travel) if not reduced else p
  if not reduced: at.y-=sin(travel*PI)*(25+m[4]%4*16)
  motif(codes[0],at,travel*0.71,smoothstep(-0.47,-0.29,t)*(1-smoothstep(-0.05,0.09,t)),c,1,travel)
 for hit in range(skill.hits):
  var local=t-hit*0.16
  if local< -0.07 or local>0.46: continue
  var k=smoothstep(-0.09,0.35,local)
  var a=smoothstep(-0.07,0.01,local)*(1-smoothstep(0.06,0.46,local))
  if reduced: a*=0.53
  var at=p
  if not reduced:
   match skill.name:
    "引雷刺": at+=Vector2(0,-65*(1-smoothstep(-0.07,0.04,local)))
    "回风舞":
     at+=Vector2(cos(k*TAU),sin(k*TAU)*0.58)*48
     motif("gust",p*2-at,k,a*0.72,c,-1)
    "焚心剑":
     at.y-=42*k
     motif("ember",p+Vector2(46*k,16),k*0.55,a*0.7,c,-1)
    "流风诀": at.x+=(-1 if hit%2 else 1)*k*44
    "蝶引魂","蝶归故里": at.y-=sin(k*PI)*48
    "凤鸣天阙": at.y-=58*k
  motif(codes[1],at,k,a,c.lerp(GOLD,0.24),1 if hit%2==0 else -1)

func boss(v,p,size,tint):
 var dt=g.clock-v.hurt
 var row=0
 var n=0 if g.prefs[3] else int(g.clock*3.6)%6
 var dragon=v.get("dragon",false)
 if not v.hp or dt<0.29:
  row=3
  n=clampi(int(dt*19),0,5) if not v.hp else (1 if dt<0.15 else 0)
 elif g.fx and not g.fx.skip and g.actor.id==v.id:
  var t=g.fx.time-g.fx.hit
  if t>= -0.61 and t<0.54:
   row=2 if g.fx.skill.get("heavy",false) or g.fx.skill.name in ["寒渊蓄势","暴风雪","冰镜折光","寒冰吐息"] else 1
   n=0
   for mark in [-0.34,-0.24,-0.085,-0.013,0.29]:
    if t>=mark: n+=1
   if row==2 and t>= -0.06 and t<0.13: n=3
   if row==1 and t>=0.44:
    row=0
    n=0
   if not g.prefs[3]:
    var brace=smoothstep(-0.55,-0.17,t)*(1-smoothstep(-0.17,0.0,t))
    var fall=smoothstep(-0.126,0.0,t)*(1-smoothstep(0.12,0.52,t))
    p+=Vector2(23,-24 if dragon else -12)*brace+Vector2(-47,9)*fall
    if t>=0 and t<0.36 and (dragon or not g.modules.strokes.bamboo_art(g.fx.skill.name)):
     var k=t/0.36
     var ring=PackedVector2Array()
     for j in range(41):
      ring.append(p+Vector2(cos(j*TAU/40),sin(j*TAU/40)*0.22)*size*(0.22+0.55*sqrt(k)))
     stroke(ring,Color("93eaff" if dragon else "f7d591"),(1-k)*0.73,3)
 pose("boss1" if dragon else "boss0",row,n,p,size,tint)
