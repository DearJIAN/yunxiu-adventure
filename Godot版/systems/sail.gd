extends "res://systems/page.gd"
## 潮生六屿。岛岸和手动行船、航线寻路共用椭圆边界。
const MAP=Vector2(1536,1024)
const SCREEN=Vector2(1280,720)
const SPEED=[155,202,253]
const HOLD=[4,7,10]
const PRICE=[0,230,640]
const ENEMIES=[[6,558,480,376],[521,540,498,448],[1026,522,504,466]]
var view="sea"
var island=0
var fast=false
var zoom=1.0
var route=[]
var aim=-1
var graph=AStar2D.new()
var wake=[]
var hands=[]
var saved_at=0.0
var letter=-1
var first=false
var story=0
var replay=false
var line=0
var response=-1
var lines=[]
var wheel=0
var mask=0
var history=[]
var hint=-1
var sea: Dictionary:
 get: return x.seaway
var pos: Vector2:
 get: return g.xy(sea.p)
 set(v): sea.p={"x":v.x,"y":v.y}
var factor: float:
 get: return 1280.0/1536*zoom
var camera: Vector2:
 get: return (pos-SCREEN/factor/2).clamp(Vector2.ZERO,(MAP-SCREEN/factor).max(Vector2.ZERO))
var load_count: int:
 get: return sea.cargo.reduce(func(total,n):return total+n,0)
var current:
 get: return d.story16[sea.phase] if sea.phase<d.story16.size() else null
var tale: Dictionary:
 get: return d.story16[story]

func enter(arg):
 hands=[]
 wake=[]
 route=[]
 fast=false
 aim=-1
 zoom=1
 view="sea"
 saved_at=elapsed
 if not wet(pos): pos=g.xy(d.bays16[0].p)
 if arg is int: to_port(arg)
 elif arg is String: go(arg)

func go(to):
 hands=[]
 route=[]
 aim=-1
 view=to

func back():
 match view:
  "sea":
   save()
   hands=[]
   g.modules.land.safe_time=2
   super.back()
  "talk": go("log" if replay else "port")
  "market","lock","mail","ending": go("port" if dock()==island else "sea")
  "find": go("collect")
  _: go("sea")

func key(k):
 if k==KEY_ESCAPE: return back()
 if view=="talk":
  if k==KEY_X: advance(true)
  if k in [KEY_ENTER,KEY_SPACE]: advance()
  if k in [KEY_1,KEY_2]: answer(k-KEY_1)
 elif view=="port":
  if k in [KEY_ENTER,KEY_SPACE]: destination()
  if k==KEY_Z: open("fish",island)
 elif view=="lock":
  if k in range(KEY_1,KEY_9+1): tap(k-KEY_1)
  if k==KEY_H: hint_one()
 elif view=="sea":
  match k:
   KEY_V: back()
   KEY_M: go("chart")
   KEY_N: go("log")
   KEY_B: go("yard")
   KEY_G: follow()
   KEY_SPACE,KEY_ENTER: anchor()
   KEY_D,KEY_A,KEY_W,KEY_S,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_SHIFT:
    if not k in hands: hands.append(k)

func release(k):
 hands.erase(k)

func click(_at,button,down):
 if down and button==MOUSE_BUTTON_RIGHT: back()

func dock():
 for bay in d.bays16:
  if pos.distance_to(g.xy(bay.p))<78: return bay.i
 return -1

func wet(pt):
 if pt.x<20 or pt.y<35 or pt.x>1516 or pt.y>994: return false
 for bay in d.bays16:
  if ((pt-g.xy(bay))/Vector2(bay.a,bay.b)).length_squared()<1.0: return false
 return true

func passage(start,end):
 for bay in d.bays16:
  var scale=Vector2(bay.a,bay.b)
  var origin=(start-g.xy(bay))/scale
  var edge=(end-start)/scale
  var r=clampf(-origin.dot(edge)/maxf(0.000001,edge.length_squared()),0,1)
  if (origin+edge*r).length_squared()<0.999999: return false
 return true

func node(pt):
 var idx=graph.get_point_count()
 graph.add_point(idx,pt)
 for j in range(idx):
  if passage(pt,graph.get_point_position(j)): graph.connect_points(idx,j)
 return idx

