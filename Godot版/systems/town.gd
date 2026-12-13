extends "res://systems/page.gd"
## 云桥镇与八间屋子共用野外移动控制。街道在河的两岸，只有桥心相连。
const HOSTS=[-1,2,-1,-1,3,4,5,6,-1]
const INDOOR=[Vector2(226,251),Vector2(390,216),Vector2(395,221),Vector2(300,235),Vector2(477,248)]
var room: int:
 get: return x.story.room
var land:
 get: return g.modules.land
var sites={}
var nearest=""
var update_at=0.0
var fade=0.0

func project(point):
 var best=INF
 var res=point
 if room<0: return res
 for q in d.walkAreas8[room]:
  var p=point.clamp(Vector2(q[0],q[1]),Vector2(q[2],q[3]))
  var length=p.distance_squared_to(point)
  if length<best:
   best=length
   res=p
 return res

func clear_segment(a,b):
 var steps=ceili(a.distance_to(b)/4)
 for i in range(1,steps):
  var p=a.lerp(b,float(i)/steps)
  if project(p).distance_to(p)>0.2: return false
 return true

func route(a,b):
 b=project(b)
 if clear_segment(a,b): return [b]
 var portals=[b]
 var rects=d.walkAreas8[room]
 for i in range(rects.size()):
  var q=rects[i]
  for j in range(i):
   var other=rects[j]
   var lo=Vector2(max(q[0],other[0]),max(q[1],other[1]))
   var hi=Vector2(min(q[2],other[2]),min(q[3],other[3]))
   if lo.x<=hi.x and lo.y<=hi.y: portals.append((hi+lo)*0.5)
 var queue=[[a]]
 while queue:
  var chain=queue.pop_front()
  for pt in portals.duplicate():
   if not clear_segment(chain[-1],pt): continue
   if pt==b: return chain.slice(1)+[b]
   queue.append(chain+[pt])
   portals.erase(pt)
 return []

func add(id,pt,title):
 sites[id]={"at":pt,"title":title,"id":id,"h":32}

func actor(who,a,b,title,h,period=10.0):
 var id="npc"+str(who)
 var phase=elapsed*TAU/period+who
 add(id,a.lerp(b,(1.0-cos(phase))*0.5),title)
 sites[id].merge({"who":who,"h":h,"moving":a!=b,"dir":2 if (b.x-a.x)*sin(phase)>0 else 6},true)

func populate():
 sites.clear()
 if room<0: return
 if room==0:
  for q in d.doors8:
   add("door"+str(q[2]),Vector2(q[0],q[1]),d.places8[q[2]].get_slice(" · ",0))
  add("out",Vector2(771,966),"出城")
  if land.weather()==4 and not x.story.mist: add("mist",Vector2(771,630),"桥下微光")
  if s.clock<300 or s.clock>=1140:
   actor(3,Vector2(632,405),Vector2(921,405),"顾伯 · 夜巡",89,22)
  elif s.clock>=990:
   actor(7,Vector2(663,440),Vector2(420,520),"阿满 · 归家",58,11)
   actor(5,Vector2(477,902),Vector2(360,860),"阿锦 · 收摊",77,15)
   actor(1,Vector2(1116,355),Vector2(890,399),"林月棠",82,13)
  else:
   actor(7,Vector2(344,440),Vector2(663,440),"阿满",58,9)
   actor(5,Vector2(335,905),Vector2(477,902),"阿锦",77,17)
   actor(1,Vector2(890,399),Vector2(1116,355),"林月棠",82,13)
  actor(6,Vector2(994,899),Vector2(1177,899),"",78,17)
  actor(4,Vector2(1206,439),Vector2(1356,398),"",86)
  return
 add("back",Vector2(385,411 if room==2 else 408),["","回到街上","下楼","回廊","出门"][min(room,4)])
 match room:
  1: add("door2",Vector2(678,250),"上二楼")
  2: add("door3",Vector2(390,202),"听雨客房")
  3: add("sleep",Vector2(189,252),"歇息换时辰")
  8:
   if not x.story.box and land.pos().distance_to(Vector2(151,288))<175: add("box",Vector2(151,288),"旧木匣")
  5: add("forge",Vector2(518,243),"锻造")
  7: add("brew",Vector2(603,247),"炼药")
 var who=HOSTS[room]
 if who>0: actor(who,INDOOR[who-2],INDOOR[who-2],g.CAST[who],96)

