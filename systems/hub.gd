extends "res://systems/page.gd"
## 行囊百事、山河长卷、江湖称号。进度从各自的行旅记录读取。
const GO=["chapters","case","feast","seasons","manuals","practice","team","spire","tides","tides","frost","frost","album","realm","sail","fish","music","house","gear","theatre"]
const SHORT=["town","manual","journal","save","practice","chapters","frost","house","tides","music","seasons","lab"]
var atlas=false
var pane="drawer"
var active_id=0
var opened_from_drawer=false
var values=[]
var badges=[]
var a: Dictionary:
 get: return x.album23

func enter(arg):
 recount()
 opened_from_drawer=arg!="atlas"
 if arg=="atlas": select_region(a.region)
 else: set_pane("drawer")

func set_pane(id):
 pane=id
 atlas=id!="drawer"

func back():
 if pane in ["titles","list"]: return set_pane("atlas")
 if atlas and opened_from_drawer: return set_pane("drawer")
 super.back()

func key(k):
 match k:
  KEY_ESCAPE,KEY_O: back()
  KEY_0:
   if atlas: back()
   else: select_region(a.region)
  KEY_LEFT,KEY_RIGHT:
   if atlas: select_region(cycle(a.region+(1 if k==KEY_RIGHT else -1),8))
  KEY_UP,KEY_DOWN:
   var ids=card_ids(a.region)
   if atlas: active_id=ids[cycle(ids.find(active_id)+(1 if k==KEY_DOWN else -1),ids.size())]
  KEY_ENTER,KEY_SPACE:
   if pane=="atlas": go(active_id)

func recount():
 var clues=0
 var schools=0
 var ascent=0
 var photos=0
 var gold=0
 var scenes=0
 var tails=0
 for act in x.rainCase.cases: clues+=act.seen.size()
 for h in s.schools: schools+=h.size()
 for j in x.starlit.record: ascent+=j
 for best in x.wildbook.best:
  if best:
   photos+=1
   if best.score>=90: gold+=1
 for play in x.theatre.plays:
  scenes+=play.scene
  tails+=(play.ends&1)+(play.ends>>1)
 var invitations=x.invites.rows.filter(func(r):return r.end>=0).size()
 var trips=x.seasons.filter(func(r):return r.step>=7).size()
 var fish=x.fishing.count.filter(func(t):return t>0).size()
 var seals=0
 for j in range(3,7): seals+=g.count_done(j,15)
 values=[[s.phase+s.step,42],[clues,18],[invitations,7],[trips,4],[s.heart.size(),12],[schools,64],[x.union.uses.size(),7],[ascent,27],[10-x.tides.marks.count(0),10],[x.tides.ends.size(),4],[min(x.union.victories,1),1],[x.union.chain.size(),6],[photos,14],[seals,4],[x.seaway.phase,d.story16.size()],[fish,16],[],[x.house.pets.filter(func(q):return q.caught).size(),6],[s.collection.size(),d.gear.size()],[scenes,12]]
 badges=[s.phase>=7,trips==4,x.rainCase.gate,x.seaway.phase>=d.story16.size(),fish==16,x.starlit.record.has(9),x.invites.served,gold==14,s.heart.size()==12,x.tides.ends.size()==4,tails==8]
 s.nameplate=d.titles23[a.title][0] if a.title>=0 and a.title<badges.size() and badges[a.title] else ""

func done(i):
 return not values[i].is_empty() and values[i][0]>=values[i][1]

func summary(i):
 if not allowed(i): return "随主线开启"
 if values[i].is_empty(): return "随时聆听"
 return ("✓ " if done(i) else "")+"%d / %d"%values[i]

func allowed(i):
 var gate=d.cardGates23[i]
 return not gate or g.gate(gate)

func card_ids(id):
 return range(20).filter(func(j):return d.cards23[j][0]==id)

func show_card(i):
 select_region(d.cards23[i][0],i)

func select_region(j,id=-1):
 recount()
 set_pane("atlas")
 a.region=clampi(j,0,7)
 if not a.region in a.visited: a.visited.append(a.region)
 var items=card_ids(a.region)
 active_id=items[0]
 for i in items:
  if not done(i):
   active_id=i
   break
 if a.pin in items: active_id=a.pin
 if id in items: active_id=id
 save()

