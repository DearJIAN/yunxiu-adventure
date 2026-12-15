extends "res://systems/page.gd"
## 天下图只负责目的地。街巷与驿路共享原有行走帧、方向和时钟，另存落脚点，
## 不占七境、秘境锚点或云桥房间编号。新地方要先走到，才可在天下图上直达。
const NAMES={"road":"旧驿道","gate":"丹枫关","ferry":"芦湾渡路","egret":"白鹭汀"}
const MARKS={
 "road":{"cloud":Vector2(78,537),"shortcut":Vector2(359,493),"ore":Vector2(805,494),"gate":Vector2(1202,503)},
 "gate":{"road":Vector2(148,473),"inn":Vector2(536,473),"courier":Vector2(754,540),"smith":Vector2(1018,473),"ferry":Vector2(1164,556)},
 "ferry":{"gate":Vector2(86,535),"reeds":Vector2(340,510),"stencil":Vector2(782,505),"egret":Vector2(1190,514)},
 "egret":{"ferry":Vector2(170,500),"maker":Vector2(580,530),"paper":Vector2(1036,490)}}
const TITLES={"cloud":"云桥镇","ore":"青晶矿","shortcut":"滴水阶","courier":"驿卒阿栎","inn":"客栈","smith":"铁铺",
 "reeds":"芦苇丛","stencil":"旧灯版","maker":"制灯人青禾","paper":"纸灯坊"}
const FOOTPATH={"road":Rect2(58,490,1162,102),"gate":Rect2(65,473,1115,152),
 "ferry":Rect2(58,505,1162,105),"egret":Rect2(64,490,1120,110)}
const SCENE={"road":"travel_postroad","gate":"travel_danfeng","ferry":"travel_ferry","egret":"travel_egret"}
const GUIDE={"road":"gate","gate":"smith","ferry":"egret","egret":"maker"}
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
var words=""

func install():
 d.initial.travel=g.modules.gate_shop.normalize({
  "place":"","px":0,"py":0,"visited":false,"letter":false,"replied":false,
  "ferry_seen":false,"egret_seen":false,"stencil":false,"hung":false,"rubbing":false,"relit":false})

func active():
 return t.place!=""

func valid(v):
 if v.place!="" and not NAMES.has(v.place): return false
 if (v.place=="gate" or v.ferry_seen) and not v.visited: return false
 if (v.place=="ferry" or v.egret_seen or v.stencil or v.rubbing) and not v.ferry_seen: return false
 if (v.place=="egret" or v.hung or v.relit) and not v.egret_seen: return false
 if v.hung and not v.stencil: return false
 if v.rubbing and not v.lamp: return false
 if v.relit and not v.rubbing: return false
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
 match id:
  "cloud","road": return true
  "gate": return t.visited
  "ferry": return t.ferry_seen
  "egret": return t.egret_seen
 return false

func go(id):
 if not can_go(id):
  if not t.visited: return say("先沿旧驿道走到东边的关门")
  return say("从丹枫关东口走上渡路" if not t.ferry_seen else "沿渡路向东走到白鹭汀")
 if id==location():
  g.resume_field()
  return
 if id=="cloud":
  g.modules.town.enter(0,POST)
  return
 enter_from(id,location())

# 天下图复访和街边出口共用落脚点。先走过出口，抵达后再记录，不能靠预览解锁。
func enter_from(id,origin):
 match id:
  "road":
   if origin=="gate": arrive("road",Vector2(1090,541),6)
   else: arrive("road",Vector2(184,549),2)
  "gate":
   if origin=="ferry": arrive("gate",Vector2(1090,572),6)
   else: arrive("gate",Vector2(184,540),3)
  "ferry":
   if origin=="egret": arrive("ferry",Vector2(1090,555),6)
   else: arrive("ferry",Vector2(186,555),2)
  "egret": arrive("egret",Vector2(277,558),2)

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
 match id:
  "gate": t.visited=true
  "ferry": t.ferry_seen=true
  "egret": t.egret_seen=true
 g.modules.music.chime({"gate":"bell29","ferry":"oar29","egret":"bell29"}.get(id,"turn"),0.93)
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
 if id in ["courier","maker"]: p+=Vector2(-66 if pos().x<p.x else 66,10)
 if id in ["reeds","stencil"]: p+=Vector2(-58 if pos().x<p.x else 58,18)
 land.path=[p]
 land.goal=id

