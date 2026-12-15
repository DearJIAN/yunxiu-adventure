extends "res://systems/page.gd"
## 两条街与十二处室内共用野外移动。桥心、码头和室内台阶各有独立通行边界。
const HOSTS=[-1,2,-1,-1,3,4,5,6,-1]
const INDOOR=[Vector2(226,251),Vector2(390,216),Vector2(395,221),Vector2(300,235),Vector2(477,248)]
var room: int:
 get: return x.story.room
var land:
 get: return g.modules.land
var river:
 get: return g.modules.river
var art:
 get: return g.modules.street_art
var sites={}
var nearest=""
var update_at=0.0
var fade=0.0
var scenic=false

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
 if who==1 and s.lead==1: return
 var id="npc"+str(who)
 var phase=s.clock*TAU/(2.0*period)+who
 add(id,a.lerp(b,(1.0-cos(phase))*0.5),title)
 sites[id].stride=sites[id].at.distance_to(a)/maxf(h*0.8,1)
 sites[id].merge({"who":who,"h":h,"moving":a!=b,"dir":2 if (b.x-a.x)*sin(phase)>0 else 6},true)

func populate():
 sites.clear()
 if room<0: return
 g.modules.playhouse.places()
 if room==17: return
 if room>=14: return g.modules.trail30.places()
 if room==0 and g.modules.echoes.together() and (s.done.has("sat32") or s.done.has("left32")) and not s.done.has("reply32"): add("bridge32",Vector2(771,590),"月棠 · 桥头")
 if room==13: add("mount30",Vector2(475,239),"上山 · 竹径")
 if room==9 and s.done.has("out30"): add("return30",Vector2(1370,554),"水洞近路")
 river.arrange()
 if room==river.QUAY: return
 if room==0:
  for q in d.doors8: river.door(q)
  add("out",Vector2(771,966),"出城")
  add("postroad",Vector2(1380,895),"旧驿道  ›")
  if x.travel.letter and not x.travel.replied: add("homeletter",Vector2(825,799),"替阿栎捎信")
  if land.weather()==4 and not x.story.mist: add("mist",Vector2(771,630),"桥下微光")
  if river.period==3:
   actor(3,Vector2(632,405),Vector2(921,405),"顾伯 · 夜巡",89,22)
  elif river.wet:
   actor(7,Vector2(548,351),Vector2(548,351),"阿满",60)
   actor(1,Vector2(1084,428),Vector2(1150,424),"林月棠",82,12)
  elif s.clock>=990:
   actor(7,Vector2(674,412),Vector2(568,450),"阿满 · 归家",58,11)
   actor(5,Vector2(447,902),Vector2(336,892),"阿锦 · 收摊",77,15)
   actor(1,Vector2(1153,355),Vector2(1020,387),"林月棠",82,13)
  else:
   actor(7,Vector2(285,390),Vector2(406,448),"阿满",58,9)
   actor(5,Vector2(335,905),Vector2(477,902),"阿锦",77,17)
   actor(1,Vector2(1003,382),Vector2(1150,346),"林月棠",82,13)
  if river.period!=3 and not river.wet:
   actor(6,Vector2(994,899),Vector2(1130,899),"",78,17)
   actor(4,Vector2(1187,439),Vector2(1299,415),"",86)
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
 if room>8: return
 var who=HOSTS[room]
 if who>0: actor(who,INDOOR[who-2],INDOOR[who-2],g.CAST[who],96)

func toggle_scenic():
 scenic=not scenic
 g.zones.clear()
 if scenic: say("赏景中　·　再按 F3 或 Esc 恢复地名")
 else: g.timer=0

func enter(place=0,spawn=null):
 g.modules.travel.detach()
 scenic=false
 g.resume_field()
 var prev=room
 x.story.room=place
 if room>=0:
  if spawn==null and room==river.QUAY: spawn=Vector2(226,512)
  if spawn==null: spawn=Vector2(384,354) if room>0 else Vector2(767,799)
  land.set_pos(project(spawn))
  g.heading=0
 if room<0 and g.map_id!=s.area: g.prepare()
 nearest=""
 fade=0.28 if prev>=0 and room>=0 and prev!=room else 0
 land.clear_view()
 populate()
 save()

func up():
 if room<0: return
 var q=null
 if room==river.QUAY: q=Vector2(1330,435)
 for a in d.doors8+river.EAST:
  if a[2]==room: q=Vector2(a[0],a[1]+40)
 if room==2: q=Vector2(592,260)
 if room==3: q=Vector2(383,278)
 enter(d.parent8[room],q)

