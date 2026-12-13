extends "res://tests/support/street.gd"
## 食摊日程 → 交易 → 存取 → 行囊 → 战斗。另测六味辨药、候雨与按键。
func run():
 start_street()
 s.cash=200
 var purse=s.cash
 check(d.bagItems.size()==40 and d.battleItems.size()==40,"two native tables aligned")
 for j in range(4):
  var id=36+j
  var place=[0,9,0,1][j]
  if j>0: land.take_break(j)
  town.enter(place)
  check(river.period==j and river.can_buy_food(),"served "+str(j))
  var f=river.FOOD[j]
  check(d.bagItems[id].id==id and d.battleItems[id].itemId==id,"matching food "+str(id))
  talk("food",6)
  check(chat.heading.begins_with(f[0]),"dish text")
  for k in range(3): press(KEY_1)
  press(KEY_ESCAPE)
  purse-=f[1]*3
  check(s.items[id]==3 and s.cash==purse and s.recent[0]==id,"purchase "+str(id))
  river.buy_food(36+(j+1)%4)
  check(s.cash==purse,"cannot buy other dish")
  load_back(1)
  check(s.items[id]==3 and s.recent[0]==id,"item saved")
  s.hp[0]=1
  s.mp[0]=0
  g.open_page(1,true)
  g.choose_cat(3)
  var selected=g.options().find(id)
  check(selected>=0,"food in satchel")
  g.pick(selected)
  if j==2: await shot("29_dish")
  press(KEY_ENTER)
  check(s.items[id]==2 and s.hp[0]==min(g.stats(0)[2],1+f[2]) and s.mp[0]==f[3],"eat "+str(j))
  press(KEY_ESCAPE)
  g.rest()
  g.consume(id)
  check(s.items[id]==2,"full party conserves food")
 check(q.taste==[0,1,2,3],"food notes")
 g.open_page(5,true)
 await shot("29_notes")
 press(KEY_ESCAPE)
 var coins=s.cash
 s.cash=0
 river.buy_food(39)
 check(s.items[39]==2,"zero coins")
 s.cash=coins
 town.enter(7)
 for id in chat.HERBS:
  s.items[id]=1
  var brew=d.recipes28[str(id)]
  var old=s.items[brew]
  talk("parcel",4)
  check(chat.heading.contains(d.bagItems[id].name),"identify "+str(id))
  if id==12: await shot("29_herb")
  press(KEY_2)
  check(s.items[id]==0 and s.items[brew]==old+1,"mix "+str(id))
  press(KEY_ESCAPE)
 check(s.brew==6,"craft counter")
 town.enter(-1)
 g.begin(4,1,1,"0:1")
 var ui=g.modules.arena
 var clash=g.modules.clash
 var who=g.actor
 if not check(not who.foe,"player starts"): return
 press(KEY_R)
 ui.select_filter(4)
 await shot("29_battle_food")
 check(ui.menu==4 and ui.cat==4,"food filter")
 for j in range(4):
  var id=36+j
  var f=river.FOOD[j]
  who.hp=1
  who.mp=0
  ui.use(d.battleItems[id])
  check(ui.pending==d.battleItems[id],"target "+f[0])
  ui.choose(who)
  if not check(g.fx and g.fx.skill==d.battleItems[id],"cast "+f[0]): return
  clash.impact(g.fx)
  check(s.items[id]==1 and who.hp==mini(who.max,1+f[2]) and who.mp==f[3],"effective "+f[0])
  g.fx={}
 check(s.cash==coins,"no accidental extra charges")