func lane(start,end):
 if not wet(end): return []
 if passage(start,end): return [end]
 if not graph.get_point_count():
  for bay in d.bays16:
   node(g.xy(bay.p))
   for i in range(16):
    var p=g.xy(bay)+Vector2.from_angle(i*PI/8)*Vector2(bay.a,bay.b)*1.065
    if wet(p): node(p)
 var i=node(start)
 var j=node(end)
 var path=Array(graph.get_point_path(i,j)).slice(1)
 graph.remove_point(j)
 graph.remove_point(i)
 return path

func navigate(p,id=-1):
 var path=lane(pos,p)
 if not path: return say("浅滩难行，请点稍远一些的水面")
 go("sea")
 aim=id
 route=path

func to_port(i):
 if dock()==i: return port(i)
 navigate(g.xy(d.bays16[i].p),i)

func to_bottle(i):
 if i in sea.found: return read(i)
 navigate(g.xy(d.bottles16[i]),10+i)

func nearest():
 var best=INF
 var jar=-1
 for v in d.bottles16:
  if v.i in sea.found: continue
  var distance=pos.distance_to(g.xy(v))
  if distance<best:
   best=distance
   jar=v.i
 return jar

func nearby():
 var i=nearest()
 if i>=0 and pos.distance_to(g.xy(d.bottles16[i]))<66: return i
 return -1

func anchor():
 if route:
  go("sea")
  save()
  return
 if nearby()>=0: return collect(nearby())
 if dock()>=0: return port(dock())
 follow()

func follow():
 if current!=null: return to_port(current.place)
 locate()

func locate():
 if nearest()>=0: to_bottle(nearest())
 else: go("log")

func cast_off():
 var pt=mouse/factor+camera
 for i in range(6):
  var bay=d.bays16[i]
  if ((pt-g.xy(bay))/Vector2(bay.a,bay.b)).length()<1.0 or pt.distance_to(g.xy(bay.p))<35: return to_port(i)
 navigate(pt)

func move(dt,axis):
 var distance=dt*SPEED[sea.ship]*(1.72 if fast or KEY_SHIFT in hands else 1.0)
 var old=pos
 if axis.length_squared()>0:
  route=[]
  aim=-1
  var v=axis.normalized()*distance
  for p in [pos+v,pos+Vector2(v.x,0),pos+Vector2(0,v.y)]:
   if wet(p) and passage(pos,p) and p.distance_to(pos)>0.01:
    pos=p
    break
 elif route:
  var dest=route[0]
  pos=pos.move_toward(dest,distance)
  if pos.distance_to(dest)<0.01:
   route.pop_front()
   if not route and aim>=0:
    var id=aim
    go("sea")
    if id<6: port(id)
    else: collect(id-10)
    return
 if pos!=old:
  if abs(pos.x-old.x)>0.05: sea.east=pos.x>old.x
  if not wake or old.distance_to(wake.back()[0])>7: wake.append([old,elapsed])
  if elapsed-saved_at>1.25:
   save()
   saved_at=elapsed
 wake=wake.filter(func(p):return elapsed-p[1]<1.15)

func frame(dt):
 if view!="sea": return
 if not g.get_window().has_focus(): hands.clear()
 var axis=Vector2(int(KEY_D in hands or KEY_RIGHT in hands)-int(KEY_A in hands or KEY_LEFT in hands),int(KEY_S in hands or KEY_DOWN in hands)-int(KEY_W in hands or KEY_UP in hands))
 move(minf(dt,0.1),axis)

func port(i):
 if dock()!=i: return go("sea")
 go("port")
 island=i
 if sea.last!=i:
  sea.day+=1
  sea.last=i
 if not i in sea.visits:
  sea.visits.append(i)
  sea.coins+=12
  g.modules.music.chime("confirm")
 save()

func sell(i,j,extra=0):
 if i==j: return d.price16[i]
 var dist=g.xy(d.bays16[i]).distance_to(g.xy(d.bays16[j]))
 return d.price16[i]+roundi(dist*0.014)+(11 if d.fav16[i]==j else 0)+((sea.day+extra)*5+i*9+j*3)%8

