extends "res://systems/page.gd"
## 天下图只负责目的地。街巷与驿路共享原有行走帧、方向和时钟，另存落脚点，
## 不占七境、秘境锚点或云桥房间编号。没有到访丹枫关之前必须亲自走过关门。
const NAMES={"road":"旧驿道","gate":"丹枫关"}
const MARKS={
 "road":{"cloud":Vector2(78,537),"shortcut":Vector2(359,493),"ore":Vector2(805,494),"gate":Vector2(1202,503)},
 "gate":{"road":Vector2(148,473),"inn":Vector2(536,473),"courier":Vector2(754,540),"smith":Vector2(1018,473)}}
const TITLES={"road":"旧驿道","gate":"丹枫关","cloud":"云桥镇","ore":"青晶矿","shortcut":"滴水阶","courier":"驿卒阿栎","inn":"客栈","smith":"铁铺"}
const FOOTPATH={"road":Rect2(58,490,1162,102),"gate":Rect2(65,473,1115,152)}
const SCENE={"road":"travel_postroad","gate":"travel_danfeng"}
const POST=Vector2(1330,895)
var t: Dictionary:
 get: return x.travel
var land:
 get: return g.modules.land
var scenic=false
var selected=0
var started=-10.0
var nearest=""
var visiting=false

func install():
 d.initial.travel=g.modules.gate_shop.normalize({"place":"","px":0,"py":0,"visited":false,"letter":false,"replied":false})

func active():
 return t.place!=""

func valid(v):
 if v.place not in ["","road","gate"] or (v.place=="gate" and not v.visited): return false
 if v.letter and not v.visited: return false
 if v.replied and not v.letter: return false
 if v.place=="": return v.px==0 and v.py==0
 var p=Vector2(v.px,v.py)
 return FOOTPATH[v.place].grow(0.01).has_point(p)

func reset_view():
 nearest=""
 scenic=false
 visiting=false
 started=-10
 selected=0
 land.stop()

func detach():
 if not active(): return
 t.place=""
 t.px=0
 t.py=0
 reset_view()
 land.clear_view()

func location():
 if active(): return t.place
 return "cloud" if x.story.room in range(14) else ""

func can_go(id):
 return id in ["cloud","road"] or (id=="gate" and t.visited)

func go(id):
 if not can_go(id): return say("先沿旧驿道走到东边的关门")
 if id==location():
  g.resume_field()
  return
 if id=="cloud":
  g.modules.town.enter(0,POST)
  return
 if id=="road":
  var returning=location()=="gate"
  arrive("road",Vector2(1090,541) if returning else Vector2(184,549),6 if returning else 2)
 else: arrive("gate",Vector2(184,540),3)

func arrive(id,p,facing):
 g.resume_field()
 g.modules.town.scenic=false
 g.modules.town.nearest=""
 g.timer=0
 reset_view()
 land.clear_view()
 g.zones.clear()
 g.heading=facing
 started=elapsed
 t.place=id
 t.px=p.x
 t.py=p.y
 if id=="gate": t.visited=true
 g.modules.music.chime("bell29" if id=="gate" else "turn",0.93)
 save()

func sites():
 return MARKS.get(t.place,{})

func pos():
 return Vector2(t.px,t.py)

func project(p):
 var r=FOOTPATH[t.place]
 return p.clamp(r.position,r.end)

func find(id):
 if not sites().has(id): return
 g.resume_field()
 scenic=false
 visiting=false
 var p=sites()[id]
 # 走到人物侧面行礼，不占同一双脚的位置。
 if id=="courier": p+=Vector2(-66 if pos().x<p.x else 66,10)
 land.path=[p]
 land.goal=id

func tap(at):
 if visiting: return dismiss()
 if not scenic:
  for id in sites():
   var p=sites()[id]
   var h=105 if id=="courier" else (64 if id=="ore" else 38)
   if Rect2(p-Vector2(45,h),Vector2(90,h+19)).has_point(at): return find(id)
 if project(at).distance_to(at)>90: return
 land.goal=""
 land.path=[project(at)]

func move(dt,dir,fast):
 if visiting: return
 if dir.length_squared()>0: land.stop()
 var old=pos()
 var at=old
 var step=minf(dt,0.075)*(346 if fast else 225)*s.pace/100.0
 if land.path:
  at=at.move_toward(land.path[0],step)
  if at.distance_to(land.path[0])<0.5:
   at=land.path.pop_front()
 elif dir.length_squared()>0: at=project(at+dir.normalized()*step)
 g.walking=at!=old
 if g.walking:
  var delta=at-old
  g.heading=posmod(roundi(atan2(delta.x,-delta.y)*4/PI),8)
  t.px=at.x
  t.py=at.y
  land.face_time+=delta.length()/(22.0 if fast else 18.0)
  land.running=fast
  land.last_step-=delta.length()
  if land.last_step<=0:
   land.last_step=45 if fast else 38
   g.modules.music.foot(0.98+sin(elapsed*3)*0.05)
 nearest=closest()
 if not land.path and land.goal!="":
  var id=land.goal
  land.stop()
  activate(id)

