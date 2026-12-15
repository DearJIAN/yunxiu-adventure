extends "res://systems/page.gd"

const CANVAS=Vector2(1280,720)
const TILE=Vector2(1536,1024)
const HOURS=["清晨","正午","黄昏","夜晚"]
const HEIGHT=[84,80,80,80,57,49,66,102,44,73,54,48,54,49,40,48,44,60,50,34,36,64,59,64,85]
const DIRECTIONS=[Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]
var camera=Vector2.ZERO
var zoom=1.44
var room: int:
 get: return x.story.room
var path=[]
var goal=""
var last_seen=Vector2.INF
var face_time=0.0
var trail=[]
var running=false

# Retain actual footsteps through bends, never extrapolate through scenery.
func trace_step(a,b,fast):
 running=fast
 face_time+=a.distance_to(b)/(22.0 if fast else 18.0)
 if room>=0: return
 if trail.is_empty() or trail[-1].distance_to(a)>40:
  trail=[a]
 if trail[-1].distance_to(b)>=4: trail.append(b)
 if trail.size()>60: trail.pop_front()

func followers(visible):
 if trail.size()<2 or s.party.size()<2: return
 var behind=s.party.filter(func(id):return id!=s.lead and s.hp[id]>0)
 var distance=0.0
 var next=76.0 if x.house.follows<0 else 110.0
 var occupied=[pos()]
 for i in range(trail.size()-1,0,-1):
  if not behind: break
  var delta=trail[i]-trail[i-1]
  distance+=delta.length()
  if distance<next: continue
  var at=trail[i-1]
  if occupied.any(func(p):return p.distance_to(at)<45): continue
  var dir=posmod(roundi(atan2(delta.x,-delta.y)*4/PI),8)
  if not g.walking:
   var look=occupied[-1]-at
   dir=posmod(roundi(atan2(look.x,-look.y)*4/PI),8)
  visible.append({"type":0,"friend35":behind.pop_front(),"dir":dir,"x":at.x,"y":at.y})
  occupied.append(at)
  next=distance+72

var last_step=0.0
var safe_time=1.4
var nodes=AStar2D.new()
var marks={}
var footsteps=[]
var autosave=0.0
var radar_size=1
var visible_points=[]
var snap_next=true

func pos():
 if room>=0: return g.xy(x.story.pos)
 return g.pos()

func set_pos(p):
 if room>=0: x.story.pos={"x":p.x,"y":p.y}
 else: s.pos=[p.x,p.y]

func weather_at(minute,day):
 if g.laboratory: return x.workshop.sky
 if room<0 and s.area==5 and not g.modules.travel.active(): return 2
 return [0,1,0,4,3,0,2,1][(int(minute/180)+6+day)%8]

func weather():
 return weather_at(s.clock,x.story.day)

func next_rain():
 for i in range(int(s.clock/180)+1,16):
  var n=i*180
  if weather_at(n%1440,x.story.day+i/8) in [1,3]: return n
 return -1

func time_label():
 var n=int(s.clock)
 var hour=HOURS[g.modules.river.period]
 if n<300 or n>=1380: hour="深夜"
 elif n>=480 and n<660: hour="上午"
 elif n>=780 and n<990: hour="午后"
 return "%s %02d:%02d · %s"%[hour,n/60,n%60,d.skies8[weather()]]

func take_break(i):
 return wait_until([390,720,1050,1230][i])

func wait_until(n):
 if n<0: return
 if n<=s.clock or n>=1440: x.story.day+=1
 s.clock=n%1440
 x.workshop.hour=s.clock
 if room<0 or room==3: g.rest()
 g.resume_field()
 stop()
 g.modules.town.nearest=""
 g.modules.town.populate()
 say("已到"+time_label())
 save()

func stop():
 path.clear()
 goal=""
 g.walking=false
 g.target=Vector2.INF

func clear_view():
 g.modules.direction.facing=-1
 stop()
 g.near={}
 safe_time=1.6
 last_seen=Vector2.INF
 snap_next=true
 footsteps.clear()
 trail.clear()
 running=false
 camera_follow(0)

func camera_follow(dt):
 var extent=TILE if room<0 or room>=14 or g.modules.river.outdoors else TILE*0.5
 zoom=1.44 if room<0 else 1280.0/extent.x
 var visible=CANVAS/zoom
 var aim=(pos()-visible*Vector2(0.5,0.59 if room<0 else 0.56)).clamp(Vector2.ZERO,(extent-visible).max(Vector2.ZERO))
 camera=aim if snap_next else camera.lerp(aim,1.0-exp(-12*dt))
 snap_next=false