func tap(at):
 if visiting: return dismiss()
 if not scenic:
  for id in sites():
   var p=sites()[id]
   var h={"courier":105,"maker":105,"stencil":105,"reeds":146,"ore":64}.get(id,38)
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
 if id in ["reeds","stencil"]: g.heading=2 if pos().x<sites()[id].x else 6
 match id:
  "gate","ferry","egret": enter_from(id,t.place)
  "cloud","road": go(id)
  "paper": open("gate_shop","egret")
  "stencil":
   if t.stencil: return say("灯版已还给青禾。" if t.hung else "带着旧灯版，去白鹭汀找制灯人。")
   t.stencil=true
   g.modules.music.chime("turn")
   if save(): say("拾到旧灯版。背面刻着「白鹭汀 · 青禾」。")
  "reeds":
   if not g.modules.gate_shop.has_lamp(): return say("木桩上有几道浅痕。用白鹭汀的萤纹纸灯照照看。")
   if t.rubbing: return say("「留一盏，等晚归。」" if t.relit else "已记下桩上的字，去白鹭汀告诉青禾。")
   t.rubbing=true
   g.modules.music.chime("bell29",1.22)
   if save(): say("灯下显出一行字：「留一盏，等晚归。」去告诉青禾。")
  "maker":
   talk(id,maker_words())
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
   talk(id,"娘把回信折成一只小船。送了这么多年信，这回总算也是收信的人了。" if t.replied else "我娘在云桥桥头收信。劳烦你回去时替我捎这一封。\n别笑，纸上就两个字：平安。")

func talk(id,line):
 scenic=false
 visiting=true
 words=line
 g.heading=2 if pos().x<sites()[id].x else 6
 save()

# 两个见闻可独立交回，哪怕先记下刻字也不必重走；灯留在实景里，不碰主线。
func maker_words():
 var found=t.stencil and not t.hung
 var seen=t.rubbing and not t.relit
 if found or seen:
  t.hung=t.stencil
  t.relit=t.rubbing
  g.modules.music.chime("bell29")
 if found and seen:
  return "是爹刻的莲花版！连桩上的字，你也替我找着了。\n一盏挂在汀上，一盏送到渡头。今后晚归的船，也认得家门。"
 if found:
  if t.relit: return "看，版上的花瓣，还缺了我小时候磕掉的那个角。\n我照它糊一盏，挂在汀上，跟渡头那盏遥遥相望。"
  return "这缺了个角的莲花，正是爹刻的灯版！我照它糊一盏，挂在汀上。\n他从前还爱在渡路的木桩上刻字。提盏萤纹纸灯，或许还能看清。"
 if seen:
  return "「留一盏，等晚归。」……是爹说过的话。\n他总说，夜里收摊，别把灯都熄了。今晚我就送一盏到渡头去。"
 if t.hung and t.relit: return "昨夜起了雾。船家说，先是看见一朵莲花，再一朵，就到家了。"
 if t.hung: return "试试提着萤纹纸灯去渡路，照一照芦苇丛里的木桩。\n爹写字时惯用左手，笔画都是斜的。"
 return "渡头那盏莲花灯，是爹刻了版，一瓣一瓣印的。\n前些天涨水，旧灯版丢了。经过芦湾时，劳烦替我往灯下瞧一眼。"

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
   elif t.place=="egret": open("gate_shop","egret")
   elif t.place=="ferry": say("往西回丹枫关，往东去白鹭汀的纸灯坊。")
   else: say("这里是旧驿道，往西回云桥，往东进丹枫关。")
  KEY_M,KEY_J: open("travel")
  KEY_TAB: open("travel")
  KEY_G:
   if land.path: land.stop()
   else: find(GUIDE[t.place])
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
 if id=="stencil" and t.stencil: return "莲花灯"
 if id=="reeds" and t.rubbing: return "桩上刻字"
 if NAMES.has(id): return NAMES[id]
 return TITLES[id]