func enter(place=0,spawn=null):
 g.resume_field()
 var prev=room
 x.story.room=place
 if room>=0:
  if spawn==null: spawn=Vector2(384,354) if room>0 else Vector2(767,799)
  land.set_pos(project(spawn))
  g.heading=0
 if room<0 and g.map_id!=s.area: g.prepare()
 nearest=""
 fade=0.3 if prev==0 and room>0 else 0
 land.clear_view()
 populate()
 save()

func up():
 if room<0: return
 var q=null
 for a in d.doors8:
  if a[2]==room: q=Vector2(a[0],a[1]+40)
 if room==2: q=Vector2(592,260)
 if room==3: q=Vector2(383,278)
 enter(d.parent8[room],q)

func find(id):
 populate()
 if not sites.has(id): return say("此刻未见踪影，点击时辰候时")
 update_at=elapsed+0.38
 land.pursue(project(sites[id].at),id)

func follow():
 if s.phase in [1,3,6] and room>0 and room!=(4 if s.phase==6 else 1): return find("back")
 g.track()

func tap(p):
 var best=46.0
 var tag=""
 for o in sites.values():
  var dist=min(o.at.distance_to(p),(o.at-Vector2(0,o.h*0.72)).distance_to(p))
  if dist<best:
   best=dist
   tag=o.id
 if tag: return find(tag)
 if project(p).distance_to(p)>105: return say("点选石路或金色地名自动寻路")
 land.pursue(project(p))

func activate(id):
 if room<0 or not sites.has(id) or g.screen!="field": return
 var o=sites[id]
 if land.pos().distance_to(project(o.at))>78: return find(id)
 land.stop()
 if id.begins_with("door"): return enter(int(id.substr(4)))
 if o.has("who"): return g.modules.drama.speak(o.who)
 match id:
  "back","out": up()
  "sleep": open("village","wait")
  "box":
   x.story.box=true
   g.modules.drama.reward("织机下的旧信","在匣底找到半张河灯图样，落款是母亲的名字。",45,30)
  "mist":
   x.story.mist=true
   g.modules.drama.reward("雾中拾珠","桥下的水珠凝成星砂，掌心还留着凉意。",20,55)
  "forge","brew": open("shop",2 if id=="forge" else 4)

func interact():
 if nearest!="": activate(nearest)
 else: say("走近街坊或金色地名再按空格")

func tick(dt):
 fade=max(0,fade-dt)
 populate()
 nearest=""
 var best=80.0
 for o in sites.values():
  var dist=o.at.distance_to(land.pos())
  if dist<best:
   nearest=o.id
   best=dist
 var goal=sites.get(land.goal)
 if goal!=null:
  if project(goal.at).distance_to(land.pos())<(49 if goal.has("who") else 16): return activate(goal.id)
  if goal.get("moving",false) and elapsed>update_at: find(land.goal)

func river():
 for q in [[0,680],[895,641]]:
  for n in range(0,99,3):
   var shift=2*sin(n*0.43+elapsed*3.2)+1.5*sin(n*0.27-elapsed*2.2)
   crop("bridge",Rect2(q[0],540+n,q[1],3),Rect2(land.view(Vector2(q[0]+shift,540+n)),Vector2(q[1],3.4)*land.zoom))
 for i in range(44):
  var h=fmod(i*173+elapsed*21,1536)
  if h>660 and h<900: continue
  var p=land.view(Vector2(h,551+i*67%79))
  g.draw_line(p,p+Vector2(4+sin(elapsed*4+i)*3,0),Color("fff9cda8"),1.4)