func view(p):
 return (p-camera)*zoom

func add_edge(a,b,r):
 for p in [a,b]:
  if not marks.has(p):
   marks[p]=marks.size()
   nodes.add_point(marks[p],p)
 if a!=b and not nodes.are_points_connected(marks[a],marks[b]): nodes.connect_points(marks[a],marks[b])
 g.roads.append([a,b,r])

func prepare():
 var area=d.maps[s.area]
 nodes.clear()
 marks.clear()
 g.roads=[]
 g.objects=[]
 for edge in area.lines: add_edge(g.xy(edge.a),g.xy(edge.b),edge.r)
 var open_seal=g.count_done(s.area,13)==2
 if area.has("secret") and open_seal:
  var parts=area.secret.split(" ")
  var prior=Vector2.ZERO
  for j in range(1,parts.size()):
   var numbers=parts[j].split(",")
   var at=Vector2(float(numbers[0]),float(numbers[1]))
   if j>1: add_edge(prior,at,int(parts[0]))
   prior=at
 for o in area.things:
  var obj=o.duplicate()
  obj.key="%d:%d"%[s.area,o.id]
  if o.type in [4,5,6,7]:
   obj.home=confine(g.xy(o))
   obj.x=obj.home.x
   obj.y=obj.home.y
   obj.facing=Vector2.UP
   obj.chasing=false
   if s.done.has(obj.key) and o.type!=7 and not x.world[s.area].respawn.has(str(o.id)):
    x.world[s.area].respawn[str(o.id)]=s.time+75
  g.objects.append(obj)
 for site in d.matSites[s.area]:
  var o=site.duplicate()
  o.key="grass%d:%d"%[s.area,o.index%4]
  g.objects.append(o)
 if s.area==0:
  var p=g.modules.river.GATHERER
  g.objects.append({"type":24,"key":"picker29","x":p.x,"y":p.y})
 g.objects.append({"type":10,"key":"exit","x":area.end[0],"y":area.end[1]})
 if s.area>0: g.objects.append({"type":12,"key":"return","x":area.start[0],"y":929 if s.area<3 else area.start[1]+41})
 if not open_seal and area.has("door"):
  var door=area.door.duplicate()
  door.key="door"
  g.objects.append(door)
 for obj in d.lairs11+d.homes21[s.area]:
  var o=obj.duplicate()
  if o.type==22 and d.familiars[o.index][1]!=s.area: continue
  o.key="wild%d:%d"%[o.type,o.index]
  g.objects.append(o)
 if g.laboratory:
  for j in range(x.workshop.placed.size()):
   var o=x.workshop.placed[j].duplicate()
   if o.area==s.area:
    o.key="lab:%d"%j
    o.id=-5000-j
    o.facing=Vector2.UP
    o.chasing=false
    o.lab=j
    o.n=o.level
    g.objects.append(o)
 clear_view()
 if room<0 and not g.modules.travel.active():
  if not g.walkable(g.pos()): set_pos(confine(g.pos()))
  reveal()

func available(o):
 var kind=o.type
 if o.has("lab"): return true
 if kind==24: return s.quay.search==3 and not g.practicing
 if kind==22: return g.gate("house") and not x.house.pets[o.index].caught
 if kind==23: return g.gate("album")
 if kind in [19,20]: return max(s.done.get(o.key,0),x.life.timers[o.index])<=s.time
 if kind==15 and g.count_done(s.area,13)<2: return false
 if kind==16 and not o.id in x.world[s.area].found: return false
 if kind in [4,5,6] and s.done.has(o.key): return x.world[s.area].respawn.get(str(o.id),INF)<=s.time
 return not s.done.has(o.key)

func closest(p):
 var best=INF
 var point=p
 var line=null
 for e in g.roads:
  var q=Geometry2D.get_closest_point_to_segment(p,e[0],e[1])
  var distance=q.distance_to(p)-e[2]
  if distance<best:
   best=distance
   point=q
   line=e
 return [point,line]

func confine(p):
 var pair=closest(p)
 return pair[0].move_toward(p,maxf(0,pair[1][2]-1))

func clear_path(a,b):
 var n=ceili(a.distance_to(b)/4)
 for j in range(1,n):
  if not g.walkable(a.lerp(b,float(j)/n)): return false
 return true