func closest():
 var best=86.0
 var found=""
 for id in sites():
  var distance=sites()[id].distance_to(pos())
  if distance<best:
   found=id
   best=distance
 return found

func interact():
 if visiting: return dismiss()
 var id=closest()
 if not id: return say("走近门前或街坊身边，再按空格")
 activate(id)

func activate(id):
 if not sites().has(id) or pos().distance_to(sites()[id])>87: return
 g.heading=0
 match id:
  "gate": arrive("gate",Vector2(184,540),3)
  "cloud","road": go(id)
  "smith","inn": open("gate_shop",id)
  "ore":
   if g.modules.gate_shop.grant_ore():
    g.modules.music.chime("tile29")
    if save(): say("拾得青晶矿 × 1　·　关里铁铺可用来打山砾串")
   else: say("只剩碎石了。关里的铁匠认得这种矿。")
  "shortcut":
   if not g.modules.gate_shop.has_boots(): return say("石阶湿滑，得有钉底靴。往右沿驿道也能入关。")
   arrive("gate",Vector2(928,522),1)
   say("穿过滴水阶，已到铁铺前")
  "courier":
   t.letter=true
   visiting=true
   g.heading=2 if pos().x<sites().courier.x else 6
   save()

func deliver():
 if not t.letter or t.replied: return
 t.replied=true
 g.modules.music.chime("turn")
 if save(): say("云桥桥头 · 阿栎的娘托你带回一只纸船")

func dismiss():
 visiting=false
 g.zones.clear()

func toggle_scenic():
 scenic=not scenic
 g.zones.clear()
 g.timer=0

func input_key(k):
 if visiting:
  if k in [KEY_ENTER,KEY_SPACE,KEY_ESCAPE]: dismiss()
  return true
 match k:
  KEY_F3: toggle_scenic()
  KEY_ESCAPE:
   if not scenic: return false
   toggle_scenic()
  KEY_C:
   if t.place=="gate": open("gate_shop","inn" if closest()=="inn" else "smith")
   else: say("这里是旧驿道，往西回云桥，往东进丹枫关。")
  KEY_M,KEY_J: open("travel")
  KEY_TAB: open("travel")
  KEY_G:
   if land.path: land.stop()
   else: find("gate" if t.place=="road" else "smith")
  _: return false
 return true

# 同一组地标用于街景、街图和自动寻路，避免入口与商铺各认一套坐标。
func enter(_arg):
 var index=sites().keys().find(closest())
 selected=maxi(0,index)

func key(k):
 var ids=sites().keys()
 match k:
  KEY_ESCAPE,KEY_M,KEY_J,KEY_TAB: back()
  KEY_4: open("worldmap")
  KEY_UP,KEY_LEFT,KEY_RIGHT,KEY_DOWN:
   selected=cycle(selected+(1 if k in [KEY_RIGHT,KEY_DOWN] else -1),ids.size())
  KEY_ENTER,KEY_KP_ENTER,KEY_SPACE: find(ids[selected])

func click(_at,b,pressed):
 if pressed and b==MOUSE_BUTTON_RIGHT: back()

func name_of(id):
 if id=="ore" and t.ore: return "旧矿堆"
 return TITLES[id]

func draw():
 if not active(): return
 var ids=sites().keys()
 var key_name=ids[selected]
 shell(NAMES[t.place]+"　·　"+("街巷" if t.place=="gate" else "驿路"),1040,586)
 var r=Rect2(155,142,710,400)
 pic(SCENE[t.place],r.position.x,r.position.y,r.size.x,r.size.y)
 label("沿途去处",899,153,21,GOLD)
 for i in range(ids.size()):
  var id=ids[i]
  var p=r.position+sites()[id]*r.size/VIEW.size
  var tag_at=p-Vector2(0,71 if id=="courier" else 42)
  var rect=land.tag(name_of(id),tag_at,Color("ffe394") if i==selected else Color("f3faf6"),16)
  g.hit(rect,find.bind(id))
  choice(name_of(id)+"  ›",892,180+60*i,221,find.bind(id),i==selected,48,18)
 var lead=r.position+pos()*r.size/VIEW.size
 land.walker(s.lead,lead,49,4,false)
 var message_by_id={
  "cloud":"沿石道往西，回到云桥长街东口。","shortcut":"带着钉底靴，拾级而上便是关中铁铺。","ore":"大路边的青晶矿，铁铺打首饰时用得上。",
  "gate":"沿驿道往东，进城便能看见客栈和铁铺。","road":"西门外便是旧驿道，循路可回云桥。",
  "inn":"暖姜汤与行路药食。","smith":"钉底靴、山砾串图谱和来料打造。","courier":"他总往云桥的方向看。"}
 text(message_by_id[key_name],900,450,210,18,JADE_SOFT)
 label("方向键选址　·　回车走近　·　M 返回",158,598,17,JADE_SOFT)
 choice("天下图　4",904,565,193,open.bind("worldmap"),false,40)