func trade(buy,n):
 if view!="market" or dock()!=island: return
 if buy:
  if n<1 or n>HOLD[sea.ship]-load_count or n*d.price16[island]>sea.coins: return
  sea.coins-=n*d.price16[island]
  sea.cargo[island]+=n
  say("已装船 · "+d.cargo16[island]+" × "+str(n))
 else:
  if not n in range(6) or not sea.cargo[n]: return
  var total=sell(n,island)*sea.cargo[n]
  var profit=total-d.price16[n]*sea.cargo[n]
  sea.coins+=total
  sea.profit+=profit
  sea.cargo[n]=0
  say("收到 %d 银贝，获利 %d 银贝"%[total,profit])
 save()

func hull(i):
 if view!="yard" or i>sea.level+1: return
 if load_count>HOLD[i]: return say("当前货物太多，先出售一些")
 if i>sea.level:
  if sea.coins<PRICE[i]: return say("银贝还差 "+str(PRICE[i]-sea.coins))
  sea.coins-=PRICE[i]
  sea.level=i
 sea.ship=i
 save()

func send():
 if view!="mail" or island in sea.marks or not sea.cargo[island] or dock()!=island: return
 sea.cargo[island]-=1
 sea.marks.append(island)
 s.dust+=12
 sea.coins+=48
 save()
 g.modules.music.chime("confirm")

func collect(i):
 if i in sea.found or pos.distance_to(g.xy(d.bottles16[i]))>70: return
 sea.found.append(i)
 sea.coins+=26
 s.dust+=64 if sea.found.size()==12 else 4
 save()
 read(i,true)

func read(i,fresh=false):
 if not i in sea.found: return
 letter=i
 first=fresh
 go("find")

func destination():
 if current==null: return go("log")
 if current.place!=island: return follow()
 beat()

func beat(id=-1):
 replay=id>=0
 story=id if replay else sea.phase
 if story>=d.story16.size() or (replay and story>=sea.phase): return
 if not replay and (view!="port" or dock()!=tale.place or island!=tale.place): return
 if tale.part is int:
  if not replay: lock(tale.part)
  return
 if tale.part is String:
  if not replay: raid(int(tale.part.right(1)))
  return
 lines=tale.part.duplicate(true)
 if story in [4,11,18]:
  var i=[4,11,18].find(story)
  lines.push_front([4,d.seaVoices16[2*i+sea.decisions[i]]])
 line=0
 response=-1
 go("talk")

func asking():
 return tale.has("choice") and line==lines.size()-1 and response<0

func answer(i):
 if view!="talk" or not asking(): return
 response=i
 lines.append([4,tale.choice[2+i]])
 line+=1

func previous():
 if line and response<0: line-=1

func advance(skip=false):
 if view!="talk": return
 if line<lines.size()-1:
  line=lines.size()-1 if skip else line+1
  return
 if asking(): return
 if replay: return go("log")
 if story!=sea.phase: return
 if tale.has("choice"): sea.decisions[[3,10,16].find(story)]=response
 progress()

func progress():
 if current==null or island!=current.place: return
 sea.phase+=1
 sea.coins+=14
 sea.best=int(sea.phase>=7)+int(sea.phase>=11)+int(sea.phase>=14)
 if current==null:
  sea.coins+=180
  s.dust+=90
 save()
 g.modules.music.chime("confirm")
 if current==null: return go("ending")
 port(island)
 say("航海志已记 · 银贝 +14")

func pattern(i):
 var bits=0
 for j in range(9):
  var dx=absi(i%3-j%3)
  var dy=absi(i/3-j/3)
  if i==j or [dx+dy==1,dx*dy==1,dx==0 or dy==0][wheel]: bits|=1<<j
 return bits

func lock(i):
 wheel=i
 mask=0
 hint=-1
 history=[]
 for j in d.grid16[i]: mask^=pattern(j)
 go("lock")

func solution():
 var best=[]
 var toggles=range(9).map(pattern)
 for k in range(512):
  var remaining=mask
  var list=[]
  for j in range(9):
   if k&(1<<j):
    remaining^=toggles[j]
    list.append(j)
  if not remaining and (not best or list.size()<best.size()): best=list
 return best

func tap(i):
 if view!="lock" or not i in range(9): return
 history.append(i)
 mask^=pattern(i)
 hint=-1
 if not mask: progress()

func undo():
 if history: mask^=pattern(history.pop_back())
 hint=-1