func route(a,b):
 var dest=confine(b)
 if clear_path(a,dest): return [dest]
 var src=closest(a)
 var end=closest(dest)
 var route_ids=[]
 for p in [src,end]:
  var index=nodes.get_available_point_id()
  nodes.add_point(index,p[0])
  for point in p[1].slice(0,2): nodes.connect_points(index,marks[point])
  route_ids.append(index)
 var raw=Array(nodes.get_point_path(route_ids[0],route_ids[1]))
 for index in route_ids: nodes.remove_point(index)
 if not raw: return []
 raw.append(dest)
 var result=[]
 var start=a
 while not raw.is_empty():
  var j=min(7,raw.size()-1)
  while j>0 and not clear_path(start,raw[j]): j-=1
  start=raw[j]
  result.append(start)
  raw=raw.slice(j+1)
 return result

func reveal(radius=132):
 var at=pos()
 if radius==132 and last_seen.distance_to(at)<13: return
 last_seen=at
 var world=x.world[s.area]
 var samples=d.maps[s.area].samples
 var allowed=g.count_done(s.area,13)==2
 var before=world.seen.size()
 for j in range(samples.size()):
  var point=samples[j]
  if point.hidden and not allowed: continue
  if at.distance_to(g.xy(point))<radius and not j in world.seen: world.seen.append(j)
 if before<samples.size() and world.seen.size()==samples.size():
  s.dust+=40
  say("踏遍"+d.names[s.area]+"　星砂 +40")
 for o in g.objects:
  if o.type==16 and not o.id in world.found and at.distance_to(g.xy(o))<106 and clear_path(at,g.xy(o)):
   world.found.append(o.id)
   say("发现隐秘宝箱")

func pursue(dest,tag=""):
 g.modules.travel.detach()
 if tag=="picker29": dest=confine(dest+Vector2(-59,-5))
 path=g.modules.town.route(pos(),dest) if room>=0 else route(pos(),dest)
 goal=tag
 if not path:
  goal=""
  say("这里没有相通的道路")
 return path.size()>0

func tap(pixel):
 if g.modules.travel.active(): return g.modules.travel.tap(pixel)
 var p=camera+pixel/zoom
 if room>=0: return g.modules.town.tap(p)
 if p.distance_to(g.plot_point())<48: return pursue(g.plot_point(),"plot")
 var chosen={}
 var best=40
 for o in g.objects:
  if not available(o): continue
  var at=g.xy(o)
  var dist=min(p.distance_to(at),p.distance_to(at-Vector2(0,HEIGHT[o.type]*0.6)))
  if dist<best:
   chosen=o
   best=dist
 if chosen: return pursue(g.xy(chosen),chosen.key)
 if p.distance_to(confine(p))>94: return say("点选石路或路旁标记前往")
 return pursue(p)

func follow():
 if path:
  stop()
  return
 if g.practicing: return g.modules.guide.next_step()
 if room>=0: return g.modules.town.follow()
 if g.plot_point().is_finite(): return pursue(g.plot_point(),"plot")
 var kinds=[19] if s.phase==2 and s.area==0 else ([10] if can_pass() else [9,13,15,7,10])
 for k in kinds:
  for o in g.objects:
   if o.type==k and available(o): return pursue(g.xy(o),o.key)
 say("可按 N 查阅行记")

func on_arrival(tag):
 if room>=0: return g.modules.town.activate(tag)
 if tag=="plot" and pos().distance_to(g.plot_point())<110: return g.talk()
 for o in g.objects:
  if o.key==tag and available(o):
   if pos().distance_to(g.xy(o))>85: return pursue(g.xy(o),tag)
   g.near=o
   return g.interact(true)

func tick(dt):
 s.time+=dt
 s.clock+=dt*(x.workshop.rate if g.laboratory else 2.0)
 if s.clock>=1440:
  s.clock-=1440
  x.story.day+=1
 x.workshop.hour=int(s.clock)
 s.incense=max(0.0,s.incense-dt)
 safe_time=max(0.0,safe_time-dt)
 autosave+=dt
 if autosave>12 and not g.practicing:
  save()
  autosave=0
 var right=Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)
 var left=Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
 var down=Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)
 var up=Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
 var dir=Vector2(int(right)-int(left),int(down)-int(up))
 if g.modules.travel.active(): return g.modules.travel.move(dt,dir,Input.is_key_pressed(KEY_SHIFT))
 move(dt,dir,Input.is_key_pressed(KEY_SHIFT))
 if g.screen!="field": return
 camera_follow(dt)
 if room>=0:
  g.modules.town.tick(dt)
  return
 reveal()
 g.locate()
 if not g.practicing: enemies(dt)