func scene(interactive):
 var street=t.place=="gate"
 pic(SCENE[t.place],0,0,1280,720)
 var cloud=g.modules.cloud
 var art=g.modules.street_art
 var p=pos()
 # 镇民、领队按脚底深度排序；人物动画沿用项目八向行走与驻足帧。
 var persons=[[p,-1,100 if street else 92]]
 if street:
  var walker_x=397+139*sin(s.clock*0.059)
  persons.append([sites().courier,14,90])
  persons.append([Vector2(walker_x,519),11,77])
  persons.append([Vector2(1120,496),0,78])
  persons.sort_custom(func(a,b):return a[0].y<b[0].y)
 elif not t.ore:
  cloud.gradient("travel-vein",Rect2(757,400,98,98),[Color("79eafe99"),Color("77e4f300")],2)
 for person in persons:
  var h=person[2]*(1.0+(person[0].y-500)*0.0017)
  if person[1]==-1: land.walker(s.lead,p,h,g.heading,g.walking,true)
  else: art.person(person[1],person[0],h,person[1]==11,person[1]!=11 or cos(s.clock*0.059)<0)
 if g.modules.river.period==3: g.draw_rect(VIEW,Color("10264e70"))
 elif g.modules.river.period==2: g.draw_rect(VIEW,Color("dd773620"))
 if street:
  for light in [Vector2(382,230),Vector2(714,230),Vector2(1044,384)]:
   art.lamp(light,57 if light.x<900 else 36,57)
 if g.modules.river.wet:
  g.draw_rect(VIEW,Color("1f425325"))
  if not g.prefs[3]:
   for j in range(67):
    var point=Vector2(fposmod(117*j-elapsed*91,1280),fposmod(59*j+elapsed*530,720))
    part("weather",(int(elapsed*6)+j)%4,4,4,Rect2(point,Vector2(28,52)),Color(1,1,1,0.7))
 if not interactive or scenic: return
 if visiting:
  jade_box(Rect2(228,510,824,157),Color("f8f8eefa"),Color("c9a45c"),16,2)
  label("驿卒阿栎",259,551,22,GOLD)
  text("娘把回信折成一只小船。送了这么多年信，这回总算也是收信的人了。" if t.replied else "我娘在云桥桥头收信。劳烦你回去时替我捎这一封。\n别笑，纸上就两个字：平安。",259,593,756,20,INK)
  choice("继续　›",912,615,112,dismiss,false,35)
  g.hit(VIEW,dismiss)
  return
 cloud.gradient("travel-horizon",Rect2(0,0,1280,120),[Color("07201bc0"),Color("041e2100")],1)
 cloud.gradient("travel-foot",Rect2(0,622,1280,98),[Color("041e2100"),Color("12261ed9")],1)
 center(" ".join(NAMES[t.place].split("")),438,48,404,29,Color("fff3ce"))
 choice("天下图　4",27,20,127,open.bind("worldmap"),false,37,16)
 choice("赏景 F3",1063,18,97,toggle_scenic,false,36,16)
 for id in sites():
  var at=sites()[id]
  var dy={"courier":116,"road":169,"ore":116,"inn":169,"smith":169,"shortcut":85}.get(id,85)
  var tag_at=at-Vector2(0,dy)
  if tag_at.distance_to(p-Vector2(0,54))<90: tag_at.y=minf(tag_at.y,p.y-133)
  var hot=id==land.goal or id==nearest or at.distance_to(mouse)<60
  var bounds=land.tag(name_of(id),tag_at,Color("ffe48e") if hot else Color("fff3d1"),18)
  g.hit(bounds,find.bind(id))
  if street and id!="courier": g.hit(Rect2(at-Vector2(71,155),Vector2(142,168)),find.bind(id))
 if not street: g.hit(Rect2(1080,100,167,177),find.bind("gate"))
 if land.path:
  cloud.glow(land.path[0],Vector2(11,11))
 if nearest and not land.path:
  choice(name_of(nearest)+"　·　空格",529,660,222,interact,true,39,17)
 else:
  center("走近按空格　·　或直接点选地名",405,687,470,17,Color("fff8db"))
 choice("菜单 Esc",28,659,105,g.open_page.bind(0),false,40,16)
 choice("街巷图 M" if street else "驿路图 M",145,659,118,open.bind("travel"),false,40,16)
 if street: choice("商铺 C",1144,659,106,open.bind("gate_shop","smith"),false,40,16)
 else: choice("往东入关 G",1104,659,146,find.bind("gate"),false,40,16)
 if not g.prefs[3] and elapsed-started<0.28:
  g.draw_rect(VIEW,Color(0.95,0.93,0.83,0.65*(1.0-(elapsed-started)/0.28)))