func hint_one():
 var answer=solution()
 if answer: hint=answer[0]

func assist():
 for i in solution(): tap(i)

func raid(i):
 var texture=g.picture("deck16")
 var half=texture.get_height()/2
 g.trial("sail",{"type":5,"n":s.level,"size":[2,1,3][i],"raid":i,"stage":["deck16",0,half+1 if i==2 else 0,texture.get_width(),half-1],"song":21,"title":d.foe16[i]})

func trial_start():
 var i=g.battle.raid
 for v in g.allies:
  v.hp=v.max
  v.mp=v.cap
 for v in g.mobs:
  var kind=v.i-1 if i==2 and v.i else i
  v.sea=kind
  v.tall=true
  v.name=d.foe16[kind]
  v.el=[2,1,4][kind]
  v.king=v.i==0 and i==2
  v.max=(86 if v.i else [172,286,287][i])+s.level*(27 if v.i else [53,88,93][i])
  v.hp=v.max
  v.atk=(10 if v.i else [16,21,22][i])+4*s.level
  v.def=s.level
  v.spd=[91,133,105][kind]+s.level*2
  v.next=g.period(v)
  if kind!=1: g.modules.clash.shield(v,0.17 if kind==2 else 0.12)

func trial_intent(v,turn):
 var q=d.normal.duplicate()
 var third=turn%3==0
 q.el=v.el
 q.name=["潮钳碎甲","千丝结","星沉海底"][v.sea] if third else ["横沙","风掠银河","鲸尾拍浪"][v.sea]
 q.power=[1.72,1.34,1.33][v.sea] if third else [1,1.07,1.11][v.sea]
 if third:
  if v.sea==1: q.bad="seal"
  else:
   q.heavy=true
   q.hits=3 if v.sea==2 else 2
   if v.sea==2: q.target="all"
 elif v.sea==1: q.hits=2
 return q

func trial_after(v,f):
 if v.foe and not f.skip:
  if v.sea==1:
   for a in g.live(g.allies):
    a.mp=maxi(0,a.mp-3)
    g.pop(a,"汲神 −3","aae9ff")
  var boss=g.mobs[0]
  if g.battle.raid==2 and v.i and boss.hp and boss.shield:
   g.modules.clash.shield(boss,0.04)
   g.pop(boss,"护潮","bffbff")
 return 1.0

func trial_hint():
 return d.tips16[g.battle.raid]

func trial_weather():
 for i in range(48):
  var v=fposmod(i*0.317+g.clock*0.21,1)
  g.draw_circle(Vector2(fposmod(i*113+g.clock*28,1280),720*(0.48-v*0.49)),1+i%3,Color(0.85,0.996,1,sin(v*PI)*0.65))

func trial_portrait(v,p,r):
 part("ships16",3+v.sea,3,2,Rect2(p-Vector2.ONE*r,Vector2.ONE*2*r))
 return true

func trial_sprite(v,p,h,pose,alpha):
 var i=v.sea
 var box=ENEMIES[i]
 var pulse=sin((g.clock+v.i*2)*(4 if i==0 else 2))
 var w=h*[1.05,1.23,1.36][i]
 var l=h*(0.85 if i==0 else 0.98)
 var move=sin(PI*g.fx.time/g.fx.len) if g.fx and v.id==g.actor.id else 0
 g.draw_set_transform(p-Vector2(move*w*0.17,h*(0.5+(0.011 if i==0 else 0.068)*pulse)),pulse*0.04+(0.07 if pose==2 else 0.0))
 crop("ships16",Rect2(box[0],box[1],box[2],box[3]),Rect2(-w*0.5,-l*0.5,w,l),Color(1,1,1,alpha))
 g.draw_set_transform(Vector2.ZERO)
 return true

func result(won,rec):
 if won and current!=null and current.part=="fight"+str(rec.raid):
  if not rec.raid in sea.fans:
   sea.fans.append(rec.raid)
   sea.coins+=60
   s.dust+=25
  progress()
  return say("海潮平息 · 银贝 +74　星砂 +25")
 port(island)
 say("船靠回了岸，丹药和体力已经还原。" if rec.lost else "已撤离，可随时再战")

