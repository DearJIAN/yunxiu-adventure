extends "res://systems/page.gd"
## 街谈与查物沿用场景实景，浮在画面下方。每页至多四个可见答复。
var river:
 get: return g.modules.river
var town:
 get: return g.modules.town
var land:
 get: return g.modules.land
var q: Dictionary:
 get: return s.quay
var speaker=-1
var heading=""
var line=""
var answers=[]
var chosen=0
var artifact=-1
var friend=-1
var began=0.0

func speak(id,body,choices=[],name_text="",item=-1,hero=-1):
 speaker=id
 line=body
 answers=choices if choices else [["告辞",back]]
 chosen=0
 artifact=item
 friend=hero
 heading=name_text if name_text else river.NAMES[id]
 if id>=0: river.remember(q.heard,id)
 began=elapsed

func back():
 # 闲谈也可能改变下一次的招呼或说书进度。
 if g.current=="neighbors": save()
 town.populate()
 town.nearest=""
 super.back()

func choose(index):
 if g.current!="neighbors" or g.screen!="mode" or index not in range(answers.size()): return
 var fn=answers[index][1]
 if fn is Callable: fn.call()

func key(k):
 if k==KEY_ESCAPE: return back()
 if k>=KEY_1 and k<KEY_1+answers.size(): return choose(k-KEY_1)
 if k in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]: return choose(chosen)
 if k in [KEY_UP,KEY_DOWN,KEY_RIGHT,KEY_LEFT]:
  chosen=cycle(chosen+(1 if k in [KEY_RIGHT,KEY_DOWN] else -1),answers.size())

func click(_p,b,pressed):
 if pressed and b==MOUSE_BUTTON_RIGHT: back()

func answer_rect(i):
 var count=answers.size()
 var stride=mini(258,890/count)
 return Rect2(308+i*stride,590,stride-12,46)

func motion(at):
 for i in range(answers.size()):
  if answer_rect(i).has_point(at): chosen=i

func draw():
 if town.room<0:
  land.draw(false)
  g.zones.clear()
 else: town.draw(false)
 var c=g.modules.cloud
 c.gradient("sundown29",VIEW,[Color("041b2217"),Color("01171c30"),Color("02141aed")],1,[0,0.42,1])
 var place=d.places8[town.room] if town.room>=0 else d.names[s.area]
 var fade=0.0 if g.prefs[3] else maxf(0.0,1-(elapsed-began)*4)
 var tray=Rect2(58,413,1164,274)
 c.gradient("letters29",tray,[Color("183e40ed"),Color("0a242bed"),Color("0b252aed")],0,[0,0.36,1])
 g.draw_rect(tray,Color("c59e60"),false,1)
 g.draw_rect(tray.grow(-6),Color("ffdf9e5e"),false,1)
 var at=Vector2(182,540+fade*7)
 c.gradient("speaker29",Rect2(at-Vector2(148,141),Vector2(296,277)),[Color("f9e6ae7a"),Color("ffe9c100")],2)
 if friend>=0: c.face(friend,Rect2(at-Vector2(104,104),Vector2(208,208)))
 elif artifact>=0: g.modules.street_art.prop(artifact,at,202)
 elif speaker>=0: g.modules.street_art.face(speaker,Rect2(at-Vector2(123,139),Vector2(246,246)))
 else: g.modules.street_art.prop(2,at,145)
 label(heading,308,458,25,GOLD)
 g.txt(place+"　·　"+land.time_label(),670,455,16,Color("b4dace"),514,HORIZONTAL_ALIGNMENT_RIGHT)
 g.draw_line(Vector2(309,470),Vector2(1180,470),Color("ffedc468"))
 text(line,309,506,860,23 if g.prefs[2] else 21,WHITE)
 for i in range(answers.size()):
  var rect=answer_rect(i)
  if i==chosen:
   c.gradient("talk-choice29",rect,[Color("b5803659"),Color("c7913b13")],0)
   g.draw_line(rect.position+Vector2(0,45),rect.end,Color("c69359cc"),1)
  label(str(i+1),rect.position.x+12,620,16,Color("d3b374"))
  center(answers[i][0],rect.position.x+27,620,rect.size.x-34,18,GOLD if i==chosen else WHITE)
  g.hit(rect,choose.bind(i))
 label("方向键选择　空格应答　数字键直选",308,663,14,Color("88b2ac"))
 var leave=Rect2(1043,645,141,29)
 center("右键 / Esc　离开",1043,664,141,15,GOLD if leave.has_point(mouse) else Color("adc5b7"))
 g.hit(leave,back)