func pin():
 a.pin=-1 if a.pin==active_id else active_id
 save()
 say("已置顶到探索界面" if a.pin>=0 else "已恢复主线入口")

func recommend():
 var next=-1
 for index in [0,4,3,1,7,12,14,15,2,19,13,17,8,9,5,10,11,18,6]:
  if active_id==index or done(index) or not allowed(index): continue
  if next==-1: next=index
  if not values[index][0]:
   next=index
   break
 show_card(max(0,next))

func wear(j):
 if j>=0 and not badges[j]: return
 a.title=j
 recount()
 save()
 g.modules.music.chime("confirm")

func go(j):
 if not allowed(j): return say(d.gateTable[d.cardGates23[j]].hint)
 if j==0:
  if s.phase and s.step<35: return g.track()
  return open("chapters")
 if j==6: return g.open_page(0)
 if j==18: return open("forge")
 open(GO[j],{9:"archive",11:"demo"}.get(j))

func short(j):
 if j==0: return g.open_page(7)
 if j==3: return g.open_page(6)
 open(SHORT[j],"log" if j==5 else null)

func drawer():
 var cards=[]
 for j in [14,15,1,7]:
  if allowed(j): cards.append(j)
 var twins=[]
 if allowed(2): twins.append(2)
 if allowed(12): twins.append(12)
 var buttons=[]
 for j in range(12):
  if g.gate("grow" if j==4 else SHORT[j]): buttons.append(j)
 var height=min(698,225+ceili(buttons.size()/3.0)*66+(82 if cards else 0)+(52 if twins else 0)+(50 if allowed(19) else 0))
 shell("行 囊 百 事",715,height)
 var y=(720-height)/2+83
 label(g.modules.cloud.location(s)+("　·　测试档" if g.laboratory else "　·　第 %d 周目"%x.tides.cycle),313,y,16,WHITE)
 label("铜钱 %d　 星砂 %d"%[s.cash,s.dust],719,y,16,GOLD,251,HORIZONTAL_ALIGNMENT_RIGHT)
 y+=13
 plaque("山河长卷　·　0　　　　"+(s.nameplate if s.nameplate else "全境进度 · 置顶目标")+"　›","","scroll23",Rect2(313,y,654,44),select_region.bind(a.region))
 y+=55
 if cards:
  var w=660.0/cards.size()
  for i in range(cards.size()):
   var j=cards[i]
   var art={14:"ocean16",15:"water17",1:"inn18",7:"sky19"}[j]
   var title={14:"远航",15:"垂钓",1:"探案",7:"登塔"}[j]
   plaque(d.cards23[j][1],title+"　·　"+d.cards23[j][2],art,Rect2(313+i*w,y,w-6,73),go.bind(j))
  y+=82
 if twins:
  var w=660.0/twins.size()
  for i in range(twins.size()):
   var j=twins[i]
   plaque(d.cards23[j][1]+" · "+d.cards23[j][2]+"　"+summary(j),"","feast20" if j==2 else "forest21",Rect2(313+i*w,y,w-6,43),go.bind(j))
  y+=52
 if allowed(19):
  plaque("灯影拾年　·　5　　　　　　　点灯 "+summary(19)+"　›","","stage18",Rect2(313,y,654,42),go.bind(19))
  y+=50
 for index in range(buttons.size()):
  var i=buttons[index]
  var entry=d.short15[i]
  var r=Rect2(313+index%3*221,y+index/3*66,212,57)
  g.draw_rect(r,Color("2b5454ad") if r.has_point(mouse) else Color("162d32db"))
  g.draw_rect(r,Color("b4975775"),false,1)
  var stamp=Rect2(r.position+Vector2(13,12),Vector2(32,32))
  svg(entry[0],'<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" fill="none" stroke="#f3e8bb" stroke-width="1.6" stroke-linejoin="round" stroke-linecap="round"><path d="'+d.marks15[entry[0]]+'"/></svg>',stamp)
  label(entry[1],r.position.x+57,r.position.y+34,17,GOLD)
  g.draw_rect(Rect2(r.position+Vector2(166,16),Vector2(31,25)),Color("a6c7be75"),false,1)
  center(entry[2],r.position.x+166,r.position.y+34,31,14,WHITE)
  g.hit(r,short.bind(i))
 var base_y=360+height/2-53
 if not g.laboratory: choice("回到封面",489,base_y,138,g.home,false,35)
 choice("返回旅途",646,base_y,138,back,true,35)
 if buttons.size()<12: label("更多玩法随主线开启",806,base_y+21,14,Color("8dbdb1"))