func draw():
 match view:
  "sea": ocean()
  "port": harbor()
  "talk": dialogue()
  "yard": yard()
  "chart": chart()
  "market": market()
  "mail","find": paper()
  "collect","log": journal()
  "lock": board()
  "ending": ending()

func project(pt):
 return (pt-camera)*factor

func toggle_zoom():
 zoom=1.48 if zoom==1.0 else 1.0

func toggle_fast():
 fast=not fast

func shore(bay,pt):
 var r=Rect2(pt-Vector2(48,17),Vector2(96,34))
 var goal=current!=null and bay.i==current.place
 g.draw_rect(r,Color("eac57df5" if goal else "0c232adf" if bay.i not in sea.visits else "194845ee"))
 g.draw_rect(r,GOLD if goal or r.has_point(mouse) else Color("ba935c"),false,1)
 center(bay.name,r.position.x,pt.y+6,96,17,INK if goal else GOLD)
 if goal:
  g.draw_circle(pt-Vector2(0,26),12,Color("1a3934"),true,-1,true)
  center("◇",pt.x-12,pt.y-19,24,18,GOLD)
 g.hit(r,to_port.bind(bay.i))

func star(pt,i):
 g.draw_circle(pt,14,Color("103e4ac5"),true,-1,true)
 g.draw_arc(pt,14,0,TAU,27,GOLD,1.2,true)
 var vertices=PackedVector2Array()
 for j in range(8): vertices.append(pt+Vector2.from_angle(j*PI/4)*(3 if j%2 else 10))
 g.draw_colored_polygon(vertices,GOLD)
 g.hit(Rect2(pt-Vector2.ONE*19,Vector2.ONE*38),to_bottle.bind(i))

func ocean():
 crop("ocean16",Rect2(camera,SCREEN/factor),VIEW)
 g.hit(VIEW,cast_off)
 for i in range(186):
  var pt=Vector2(fposmod(i*331+sin(elapsed*0.8+i)*9+1550,1536),fposmod(i*713+sin(i+elapsed)*3+1024,1024))
  if not wet(pt): continue
  var at=project(pt)
  if not VIEW.has_point(at): continue
  g.draw_set_transform(at,0.03*i,Vector2(1,0.22))
  g.draw_arc(Vector2.ZERO,4+i%12,0.1,2.2,10,Color(0.79,0.98,1,0.17+0.17*sin(elapsed*2+i*3.1)),2,true)
 for v in wake:
  var t=(elapsed-v[1])/1.15
  g.draw_set_transform(project(v[0]),0,Vector2(1,0.31))
  g.draw_arc(Vector2.ZERO,12+t*31,0,PI,24,Color(0.91,1,1,maxf(0,0.53-t*0.44)),3,true)
 for bay in d.bays16:
  g.draw_set_transform(project(g.xy(bay.p)),0,Vector2(1,0.43))
  g.draw_arc(Vector2.ZERO,24+2*sin(elapsed*2),0,TAU,35,Color("ffec9a"),2.4,true)
 g.draw_set_transform(Vector2.ZERO)
 var last=project(pos)
 for step in route:
  var next=project(step)
  g.draw_dashed_line(last,next,GOLD,2,7,true,true)
  last=next
 for v in d.bottles16:
  if not v.i in sea.found: star(project(g.xy(v))+Vector2(0,sin(elapsed*2+v.i)*4),v.i)
 for bay in d.bays16:
  var at=project(g.xy(bay))
  if VIEW.grow(12).has_point(at): shore(bay,at.clamp(Vector2(50,67),Vector2(1230,621)))
 var size=(105+sea.ship*13)*clampf(1.0/factor,0.78,1.39)
 g.draw_set_transform(project(pos)+Vector2(0,2*sin(elapsed*3)),sin(elapsed*2.4)*0.04,Vector2(1 if sea.east else -1,1))
 crop("ships16",Rect2(512*sea.ship,0,512,500),Rect2(-size/2,-size*0.86,size,size*0.98))
 g.draw_set_transform(Vector2.ZERO)
 g.modules.arena.tab("‹　返程",Rect2(22,21,89,41),back)
 g.modules.arena.tab("海图　M",Rect2(1166,21,94,41),go.bind("chart"))
 var r=Rect2(22,627,221,69)
 g.draw_rect(r,Color("061c25dd"))
 label("潮生六屿　N　·　第 %d 潮"%(sea.day+1),40,652,14,WHITE)
 label(current.name+"　› "+d.bays16[current.place].name if current!=null else "鲸歌已歇 · 自由航行",40,678,16,GOLD,199)
 g.hit(r,go.bind("log"))
 g.draw_rect(Rect2(468,628,344,71),Color("061c25e8"))
 part("ships16",sea.ship,3,2,Rect2(477,632,60,60))
 label(d.hulls16[sea.ship],548,655,16,WHITE)
 label("%d 银贝"%sea.coins,548,678,14,GOLD)
 g.hit(Rect2(470,628,145,71),go.bind("yard"))
 g.modules.arena.tab("拾遗",Rect2(619,643,60,39),go.bind("collect"))
 var cmd="停船" if route else "打捞" if nearby()>=0 else "进"+d.bays16[dock()].name if dock()>=0 else "追踪　G"
 g.draw_rect(Rect2(690,641,113,45),Color("efc780"))
 center(cmd,690,670,113,17,INK)
 g.hit(Rect2(690,641,113,45),anchor)
 choice("复原" if zoom>1 else "望远",1108,650,74,toggle_zoom)
 choice("收帆" if fast else "扬帆",1186,650,74,toggle_fast)