func find(id):
 populate()
 if not sites.has(id): return say("此刻未见踪影，点击时辰候时")
 update_at=elapsed+0.38
 var item=sites[id]
 var dest=project(item.at)
 if id!="float" and (item.has("face") or item.has("who") or item.has("companion") or item.has("prop")):
  var dx=59 if land.pos().x>=dest.x or id=="food" else -59
  var next=project(dest+Vector2(dx,19))
  if next.distance_to(dest)<45: next=project(dest+Vector2(-dx,19))
  if next.distance_to(dest)<75: dest=next
 land.pursue(dest,id)

func follow():
 if room==river.QUAY: return find("west")
 if s.phase in [1,3,6] and room>0 and room!=(4 if s.phase==6 else 1): return find("back")
 g.track()

func tap(p):
 if sites.has("float") and p.distance_to(art.wish_point(room==river.QUAY))<38: return find("float")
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
 var dir=o.at-land.pos()
 if dir.length()>8: g.heading=posmod(roundi(atan2(dir.x,-dir.y)*4/PI),8)
 if id!="back" and not river.trading(room): return river.visit(room)
 if id.begins_with("door"): return river.visit(int(id.substr(4)))
 if id.ends_with("34"): return g.modules.playhouse.act(id)
 if id=="bridge32": return g.modules.echoes.bridge()
 if id.ends_with("30"): return g.modules.trail30.act(id)
 if id=="postroad": return g.modules.travel.go("road")
 if id=="homeletter": return g.modules.travel.deliver()
 if id=="east": return enter(river.QUAY)
 if id=="west": return up()
 if o.has("event"): return open("neighbors",id)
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
 if goal==null and land.goal!="":
  land.stop()
  say("街坊已换地方，去街巷图看看。")
 if goal!=null:
  if project(goal.at).distance_to(land.pos())<(49 if goal.has("who") else 16): return activate(goal.id)
  if goal.get("moving",false) and elapsed>update_at: find(land.goal)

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