func workshop():
 var steel=room==5
 var at=Vector2(204,136) if steel else Vector2(578,87)
 var glow=Color("ff9225") if steel else Color("8effdd")
 for i in range(16):
  g.draw_circle(land.view(at),i*(7+sin(elapsed*14)),Color(glow,0.025))
 for i in range(25):
  var t=fmod(i*0.173+elapsed*(0.4+i%5*0.12),1)
  g.draw_circle(land.view(at+Vector2(sin(t*6+i)*28,-78*t)),1.7,Color(glow.lightened(0.6),1.0-t))
 if steel:
  g.draw_set_transform(land.view(Vector2(485,74)),-0.85+0.75*sin(elapsed*5),Vector2.ONE*land.zoom)
  g.draw_rect(Rect2(-56,-4,58,8),Color("774024"))
  g.draw_rect(Rect2(-62,-12,16,24),Color("37404c"))
  g.draw_set_transform(Vector2.ZERO)

func draw():
 if sites.is_empty(): populate()
 if room==0:
  g.draw_texture_rect(g.picture("bridge"),Rect2(land.view(Vector2.ZERO),Vector2(1536,1024)*land.zoom),false)
  river()
 else:
  var tile=d.inn8[room]
  crop(tile[0],Rect2(tile[1]*768+2,tile[2]*512+2,764,508),Rect2(land.view(Vector2.ZERO),Vector2(768,512)*land.zoom))
  if room in [5,7]: workshop()
 land.draw_path()
 var ppl=sites.values().filter(func(o):return o.has("who"))
 ppl.append({"at":land.pos(),"who":-1})
 ppl.sort_custom(func(a,b):return a.at.y<b.at.y)
 for o in ppl:
  if o.who<0:
   land.walker(s.lead,land.view(o.at),(89 if room==0 else 103)*land.zoom,g.heading,g.walking,true)
  else:
   var h=[0,1,1,2,0,3,1,0][o.who]
   land.walker(h,land.view(o.at),o.h*land.zoom,o.dir if o.moving else 4,o.moving)
 for o in sites.values():
  if o.title=="" or land.view(o.at).y<0 or land.view(o.at).y>825: continue
  var at=land.view(o.at-Vector2(0,o.h+15))
  var rgb=Color("afffee") if o.has("who") else GOLD
  var size=14 if room==0 else 26
  var r=land.tag(o.title,at,rgb,size)
  g.hit(r.grow(4),find.bind(o.id))
 if not room: land.climate()
 var cloud=g.modules.cloud
 cloud.gradient("town-top",Rect2(0,0,1280,129),[Color("02191fb5"),Color("02191f00")],1)
 cloud.gradient("town-bottom",Rect2(0,591,1280,129),[Color("00171b00"),Color("00171bd8")],1)
 choice("百事",17,17,69,open.bind("hub"),false,39,16)
 choice(land.time_label(),363 if room==0 else 311,17,174,open.bind("village","wait"),false,39,16)
 center(d.places8[room],649,47,414,28,GOLD)
 choice("行记 N",1176,17,87,g.open_page.bind(5))
 choice("操作手册" if not room else "返回上一层",416,663,119,open.bind("manual") if room==0 else up)
 choice("街巷图",544,663,92,open.bind("village","map"))
 choice("商铺速览",645,663,102,open.bind("shop"))
 choice("出城探索",755,663,104,enter.bind(-1))
 if nearest!="" and sites.has(nearest):
  var title=sites[nearest].title
  choice((title if title else "交谈")+" · 空格",555,598,170,interact,true)
 if fade>0: g.draw_rect(VIEW,Color(0.05,0.07,0.09,fade*1.7))
