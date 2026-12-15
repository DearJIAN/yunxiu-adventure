extends "res://systems/page.gd"
## 九重星阙。星印、精力比例、药品和待选路线只在本次登塔中延续。
const RANKS=["问星","夺曜","逆命"]
const BOXES=[Rect2(5,38,452,418),Rect2(467,4,546,448),Rect2(1017,0,518,456),Rect2(0,480,516,526),Rect2(518,454,469,550),Rect2(987,475,548,528)]
var view="home"
var ended={}
var tab=0
var tower: Dictionary:
 get: return x.starlit
var r:
 get: return tower.run

func enter(arg):
 if arg=="demo" and g.laboratory:
  tower.run=null
  start(0,553)
  if r!=null:
   r.merge({"floor":8,"pending":"","stars":[0,6,1,10,9],"gold":130},true)
   save()
 resume()

func resume():
 if r==null:
  view="home"
  return
 view="steps" if r.pending=="" else "pick" if r.pending=="bonus" else r.pending
 if view in ["pick","dream"] and not r.offered:
  offer(2 if view=="dream" else 3)
  if not r.offered and view=="pick": return advance()
  save()

func back():
 if view in ["info","log","leave","end"]: return resume()
 super.back()

func key(k):
 if k==KEY_ESCAPE: return back()
 if view=="home" and k in [KEY_1,KEY_2,KEY_3]: return start(k-KEY_1)
 if view=="steps" and k in [KEY_1,KEY_2]:
  var choices=d.paths19[r.floor]
  if k-KEY_1<choices.size(): step(choices[k-KEY_1])
 if view=="pick" and k in range(KEY_1,KEY_4+1):
  if k-KEY_1<r.offered.size(): take(r.offered[k-KEY_1])

func click(_p,b,pressed):
 if pressed and b==MOUSE_BUTTON_RIGHT: back()

func start(rank,seed_value=0):
 if r!=null or rank not in range(3): return
 if s.party.size()!=3: return say("请先在队伍中选三名同伴")
 tower.attempts+=1
 tower.run={"team":s.party.duplicate(),"seed":seed_value if seed_value else randi_range(1,2147483645),"rank":rank,"floor":0,"gold":48,"stars":[],"path":[],"score":0,"herb":3,"health":[[1000,1000],[1000,1000],[1000,1000]],"grace":true,"pending":"pick","offered":[0,4,6],"bought":[],"healed":false,"reroll":true}
 save()
 resume()

func has(i):
 return r!=null and i in r.stars

func offer(n,exclude=[]):
 var bag=range(18).filter(func(i):return not has(i) and not i in exclude)
 r.offered=[]
 while r.offered.size()<n and bag:
  r.seed=(r.seed*48271)%2147483647
  r.offered.append(bag.pop_at(floori((r.seed/2147483647.0)*bag.size())))

func roll():
 if view!="pick" or not r.reroll: return
 var last=r.offered
 r.reroll=false
 offer(last.size(),last)
 if not r.offered: r.offered=last
 save()

func receive(i):
 if i in r.stars or i not in range(18): return
 r.stars.append(i)
 if not i in tower.gallery: tower.gallery.append(i)
 g.modules.music.chime("confirm")

func take(i):
 if i not in r.offered or i in r.stars: return
 match view:
  "pick":
   receive(i)
   if r.path: return advance()
   r.pending=""
   r.offered=[]
   r.reroll=true
   save()
   resume()
  "dream":
   if i==r.offered[0]:
    for pair in r.health: pair[0]=maxi(1,roundi(pair[0]*0.75))
   else:
    if r.gold<40: return say("星铢不足")
    r.gold-=40
   receive(i)
   advance()
  "shop": buy("star",i)

func buy(kind,id=-1):
 if view!="shop": return
 var price={"pill":18,"heal":38,"star":65}[kind]
 if r.gold<price: return say("星铢不足，换一样试试")
 if kind=="star" and id in r.offered and not has(id):
  receive(id)
  r.bought.append(id)
 elif kind=="pill" and r.herb<9: r.herb+=1
 elif kind=="heal" and not r.healed:
  rest(400,400)
  r.healed=true
 else: return
 r.gold-=price
 save()

