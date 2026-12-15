extends "res://systems/page.gd"
## 街巷速览、五家商铺、散件与信物，以及野外拾获。
const GOODS={0:[20,21,22,23,32,33],3:[24,25,26,27,34,35],4:[12,13,14,15,28,29]}
const RECIPES=[
 ["炼制凝露丹 × 2","月露草 × 2",8,2,0,0],
 ["炼制赤血丹 × 1","月露草 × 1 · 青晶矿 × 1",10,1,1,4],
 ["炼制磐石散 × 1","青晶矿 × 2",10,0,2,5],
 ["炼制回春散","月露草 × 3 · 当场恢复全队",12,3,0,-1],
 ["炼制聚灵丹","月露草 × 1 · 青晶矿 × 2 · 经验 +40",15,1,2,-2],
 ["炼制星辉丹","青晶矿 × 3 · 星砂 +25",10,0,3,-3]]
var index=-1
var start=0
var confirm_id=-1
var greeting=false
var pickup=[]
var from_shelf=false
var craft:
 get: return g.modules.craft

func enter(arg):
 confirm_id=-1
 start=0
 greeting=false
 from_shelf=arg is int and arg==5
 pickup=[]
 if arg is Array:
  pickup=arg
  index=6
  g.hero=s.lead
  return
 if arg==1:
  index=-1
  return open("practice",4)
 if arg==3 and not g.modules.river.trading(6):
  index=-1
  return open("neighbors",["closed",6])
 index=-1 if arg==null else arg

func back():
 if confirm_id>=0: confirm_id=-1
 elif greeting: overview()
 elif index==6 or (index==5 and from_shelf): super.back()
 elif index==5: enter(2)
 elif index>=0: overview()
 else: super.back()

func overview():
 enter(null)

func key(k):
 match k:
  KEY_ESCAPE,KEY_C: back()
  KEY_UP,KEY_DOWN: scroll(1 if k==KEY_DOWN else -1)
  KEY_LEFT,KEY_RIGHT,KEY_PAGEUP,KEY_PAGEDOWN: scroll(4 if k in [KEY_RIGHT,KEY_PAGEDOWN] else -4)
  KEY_ENTER,KEY_SPACE:
   if greeting: enter(index)
   elif index==6: back()

func click(_at,b,pressed):
 if pressed and b in [4,5]: scroll(2*b-9)

func scroll(delta):
 start=max(0,start+delta)

func wallet(y):
 center("铜钱 %d　 月露草 %d　 青晶矿 %d　 凝露丹 %d　 星砂 %d"%[s.cash,s.leaf,s.ore,s.items[0],s.dust],258,y,765,15,GOLD)

func greet(id):
 if id==3 and not g.modules.river.trading(6): return open("neighbors",["closed",6])
 index=id
 greeting=true

func hunt(kind):
 var target={}
 var nearest=INF
 for item in g.objects:
  if item.type==kind and g.available(item):
   var distance=g.xy(item).distance_to(g.pos())
   if distance<nearest:
    nearest=distance
    target=item
 if not target: return say("本境已采完，野外等待约一分钟或去其他场景")
 g.modules.town.enter(-1)
 g.modules.land.pursue(g.xy(target),target.key)
 say("前往采集 · "+("月露草" if kind==19 else "青晶矿"))

func town():
 shell("云　桥　镇",800,610)
 wallet(131)
 var r=Rect2(284,146,712,404)
 pic("town",284,146,712,404)
 g.draw_rect(r,GOLD,false,1)
 for j in range(5):
  var pos=r.position+Vector2([19,54,83,17,82][j],[32,24,38,68,67][j])*r.size/100
  var box=Rect2(pos-Vector2(62,23),Vector2(124,46))
  g.draw_rect(box,Color("60351de5") if box.has_point(mouse) else Color("301d13ee"))
  g.draw_rect(box,GOLD,false,1)
  var kind=["休息","委托","锻造","买卖" if g.modules.river.trading(6) else "歇业","炼药"][j]
  center(d.townNames[j]+" "+kind,box.position.x,pos.y+6,124,16,GOLD)
  g.hit(box,greet.bind(j))
 choice("东埠 · 当铺　茶馆　书肆　水神庙  ›",484,492,312,g.modules.town.enter.bind(9),false,38,16)
 for j in range(5):
  choice(["步行逛街","图鉴成就","寻草","采矿","出城探索"][j],329+j*126,577,115,[g.modules.town.enter.bind(0),open.bind("journal"),hunt.bind(19),hunt.bind(20),g.modules.town.enter.bind(-1)][j],j==4,38,16)

