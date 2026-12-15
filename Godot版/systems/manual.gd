extends "res://systems/page.gd"
var lesson=0
var detail=0
var available=[]
var origin_title=false
var cat=0
# 行路笺是夹页，不给既有章节和解锁条件重新编号。
var itinerary=false
const STOPS=[
 [19,61,"云桥镇 · 展图","走动时按 4 看天下图，按 M 看附近。","点地名或按方向键只看沿途风光。选中「旧驿道」，按回车出发。"],
 [65,18,"丹枫关 · 出关","沿旧驿道向东入关，再点关内右侧的「芦湾渡路」。","在渡路按 G 东行至白鹭汀。亲自去过，往后才可从图上直达。"],
 [62,77,"白鹭汀 · 寻灯","渡路上若拾到旧灯版，到了汀上按 G 去找制灯人青禾。","按 C 逛纸灯坊。不买也能通行，寻灯不影响主线。"]]
var notes: Array:
 get: return STOPS if itinerary else d.lessons[lesson][4]
const CATS=[["新手上路",[12,0,5,7]],["探索操作",[0,4,13,18,20]],["战斗与仙术",[1,6,8,19]],["装备与队伍",[2,3]],["任务与行记",[7,15,17,11]],["城镇生活",[5,9,14,16,22,23]],["系统与存档",[21,10]]]

func enter(arg):
 origin_title=g.origin=="title" or g.return_book=="title"
 available=range(d.lessons.size()).filter(func(i):return not d.lessonGates[i] or g.gate(d.lessonGates[i]))
 select(arg if arg in available else 0)

func select(p):
 itinerary=false
 lesson=p
 detail=0
 for i in range(CATS.size()):
  if p in CATS[i][1]: cat=i; break

func pick_cat(i):
 if itinerary: focus(0)
 itinerary=false
 cat=i
 var ids=CATS[i][1].filter(func(id):return id in available)
 if ids and lesson not in ids: select(ids[0]); cat=i

func focus(i):
 detail=i

func show_route():
 itinerary=true
 focus(0)

func turn(n):
 select(available[cycle(available.find(lesson)+n,available.size())])

func key(k):
 match k:
  KEY_H,KEY_ESCAPE: back()
  KEY_4: show_route()
  KEY_LEFT,KEY_PAGEUP: turn(-1)
  KEY_RIGHT,KEY_PAGEDOWN: turn(1)
  KEY_DOWN,KEY_UP: focus(cycle(detail+(1 if k==KEY_DOWN else -1),notes.size()))
  KEY_ENTER: practice()

func action():
 if itinerary: return "收起行路笺" if origin_title else "打开天下图"
 if lesson==0 and detail==2 or lesson==4 and detail>0: return "打开地图"
 if lesson==5 and detail==2: return "管理存档"
 if lesson==21 and detail==2: return "试读对白"
 return d.lessons[lesson][3]

func practice():
 if itinerary:
  if origin_title: itinerary=false; focus(0)
  else: open("worldmap")
  return
 var destination=action()
 if lesson==12: return open("guide")
 if lesson==1: return g.modules.guide.demo()
 g.resume_field()
 if destination=="打开地图": return g.open_page(8)
 if destination=="管理存档": return g.open_page(6)
 if destination=="试读对白": return open("records",2)
 match lesson:
  0: g.modules.land.follow()
  2: open("forge")
  3: g.open_page(0)
  4: open("realm")
  5: g.open_page(7)
  8: open("frost","demo")
  20: open("hub","atlas")
  21: g.open_page(6)
  23: g.modules.town.enter(g.modules.river.QUAY)
  _: open({6:"practice",7:"chapters",9:"house",10:"tides",11:"seasons",13:"sail",14:"fish",15:"case",16:"spire",17:"feast",18:"album",19:"manuals",22:"theatre"}[lesson])

func draw():
 jade_shell("帮 助 · 操 作 手 册",1060,672)
 jade_box(Rect2(128,84,248,500),Color("eef7f9"),Color("8fb8bf"),12,1)
 var y=96
 for i in range(CATS.size()):
  var ids=CATS[i][1].filter(func(id):return id in available)
  if not ids: continue
  jade_choice(CATS[i][0],140,y,224,pick_cat.bind(i),i==cat,36,17)
  y+=40
  if i==cat:
   for id in ids:
    jade_choice(d.lessons[id][0]+" · "+d.lessons[id][1],158,y,206,select.bind(id),id==lesson and not itinerary,32,14)
    y+=36
 jade_choice("天下图 · 三城行路笺　4",140,596,224,show_route,itinerary,39,16)
 var entry=d.lessons[lesson]
 var r=Rect2(392,84,748,300)
 cover("travel_atlas_east" if itinerary else entry[2],r)
 g.draw_rect(r,Color("c9a45c"),false,2)
 for i in range(notes.size()):
  var item=notes[i]
  var pt=r.position+Vector2(item[0],item[1])*r.size/100.0
  spot(pt,str(i+1),focus.bind(i),detail==i,17)
 var heading="第 %d 章 / 共 %d 章　%s · %s"%[available.find(lesson)+1,available.size(),entry[0],entry[1]]
 if itinerary: heading="三城行路笺　·　从云桥镇出发，经旧驿道入丹枫关，循芦湾渡路至白鹭汀"
 label(heading,392,418,18,JADE_INK,748)
 var yy=446
 for i in range(notes.size()):
  var item=notes[i]
  jade_choice("%d　%s"%[i+1,item[2]],392,yy,240,focus.bind(i),detail==i,34,15)
  if detail==i:
   label(item[3],648,yy+22,16,Color("8a5a1e"),492)
   text(item[4],648,yy+48,492,15,JADE_INK)
  yy+=40
 jade_choice("‹　上一章",470,596,118,turn.bind(-1))
 jade_primary(action(),604,596,160,practice,39,16)
 jade_choice("下一章　›",780,596,118,turn.bind(1))
 center("点图中标记或按上下键查看走法　·　Esc 返回" if itinerary else "左选分类与条目　·　方向键翻页　·　Esc 返回",392,656,748,14,JADE_SOFT)