func gift():
 if view!="dream": return
 r.herb=mini(9,r.herb+2)
 advance()

func revive():
 if view!="retry" or not r.grace: return
 r.grace=false
 r.pending=""
 rest(1000,1000)
 save()
 resume()

func rest(h,m):
 for pair in r.health:
  pair[0]=mini(1000,pair[0]+h)
  pair[1]=mini(1000,pair[1]+m)

func foes(key):
 var n=r.floor
 var j=n/3
 if key=="king": return [[3,0],[4,1,0],[5,2,1]][j]
 var ids=[(r.seed+n)%3,(r.seed+1+2*n)%3,(r.seed+2+n)%3]
 if not j: ids.pop_back()
 if key=="risk": ids.append(4 if j==2 else 3)
 return ids

func step(key):
 if view!="steps" or r.pending or not key in d.paths19[r.floor]: return
 if key in ["road","risk","king"]:
  var ids=foes(key)
  var tex=g.picture("sky19")
  var half=tex.get_height()/2
  g.trial("spire",{"type":5,"n":s.level,"size":ids.size(),"party":r.team,"route":key,"creatures":ids,"stage":["sky19",0,half+2 if r.floor>4 else 0,tex.get_width(),half-3],"title":"第 %d 重 · %s"%[r.floor+1,d.floors19[r.floor]]})
  return
 r.path.append(key)
 r.bought=[]
 r.healed=false
 match key:
  "shop","altar":
   r.pending="shop" if key=="shop" else "pick"
   offer(3)
  "dream":
   r.pending="dream"
   offer(2)
  "spring":
   rest(500,1000)
   r.herb=mini(9,r.herb+2)
   return advance()
 save()
 resume()

func advance():
 r.floor+=1
 r.pending=""
 r.score+=50*(r.rank+1)
 r.offered=[]
 r.reroll=true
 r.bought=[]
 r.healed=false
 if r.floor>tower.record[r.rank]:
  tower.record[r.rank]=r.floor
  s.dust+=5*(r.rank+1)
 if r.floor>=9: return finish(true)
 save()
 resume()

func finish(win=false):
 if r==null or not win and view not in ["retry","leave"]: return
 var bonus=(45 if tower.wins[r.rank] else 155)*(r.rank+1) if win else 0
 if win:
  tower.wins[r.rank]+=1
  r.score+=500*(r.rank+1)
  s.dust+=bonus
  s.cash+=320*(r.rank+1)
  g.modules.music.chime("win")
 tower.high=maxi(tower.high,r.score)
 ended={"win":win,"bonus":bonus,"run":r}
 tower.run=null
 save()
 view="end"

func trial_start():
 var n=s.level
 var stage=r.floor/8.0
 var scale=[1.02,1.9,3.25][r.rank]*(0.84+0.48*stage)
 s.items.fill(0)
 s.items[0]=r.herb
 for u in g.allies:
  var ratio=r.health[u.i]
  if has(0): u.atk*=1.2
  if has(1): u.def*=1.28
  if has(2): u.spd*=1.25
  if has(5): u.v[5]+=28
  if has(8): u.v[6]+=13
  if has(9): u.max=roundi(u.max*1.28)
  if has(12):
   u.atk*=1.14
   u.spd*=1.12
  u.next=g.period(u)*(0.55 if has(10) else 1.0)
  u.hp=maxi(1,roundi(u.max*ratio[0]/1000.0))
  u.mp=mini(u.cap,roundi(u.cap*ratio[1]/1000.0)+(18 if has(16) else 0))
  if has(4):g.modules.clash.shield(u,0.22)
 for v in g.mobs:
  var i=g.battle.creatures[v.i]
  v.star=i
  v.tall=true
  v.king=not v.i and g.battle.route=="king"
  v.name=d.starMobs19[i][0]
  v.el=d.starMobs19[i][1]
  v.trait=""
  v.max=roundi((84+n*28)*scale*[0.8,1,0.93,1.23,1.26,1.4][i]*(2.2 if v.king else 1.0))
  v.hp=v.max
  v.atk=roundi((14+n*4)*(0.91+stage*0.55)*[1.05,1.83,2.65][r.rank]*[0.65,0.91,0.87,1,1,1.3][i])
  v.def=roundi(n*scale)
  v.spd=[76,123,102,72,95,113][i]+n*2+r.rank*13
  v.next=g.period(v)
  if i==3: g.modules.clash.shield(v,0.23)

