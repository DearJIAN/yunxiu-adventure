extends "res://systems/page.gd"
var lesson=0
var detail=0
var available=[]
var origin_title=false

func enter(arg):
 origin_title=g.origin=="title" or g.return_book=="title"
 available=range(d.lessons.size()).filter(func(i):return not d.lessonGates[i] or g.gate(d.lessonGates[i]))
 select(arg if arg in available else 0)

func select(p):
 lesson=p
 detail=0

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
 shell("云 岫 行 记　·　操 作 手 册",998,672)
 var index=available.find(lesson)
 for j in range(available.size()):
  var id=available[j]
  var row_length=min(16,available.size()-16*int(j/16))
  choice(d.lessons[id][0],640-29.5*row_length+j%16*59,97+36*(j/16),54,select.bind(id),id==lesson,32,14)
 var entry=d.lessons[lesson]
 var r=Rect2(165,181,644,402)
 cover(entry[2],r)
 g.draw_rect(r,GOLD,false,1.5)
 var y=252
 label("第 %d 章 / 共 %d 章　/　%s"%[index+1,available.size(),entry[1]],831,y,14,WHITE,286)
 y+=21
 for i in range(entry[4].size()):
  var item=entry[4][i]
  var pt=r.position+Vector2(item[0],item[1])*r.size/100.0
  spot(pt,str(i+1),focus.bind(i),detail==i,19)
  choice("%d　%s"%[i+1,item[2]],831,y,284,focus.bind(i),detail==i,39,16)
  y+=44
  if detail==i:
   label(item[3],843,y+22,16,GOLD,263)
   text(item[4],841,y+50,260,15,WHITE)
   y+=120
 choice("‹　上一章",443,607,118,turn.bind(-1))
 choice(action(),570,607,135,practice,true,39,16)
 choice("下一章　›",716,607,118,turn.bind(1))
 center("点击图中光点查看操作　·　方向键翻页　·　Esc 返回",340,673,600,14,WHITE)