# 优先保住人物和门的位置。人名落在画上，路牌才有底色，密集时就近错开。
func tags():
 var busy=[Rect2(0,0,1280,61),Rect2(317,652,659,68)]
 var standing=land.view(land.pos())
 var h=75 if river.outdoors else 160
 busy.append(Rect2(standing-Vector2(h*0.26,h),Vector2(h*0.52,h)))
 if nearest in sites: busy.append(Rect2(521,591,238,54))
 for o in sites.values():
  if not o.has("face") and not o.has("who"): continue
  var height=land.zoom*o.h
  busy.append(Rect2(land.view(o.at)-Vector2(height*0.3,height),Vector2(0.6*height,height*0.89)))
 for o in sites.values():
  var base=land.view(o.at)
  if o.title=="" or base.y<0 or base.y>820: continue
  var human=o.has("face") or o.has("who") or o.has("companion")
  var above=o.h+(24 if river.outdoors else 16)
  if o.has("companion"): above=110
  if o.get("umbrella",false) or (o.get("moving",false) and river.wet and river.outdoors): above+=11
  var at=land.view(o.at-Vector2(0,above))
  var size=16 if river.outdoors else 19
  var half=g.font.get_string_size(o.title,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*0.5+(9 if human else 19)
  var bounds=Rect2()
  var best=INF
  var center_at=at
  for delta in [Vector2.ZERO,Vector2(0,-34),Vector2(0,-69),Vector2(-half-20,0),Vector2(half+20,0),Vector2(0,34),Vector2(-half-23,-36),Vector2(half+23,-36),Vector2(-half-23,36),Vector2(half+23,36)]:
   var point=(at+delta).clamp(Vector2(half+10,81),Vector2(1270-half,684))
   var rect=Rect2(point-Vector2(half,16),Vector2(2*half,32))
   var weight=point.distance_to(at)
   for other in busy:
    if rect.intersects(other): weight+=rect.intersection(other).get_area()
   if weight<best:
    best=weight
    center_at=point
    bounds=rect
   if best<0.01: break
  if not human and base.y>744 and center_at.y>=680: continue
  var color=Color("daffef") if human else GOLD
  if o.id.begins_with("door") and not river.trading(int(o.id.substr(4))): color=Color("d3d0be")
  if o.id==nearest or o.id==land.goal or bounds.has_point(mouse): color=Color("fff193")
  if center_at.distance_to(at)>36:
   var end=at if not human else base-Vector2(0,land.zoom*o.h)
   g.draw_line(center_at,end,Color("081a1e98"),3,true)
   g.draw_line(center_at,end,Color(color,0.86),1,true)
  if human:
   var top=Vector2(center_at.x-half,center_at.y+size*0.32)
   g.draw_string_outline(g.font,top,o.title,HORIZONTAL_ALIGNMENT_CENTER,2*half,size,5,Color("0e2827f4"))
   center(o.title,top.x,top.y,2*half,size,color)
  else: land.tag(o.title,center_at,color,size)
  busy.append(bounds.grow(2))
  g.hit(bounds,find.bind(o.id))

func draw(interactive=true):
 if sites.is_empty(): populate()
 if room in [1,7,17]: g.modules.playhouse.paint()
 elif room>=14: g.modules.trail30.scenery()
 elif river.outdoors:
  var street=art.street(room==river.QUAY,river.period,river.wet)
  g.draw_texture_rect(g.picture(street),Rect2(land.view(Vector2.ZERO),Vector2(1536,1024)*land.zoom),false)
  art.water(room==river.QUAY)
 else:
  var tile=d.inn8[room]
  crop(tile[0],Rect2(tile[1]*768+2,tile[2]*512+2,764,508),Rect2(land.view(Vector2.ZERO),Vector2(768,512)*land.zoom))
  if room in [5,7] and not g.prefs[3]: workshop()
 if river.outdoors:
  land.climate()
  art.light_street(room==river.QUAY)
  if room==0 and s.done.has("crossed32"):
   for n in range(2+int(s.quay.search>=6)+int(s.quay.bell in [4,5])):
    var light=land.view(Vector2(541+n*36,585+8*cos(n*2+elapsed)))
    art.lamp(light,32,20)
    art.prop(2,light,29)
 elif room<14: art.inside(room)
 if interactive and not scenic: land.draw_path()
 art.occupants(sites)
 if room==17: g.modules.playhouse.audience()
 if not interactive or scenic: return
 var cloud=g.modules.cloud
 cloud.gradient("town-top",Rect2(0,0,1280,128),[Color("02191fc7"),Color("02191f00")],1)
 cloud.gradient("town-bottom",Rect2(0,600,1280,120),[Color("00171b00"),Color("00171be0")],1)
 tags()
 choice("百事 O",17,17,85,open.bind("hub"),false,39,16)
 choice(land.time_label(),113,17,194,open.bind("village","wait"),false,39,16)
 center(d.places8[room],420,47,440,28,GOLD)
 choice("赏景 F3",1071,17,93,toggle_scenic,false,39,16)
 choice("行记 N",1176,17,87,open.bind("chapters","log"))
 if room==17:
  choice("回东埠",430,663,124,find.bind("back34"))
  choice("候时 Tab",578,663,130,open.bind("village","wait"))
  choice("登台",734,663,124,find.bind("show34"))
  if nearest in sites: choice(sites[nearest].title+" · 空格",527,598,226,interact,true)
  return
 if room>=14:
  choice("原路返回",363,663,124,find.bind("down30"))
  choice("东埠街图 M",498,663,130,open.bind("village","map"))
  choice("候时 Tab",638,663,113,open.bind("village","wait"))
  choice(["往荒祠","往水洞","沿天光回镇"][room-14],762,663,151,find.bind("out30" if room==16 else "up30"))
  if nearest in sites: choice(sites[nearest].title+" · 空格",527,598,226,interact,true)
  return
 choice("操作手册" if not room else ("回长街" if room==river.QUAY else "返回上一层"),369,663,119,open.bind("manual") if room==0 else up)
 choice("街巷图 M",497,663,108,open.bind("village","map"))
 choice("商铺 C",614,663,88,open.bind("shop"))
 choice("候时 Tab",711,663,108,open.bind("village","wait"))
 choice("出城",828,663,83,enter.bind(-1))
 choice("天下图 4",921,663,115,open.bind("worldmap"))
 if nearest!="" and sites.has(nearest):
  var title=sites[nearest].title
  choice((title if title else "交谈")+" · 空格",527,598,226,interact,true)
 if fade>0: g.draw_rect(VIEW,Color(0.05,0.07,0.09,fade*1.7))