func trial_damage(u,v,f,n):
 if u.foe: return n*(0.85 if has(15) else 1.0)
 var amount=n*1.0
 if has(7) and u.turns==1: amount*=1.75
 if has(13) and v.hp*2<v.max: amount*=1.48
 if has(14) and f.skill.target=="foe": amount*=1.27
 return amount

func trial_before(u):
 if u.foe: return
 if has(3): g.modules.clash.heal(u,0,5)
 if has(6): g.modules.clash.heal(u,u.max*0.06,0)

func trial_intent(u,turn):
 var i=u.star
 var third=turn%3==0
 var storm=third and i in [2,5]
 var spell=d.normal.duplicate()
 spell.name=d.starMobs19[i][3]
 spell.el=u.el
 spell.power=1.26 if storm else 1.36 if third else 1.0
 spell.target="all" if storm else "foe"
 spell.heavy=third
 spell.hits=3 if storm else 1
 if i==1 and turn%2==0: spell.bad="poison"
 if i==4 and third: spell.bad="ice"
 spell.chance=1.0
 return spell

func trial_after(u,f):
 var boss=g.mobs[0]
 if boss.star==5 and boss.hp and boss.hp*2<=boss.max and not boss.get("fury",false):
  boss.fury=true
  boss.atk*=1.32
  boss.spd*=1.3
  boss.next=g.now+(boss.next-g.now)/1.3
  g.pop(boss,"蚀月","ffd272",true)
 if not u.foe or f.skip or u.status.get("seal",0) or not u.hp: return 1.0
 if u.star==3 and u.turns%3==0:
  g.modules.clash.shield(u,0.15)
  g.pop(u,"重铸","ffdeaa")
 if u.star==0 or u.star==4 and u.turns%2==0:
  var live=g.live(g.mobs)
  for v in ([g.weakest(live)] if not u.star else live):
   g.modules.clash.heal(v,ceili(v.max*(0.09 if not u.star else 0.075)))
 return 1.0

func trial_hint():
 return d.starMobs19[g.mobs[0].star][2]+"　丹药 %d"%s.items[0]

func trial_portrait(v,p,radius):
 crop("guard19",BOXES[v.star],Rect2(p-Vector2.ONE*radius,Vector2.ONE*2*radius))
 return true

func trial_sprite(v,p,h,pose,alpha):
 var i=v.star
 var box=BOXES[i]
 var action=sin(PI*g.fx.time/g.fx.len) if g.fx and g.actor.id==v.id else 0
 var pulse=sin((g.clock+v.i*2)*(5 if i==0 else 2))
 var w=h*box.size.x/box.size.y
 g.draw_set_transform(p-Vector2(action*w*0.22,h*(0.5+pulse*(0.085 if i==2 else 0.029))),pulse*0.032+(0.076 if pose==2 else 0.0))
 crop("guard19",box,Rect2(-w/2,-h/2,w,h),Color(1,1,1,alpha))
 g.draw_set_transform(Vector2.ZERO)
 return true

func trial_weather():
 for j in range(55):
  var t=fposmod(g.clock*0.16+j*0.326,1)
  var p=Vector2(fposmod(1280+j*137-t*1280*0.14,1280),360*t)
  g.draw_line(p,p+Vector2(1,-2)*(j%7),Color(0.89,0.97,1,0.8*sin(t*PI)),1+j%2,true)