func move(dt,dir,fast=false):
 if dir.length()>0.01: stop()
 var at=pos()
 var old=at
 var speed=(260 if fast else 177)*s.pace/100.0*g.stats(s.lead)[4]/100.0
 if room>=0: speed=(212 if g.modules.river.outdoors else 151)*(1.55 if fast else 1.0)*s.pace/100.0
 # 切场后偶有极短帧。小于一步的位移是有效移动，不能当作撞墙清空寻路。
 var planned=minf(dt,0.075)*speed
 var distance=planned
 while distance>0 and (path or dir.length()>0.01):
  var delta=min(3.0,distance)
  distance-=delta
  var next=at.move_toward(path[0],delta) if path else at+dir.normalized()*delta
  if room>=0: at=g.modules.town.project(next)
  else: at=next if g.walkable(next) else confine(next)
  if path and at.distance_to(path[0])<1.2:
   path.pop_front()
   if not path: break
 g.walking=at!=old
 if g.walking:
  var v=at-old
  g.heading=posmod(roundi(atan2(v.x,-v.y)*4/PI),8)
  set_pos(at)
  if room<0: g.modules.house.walk(v.length())
  trace_step(old,at,fast)
  if last_step<=0:
   g.modules.music.foot(0.95+sin(elapsed*3)*0.06)
   footsteps.append([at,elapsed])
   if footsteps.size()>18: footsteps.pop_front()
   last_step+=44 if fast else 36
  last_step-=v.length()
 elif path and planned>0.05: stop()
 if not path and goal!="":
  var tag=goal
  goal=""
  on_arrival(tag)

func enemies(dt):
 for o in g.objects:
  if o.type not in [4,5,6] or not available(o) or o.has("lab"): continue
  var at=g.xy(o)
  var dist=pos().distance_to(at)
  var alert=s.incense<=0 and safe_time<=0 and not (g.laboratory and s.flags.get("peace",false))
  o.chasing=alert and dist<(132 if o.chasing else 92) and pos().distance_to(o.home)<225 and clear_path(at,pos())
  if o.chasing and dist<32:
   stop()
   g.encounter(o)
   break
  var destination=pos() if o.chasing else o.home+Vector2(30*sin(elapsed*0.41+o.id),20*cos(elapsed*0.7+o.id))
  var next=at.move_toward(destination,dt*(75 if o.chasing else 26))
  if g.walkable(next):
   o.facing=at.direction_to(next)
   o.x=next.x
   o.y=next.y

func tag(t,pt,c=Color("ffe8ad"),size=17):
 var half=g.font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*0.5+14
 var center_pt=Vector2(clampf(pt.x,half+9,1271-half),clampf(pt.y,20,695))
 var v=PackedVector2Array()
 var height=clamp(size*0.84,11,24)
 for delta in [Vector2(-half-5,0),Vector2(-half,-height),Vector2(half,-height),Vector2(half+5,0),Vector2(half,height),Vector2(-half,height)]:
  v.append(center_pt+delta)
 g.draw_colored_polygon(v,Color("091c22dc"))
 v.append(v[0])
 g.draw_polyline(v,Color(c,0.7),1,true)
 center(t,center_pt.x-half,center_pt.y+size*0.32,half*2,size,c)
 return Rect2(center_pt-Vector2(half,14),Vector2(2*half,28))

# 转向只改变绘制朝向，行进和交互使用实际方向。
func walker(h,feet,side,heading,moving,lead=false,tint=Color.WHITE):
 if lead and g.screen=="field":
  var target=heading
  heading=g.modules.direction.turn(target)
  if target!=heading: moving=false
 var row_index=absi(4-heading)
 var phase=face_time if lead else (face_time+h*1.3 if room<0 else elapsed*8)
 g.draw_set_transform(feet,0,Vector2(1,0.29))
 g.draw_circle(Vector2.ZERO,side*0.3,Color("071c1d62"))
 if lead and (room<0 or not g.modules.town.scenic):
  for j in range(2):
   g.draw_arc(Vector2.ZERO,side*(0.36+j*0.05),0,TAU,44,Color("fffadc9e") if j==0 else Color("139988a6"),2,true)
 var lift=0.0
 if moving and not g.prefs[3]:
  var stride=fposmod(phase,2.0)/2.0
  lift=4*stride*(1-stride)*side*(0.053 if running else 0.026)
  feet.x+=cos(phase*PI*0.5)*side*0.013
 g.draw_set_transform(feet-Vector2(0,lift),0,Vector2(-1 if heading>4 else 1,1))
 if moving:
  if row_index==2: g.modules.motion37.sprite(h,int(phase*2)%8,Vector2.ZERO,side*0.92,tint)
  else: g.modules.motion37.stride(h,row_index,phase,side,tint)
  g.draw_set_transform(Vector2.ZERO)
  return
 g.modules.direction.idle(h,row_index,side,tint)
 g.draw_set_transform(Vector2.ZERO)