func scene(i):
 part("ports16",i,2,3,Rect2(238,120,804,314))
 g.draw_rect(Rect2(238,120,804,314),Color("c69d66"),false,1)

func harbor():
 var q=d.bays16[island]
 shell(q.name,866,618,"ocean16")
 scene(island)
 label("第 %d 潮　·　%s"%[sea.day+1,d.hulls16[sea.ship]],240,470,18,WHITE)
 label("%d 银贝　　 %d / %d 舱"%[sea.coins,load_count,HOLD[sea.ship]],789,470,18,GOLD,252,HORIZONTAL_ALIGNMENT_RIGHT)
 text(q.desc,240,511,804,19,GOLD)
 choice("港市 · "+d.cargo16[island],318,540,178,go.bind("market"))
 choice("船邮 · 已投" if island in sea.marks else "船邮委托",506,540,163,go.bind("mail"))
 choice("垂钓",679,540,126,open.bind("fish",island))
 choice("航海志",815,540,144,go.bind("log"))
 choice("登船离岸",434,599,156,back)
 var cmd="回顾灯火" if current==null else current.name+"　›" if current.place==island else "下一站 · "+d.bays16[current.place].name
 choice(cmd,606,599,240,destination,true)

func dialogue():
 shell(tale.name,866,618,"ocean16")
 scene(tale.place)
 var h=lines[line][0]
 var r=Rect2(244,461,105,114)
 if h<4: g.modules.cloud.face(h,r)
 elif h==4: center("◇",244,535,105,51,GOLD)
 elif h==11: part("ships16",5,3,2,r)
 else: part("faces16",h-5,3,2,r)
 var who=d.people[h] if h<4 else d.guest16[h-4]
 label("%s　／　%d · %d"%[who,line+1,lines.size()],372,477,17,GOLD)
 text(lines[line][1],372,515,659,20,WHITE)
 if line and response<0: choice("上句",248,598,112,previous)
 if asking():
  for i in range(2): choice(tale.choice[i],519+i*260,598,250,answer.bind(i),i==0)
 else:
  if line<lines.size()-1: choice("读到末句",665,598,150,advance.bind(true))
  choice("听罢" if line==lines.size()-1 else "继续　›",832,598,197,advance,true)

func yard():
 shell("听潮船坞",890,548,"ocean16")
 center("现有 %d 银贝　　　　累计商利 %d"%[sea.coins,sea.profit],240,172,800,18,WHITE)
 for i in range(3):
  var left=228+279*i
  var r=Rect2(left,199,266,273)
  g.draw_rect(r,Color("143843aa"))
  g.draw_rect(r,GOLD if sea.ship==i else Color("b48d6e88"),false,1.5)
  part("ships16",i,3,2,Rect2(left+55,207,156,142))
  center(d.hulls16[i],left,371,266,21,GOLD)
  center("船速 %d　舱位 %d"%[SPEED[i],HOLD[i]],left,399,266,16,WHITE)
  var cmd="航行中" if i==sea.ship else "换乘" if i<=sea.level else "%d 银贝"%PRICE[i] if i==sea.level+1 else "先造云帆客"
  choice(cmd,left+51,416,164,hull.bind(i),i==sea.ship,38,17,i<=sea.level+1)
 text("打捞、跑商、投递船邮和完成航程都能获得银贝。新船永久保留，仓位足够就能自由换乘。",239,512,800,18,WHITE)
 choice("返回海上",546,560,188,back,true)