func place_kind():
 return {"road":"驿路","gate":"街巷","ferry":"渡路","egret":"街巷"}[t.place]

func draw():
 if not active(): return
 var ids=sites().keys()
 var key_name=ids[selected]
 shell(NAMES[t.place]+"　·　"+place_kind(),1040,586)
 var r=Rect2(155,142,710,400)
 pic(SCENE[t.place],r.position.x,r.position.y,r.size.x,r.size.y)
 label("沿途去处",899,153,21,GOLD)
 for i in range(ids.size()):
  var id=ids[i]
  var p=r.position+sites()[id]*r.size/VIEW.size
  var tag_at=p-Vector2(0,71 if id in ["courier","maker"] else 42)
  var rect=land.tag(name_of(id),tag_at,Color("ffe394") if i==selected else Color("f3faf6"),16)
  g.hit(rect,find.bind(id))
  var row_h=52 if ids.size()>4 else 60
  choice(name_of(id)+"  ›",892,180+row_h*i,221,find.bind(id),i==selected,row_h-12,18)
 var lead=r.position+pos()*r.size/VIEW.size
 land.walker(s.lead,lead,49,4,false)
 var message_by_id={
  "cloud":"沿石道往西，回到云桥长街东口。","shortcut":"带着钉底靴，拾级而上便是关中铁铺。","ore":"大路边的青晶矿，铁铺打首饰时用得上。",
  "gate":"沿驿道往东，进城便能看见客栈和铁铺。","road":"西门外便是旧驿道，循路可回云桥。",
  "inn":"暖姜汤与行路药食。","smith":"钉底靴、山砾串图谱和来料打造。","courier":"他总往云桥的方向看。",
  "ferry":"沿木栈道往西可回丹枫关。" if t.place=="egret" else "从东口出关，沿木栈道可到白鹭汀。",
  "egret":"渡船停在芦花深处，汀上有人扎纸灯。",
  "maker":"她在等一块旧灯版。" if not t.stencil else ("她认得这块旧灯版。" if not t.hung else "她在窗下糊一盏新灯。"),
  "paper":"萤纹纸灯可照见渡路芦苇丛里的细字。",
  "stencil":"灯下的旧灯版已收好。" if t.stencil else "莲花灯下，冲来一块水淋淋的木版。",
  "reeds":"「留一盏，等晚归。」" if t.rubbing else "芦苇丛里的旧木桩，暗处似有细字。"}
 if t.place=="ferry": message_by_id.gate="沿木栈道往西，从东口进入丹枫关。"
 text(message_by_id[key_name],900,450,210,18,JADE_SOFT)
 label("方向键选址　·　回车走近　·　M 返回",158,598,17,JADE_SOFT)
 choice("天下图　4",904,565,193,open.bind("worldmap"),false,40)