func land():
 shell("山 河 长 卷",1126,674)
 var r=Rect2(105,118,636,482)
 label(d.people[s.lead]+"　·　"+(s.nameplate if s.nameplate else "云桥旅人"),108,97,17,WHITE)
 label("第 %d 周目　·　长卷 %d / 8"%[x.tides.cycle,a.visited.size()],881,97,17,GOLD,288,HORIZONTAL_ALIGNMENT_RIGHT)
 pic("scroll23",105,118,636,482)
 var last=null
 for j in d.route23:
  var info=d.regions23[j]
  var pt=r.position+Vector2(info[1],info[2])*r.size/100.0
  if last!=null:
   g.draw_dashed_line(last,pt,Color("183336be"),4,10,true)
   g.draw_dashed_line(last,pt,GOLD,2,10,true)
  last=pt
 for j in range(8):
  var info=d.regions23[j]
  var pt=r.position+Vector2(info[1],info[2])*r.size/100.0
  var active=a.region==j
  var title=("◆ " if active else ("✦ " if j in a.visited else "◇ "))+info[0]
  choice(title,pt.x-58,pt.y-19,116,select_region.bind(j),active)
  if j==0 and s.step<35: center("主线",pt.x-39,pt.y+36,78,15,GOLD)
 var ids=card_ids(a.region)
 var y=118
 for i in ids:
  choice(("★ " if a.pin==i else "")+d.cards23[i][1]+"　　　　"+summary(i),760,y,408,show_card.bind(i),i==active_id,41,17)
  y+=46
 var item=d.cards23[active_id]
 var header=d.regions23[a.region]
 var val=values[active_id]
 dark(760,y+8,408,593-y)
 label(header[3]+"　·　"+header[0],778,y+39,16,Color("a3d6c5"))
 var copy=g.objective() if not active_id else item[1]
 label(copy,777,y+74,22,GOLD,381)
 if val and allowed(active_id): meter(778,y+89,366,6,val[0],val[1],Color("d9bd77"))
 text(item[4]+("（"+d.gateTable[d.cardGates23[active_id]].hint+"）" if not allowed(active_id) else ""),778,y+124,366,17,WHITE)
 choice("取消置顶" if a.pin==active_id else "☆ 置顶",782,537,105,pin)
 if active_id!=16: choice("图解",900,537,95,open.bind("manual",item[3]))
 choice("前往 "+item[2] if allowed(active_id) else "尚未开启",1009,537,134,go.bind(active_id),allowed(active_id))
 choice("江湖称号",334,631,141,set_pane.bind("titles"))
 choice("全部进度",490,631,141,set_pane.bind("list"))
 choice("帮我推荐",646,631,141,recommend)
 choice("返回旅途",802,631,141,back)

func list_view():
 shell("行 旅 足 迹",997,651)
 for i in range(20):
  row("["+d.cards23[i][2]+"]　"+d.cards23[i][1],summary(i),174+i%4*235,118+i/4*92,222,show_card.bind(i),a.pin==i,79)
 choice("回到长卷",563,603,154,set_pane.bind("atlas"),true)

func trophies():
 shell("江 湖 称 号",898,640)
 center(d.people[s.lead]+"　·　"+(s.nameplate if s.nameplate else "云桥旅人"),230,139,820,27,GOLD)
 for j in range(11):
  var t=d.titles23[j]
  row(t[0]+"　·　"+("已佩戴" if a.title==j else ("佩戴" if badges[j] else "未获得")),t[1],225+j%3*281,174+j/3*97,269,wear.bind(j),a.title==j,83)
 choice("卸下",493,599,133,wear.bind(-1))
 choice("长卷",650,599,133,set_pane.bind("atlas"),true)

func draw():
 match pane:
  "drawer": drawer()
  "list": list_view()
  "titles": trophies()
  _: land()