func greeting_view():
 shell(d.townNames[index],718,455)
 var bg=["rooms","halls","rooms","halls","rooms"][index]
 var id=[0,2,2,3,3][index]
 part(bg,id,2,2,Rect2(307,210,664,247))
 g.draw_rect(Rect2(307,210,664,247),Color("031b259f"))
 part("portraits",2*(index+2),4,4,Rect2(331,230,207,207))
 label(d.npcNames[index],574,296,21,GOLD)
 text(d.voices[index],574,343,362,19,WHITE)
 choice("再逛逛",450,503,158,overview)
 choice(["住店休整","看看委托","查看炉火","看看行情","配药问诊"][index],637,503,176,enter.bind(index),true)

func payment(cost,leaf=0,ore=0):
 if s.cash<cost or s.leaf<leaf or s.ore<ore:
  say("铜钱或材料不足")
  return false
 s.cash-=cost
 s.leaf-=leaf
 s.ore-=ore
 return true

func buy_material(key):
 if not payment(18 if key=="leaf" else 25): return
 s[key]+=1
 save()
 say("材料已入袋")

func brew(j):
 var r=RECIPES[j]
 if not payment(r[2],r[3],r[4]): return
 var id=r[5]
 match id:
  -1: g.rest()
  -2:
   s.xp+=40
   g.level_up()
  -3: s.dust+=25
  _:
   s.items[id]+=2 if id==0 else 1
   g.note_item(id)
 s.brew+=1
 save()
 say(r[0]+"　药成")

func smith_ids():
 var ids=[3,4,5,6,7,8,9,54,60,78,84,96,108,114]
 for suit in d.suits.slice(20):
  if suit.q<=g.quality_limit(): ids.append_array(suit.ids)
 return ids

func make(id):
 if id in s.owned or not id in smith_ids(): return
 if not payment(g.price(id)*2,0,2): return
 craft.receive(id)
 s.made+=1
 save()
 say("锻造完成 · "+d.gear[id][0])

func sell(id):
 if craft.saleable(id): confirm_id=id

func sell_ok():
 var id=confirm_id
 confirm_id=-1
 craft.sell(id)

func folk(id):
 if id in s.owned: return open("forge",id)
 g.obtain(id)

func shelf():
 index=5
 start=0
 from_shelf=false

func inventory():
 var ids=[]
 if index in GOODS:
  ids=GOODS[index].duplicate()
 if index==0: ids.append(-10)
 elif index==2:
  for id in smith_ids(): ids.append(100+id)
 elif index==3:
  ids.append_array([-11,-12,6,8,9,10,11])
  for id in s.owned:
   if craft.saleable(id): ids.append(300+id)
 elif index==4: ids.append_array([0,-1,1,2,3,4,5,7,-2,-3,-4,-5,-6])
 return ids

func describe(id):
 if id==-10: return ["客栈歇息","全队精、神回满　·　休息至清晨","20 铜钱",g.stay,s.cash>=20]
 if id in [-11,-12]:
  var herb=id==-11
  return ["月露草" if herb else "青晶矿","炼药材料" if herb else "打造材料","18 铜钱" if herb else "25 铜钱",buy_material.bind("leaf" if herb else "ore"),s.cash>=(18 if herb else 25)]
 if id<0:
  var r=RECIPES[-1-id]
  return [r[0],r[1],"%d 铜钱"%r[2],brew.bind(-1-id),s.cash>=r[2] and s.leaf>=r[3] and s.ore>=r[4]]
 if id>=300:
  var i=id-300
  return [g.modules.cloud.wear_name(i),"出售所得 %d 铜钱"%craft.fee(i),"出售",sell.bind(i),true]
 if id>=100:
  var i=id-100
  var info=d.gear[i]
  var attrs=[[1 if info[1]==5 else info[1],g.gear_value(i)]]+d.relic[i].fx
  return [info[0],g.modules.forge.compact(attrs),"已持有" if i in s.owned else "%d 铜钱"%(g.price(i)*2),make.bind(i),not i in s.owned and s.cash>=g.price(i)*2 and s.ore>=2]
 var item=d.bagItems[id]
 return [item.name+" · 持有 %d"%s.items[id],item.desc,"%d 铜钱"%item.price,g.purchase.bind(id),s.cash>=item.price]

func arrows(total,n):
 if total<=n: return
 choice("‹",463,591,46,scroll.bind(-n),false,31,19,start>0)
 center("%d–%d / %d"%[start+1,min(total,start+n),total],526,613,228,16,WHITE)
 choice("›",771,591,46,scroll.bind(n),false,31,19,start+n<total)