func chart():
 shell("六屿海图",962,657,"ocean16")
 var r=Rect2(190,97,712,556)
 crop("ocean16",Rect2(Vector2.ZERO,MAP),r)
 for bay in d.bays16: shore(bay,r.position+g.xy(bay)*r.size/MAP)
 for jar in d.bottles16:
  if jar.i not in sea.found: star(r.position+g.xy(jar)*r.size/MAP,jar.i)
 var pt=r.position+pos*r.size/MAP
 g.draw_circle(pt,8,Color("ffeaaf"),true,-1,true)
 g.draw_arc(pt,14,0,TAU,30,WHITE,1.8,true)
 for i in range(6):
  choice(d.bays16[i].name+("　✓" if i in sea.visits else ""),922,98+55*i,167,to_port.bind(i),current!=null and current.place==i,45)
 choice("航海志",922,456,167,go.bind("log"))
 choice("拾遗册",922,507,167,go.bind("collect"))
 choice("船坞",922,558,167,go.bind("yard"))
 choice("回到海上",922,609,167,back,true)

func market():
 shell(d.bays16[island].name+" · 港市",800,628,"ocean16")
 center("银贝 %d　　　　货舱 %d / %d　　　　累计获利 %d"%[sea.coins,load_count,HOLD[sea.ship],sea.profit],250,134,780,18,WHITE)
 var j=d.fav16[island]
 var max_qty=mini(HOLD[sea.ship]-load_count,int(sea.coins/d.price16[island]))
 g.draw_rect(Rect2(278,159,724,131),Color("214642"))
 label("%s　　每件 %d 银贝"%[d.cargo16[island],d.price16[island]],299,190,20,GOLD)
 label("%s 收购价高。现在启航，下一潮预计每件可卖 %d 银贝。"%[d.bays16[j].name,sell(island,j,1)],299,222,17,WHITE)
 if max_qty:
  choice("买一件",297,238,135,trade.bind(true,1),max_qty==1,36)
  if max_qty>1: choice("买 %d 件"%max_qty,447,238,135,trade.bind(true,max_qty),true,36)
 else: label("银贝不足，可以打捞漂流瓶。" if load_count<HOLD[sea.ship] else "舱位已满。",299,262,17,GOLD)
 var y=305
 for i in range(6):
  if sea.cargo[i]:
   var price=sell(i,island)
   label("%s × %d"%[d.cargo16[i],sea.cargo[i]],298,y+26,18,GOLD)
   label("单价 %d　·　"%price+("原价退货" if i==island else "每件赚 %d"%(price-d.price16[i])),517,y+26,16,WHITE)
   choice("出售 %d 件"%sea.cargo[i],833,y,155,trade.bind(false,i))
   y+=46
 if not load_count: center("空舱 · 买入本地特产，运到异地出售。",278,395,724,19,WHITE)
 choice("返回港口",428,602,179,back)
 choice("运往"+d.bays16[j].name,624,602,225,to_port.bind(j),true)

func paper():
 var mail=view=="mail"
 var note=d.mail16[island] if mail else d.finds16[letter]
 var j=d.fav16[island]
 shell(("船邮 · " if mail else "拾遗 · ")+note[0],755,445,"ocean16")
 var r=Rect2(304,221,672,182)
 g.draw_rect(r,Color("ecdaba"))
 g.draw_rect(r.grow(-7),Color("a8866155"),false,1.4)
 text(note[1],343,273,589,21,Color("422f2b"))
 label("寄往 "+d.bays16[j].name if mail else "海上来信　%d ／ 12"%(letter+1),651,367,17,Color("905632"),281,HORIZONTAL_ALIGNMENT_RIGHT)
 if mail:
  var done=island in sea.marks
  center("船邮已寄出，收信人向你道谢。" if done else "带一件本地的%s交给信使，随下一班船寄出。得 48 银贝、12 星砂。"%d.cargo16[island],288,457,704,17,WHITE)
  choice("返回港口",437,508,176,back)
  if done: choice("探望收信人",634,508,203,to_port.bind(j),true)
  elif sea.cargo[island]: choice("交给信使",634,508,203,send,true)
  else: choice("去买"+d.cargo16[island],634,508,203,go.bind("market"),true)
 else:
  if first: center("打捞得 26 银贝、"+("64 星砂　·　十二封已集齐" if sea.found.size()==12 else "4 星砂"),288,457,704,18,WHITE)
  choice("拾遗册",435,508,180,back)
  choice("回到海上",632,508,207,go.bind("sea"),true)

