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
var moves={}

func add_moves(list,codes,h,kind):
 var pairs=codes.split(" ")
 var i=0
 for m in list:
  if m.get("passive",false): continue
  var row=i if kind==0 else (i/3 if kind==1 else 4)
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

const ICONS=["cut","gust","moon","wave","bolt","storm","chain","crack","wall","seal","rune","mirror","orbit","wing","phoenix","bloom","vine","snake","dew","rain","ice","mist","pearl","star","ember"]
## All motifs use painted 8-frame sheets instead of the sigil overlay plus
## drawn strokes: assets/motif8.webp rows 0-4, motif8b.webp rows 0-10 and
## motif8c.webp rows 0-10, in FRAMED order.
const FRAMED=["needle","rock","cut","bolt","phoenix",
 "gust","moon","wave","storm","chain","crack","wall","seal","rune","mirror","orbit",
 "wing","bloom","snake","vine","dew","rain","ice","mist","pearl","star","ember"]
func motif(kind,p,k,a,c,sign,phase=-1.0):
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
 var id=ICONS.find(kind)
 if id>=0:
  if not boxes: boxes=g.read_data("res://data/action373.json")
  var box=boxes.sigil[id/5][id%5]
  var extent=Vector2(box[2],box[3])*(76+105*sqrt(k))/box[4]
  crop("sigil373",Rect2(box[0],box[1],box[2],box[3]),Rect2(p-extent*0.5,extent),Color(1,1,1,a*0.97))
  a*=0.5
 var r=18+77*k
 var up=Vector2.UP
 var spin=sign*(k-0.5)
 match kind:
  "cut","gust","moon","wave":
   var count={"cut":1,"gust":3,"moon":2,"wave":4}[kind]
   for j in range(count):
    var line=PackedVector2Array()
    for i in range(21):
     var z=i/20.0
     var v=up.rotated((z-0.5)*3.8+spin*3+j*TAU/count)*(r+28)
     if kind=="cut": v=Vector2((z-0.5)*248,(z-0.5)*sign*129-sin(z*PI)*38+spin*78)
     if kind=="wave": v=Vector2((z-0.5)*183,sin(z*TAU+spin*7+j)*19+j*16-45*k)
     line.append(p+v)
    stroke(line,c,a,5-j*0.7)
  "bolt","storm","chain","crack":
   var branches={"bolt":1,"storm":5,"chain":3,"crack":7}[kind]
   for j in range(branches):
    var ray=up.rotated((j-branches/2.0+0.5)*0.34)*169
    if kind=="chain": ray=Vector2(119,0).rotated(j*TAU/3+spin)
    if kind=="crack": ray=up.rotated(j*TAU/7)*r
    var line=PackedVector2Array([p])
    for i in range(1,10):
     line.append(p+ray*i/9.0+Vector2(13*sin(i*42+j+floor(k*9)),0))
    stroke(line,c,a,3)
  "wall","seal","rune","mirror","orbit":
   var sides={"wall":6,"seal":8,"rune":4,"mirror":32,"orbit":12}[kind]
   for ring in range(2):
    var line=PackedVector2Array()
    for j in range(sides+1):
     var v=up.rotated(j*TAU/sides+spin*(1-2*ring))*(r+12-ring*16)
     if kind=="wall": v.x*=0.68
     if kind=="orbit": v.y*=0.42
     line.append(p+v)
     if kind=="orbit" or kind=="rune": g.draw_circle(p+v,4,Color(GOLD,a))
    stroke(line,c,a)
  "wing","phoenix","bloom","vine","snake":
   var count={"wing":4,"phoenix":12,"bloom":8,"vine":3,"snake":1}[kind]
   for j in range(count):
    var line=PackedVector2Array()
    for i in range(17):
     var z=i/16.0
     var v=Vector2(sin(z*TAU)*17,-sin(z*PI)*r).rotated(j*TAU/count+spin)
     if kind in ["wing","phoenix"]:
      v=Vector2((1 if j%2 else -1)*sin(z*PI)*(r+22),-sin(z*TAU)*20+sin(z*PI)*(j*90.0/count-66+24*sin(10*k)))
     if kind in ["vine","snake"]: v=Vector2(sin(z*8+spin*6+j)*24+j*19,52-z*r*1.65)
     line.append(p+v)
    stroke(line,c,a)
  _:
   var count={"dew":9,"rain":12,"ice":6,"mist":14,"pearl":1,"needle":5,"star":8,"ember":10,"rock":5}[kind]
   for j in range(count):
    var angle=j*TAU/count
    var ray=up.rotated(angle+spin)
    var v=p+ray*r
    var length=23.0
    match kind:
     "rain","dew","mist","ember":
      var fall=fposmod(k+j*0.37,1.0)
      v=p+Vector2(77*sin(j*9+spin),160*(fall-0.5)*(1 if kind=="rain" else -1))
      if kind!="rain":
       g.draw_circle(v,4+fall*6,Color(c,a*0.52))
       if kind!="ember": continue
      ray=Vector2(-0.24,1)
     "ice","rock":
      v=p+Vector2((j-count*0.5)*29,55)
      ray=up.rotated((j-2)*0.17)
      length=(1+sin(j*3.7)*0.36)*r*1.36
     "pearl":
      g.draw_arc(p,r*0.65,0,TAU,44,Color(c,a),5,true)
      continue
     "needle":
      ray=Vector2.RIGHT.rotated((j-2)*0.19)
      v=p+ray*(k*188-122)
      length=59
    var edge=ray.orthogonal()*(12 if kind=="rock" else 5)
    stroke(PackedVector2Array([v-edge,v+ray*length,v+edge]),c,a)

func effect(skill,source,p,t):
 var m=lookup(skill)
 if not m: return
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
    if t>=0 and t<0.36:
     var k=t/0.36
     var ring=PackedVector2Array()
     for j in range(41):
      ring.append(p+Vector2(cos(j*TAU/40),sin(j*TAU/40)*0.22)*size*(0.22+0.55*sqrt(k)))
     stroke(ring,Color("93eaff" if dragon else "f7d591"),(1-k)*0.73,3)
 pose("boss1" if dragon else "boss0",row,n,p,size,tint)