func goods():
 shell(d.townNames[index],792,667)
 wallet(114)
 if index==2:
  label("每件需青晶矿 × 2，另付工钱。",284,155,16,WHITE)
  choice("散件与信物",674,130,149,shelf,false,36,16)
  choice("装备图谱",840,130,135,open.bind("forge"),false,36,16)
 elif index==3: center("受保护的装备不出售。出售后清除强化与铭文，宝石退回。",262,156,753,16,WHITE)
 elif index==4: center("草药可在行囊制药，药铺另有成药与配方。",262,156,753,16,WHITE)
 else: center("灶上吃食　·　住店休整",262,156,753,16,WHITE)
 var ids=inventory()
 start=clampi(start,0,max(0,ids.size()-6))
 for j in range(start,min(start+6,ids.size())):
  var id=ids[j]
  var y=175+(j-start)*68
  var info=describe(id)
  row(info[0],info[1],354,y,474,func():pass,false,64)
  var p=Vector2(320,y+32)
  if id>=100: g.gear_icon(id-300 if id>=300 else id-100,p,59)
  elif id>=0: g.thing_icon(id,p,56)
  else: g.tile("icons26",[4,6,1,0,5,3][(-1-id)%6],4,6,p,45)
  choice(info[2],849,y+12,139,info[3],false,40,16,info[4])
 arrows(ids.size(),6)
 choice("返回镇上",482,635,143,overview)
 choice("出城探索",650,635,143,g.modules.town.enter.bind(-1))

# 在标点处断句，保留赠物后的长说明，第二行不占用属性行。
func loose_lines(story):
 var width=g.font.get_string_size(story,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
 if width<=331: return [story]
 var best=-1
 var score=INF
 for i in range(1,story.length()):
  var upper=story.left(i)
  var lower=story.substr(i)
  if g.font.get_string_size(upper,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x>331: break
  if g.font.get_string_size(lower,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x>331: continue
  var gap=abs(upper.length()-lower.length())+(0 if story[i-1] in "，。！？；、" else 100)
  if gap<score:
   best=i
   score=gap
 if best<0: return [story]
 return [story.left(best),story.substr(best)]

func loose():
 shell("行旅　·　散件与信物",616,661)
 wallet(112)
 start=clampi(start,0,12)
 for j in range(start,min(16,start+4)):
  var id=j+144
  var data=d.looseGear[j]
  var y=135+(j-start)*111
  var r=Rect2(357,y,566,105)
  g.draw_rect(r,Color("132e34aa"))
  g.draw_rect(r,Color("66826f66"),false,1)
  g.gear_icon(id,Vector2(397,y+54),72)
  label(data[0]+"　"+d.slots[data[1]]+" · "+g.modules.cloud.stat(1 if data[1]==5 else data[1],data[2]),445,y+25,17,Color("ffe8ad"),331)
  var story=loose_lines(craft.lore(id))
  for i in range(story.size()): label(story[i],445,y+48+22*i,14,Color("f2fff8"),331)
  var detail=g.modules.forge.compact(data[4])+("　"+data[10] if data.size()>10 else "")
  var fs=13
  while fs>11 and g.font.get_string_size(detail,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>331: fs-=1
  label(detail,445,y+94,fs,Color("bdf8e8"),331)
  var owned=id in s.owned
  var limit=0 if data[6] else data[8]
  var have=s.cash if data[6] else s["brew" if data[7]=="brewed" else data[7]]
  var ready=have>=(data[6] if data[6] else limit)
  var title="查看装备" if owned else ("%d 铜钱"%data[6] if data[6] else ("收下信物" if ready else data[9]+" %d/%d"%[have,limit]))
  choice(title,784,y+33,130,folk.bind(id),false,39,15,ready or owned)
 arrows(16,4)
 choice("物品行囊",498,635,126,g.open_page.bind(1))
 choice("返回",647,635,126,back)

func loot():
 var id=pickup[0]
 var current=s.wear[g.hero][d.gear[id][1]]
 shell("宝 箱 开 启",638,535)
 g.gear_icon(id,Vector2(640,254),156)
 center(d.gear[id][0]+"　·　"+g.modules.cloud.stat(1 if d.gear[id][1]==5 else d.gear[id][1],g.gear_value(id)),339,368,601,23,GOLD)
 text(craft.lore(id),390,410,513,17,WHITE)
 center("当前　"+d.gear[current][0]+"　　　属性差值 %+d"%(g.gear_value(id)-g.gear_value(current)),337,477,606,18,WHITE)
 center(pickup[1],335,519,610,17,GOLD)
 choice("收入行囊",476,556,148,back)
 choice("立即装备",659,556,148,wear.bind(id),true)

func wear(id):
 g.equipped(id)
 back()

func draw():
 if greeting: return greeting_view()
 if confirm_id>=0:
  shell("出售装备",567,422)
  g.gear_icon(confirm_id,Vector2(640,315),138)
  center(g.modules.cloud.wear_name(confirm_id)+"　换取 %d 铜钱，强化将清零。"%craft.fee(confirm_id),369,433,541,18,GOLD)
  choice("取消",481,488,143,back)
  choice("确认出售",650,488,143,sell_ok,true)
  return
 match index:
  -1: town()
  5: loose()
  6: loot()
  _: goods()