func journal():
 var logbook=view=="log"
 shell("航海志 · 替我点一盏灯" if logbook else "海上拾遗",948,620,"ocean16")
 var status="行程 %d / %d　　心灯 %d / 3"%[sea.phase,d.story16.size(),sea.best] if logbook else "已集齐 %d / 12"%sea.found.size()
 center(status+"　　　船邮 %d / 6"%sea.marks.size(),180,146,920,19,GOLD)
 if logbook:
  var tip="去%s，继续「%s」。"%[d.bays16[current.place].name,current.name] if current!=null else "阿汐已归家，你可继续在六屿间自由行船。"
  text(tip+"点海面行船，点岛名靠岸。按住 Shift 加速，星光处有漂流瓶。点击读过的故事可重温，重温不更改选择。",209,187,860,18,WHITE)
  for i in range(mini(sea.phase+1,d.story16.size())):
   var q=d.story16[i]
   var active=sea.phase==i
   choice(("◇　" if active else "✓　")+q.name,208+i%3*291,247+i/3*46,282,follow if active else beat.bind(i),active,39,17,active or q.part is Array)
  if current==null: choice("看后记",730,592,178,go.bind("ending"),true)
  else: choice("引航 · "+d.bays16[current.place].name,730,592,178,follow,true)
 else:
  center("海面金星处藏着信笺，点星星可驶近打捞。海图上也有标记。",198,198,887,18,WHITE)
  for i in range(12): choice(d.finds16[i][0] if i in sea.found else "未拾 · "+str(i+1),208+i%3*291,240+i/3*73,282,to_bottle.bind(i),i in sea.found,60)
  if nearest()>=0: choice("追踪最近一封",730,592,178,locate,true)
 choice("六屿海图",369,592,166,go.bind("chart"))
 choice("继续航行",549,592,166,go.bind("sea"))

func board():
 shell(current.name,820,484,"ocean16")
 for i in range(9):
  var r=Rect2(280+i%3*106,228+i/3*106,93,93)
  var lit=(mask&(1<<i))==0
  g.draw_rect(r,Color("f5d390") if lit else Color("123a43"))
  g.draw_rect(r.grow(-5),Color("68ffca") if hint==i else GOLD if r.has_point(mouse) else Color("a28659"),false,4 if hint==i else 1)
  center(["花","水","火"][wheel],r.position.x,r.get_center().y+12,93,36,INK if lit else GOLD)
  g.hit(r,tap.bind(i))
 label("点亮全部九格",645,271,24,GOLD)
 text("按一格会同时切换本格和"+["上下左右的邻格。","四角斜对的邻格。","整行、整列的格子。"][wheel],645,318,338,18,WHITE)
 label("已走 %d 步　·　金色为亮"%history.size(),645,393,18,GOLD)
 choice("撤销",645,424,126,undo,false,40,17,not history.is_empty())
 choice("指点一步",781,424,172,hint_one)
 choice("请同伴相助",645,481,308,assist,true)

func ending():
 var lit=sea.decisions[2]
 shell("万船星火" if lit else "十七夜灯",866,631,"ocean16")
 scene(5 if lit else 0)
 var note=""
 for i in range(3): note+=d.seaVoices16[2*i+sea.decisions[i]]
 text(note,247,471,785,18,WHITE)
 center("替我点一盏灯 · 全篇终　／　初次完成另获 180 银贝与 90 星砂",222,576,836,17,GOLD)
 choice("再度扬帆",465,603,161,go.bind("sea"))
 choice("回望航程",642,603,172,go.bind("log"),true)