func result(win,rec):
 for id in rec.creatures:
  if not id in tower.bestiary: tower.bestiary.append(id)
 if not win:
  if rec.lost: r.pending="retry"
  save()
  resume()
  if not rec.lost: say("已回到战前，丹药和体力已还原")
  return
 var risk=rec.route=="risk"
 var gold=(66 if risk else 34)+(18 if has(11) else 0)
 r.health=g.allies.map(func(u):return [roundi(1000.0*u.hp/u.max),roundi(1000.0*u.mp/maxi(1,u.cap))])
 rest(260 if has(17) else 100,150)
 r.herb=rec.items[0]
 r.path.append(rec.route)
 r.gold+=gold
 r.score+=(130 if risk else 180 if rec.route=="king" else 80)*(r.rank+1)
 if r.floor==8: return advance()
 r.pending="pick"
 offer(4 if risk else 3)
 save()
 resume()
 say("战胜星灵 · 星铢 +%d"%gold)

func go(id):
 view=id

func archive(i=0):
 tab=i
 view="log"

func draw():
 match view:
  "home": home()
  "steps": steps()
  "pick","shop","dream": print_stars()
  "log": journal()
  "info": rules()
  "end","leave","retry": ending()

func window(title,w,h):
 cover("tower19",VIEW,Color.WHITE,Vector2(0.5,0.0))
 shade_rect(VIEW,Color("06142b4a"),Color("05071b88"))
 var box=Rect2((1280-w)/2.0,(720-h)/2.0,w,h)
 g.draw_rect(box.grow(4),Color("0a143294"))
 shade_rect(box,Color("101930fa"),Color("112c49fa"))
 shade_rect(box,Color("08132300"),Color("28203c86"),true)
 g.draw_rect(box,Color("f9dca185"),false,1)
 center("—  "+title+"  —",box.position.x,box.position.y+48,w,27,Color("ffe8ad"))
 center("×",box.end.x-44,box.position.y+34,36,23,Color("ffe8ad"))
 g.hit(Rect2(box.end.x-49,box.position.y+4,44,39),back)

func sky(box,caption,sub):
 cover("tower19",box,Color.WHITE,Vector2(0.5,0.04))
 shade_rect(box,Color("02142d00"),Color("02142df4"))
 g.draw_rect(box,Color("fcd48d55"),false,1)
 center(caption,box.position.x,box.end.y-60,box.size.x,18,Color("ebfff8"))
 center(sub,box.position.x,box.end.y-27,box.size.x,15,Color("ffe8ad"))

func glass(box,fn,active=false,enabled=true):
 var hot=enabled and box.has_point(mouse)
 shade_rect(box,Color("335278" if hot or active else "213f5c"),Color("483b5e" if hot or active else "14243c"),true)
 g.draw_rect(box,Color("ffe8ad") if hot or active else Color("d1f5f966"),false,1.2)
 if enabled: g.hit(box,fn)

func home():
 window("九 重 星 阙",796,557)
 sky(Rect2(274,158,732,188),"“走到塔顶的人，能看到自己从未走过的那条路。”","星印 %d/18　星灵 %d/6　最高 %d 分"%[tower.gallery.size(),tower.bestiary.size(),tower.high])
 for i in range(3):
  var left=274+248*i
  glass(Rect2(left,361,236,123),start.bind(i))
  center(RANKS[i],left,405,236,23,Color("ffe8ad"))
  center(["寻路初体验","强敌与消耗","留给精修队伍"][i],left,437,236,16,Color("ebfff8"))
  center("最佳 %d 层　登顶 %d 次"%[tower.record[i],tower.wins[i]],left,462,236,14,Color("a1ebeb"))
 for j in range(s.party.size()):
  var h=s.party[j]
  var left=640-s.party.size()*58+j*116
  g.modules.seasons.portrait(d.role14[h],Rect2(left,502,46,46))
  label(d.people[h],left+54,532,16,Color("ebfff8"))
 choice("玩法",423,572,86,go.bind("info"),false,37,16)
 choice("星图册",521,572,104,archive,false,37,16)
 choice("调整队伍",639,572,121,g.open_page.bind(0),false,37,16)
 choice("返回",774,572,84,back,true,37,16)

func stats(y):
 label("%s　·　%d 分"%[RANKS[r.rank],r.score],246,y,17,Color("ebfff8"))
 label("星铢 %d　丹药 %d　续命 %s"%[r.gold,r.herb,"壹" if r.grace else "无"],690,y,17,Color("ffe8ad"),340,HORIZONTAL_ALIGNMENT_RIGHT)