func draw_path():
 var prior=view(pos())
 for p in path:
  var end=view(p)
  g.draw_dashed_line(prior,end,Color("16352d99"),6,10,true,true)
  g.draw_dashed_line(prior,end,Color("ffe8ad"),3,10,true,true)
  prior=end
 if path: g.draw_arc(prior,13+sin(elapsed*4),0,TAU,28,Color("ffe8ad"),2,true)

# 听竹涧沿用野外时辰、天气与雨雪图集；不调用野外时钟，不影响战斗结算。
func bamboo_air(canvas=RID()):
 var w=weather()
 var minute=int(s.clock)
 var shade=Color.TRANSPARENT
 if minute<300 or minute>=1140: shade=Color("10264e6a")
 elif minute>=990: shade=Color("d9774326")
 if w==4: shade=shade.blend(Color("c6e8e934"))
 if w in [1,3]: shade=shade.blend(Color("1f42533b"))
 if canvas.is_valid(): RenderingServer.canvas_item_add_rect(canvas,VIEW,shade)
 else: g.draw_rect(VIEW,shade)
 if g.prefs[3] or w==0: return
 var t=g.clock if canvas.is_valid() else elapsed
 var rain=w in [1,3]
 var size=Vector2(27,49) if rain else (Vector2(18,18) if w==2 else Vector2(107,47))
 var cell=g.picture("weather").get_size()/4.0
 for i in range(55 if rain else 30):
  var p=Vector2(fposmod(117*i+sin(i*0.21+t)*17-t*(91 if rain else 12),1280),fposmod(59*i+t*(540 if rain else (37 if w==2 else 19)),720))
  var frame=Vector2((int(t*6)+i)%4,0 if rain else (1 if w==2 else 2))
  var source=Rect2(cell*frame,cell)
  var dest=Rect2(p-size*0.5,size)
  var tint=Color(1,1,1,0.57 if rain else 0.42)
  if canvas.is_valid(): RenderingServer.canvas_item_add_texture_rect_region(canvas,dest,g.picture("weather").get_rid(),source,tint)
  else: crop("weather",source,dest,tint)

func climate():
 if room>0 and room!=17 and not g.modules.river.outdoors: return
 var w=weather()
 var n=int(s.clock)
 if n<300 or n>=1140:
  if room<0 or room==17: g.draw_rect(VIEW,Color("10264e9d") if room==17 else Color("10264e79"))
  var at=view(pos())
  g.modules.cloud.gradient("lamp",Rect2(at-Vector2(194,172),Vector2(388,304)),[Color("ffd57f56"),Color("ffda7400")],2)
 elif n>=990: g.draw_rect(VIEW,Color("d9774329"))
 if w==4: g.draw_rect(VIEW,Color("c6e8e94a"))
 if w in [1,3]: g.draw_rect(VIEW,Color("1f425342") if room<0 else Color("1f425321"))
 if w==3 and fmod(elapsed,9.0)<0.1: g.draw_rect(VIEW,Color("feffff7a"))
 for i in range(104 if w in [1,2,3] else 34):
  var rain=w in [1,3]
  var pt=Vector2(fposmod(117*i+sin(i*0.21+elapsed)*17-elapsed*(91 if rain else 12)-camera.x*0.42,1280),fposmod(59*i+elapsed*(540 if rain else (37 if w==2 else 19))-camera.y*0.32,720))
  var fr=int(elapsed*6+i)%4
  if rain: part("weather",fr,4,4,Rect2(pt-Vector2(14,26),Vector2(28,52)),Color(1,1,1,0.75))
  elif w==2: part("weather",4+fr,4,4,Rect2(pt-Vector2.ONE*(7+i%3*3),Vector2.ONE*(14+i%3*6)),Color(1,1,1,0.9))
  elif w==4: part("weather",8+fr,4,4,Rect2(pt-Vector2(45,22),Vector2(90,44)),Color(1,1,1,0.5))
  else: part("weather",12+fr,4,4,Rect2(pt-Vector2.ONE*8,Vector2.ONE*16),Color(1,1,1,0.85))

