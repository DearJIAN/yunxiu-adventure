extends "res://systems/page.gd"
## 长街与东埠共用一张街巷图。图上的地点用真实门位寻路，营业时间由同一份日程判断。
const TIMES=[390,720,1050,1230]
const TIPS=["桥头担子冒着热气，方嫂在河边捶衣。","吴先生醒木一响，花馍也该出笼了。","炙鱼裹上荷叶，庙前的灯一盏盏系好。","桥下放灯，客栈灶上温着酒酿圆子。"]
const PLACE_HINTS={1:"听书 · 同桌 · 住宿",4:"守灯人 · 委托",5:"锻造 · 认旧物",6:"街市买卖",7:"辨药 · 补给",8:"方家的织机",10:"一张未赎的票",11:"一壶旧事",12:"翻阅渡簿",13:"上竹径 · 去听泉谷"}
var pane="map"
var side=0
var selected=0
var town:
 get: return g.modules.town
var land:
 get: return g.modules.land
var river:
 get: return g.modules.river

func enter(arg):
 pane=arg if arg else "map"
 side=int(town.room>=river.QUAY)
 selected=0

func doors():
 return d.doors8 if side==0 else river.EAST

func arrive(i):
 var street=0 if i<river.QUAY else river.QUAY
 if town.room!=street: town.enter(street)
 else: g.resume_field()
 town.find("door"+str(i))

func visit_person(id):
 var street=0 if side==0 else river.QUAY
 if town.room!=street: town.enter(street)
 else: g.resume_field()
 town.find(id)

func switch_side(n):
 side=n
 selected=0

func key(k):
 if k in [KEY_ESCAPE,KEY_M,KEY_J]: return back()
 if k==KEY_TAB:
  if pane=="wait": return back()
  return enter("wait")
 if pane=="wait" and k==KEY_5: return land.wait_until(land.next_rain())
 var n=4 if pane=="wait" else doors().size()
 if pane!="wait" and k in [KEY_LEFT,KEY_RIGHT]: return switch_side(1-side)
 if k in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]:
  selected=cycle(selected+(1 if k in [KEY_DOWN,KEY_RIGHT] else -1),n)
 if k>=KEY_1 and k<KEY_1+n: selected=k-KEY_1
 elif k not in [KEY_ENTER,KEY_SPACE]: return
 if pane=="wait": land.take_break(selected)
 else: arrive(doors()[selected][2])

func click(_at,b,pressed):
 if pressed and b==MOUSE_BUTTON_RIGHT: back()

# 静止的鼠标不能把键盘选项抢回去。
func wait_card(i):
 return Rect2(245+i*200,249,188,142)

func door_card(i):
 return Rect2(827,131+78*i,357,69)

func motion(at):
 for i in range(4 if pane=="wait" else doors().size()):
  var card=wait_card(i) if pane=="wait" else door_card(i)
  if card.has_point(at):
   selected=i
   return

func preview_time(n):
 var tomorrow=n<=s.clock or n>=1440
 var w=land.weather_at(n%1440,river.day+int(tomorrow))
 return "%s %02d:%02d  %s"%["明日" if tomorrow else "今日",n%1440/60,n%60,d.skies8[w]]

func wait_panel():
 shell("候  时",864,484)
 center("%s　·　第 %d 日　·　%s"%[d.places8[town.room] if town.room>=0 else d.names[s.area],river.day+1,land.time_label()],236,212,808,20,Color("ebfff8"))
 for i in range(4):
  var r=wait_card(i)
  var left=r.position.x
  var tint=[Color("fffadf"),Color.WHITE,Color("ffc78d"),Color.WHITE][i]
  var wet=land.weather_at(TIMES[i],river.day+int(TIMES[i]<=s.clock)) in [1,3]
  crop(g.modules.street_art.street(i%2==1,i,wet),[Rect2(382,256,565,426),Rect2(248,0,672,508),Rect2(757,235,778,588),Rect2(838,533,654,491)][i],r,tint)
  if i==3:
   for j in range(4): g.modules.street_art.prop(2,Vector2(left+19+28*j,336+sin(j)*8),23)
  shade_rect(r,Color("09202600"),Color("071517d9"))
  var hot=selected==i
  center("%d　%s"%[i+1,land.HOURS[i]],left,344,188,22,Color("ffe8ad") if hot else Color("ebfff8"))
  center(preview_time(TIMES[i]),left,376,188,16,Color("ebfff8"))
  g.draw_rect(r,Color("ffe8ad") if hot else Color("927f58"),false,1.5)
  g.hit(r,land.take_break.bind(i))
 var tip=TIPS[selected] if town.room>=0 else "在路旁歇一歇，静候山色变换。"
 if town.room>=0 and land.weather_at(TIMES[selected],river.day+int(TIMES[selected]<=s.clock)) in [1,3]:
  tip=["檐下避雨，听听邱三和卢老爹打了什么赌。","茶馆能买花馍，客栈照常开讲。","卢老爹挑着担子回了客栈，鱼还热。",TIPS[3]][selected]
 center(tip,231,438,818,20,Color("ffe8ad"))
 var rain=land.next_rain()
 if rain>=0: choice("5　等雨 · "+preview_time(rain),284,473,266,land.wait_until.bind(rain))
 choice("再想想",830 if rain>=0 else 558,473,164,back)
 var help="街边候时只等天色。投宿可恢复精、神。" if town.room>=0 and town.room!=3 else "歇息后全队恢复精、神。"
 center(help+"　数字键 1–4 直达对应时辰。",225,562,830,16,Color("a5cabd"))