func trail(y):
 for i in range(9):
  var pt=Vector2(285+i*89,y)
  var here=r.floor if r!=null else 0
  var active=here==i
  if i<8: g.draw_line(pt,pt+Vector2(89,0),Color("6d91a8"),1.5)
  g.draw_circle(pt,12 if active else 8,Color("947447" if here>=i else "1d415f"),true,-1,true)
  g.draw_arc(pt,12 if active else 8,0,TAU,26,Color("ffe8ad") if here>=i else Color("6d91a8"),1.4,true)
  center(d.floors19[i],pt.x-42,y+35,84,17,Color("ffe8ad") if active else Color("ebfff8"))

func steps():
 window("第 %d 重　·　%s"%[r.floor+1,d.floors19[r.floor]],860,581)
 stats(161)
 trail(197)
 var paths=d.paths19[r.floor]
 for i in range(paths.size()):
  var key=paths[i]
  var left=640-paths.size()*202+i*404
  var width=391
  var info=d.pathInfo19[key]
  glass(Rect2(left,258,width,186),step.bind(key))
  center(info[0],left,294,width,22,Color("ffe8ad"))
  if key in ["road","risk","king"]:
   var ids=foes(key)
   for j in range(ids.size()):
    var pos=left+width/2-ids.size()*44+88*j
    crop("guard19",BOXES[ids[j]],Rect2(pos+16,302,56,58))
    center(d.starMobs19[ids[j]][0],pos,381,88,14,Color("ebfff8"))
  else: g.tile("tactics",{"shop":19,"altar":22,"dream":9,"spring":5}[key],6,4,Vector2(left+196,343),69)
  text(info[1],left+24,411,345,15,Color("ebfff8"))
 for j in range(3):
  var left=251+267*j
  var h=r.team[j]
  g.modules.seasons.portrait(d.role14[h],Rect2(left,470,57,57))
  label("%s　%d%%"%[d.people[h],ceili(r.health[j][0]/10.0)],left+71,487,17,Color("ebfff8"))
  meter(left+71,498,167,8,r.health[j][0],1000,Color("eb7868"))
  meter(left+71,512,167,8,r.health[j][1],1000,Color("68bcf6"))
 choice("星印 %d"%r.stars.size(),379,567,122,archive)
 choice("玩法",512,567,97,go.bind("info"))
 choice("放弃本次",622,567,146,go.bind("leave"))
 choice("暂离",781,567,125,back,true)

func print_stars():
 var shop=view=="shop"
 var dream=view=="dream"
 var first=r.path.is_empty()
 window("星市" if shop else "过客 · 五年后的信" if dream else "向星而行" if first else "星落如雨",865,596)
 stats(156)
 var count=r.offered.size()
 if dream: sky(Rect2(247,175,785,129),"来信没有落款。纸上只有你的笔迹。","“若你走到一口枯井旁，别急着赶路。看一眼倒影，选你真正愿意付的代价。”")
 var width=mini(321,792/maxi(1,count))
 for k in range(count):
  var id=r.offered[k]
  var item=d.stars19[id]
  var left=640-count*width/2+k*width
  var box=Rect2(left+5,326 if dream else 198,width-10,178 if dream else 233)
  glass(box,take.bind(id),false,not has(id))
  var mid=box.get_center().x
  var y=box.position.y
  g.tile("tactics",item[2],6,4,Vector2(mid,y+(36 if dream else 61)),53 if dream else 74)
  center(item[0],left,y+(90 if dream else 135),width,21,Color("ffe8ad"))
  if dream: center(item[1],left,y+121,width,16,Color("ebfff8"))
  else: text(item[1],left+26,y+173,width-49,16,Color("ebfff8"))
  if shop: center("已换取" if has(id) else "65 星铢",left,y+216,width,16,Color("ffe8ad"))
  if dream: center("撕去一角 · 每人付出当前精力的 25%" if not k else "投入井里 · 付出 40 星铢",left,y+155,width,16,Color("ffe8ad"))
 if shop:
  choice("丹药　18 星铢",385,470,198,buy.bind("pill"),false,39,17,r.herb<9)
  choice("全队恢复四成　38 星铢",602,470,273,buy.bind("heal"),false,39,17,not r.healed)
  choice("前往下一重",703,576,162,advance,true)
 elif dream: choice("取两枚丹药",707,576,168,gift,true)
 else:
  center("任选一枚，持续至本次登塔结束。"+("首次选择决定起手，日后可自由组合。" if first else "暂离会保留眼前的星印。"),240,494,800,17,Color("ebfff8"))
  choice("另换一批 · 免费",705,576,178,roll,false,39,17,r.reroll)
 choice("查看星图",395,576,154,archive)
 choice("暂离",564,576,128,back)

