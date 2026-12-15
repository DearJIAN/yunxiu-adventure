extends "res://systems/page.gd"
## 丹枫关与白鹭汀各有货架，共用铜钱、矿石和旧行囊。旅具与图谱不占装备位。
const BOOTS=-1
const PLAN=-2
const PENDANT=32
const MAKE=-3
const LAMP=-4
const SMITH=[BOOTS,PLAN,MAKE,5]
const INN=[31,0,19,20]
const EGRET=[LAMP,6,17,32]
const LOCATIONS={"smith":"gate","inn":"gate","egret":"egret"}
var venue="smith"
var selected=0

func normalize(travel):
 for k in ["boots","pattern","ore","lamp"]:
  if not travel.has(k): travel[k]=false
 return travel

func has_boots():
 return x.travel.boots

func has_lamp():
 return x.travel.lamp

# 只处理领取；行走模块统一保存位置、播音和提示。
func grant_ore():
 if x.travel.ore: return false
 x.travel.ore=true
 s.ore+=1
 return true

func enter(arg):
 var dest=arg if arg!=null else ("egret" if x.travel.place=="egret" else "smith")
 if not LOCATIONS.has(dest) or LOCATIONS[dest]!=x.travel.place:
  if g.current=="gate_shop" and LOCATIONS[venue]!=x.travel.place: back()
  return
 venue=dest
 selected=0

func stock():
 if venue=="egret": return EGRET
 return INN if venue=="inn" else SMITH

func pick(i):
 selected=posmod(i,stock().size())

func key(k):
 match k:
  KEY_ESCAPE,KEY_C: back()
  KEY_LEFT,KEY_RIGHT,KEY_TAB:
   if venue!="egret": enter("inn" if venue=="smith" else "smith")
  KEY_UP,KEY_W: pick(selected-1)
  KEY_DOWN,KEY_S: pick(selected+1)
  KEY_ENTER,KEY_KP_ENTER,KEY_SPACE: buy()

func click(_at,b,pressed):
 if not pressed: return
 match b:
  MOUSE_BUTTON_WHEEL_UP: pick(selected-1)
  MOUSE_BUTTON_WHEEL_DOWN: pick(selected+1)
  MOUSE_BUTTON_RIGHT: back()

func price(id):
 match id:
  LAMP: return 42
  17: return 18
  BOOTS: return 58
  PLAN: return 12
  MAKE: return 22
  # 云桥须自行煎煮的两种汤剂，在山关也可以直接买到。
  31: return 20
  19: return 28
 return d.bagItems[id].price

func title(id):
 match id:
  LAMP: return "萤纹纸灯"
  BOOTS: return "钉底靴"
  PLAN: return "山砾串图谱"
  MAKE: return d.gear[PENDANT][0]
 return d.bagItems[id].name

func effect(id):
 match id:
  LAMP: return "在芦湾渡路的芦苇丛里，能照出旧刻痕。\n随身生效，不占装备位。"
  BOOTS: return "可从旧驿道的滴水阶抄近路。\n随身生效，不占装备位。"
  PLAN: return "凭此图谱与一块青晶矿，\n可在关里铁铺打造山砾串。"
  MAKE:
   var stats=g.modules.forge.compact([[2,g.gear_value(PENDANT)]]+d.relic[PENDANT].fx)
   return "饰物　"+stats+"\n每件需青晶矿一块，另付工钱。"
 return d.bagItems[id].desc

func blocked(id):
 if id==LAMP and has_lamp(): return "已随身携带"
 if id==BOOTS and has_boots(): return "已随身携带"
 if id==PLAN:
  if x.travel.pattern: return "图谱已收好"
  if PENDANT in s.owned: return "已有山砾串，无须再购"
 if id==MAKE:
  if PENDANT in s.owned: return "已持有山砾串"
  if not x.travel.pattern: return "请先买下图谱"
  if s.ore<1: return "还缺一块青晶矿"
 if s.cash<price(id): return "铜钱不足"
 return ""

# 鼠标、键盘共用入口；再次核对当前店面、持有量和实付价。
func buy(expect=null):
 if g.screen!="mode" or g.current!="gate_shop" or LOCATIONS[venue]!=x.travel.place: return
 var id=stock()[selected]
 if expect!=null and id!=expect: return
 var reason=blocked(id)
 if reason: return say(reason)
 var cost=price(id)
 var ore_cost=int(id==MAKE)
 if not g.modules.shop.payment(cost,0,ore_cost): return
 match id:
  LAMP: x.travel.lamp=true
  BOOTS: x.travel.boots=true
  PLAN: x.travel.pattern=true
  MAKE:
   if not g.modules.craft.receive(PENDANT):
    s.ore+=ore_cost
    s.cash+=cost
    return say("未能打造，工钱与矿石已退还")
   s.made+=1
  _:
   s.items[id]+=1
   g.note_item(id)
 var ok=save()
 g.modules.music.chime("confirm")
 if ok: say(("已打成　" if id==MAKE else "已收下　")+title(id)+"　·　铜钱 −%d"%cost)

