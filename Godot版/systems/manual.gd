extends "res://systems/page.gd"
var lesson=0
var detail=0
var available=[]
var origin_title=false
var cat=0
const CATS=[["新手上路",[12,0,5,7]],["探索操作",[0,4,13,18,20]],["战斗与仙术",[1,6,8,19]],["装备与队伍",[2,3]],["任务与行记",[7,15,17,11]],["城镇生活",[5,9,14,16,22,23]],["系统与存档",[21,10]]]

func enter(arg):
 origin_title=g.origin=="title" or g.return_book=="title"
 available=range(d.lessons.size()).filter(func(i):return not d.lessonGates[i] or g.gate(d.lessonGates[i]))
 select(arg if arg in available else 0)

func select(p):
 lesson=p
 detail=0
 for i in range(CATS.size()):
  if p in CATS[i][1]: cat=i; break

func pick_cat(i):
 cat=i
 var ids=CATS[i][1].filter(func(id):return id in available)
 if ids and lesson not in ids: select(ids[0]); cat=i

func focus(i):
 detail=i

func turn(n):
 select(available[cycle(available.find(lesson)+n,available.size())])

func key(k):
 match k:
  KEY_H,KEY_ESCAPE: back()
  KEY_LEFT,KEY_PAGEUP: turn(-1)
  KEY_RIGHT,KEY_PAGEDOWN: turn(1)
  KEY_DOWN,KEY_UP: focus(cycle(detail+(1 if k==KEY_DOWN else -1),d.lessons[lesson][4].size()))
  KEY_ENTER: practice()

func action():
 if lesson==0 and detail==2 or lesson==4 and detail>0: return "打开地图"
 if lesson==5 and detail==2: return "管理存档"
 if lesson==21 and detail==2: return "试读对白"
 return d.lessons[lesson][3]

func practice():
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
    jade_choice(d.lessons[id][0]+" · "+d.lessons[id][1],158,y,206,select.bind(id),id==lesson,32,14)
    y+=36
 var entry=d.lessons[lesson]
 var r=Rect2(392,84,748,300)
 cover(entry[2],r)
 g.draw_rect(r,Color("c9a45c"),false,2)
 for i in range(entry[4].size()):
  var item=entry[4][i]
  var pt=r.position+Vector2(item[0],item[1])*r.size/100.0
  spot(pt,str(i+1),focus.bind(i),detail==i,17)
 label("第 %d 章 / 共 %d 章　%s · %s"%[available.find(lesson)+1,available.size(),entry[0],entry[1]],392,418,18,JADE_INK,748)
 var yy=446
 for i in range(entry[4].size()):
  var item=entry[4][i]
  jade_choice("%d　%s"%[i+1,item[2]],392,yy,240,focus.bind(i),detail==i,34,15)
  if detail==i:
   label(item[3],648,yy+22,16,Color("8a5a1e"),492)
   text(item[4],648,yy+48,492,15,JADE_INK)
  yy+=40
 jade_choice("‹　上一章",470,596,118,turn.bind(-1))
 jade_primary(action(),604,596,160,practice,39,16)
 jade_choice("下一章　›",780,596,118,turn.bind(1))
 center("左选分类与条目　·　方向键翻页　·　Esc 返回",392,656,748,14,JADE_SOFT)