func rules():
 window("指尖星河",839,528)
 trail(190)
 text("按 9 进入星阙。携三人登塔，初始精、神充满，带三枚丹药。精、神与药品只在塔内延续，不会扣掉行囊里的药。",273,289,729,19,Color("ebfff8"))
 text("每三重有守星者。检查对手后再选路线。每胜一场恢复 10% 精力与 15% 神，战败可点亮一次命灯。主动撤退会回到战前。",273,379,729,19,Color("ebfff8"))
 text("每种难度每层首次通过得 5 / 10 / 15 星砂。登顶另有奖励。可暂离去强化装备，返塔仍由原三人出战。",273,465,729,19,Color("ffe8ad"))
 choice("星图册",486,550,147,archive)
 choice("返回星阙",645,550,152,resume,true)

func journal():
 window("星图册",940,644)
 choice("星印 %d/18"%tower.gallery.size(),472,106,160,archive.bind(0),not tab)
 choice("星灵 %d/6"%tower.bestiary.size(),647,106,161,archive.bind(1),tab==1)
 var list=d.starMobs19 if tab else d.stars19
 for i in range(list.size()):
  var item=list[i]
  var box=Rect2(204+i%3*294,165+i/3*(204 if tab else 72),284,189 if tab else 67)
  var owned=i in tower.bestiary if tab else i in tower.gallery
  var on=not tab and has(i)
  g.draw_rect(box,Color("345061" if on else "122339a4"))
  if on: g.draw_rect(box,Color("ffe8ad"),false,1)
  var left=box.position.x
  var y=box.position.y
  if not owned:
   center("尚未遇见" if tab else "未点亮",left,box.get_center().y+6,box.size.x,17,Color("89a5b9"))
  elif tab:
   crop("guard19",BOXES[i],Rect2(left+95,y+4,89,86))
   center(item[0],left,y+110,284,19,Color("ffe8ad"))
   text(item[2],left+20,y+140,245,15,Color("ebfff8"))
  else:
   g.tile("tactics",item[2],6,4,Vector2(left+34,y+33),47)
   label(item[0]+(" · 本次" if on else ""),left+66,y+21,16,Color("ffe8ad"))
   text(item[1],left+66,y+42,208,14,Color("ebfff8"))
 choice("返回星阙",551,615,177,resume,true)

func ending():
 var end=view=="end"
 var retry=view=="retry"
 var t=ended.run if end else r
 window(("星河在手" if ended.win else "归来仍是少年") if end else "命灯" if retry else "放弃本次登塔",756,401)
 var title="%s　·　抵达 %d 层　·　%d 分"%[RANKS[t.rank],t.floor,t.score]
 var sub="尚有一盏命灯，点亮后回满精、神再战，保留星印。" if retry and t.grace else "命灯已经燃尽。下一次，记得先击败会治疗的星灵。" if retry else "将结束本次登塔。若只是暂离，点击返回就能保留路线。"
 if end: sub="星砂 +%d　　铜钱 +%d"%[ended.bonus,320*(t.rank+1)] if ended.win else "星图册保留了这一程遇见的星灵与星印。"
 sky(Rect2(293,233,694,183),title,sub)
 if end: choice("返回星阙",546,479,184,resume,true)
 else:
  choice("结束登塔",470,470,162,finish)
  if retry and t.grace: choice("点亮命灯",646,470,164,revive,true)
  else: choice("暂离" if retry else "返回",646,470,164,back,true)