func scene(interactive):
 var street=t.place in ["gate","egret"]
 pic(SCENE[t.place],0,0,1280,720)
 var cloud=g.modules.cloud
 var art=g.modules.street_art
 var p=pos()
 # 镇民、领队按脚底深度排序；人物动画沿用项目八向行走与驻足帧。
 var persons=[[p,-1,100 if street else 92]]
 if t.place=="gate":
  var walker_x=397+139*sin(s.clock*0.059)
  persons.append([sites().courier,14,90])
  persons.append([Vector2(walker_x,519),11,77])
  persons.append([Vector2(1120,496),0,78])
 elif t.place=="egret":
  persons.append([sites().maker,13,96])
  persons.append([Vector2(811,495),8,81])
 elif t.place=="road" and not t.ore:
  cloud.gradient("travel-vein",Rect2(757,400,98,98),[Color("79eafe99"),Color("77e4f300")],2)
 if street: persons.sort_custom(func(a,b):return a[0].y<b[0].y)
 for person in persons:
  var h=person[2]*(1.0+(person[0].y-500)*0.0017)
  if person[1]==-1: land.walker(s.lead,p,h,g.heading,g.walking,true)
  else: art.person(person[1],person[0],h,person[1]==11,person[1]!=11 or cos(s.clock*0.059)<0)
 if g.modules.river.period==3: g.draw_rect(VIEW,Color("10264e70"))
 elif g.modules.river.period==2: g.draw_rect(VIEW,Color("dd773620"))
 if t.place=="gate":
  for light in [Vector2(382,230),Vector2(714,230),Vector2(1044,384)]:
   art.lamp(light,57 if light.x<900 else 36,57)
 elif t.place in ["ferry","egret"]:
  shore_lights(art)
 if g.modules.river.wet:
  g.draw_rect(VIEW,Color("1f425325"))
  if not g.prefs[3]:
   for j in range(67):
    var point=Vector2(fposmod(117*j-elapsed*91,1280),fposmod(59*j+elapsed*530,720))
    part("weather",(int(elapsed*6)+j)%4,4,4,Rect2(point,Vector2(28,52)),Color(1,1,1,0.7))
 if not interactive or scenic: return
 if visiting:
  jade_box(Rect2(228,510,824,157),Color("f8f8eefa"),Color("c9a45c"),16,2)
  label(TITLES.maker if t.place=="egret" else TITLES.courier,259,551,22,GOLD)
  text(words,259,593,756,20,INK)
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
  var dy={"courier":116,"road":169,"ore":116,"inn":169,"smith":169,"maker":125,"paper":98,"stencil":137,"reeds":195}.get(id,85)
  if id=="ferry": dy=156 if t.place=="egret" else 174
  var tag_at=at-Vector2(0,dy)
  if tag_at.distance_to(p-Vector2(0,54))<90: tag_at.y=minf(tag_at.y,p.y-133)
  var hot=id==land.goal or id==nearest or at.distance_to(mouse)<60
  var bounds=land.tag(name_of(id),tag_at,Color("ffe48e") if hot else Color("fff3d1"),18)
  g.hit(bounds,find.bind(id))
  if street and id not in ["courier","maker"]: g.hit(Rect2(at-Vector2(71,155),Vector2(142,168)),find.bind(id))
 match t.place:
  "road": g.hit(Rect2(1080,100,167,177),find.bind("gate"))
  "ferry": g.hit(Rect2(895,346,245,99),find.bind("egret"))
  "egret": g.hit(Rect2(651,298,250,182),find.bind("paper"))
 if land.path:
  cloud.glow(land.path[0],Vector2(11,11))
 if nearest and not land.path:
  choice(name_of(nearest)+"　·　空格",529,660,222,interact,true,39,17)
 else:
  center("走近按空格　·　或直接点选地名",405,687,470,17,Color("fff8db"))
 choice("菜单 Esc",28,659,105,g.open_page.bind(0),false,40,16)
 choice(place_kind()+"图 M",145,659,118,open.bind("travel"),false,40,16)
 if street:
  choice("纸灯坊 C" if t.place=="egret" else "商铺 C",1144,659,106,open.bind("gate_shop","egret" if t.place=="egret" else "smith"),false,40,16)
 else:
  choice("去白鹭汀 G" if t.place=="ferry" else "往东入关 G",1104,659,146,find.bind(GUIDE[t.place]),false,40,16)
 if not g.prefs[3] and elapsed-started<0.28:
  g.draw_rect(VIEW,Color(0.95,0.93,0.83,0.65*(1.0-(elapsed-started)/0.28)))

func shore_lights(art):
 var time=0.0 if g.prefs[3] else elapsed
 var pulse=sin(time*2.2)*2.0
 if t.place=="egret":
  if g.modules.river.period in [2,3]:
   for at in [Vector2(673,299),Vector2(705,298),Vector2(737,300),Vector2(791,317),Vector2(870,312),Vector2(1050,300),Vector2(1077,350)]:
    art.lamp(at,27+pulse,32)
  if t.hung:
   var flower=Vector2(855,378)
   art.lamp(flower,62+pulse,54)
   art.prop(2,flower,60)
 else:
  if not t.stencil: art.lamp(Vector2(782,426),46+pulse,39)
  if t.relit:
   var flower=Vector2(323,393)
   art.lamp(flower,62+pulse,52)
   art.prop(2,flower,51)
  elif g.modules.gate_shop.has_lamp():
   art.lamp(Vector2(326,422),39+pulse,52)
   if pos().distance_to(sites().reeds)<120: pic("travel_lamp",299,381,49,49)