func details():
 for a in d.flora12[s.area]:
  var p=view(g.xy(a))
  if not VIEW.grow(60).has_point(p): continue
  var frame=[0,1,2,3,2,1][int(elapsed*3+a.seed)%6]
  var side=(38+int(a.seed)%22)*zoom
  part("grass",frame+(0 if a.grass else 4),4,2,Rect2(p.x-side/2,p.y-side+6,side,side),Color(1,1,1,0.83))
 for f in footsteps:
  var age=elapsed-f[1]
  if age>1.4: continue
  g.draw_circle(view(f[0]),5,Color(0.23,0.33,0.31,0.27*(1-age/1.4)))

func herb_id(o):
 return [12,13,14,15,28,29][(s.area*2+int(o.index%4/2)+int((s.picked+1)/3))%6]

func name_of(o):
 var k=o.type
 if k in [4,5,6,7]: return d.titles[k]+"　Lv. %d"%o.n
 if k==24: return "采药人 · 方青"
 if k==10:
  if s.area==6: return "双龙祭坛"
  if s.area==2: return "天门"
  return d.names[s.area+1] if can_pass() else "山门 · 封印中"
 if k==12: return "离开秘境" if s.area==3 else "返回"+d.names[s.area-1]
 if k<12: return d.titles[k]
 if k==13: return d.runeNames[o.n]+"机关"
 if k==15: return d.sealNames[s.area-3]+"印匣"
 if k==19: return "月露草 · "+d.bagItems[herb_id(o)].name
 if k==22: return d.familiars[o.index][0]
 if k==23: return "留影 · "+d.species21[o.index][0]
 return {14:"传送阵",16:"隐秘宝箱",17:"四象秘境",18:"密道封印",20:"青晶矿"}.get(k,"调查")

func draw_obj(o):
 var k=o.type
 var p=view(g.xy(o))
 if not VIEW.grow(95).has_point(p): return
 if k==0:
  if o.has("friend35"): return walker(o.friend35,p,81*zoom,o.dir,g.walking)
  if x.house.follows>=0 and g.modules.has("house"): g.modules.house.tail(p)
  walker(s.lead,p,84*zoom,g.heading,g.walking,true)
  return
 if k==24:
  g.modules.street_art.person(9,p,85*zoom)
  tag("方青",p-Vector2(0,101*zoom),Color("b0ffee"),18)
  return
 var h=HEIGHT[k]*zoom
 var close=g.xy(o).distance_to(pos())<190
 var c=Color("9afff2") if k in [9,10,11,14,17,21,23] else Color("ffe8ad")
 var at=p-Vector2(0,h*0.5)
 if k in [19,20]:
  var frame=int(elapsed*4+o.index*1.3)%4
  var side=(58 if k==19 else 62)*zoom
  part("gather",frame+(0 if k==19 else 4),4,2,Rect2(p.x-side/2,p.y-side+7,side,side))
  h=54*zoom
  c=Color("a3fca8") if k==19 else Color("ebfff8")
 elif k in [10,12,14,17,18]:
  g.modules.cloud.gradient("portal",Rect2(p-Vector2(77,54),Vector2(154,93)),[Color("87ffecae"),Color("50babb00")],2)
  g.draw_set_transform(p,0,Vector2(1,0.32))
  g.draw_arc(Vector2.ZERO,47,0,TAU,48,c,3,true)
  g.draw_set_transform(Vector2.ZERO)
  for i in range(9):
   var v=fmod(i/9.0+elapsed*0.42,1)
   g.draw_circle(p+Vector2(sin(i*5)*36,-v*57),2,Color(c,1-v))
 elif k in [22,23]:
  if k==23:
   g.modules.album.wildlife(o.index,p)
  else: part("pets",o.index,3,2,Rect2(p.x-45,p.y-85,90,90))
 elif k==21 and s.phase==7 and s.step==3 and s.area==3:
  h=82*zoom
  var frame=0 if g.prefs[3] else [0,1,2,3,2,1][int(elapsed*4)%6]
  part("bamboo_bend",frame,4,1,Rect2(p-Vector2(h*0.64,h*0.92),Vector2(h*1.28,h)))
 elif k==21 and s.phase==4:
  walker(1,p,107,4,false)
  h=106
 else:
  var sprite=k if k<12 else (8 if k in [15,16] else 9)
  var b=d.boxes[sprite]
  var width=h*b[2]/b[3]
  var lift=sin(elapsed*2.6+p.x)*2
  if k==6: lift+=13
  if k in [8,9,11,13,15,16,21]: g.modules.cloud.gradient("light",Rect2(at-Vector2.ONE*h,Vector2.ONE*2*h),[Color("fff3a699"),Color("fff37600")],2)
  g.draw_set_transform(p,0,Vector2(-1 if o.get("facing",Vector2.ZERO).x>0 else 1,1))
  crop("sprites",Rect2(b[0],b[1],b[2],b[3]),Rect2(-width/2,-h-lift,width,h))
  g.draw_set_transform(Vector2.ZERO)
 if k==21: tag("缘 · "+g.objective(),p-Vector2(0,h+24),Color("ffe8ad"),17)
 elif k not in [8,9,11,16,19,20] or close and k in [19,20] or o==g.near:
  tag(name_of(o),p-Vector2(0,h+(12 if k not in [19,20] else 0)),Color("ffab87") if o.get("chasing",false) else c,17)