func icon(id,pos,w):
 match id:
  LAMP: pic("travel_lamp",pos.x-w/2.0,pos.y-w/2.0,w,w)
  BOOTS: pic("travel_boots",pos.x-w/2.0,pos.y-w/2.0,w,w)
  PLAN: g.tile("icons26",14,4,6,pos,w*0.86)
  MAKE: pic("travel_pendant",pos.x-w/2.0,pos.y-w/2.0,w,w)
  _: g.thing_icon(id,pos,w)

func draw_row(j,id):
 var r=Rect2(470,165+96*j,303,84)
 var chosen=j==selected
 var hot=r.has_point(mouse)
 if chosen or hot:
  jade_box(r,Color("e1f3ee") if chosen else Color("eff8f4"),Color("4a978b") if chosen else Color("accdc1"),9,2 if chosen else 1)
 icon(id,Vector2(512,r.position.y+42),60)
 label(title(id),555,r.position.y+35,21,INK,204)
 var info="%d 铜钱"%price(id)
 if id==MAKE: info+=" · 青晶矿 × 1"
 if id>=0: info+="　持有 %d"%s.items[id]
 if (id==BOOTS and has_boots()) or (id==LAMP and has_lamp()) or (id==PLAN and x.travel.pattern) or (id==MAKE and PENDANT in s.owned):
  info=blocked(id)
 label(info,555,r.position.y+63,16,GOLD if chosen else JADE_SOFT,207)
 g.hit(r,pick.bind(j))

func detail(id):
 icon(id,Vector2(986,254),180)
 center(title(id),806,373,356,25)
 text(effect(id),826,415,326,18)
 var reason=blocked(id)
 if reason:
  choice(reason,824,486,328,buy,false,52,19,false)
 else:
  var action="打造" if id==MAKE else "买下"
  choice(action+"　·　%d 铜钱"%price(id),824,486,328,buy.bind(id),true,52,19)

func draw():
 var smith=venue=="smith"
 var egret=venue=="egret"
 var bg="travel_lampwork" if egret else "travel_"+venue
 if not ResourceLoader.exists("res://assets/"+bg+".webp"): bg="travel_egret" if egret else "travel_danfeng"
 cover(bg,VIEW)
 shade_rect(Rect2(0,340,1280,154),Color("10292c00"),Color("0b202998"))
 shade_rect(Rect2(0,494,1280,226),Color("0b202998"),Color("0b2029eb"))
 label("白 鹭 汀" if egret else "丹 枫 关",50,505,20,Color("f5d79d"))
 label("纸 灯 坊" if egret else ("铁  铺" if smith else "客  栈"),47,565,43,Color("fff9df"))
 var words="鞋底的钉，颗颗都得敲平。\n滴水阶上，一步都滑不得。" if smith else "汤还烫着，先捂捂手。\n过了关口，山风就硬了。"
 if egret: words="竹篾是昨儿劈的，鹭是今早画的。\n你提着它，沿芦苇走一走。"
 text(words,50,614,355,20,Color("fff8df"))
 jade_box(Rect2(437,74,760,562),Color("f7f8eef7"),Color("a88448"),15,2)
 g.draw_style_box(inner_edge(),Rect2(445,82,744,546))
 if egret:
  label("灯下小铺　·　纸艺与茶点",484,133,19,INK)
  label("铜钱 %d"%s.cash,820,133,18,GOLD,328,HORIZONTAL_ALIGNMENT_RIGHT)
 else:
  choice("铁铺",474,106,105,enter.bind("smith"),smith,39,18)
  choice("客栈",588,106,105,enter.bind("inn"),not smith,39,18)
  label("铜钱 %d　　青晶矿 %d"%[s.cash,s.ore],710,133,18,GOLD,438,HORIZONTAL_ALIGNMENT_RIGHT)
 var items=stock()
 for j in range(items.size()): draw_row(j,items[j])
 detail(items[selected])
 label("↑ ↓ 选货　　回车 确认" if egret else "↑ ↓ 选货　　← → 换店　　回车 确认",478,594,16,JADE_SOFT)
 choice("回街上　Esc",993,564,160,back,false,41,17)

func inner_edge():
 var edge=StyleBoxFlat.new()
 edge.draw_center=false
 edge.border_color=Color("bfd5c6")
 edge.set_border_width_all(1)
 edge.set_corner_radius_all(11)
 return edge