func map_pin(pt,desc,fn,active=false):
 var width=g.font.get_string_size(desc,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+34
 var r=Rect2(clampf(pt.x-width/2,96,804-width),pt.y-32,width,32)
 g.draw_colored_polygon(PackedVector2Array([pt-Vector2(6,1),pt+Vector2(0,7),pt+Vector2(6,-1)]),Color("ffe8ad"))
 g.draw_rect(r,Color("663524ec") if active else Color("0a2429ec"))
 g.draw_rect(r,Color("ffe8ad") if active or r.has_point(mouse) else Color("dbc594c9"),false,1)
 center(desc,r.position.x,pt.y-10,width,17,Color("ffe8ad") if active else Color("ebfff8"))
 g.hit(r.grow(3),fn)

func draw():
 if pane=="wait": return wait_panel()
 shell("云 桥 · 街 巷 图",1154,654)
 var r=Rect2(94,130,711,474)
 for i in range(2):
  choice(["云桥长街","东埠渡口"][i],94+i*132,79,122,switch_side.bind(i),side==i,36,17)
 choice(land.time_label(),963,79,196,enter.bind("wait"),false,36,16)
 pic(g.modules.street_art.street(side==1,river.period,river.wet),94,130,711,474)
 g.draw_rect(r,Color("ffe8ad"),false,1)
 if town.room==[0,river.QUAY][side]:
  var here=r.position+land.pos()*r.size/land.TILE
  g.draw_circle(here,9,Color("343840"))
  g.draw_circle(here,6,Color("fff0a2"))
  g.draw_arc(here,13+2*sin(elapsed*3),0,TAU,24,Color("ffe8ad"),1.6,true)
 for j in range(doors().size()):
  var p=doors()[j]
  var id=p[2]
  var title=d.places8[id].get_slice(" · ",0)
  var action=arrive.bind(id)
  map_pin(r.position+Vector2(p[0],p[1])*r.size/land.TILE,title,action,j==selected)
  var card=door_card(j)
  var top=card.position.y
  var col=Color("ffe8ad") if j==selected else Color("ebfff8")
  if j==selected: shade_rect(card,Color("47887a76"),Color("16333b33"),true)
  label("%d　%s"%[j+1,title],841,top+26,20,col)
  g.txt("歇业" if not river.trading(id) else PLACE_HINTS[id],968,top+26,15,Color("dfb67f") if not river.trading(id) else Color("b2d4c6"),200,HORIZONTAL_ALIGNMENT_RIGHT)
  label(river.hours(id),884,top+54,16,Color("a1c0b3"))
  g.draw_line(card.position+Vector2(0,68),card.end,Color("ae9a704c"))
  g.hit(card,action)
 if side==1:
  map_pin(Vector2(694,357),"水洞近路" if s.done.has("out30") else "上山 · 竹径",g.modules.trail30.go.bind(16,true) if s.done.has("out30") else g.modules.trail30.go.bind(14))
  map_pin(Vector2(552,500),"船夫周篙",visit_person.bind("boat"))
  choice("渡口 · 周篙",833,463,167,visit_person.bind("boat"))
  choice("去听泉谷",1012,463,167,river.exit_to_valley.bind(s.quay.search==3))
  text("商铺落闩后，可在门边等到开张。水神庙与渡口昼夜都能通行。",839,547,342,17,Color("b2d4c6"))
  map_pin(Vector2(172,399),"‹  回长街",town.enter.bind(0,Vector2(1324,429)))
 else:
  map_pin(Vector2(747,337),"东埠  ›",town.enter.bind(river.QUAY))
  if river.period==3: map_pin(Vector2(412,413),"看河灯" if s.quay.lantern else "放河灯",visit_person.bind("float"))
  elif s.quay.search!=4 and river.day!=s.quay.supper_day: map_pin(Vector2(289,350) if not river.wet else Vector2(130,302),"方嫂",visit_person.bind("washer"))
 label("← → 换街　↑ ↓ 选址　回车或数字键前往　方向键可中止寻路",100,654,16,Color("ebfff8"))
 choice("候时",908,622,128,enter.bind("wait"))
 choice("返回",1047,622,132,back)