func draw(interactive=true):
 if g.modules.travel.active(): return g.modules.travel.scene(interactive)
 if room>=0:
  g.modules.town.draw(interactive)
  return
 var origin=view(Vector2.ZERO)
 pic(d.scenes[s.area],origin.x,origin.y,1536*zoom,1024*zoom)
 details()
 draw_path()
 var visible=g.objects.filter(available)
 followers(visible)
 visible.append({"type":0,"x":pos().x,"y":pos().y})
 var pt=g.plot_point()
 if pt.is_finite(): visible.append({"type":21,"x":pt.x,"y":pt.y})
 visible.sort_custom(func(a,b):return a.y<b.y)
 for obj in visible: draw_obj(obj)
 climate()
 if interactive:
  if g.laboratory: g.modules.lab.overlay()
  hud()

func can_pass():
 if g.laboratory: return true
 if s.area<2: return g.count_done(s.area,9)==2
 if s.area==2: return g.count_done(2,7)>0
 return g.count_done(s.area,15)>0 and (s.area<6 or g.count_done(6,7)>0)

func aim():
 if s.area<2: return "点亮两座灵台　%d / 2"%g.count_done(s.area,9) if not can_pass() else "前往北侧山门"
 if s.area==2: return "已通关 · 可继续探索" if can_pass() else "击败玄霄麟"
 if g.count_done(s.area,13)<2: return "启动机关　%d / 2"%g.count_done(s.area,13)
 if not g.count_done(s.area,15): return "收回"+d.sealNames[s.area-3]+"印"
 return "挑战镇守" if not can_pass() else ("前往祭坛" if s.area==6 else "前往下一境")

func hud():
 var hero=s.lead
 var v=g.stats(hero)
 var cloud=g.modules.cloud
 cloud.gradient("field-top",Rect2(0,0,1280,168),[Color("02191f80"),Color("02191f00")],1)
 cloud.gradient("field-bottom",Rect2(0,547,1280,173),[Color("00171b00"),Color("00171b74")],1)
 cloud.gradient("field-hud",Rect2(57,26,259,77),[Color("031c24fa"),Color("062532dc"),Color("031c2400")],0,[0,0.8,1])
 cloud.face(hero,Rect2(25,29,72,72))
 dark(35,90,56,17)
 center("Lv.%d"%s.level,35,104,56,13,Color("ffe8ad"))
 label(d.people[hero],105,49,22,Color("ffe8ad"))
 label("EXP %d / %d"%[s.xp,45+25*(s.level-1)],210,47,12,Color("ffe8ad"))
 for j in range(2):
  var value=[s.hp[hero],s.mp[hero]][j]
  label(["精","神"][j],104,70+j*16,14,Color("ffe8ad"))
  meter(121,59+j*16,151,8,value,v[j+2],Color("ca5036") if not j else Color("3290c6"))
  center("%d / %d"%[value,v[j+2]],122,68+j*16,150,13,Color("ebfff8"))
 g.hit(Rect2(22,20,289,87),g.open_page.bind(0))
 center(" ".join(d.names[s.area].split("")),412,55,456,32,Color("ffe8ad"))
 jade_box(Rect2(576,72,128,28),Color("e8f4f6e6"),Color("c9a45c"),14,1)
 center(time_label(),563,92,154,14,JADE_INK)
 jade_box(Rect2(24,141,182,93),Color("eef6f4e0"),Color("9db8b4"),14,1)
 label("◇  "+d.names[s.area],36,170,18,Color("8a5a1e"))
 label(aim(),37,198,14,JADE_INK)
 var kind=8 if s.area<3 else 16
 var total=d.maps[s.area].things.filter(func(o):return o.type==kind).size()
 label("探索 %d%%　%s %d/%d"%[g.exploration(s.area),"宝箱" if kind==8 else "藏匣",g.count_done(s.area,kind),total],37,221,13,Color("2e7d5b"))
 g.hit(Rect2(24,141,182,93),follow)
 choice("◇　菜单　Esc",24,667,127,g.open_page.bind(0),false,31,14)
 choice("天下图　4",161,667,115,open.bind("worldmap"),false,31,14)
 var pin=x.album23.pin
 if pin>=0 and pin<20: choice("置顶　"+d.cards23[pin][1],24,244,182,g.modules.hub.go.bind(pin),false,32,15)
 if g.laboratory: choice("测试档　F2",24,290,131,open.bind("lab"),false,33,16)

 var hint=""
 if g.pos().distance_to(g.plot_point())<110: hint=g.objective()
 elif not g.near.is_empty(): hint=name_of(g.near)
 if hint: choice(hint+"　·　空格",465,644,350,g.interact,true,40,16)
 radar()

func adjust_lens(n):
 radar_size=clampi(radar_size+n,0,3)
 s.lens=radar_size

func radar():
 var center_pt=Vector2(1166,595)
 var scale=168.0/d.zSteps[radar_size]
 g.draw_circle(center_pt,87,Color("041823ee"),true,-1,true)
 g.draw_arc(center_pt,85,0,TAU,88,Color("c9a45c"),4,true)
 g.draw_arc(center_pt,81,0,TAU,88,Color("9db8b4"),1.5,true)
 g.draw_arc(center_pt,76,0,TAU,88,Color("657e7366"),1,true)
 var samples=d.maps[s.area].samples
 for index in x.world[s.area].seen:
  if not index is int or index<0 or index>=samples.size(): continue
  var offset=(g.xy(samples[index])-pos())*scale
  if offset.length()<70: g.draw_circle(center_pt+offset,4.5,Color("83c4b866"))
 for o in g.objects:
  var offset=(g.xy(o)-pos())*scale
  if offset.length()>76 or not available(o): continue
  if o.type not in [9,10,13,15,17,24] and g.xy(o).distance_to(pos())>155: continue
  g.draw_circle(center_pt+offset,1.9,Color("ffc685") if o.type in [4,5,6,7] else Color("ebfff8"))
 g.draw_line(center_pt-Vector2(30,0),center_pt+Vector2(30,0),Color("ebfff8"),1)
 g.draw_line(center_pt-Vector2(0,31),center_pt+Vector2(0,31),Color("ebfff8"),1)
 g.draw_circle(center_pt,5,Color("ebfff8"))
 g.draw_circle(center_pt+Vector2.UP.rotated(g.heading*PI/4)*12,3,Color("ffe8ad"))
 crop("compass",Rect2(0,0,512,512),Rect2(center_pt-Vector2(143,151),Vector2(286,286)))
 center("北",1146,512,40,15,Color("ffe8ad"))
 g.hit(Rect2(1080,509,173,174),g.open_page.bind(8))
 for i in [-1,1]: spot(Vector2(1051,595-i*23),"+" if i==1 else "−",adjust_lens.bind(i),false,15)
 jade_box(Rect2(1098,677,136,24),Color("e8f4f6e6"),Color("c9a45c"),12,1)
 center("%s · %d, %d"%[["北","东北","东","东南","南","西南","西","西北"][g.heading],pos().x,pos().y],1098,695,136,13,JADE_INK)

func gate_pass(k):
 if k==12:
  if s.area==3: g.return_realm()
  else: g.visit(max(0,s.area-1))
 elif not can_pass(): return say(aim())
 elif s.area==2: return say("天门已开 · 三境可自由往来")
 elif s.area<6: g.visit(s.area+1)
 else:
  for area in range(3,7):
   if not g.count_done(area,15): return say("集齐四印后再来祭坛")
  if not s.flags.get("cleared",false):
   s.flags.cleared=true
   s.dust+=260
   for i in d.suits[19].ids:
    if not i in s.owned: s.owned.append(i)
   say("四象归位　昆仑六件　星砂 +260")
  else: say("四象秘境已通关")
  g.return_realm()
 g.rest()
 save()
