extends "res://systems/page.gd"
## 玉案人物装备页。左侧属性和预览共用同一套换装公式。
const SOCKETS=[Vector2(580,260),Vector2(702,162),Vector2(506,393),Vector2(1022,91),Vector2(478,567),Vector2(874,96)]
const PREVIEWS={0:"zhuying",6:"chixia"}
const LIGHT_GOLD=Color("ffe8ad")
const SEPIA=Color("4a381e")
const DEEP=Color("153a33")
const BRASS=Color("c9a467")
var craft:
 get: return g.modules.craft
var hero: int:
 get: return g.hero
var slot=0
var selected=0
var offset=0
var owned=true
var pane="desk"
var drag=-1
var from=Vector2.ZERO
var last=-1
var last_click=-10.0
var batch=[]

func enter(id):
 slot=d.gear[id][1] if id is int and id>=0 and id<160 else 0
 selected=id if id is int else s.wear[hero][slot]
 if selected not in s.owned and selected<144 and d.relic[selected].q>g.quality_limit(): selected=s.wear[hero][slot]
 owned=selected in s.owned
 pane="desk"
 drag=-1
 offset=0
 focus()

func list():
 var result=[]
 var more=[]
 for i in range(d.gear.size()):
  if d.gear[i][1]!=slot: continue
  if i in s.owned: result.append(i)
  elif not owned and (i>=144 or d.relic[i].q<=g.quality_limit()): more.append(i)
 return result+more

func focus():
 var index=list().find(selected)
 if index<offset or index>=offset+5: offset=max(0,index-2)

func change(j):
 slot=j
 selected=s.wear[hero][j]
 offset=0
 pane="desk"
 focus()

func person(h):
 g.hero=h
 change(slot)

func back():
 if pane in ["wash","recycle"]:
  craft.preview_for=-1
  pane="gem"
 elif pane=="gem": pane="detail"
 elif pane=="detail": pane="desk"
 else: super.back()

func select(id):
 if id==last and elapsed-last_click<=0.32 and id in s.owned:
  g.equipped(id)
  drag=-1
 else:
  drag=id if id in s.owned else -1
  from=mouse
 last_click=elapsed
 last=id
 selected=id
 pane="desk"

func click(at,b,pressed):
 if pressed and b in [4,5] and pane=="desk":
  if Rect2(146,360,251,210).has_point(at): offset=clampi(offset+2*b-9,0,max(0,list().size()-5))
  else: shift(2*b-9)
 if not pressed and b==1 and drag>=0:
  if at.distance_to(from)>10 and Rect2(394,30,737,605).has_point(at):
   var hit=SOCKETS.find_custom(func(pt):return pt.distance_to(at)<64)
   if hit<0 or hit==slot: g.equipped(drag)
   else: say("请拖到"+d.slots[slot]+"位或右侧预览区")
  drag=-1
 if pressed and b==2: back()

func shift(delta):
 var items=list()
 selected=items[cycle(items.find(selected)+delta,items.size())]
 focus()

func key(k):
 match k:
  KEY_ESCAPE,KEY_B: back()
  KEY_LEFT,KEY_RIGHT:
   if pane=="desk": change(cycle(slot+(1 if k==KEY_RIGHT else -1),6))
  KEY_UP,KEY_DOWN:
   if pane=="desk": shift(1 if k==KEY_DOWN else -1)
  KEY_Q: person((hero+1)%g.party_size())
  KEY_ENTER:
   if pane=="desk": action()
  KEY_SPACE:
   if pane=="desk": pane="detail"

func action():
 if selected in s.owned:
  if selected!=s.wear[hero][slot]: g.equipped(selected)
 elif selected>=144: open("shop",5)
 else: g.obtain(selected)
 focus()

func toggle():
 owned=not owned
 if owned and not selected in s.owned: selected=s.wear[hero][slot]
 focus()

func set_pane(key):
 pane=key

func work(op,i=-1):
 if not craft.work(selected,op,i): return
 if op=="wash" and craft.preview_for==selected: pane="wash"
 if op=="replace": pane="gem"

func smelt(all):
 batch=craft.spare() if all else [selected]
 if not batch: return say("暂无可分解的闲置装备")
 pane="recycle"

func recycle():
 craft.recycle(batch)
 if not selected in s.owned: selected=s.wear[hero][slot]
 pane="gem"

func compact(fx):
 var words=[]
 for stat in fx: words.append(g.modules.cloud.stat(stat[0],stat[1]))
 return "　".join(words)

func next_ids():
 var ids=s.wear[hero].duplicate()
 ids[slot]=selected
 return ids

func stat_line():
 return compact([[1 if slot==5 else slot,g.gear_value(selected)]]+d.relic[selected].fx+craft.bonuses(selected))

func footer():
 var curr=g.stats(hero)
 g.draw_rect(Rect2(144,645,992,61),DEEP)
 label("精 %d/%d　神 %d/%d　星砂 %s"%[s.hp[hero],curr[2],s.mp[hero],curr[3],"∞" if g.laboratory else str(s.dust)],160,680,15,LIGHT_GOLD)
 var links=["物品","凝露丹 × "+str(s.items[0]),"镜像","测试管理" if g.laboratory else "开发者模式","返回"]
 var funcs=[g.open_page.bind(1),g.consume.bind(0),mirror,open.bind("lab"),back]
 for j in range(5):
  var r=Rect2(494+j*129,651,116,45)
  var on=j!=1 or s.items[0]>0 and (s.hp[hero]<curr[2] or s.mp[hero]<curr[3])
  center(links[j],r.position.x,680,116,17,(Color("f2fff8") if r.has_point(mouse) else LIGHT_GOLD) if on else Color("f0e5c096"))
  if on: g.hit(r,funcs[j])

func mirror():
 g.begin(4+mini(3,s.level/2),s.level,3,"mirror")

func stat_panel():
 g.draw_rect(Rect2(144,16,249,630),Color("0d332cd6"))
 center(d.people[hero]+"　Lv. %d"%s.level,145,51,246,22,LIGHT_GOLD)
 g.draw_rect(Rect2(154,83,229,272),Color("e8eddeef"))
 var now=g.stats(hero)
 var later=g.stats(hero,next_ids())
 for j in range(13):
  var y=100+j*20
  var unit="%" if j>=4 else ""
  label(d.marks[j],165,y,14,SEPIA)
  label(str(now[j])+unit,234,y,14,DEEP,55,HORIZONTAL_ALIGNMENT_RIGHT)
  label("›",303,y,14,SEPIA)
  var tint=Color("14674c") if later[j]>now[j] else (Color("a03a29") if later[j]<now[j] else DEEP)
  label(str(later[j])+unit,315,y,14,tint,56,HORIZONTAL_ALIGNMENT_RIGHT)
 g.draw_rect(Rect2(154,366,229,202),Color("e7f1deed"))
 label(d.slots[slot],167,392,16,SEPIA)
 label("查看图谱" if owned else "只看持有",295,392,14,Color("773820"))
 g.hit(Rect2(281,366,98,38),toggle)
 var items=list()
 offset=clampi(offset,0,max(0,items.size()-5))
 for j in range(offset,min(items.size(),offset+5)):
  var id=items[j]
  var r=Rect2(163,408+30*(j-offset),211,29)
  var active=id==selected
  if active: g.draw_rect(r,DEEP)
  g.draw_line(Vector2(r.position.x,r.end.y),r.end,Color("aa774544"))
  var tint=GOLD if active else (Color("a65332") if r.has_point(mouse) else DEEP)
  label(g.modules.cloud.wear_name(id),169,r.position.y+20,15,tint)
  label("佩" if id==s.wear[hero][slot] else ("一" if id in s.owned else ("寻" if id>=144 else "造")),351,r.position.y+20,14,tint)
  g.hit(r,select.bind(id))
 if items.size()>5:
  var top=409+150.0*offset/items.size()
  g.draw_rect(Rect2(376,top,4,746.0/items.size()),JADE)
  g.hit(Rect2(372,405,12,73),shift.bind(-5))
  g.hit(Rect2(372,479,12,78),shift.bind(5))
 for h in range(g.party_size()):
  var box=Rect2(157+h*56,582,48,48)
  g.modules.cloud.face(h,box)
  g.draw_rect(box.grow(1),LIGHT_GOLD if h==hero else Color("9b875e"),false,2 if h==hero else 1)
  g.hit(box,person.bind(h))

func socket(j):
 var pos=SOCKETS[j]
 var id=s.wear[hero][j]
 var hot=pos.distance_to(mouse)<65
 g.draw_circle(pos+Vector2(1,5),66,Color("231e158c"),true,-1,true)
 g.draw_circle(pos,63,BRASS,true,-1,true)
 g.draw_circle(pos,60,DEEP,true,-1,true)
 g.modules.cloud.gradient("jade-socket",Rect2(pos-Vector2.ONE*61,Vector2.ONE*122),[Color("b0ffd688"),Color("0a302700")],2)
 g.draw_arc(pos,59,0,TAU,72,Color("65e4d2") if j==slot else Color("edd591"),3 if j==slot else 1,true)
 if hot or j==slot: g.draw_circle(pos,66,Color("bbffeb71"),false,2,true)
 g.gear_icon(id,pos-Vector2(0,11),76)
 g.draw_rect(Rect2(pos.x-47,pos.y+26,94,24),Color("102b24ed"))
 center(d.gear[id][0],pos.x-48,pos.y+44,96,15,LIGHT_GOLD)
 if craft.get_piece(id).lock: label("◆",pos.x-43,pos.y-16,13,LIGHT_GOLD)
 if s.up.get(str(id),0): label("+"+str(s.up[str(id)]),pos.x+23,pos.y-24,13,LIGHT_GOLD)
 g.hit(Rect2(pos-Vector2.ONE*58,Vector2.ONE*116),change.bind(j))

func desk():
 g.draw_rect(VIEW,Color("02171c"))
 if g.blur: g.draw_texture_rect(g.blur,VIEW,false,Color("757575"))
 dark(137,9,1006,702)
 cover("jadeDesk",Rect2(145,17,990,629))
 stat_panel()
 for j in range(6): socket(j)
 # 玉案大图独立于格子和拖拽图标，缺图时使用原来的图标。
 var key="gear_preview/"+PREVIEWS.get(selected,"")
 if PREVIEWS.has(selected) and ResourceLoader.exists("res://assets/"+key+".webp"):
  pic(key,745,235,312,312)
 else: g.gear_icon(selected,Vector2(901,391),312)
 center(g.modules.cloud.wear_name(selected),704,561,398,25,SEPIA)
 var info=stat_line()
 if selected>=144 and d.looseGear[selected-144].size()>10: info+="　"+d.looseGear[selected-144][10]
 var begin=901-clamp(info.length()*7.2,103,201)
 text(info,begin,586,1120-begin,14,DEEP)
 choice("详情",799,606,82,set_pane.bind("detail"),false,33,15)
 var on=selected==s.wear[hero][slot]
 var button="已装备" if on else ("装备" if selected in s.owned else ("查看来历" if selected>=144 else "打造 · %d 星砂"%g.price(selected)))
 choice(button,895,606,152,action,false,33,15,not on)
 g.draw_circle(Vector2(1097,51),18,DEEP,true,-1,true)
 center("×",1077,59,40,21,LIGHT_GOLD)
 g.hit(Rect2(1073,29,48,44),back)
 footer()
 if drag>=0 and from.distance_to(mouse)>10: g.gear_icon(drag,mouse,104)

func detail():
 dark(560,162,551,463,0.99)
 label(g.modules.cloud.wear_name(selected),594,218,26,GOLD)
 g.gear_icon(selected,Vector2(646,301),115)
 choice("收起",983,185,94,back)
 label(d.disciplines[d.relic[selected].el]+"系　·　"+d.slots[slot],725,262,18,GOLD)
 text(stat_line(),725,300,360,17,WHITE)
 var loose=selected>=144
 text(craft.lore(selected),594,392,474,17,WHITE)
 if loose:
  var info=d.looseGear[selected-144]
  text(info[10] if info.size()>10 else "独立散件",594,466,479,17,GOLD)
 else:
  var suit=d.relic[selected].s
  var data=d.suits[suit]
  var count=s.wear[hero].filter(func(id):return d.relic[id].s==suit).size()
  label(data.name+"套装　%d / 6"%count,593,463,19,GOLD)
  if count<6 and data.ids.all(func(id):return id in s.owned):
   choice("穿戴整套",928,434,137,craft.equip_suit.bind(hero,suit),false,34,15)
  for j in range(data.perks.size()):
   var perk=data.perks[j]
   label("%d 件　"%perk[0]+g.modules.cloud.stat(perk[1],perk[2]),595+j*160,511,14,GOLD if count>=perk[0] else WHITE)
 if selected in s.owned:
  var n=s.up.get(str(selected),0)
  choice("琢玉阁",639,553,153,set_pane.bind("gem"))
  choice("强化 · %d 星砂"%(2+n+d.relic[selected].q) if n<15 else "强化已满",812,553,213,craft.temper.bind(selected),true,39,17,n<15)
 else: choice("查看来历" if loose else "打造 · %d 星砂"%g.price(selected),741,550,196,action,true)

func workbench():
 var p=craft.get_piece(selected)
 shell("琢 玉 阁　·　"+g.modules.cloud.wear_name(selected),872,623)
 g.gear_icon(selected,Vector2(340,224),154)
 label("器上铭文",458,173,21,GOLD)
 text(compact(p.roll) if p.roll else "尚未开光",458,213,537,19,WHITE)
 choice("解除收藏" if p.lock else "收藏",458,251,124,work.bind("lock"))
 choice("洗练　%d 星砂"%(12+3*d.relic[selected].q) if p.roll else "天工开光",603,251,183,work.bind("wash"))
 choice("开石　青晶矿 × 1",806,251,189,work.bind("quarry"))
 for j in range(5):
  var left=245+j*161
  var stone=d.gems11[j]
  var active=j==p.gem
  g.draw_circle(Vector2(left+71,350),20,Color(stone[3]),true,-1,true)
  g.draw_circle(Vector2(left+65,343),7,Color("fffae499"),true,-1,true)
  center(stone[0]+"　× "+str(x.house.gems[j]),left,399,147,17,GOLD)
  center(g.modules.cloud.stat(stone[1],stone[2]),left,426,147,15,WHITE)
  choice("取下" if active else "镶嵌",left+23,443,99,work.bind("inlay",j),active,35,16,active or x.house.gems[j]>0)
 center("同一套装每两件镶入相同宝石，额外获得一颗的效果。",251,516,779,16,WHITE)
 if craft.can_awaken(selected):
  label("觉醒 %d / 3　蛟鳞 %d　蛟角 %d"%( [p.star,x.union.scale,x.union.horn] ),251,557,17,GOLD)
  choice("觉醒",856,532,117,work.bind("awaken"),false,33,16,p.star<3)
 choice("分解此件",352,590,161,smelt.bind(false),false,39,17,craft.saleable(selected))
 choice("分解闲置",537,590,161,smelt.bind(true))
 choice("返回玉案",722,590,161,back,true)

func confirm():
 shell("重炼铭文" if pane=="wash" else "分解装备",656,358)
 if pane=="wash":
  label("原铭文　"+compact(craft.get_piece(selected).roll),365,304,18,WHITE)
  label("新铭文　"+compact(craft.preview),365,350,19,GOLD)
  text("星砂已消耗。关窗保留原铭文。",365,397,527,17,WHITE)
  choice("保留原铭文",421,453,189,back)
  choice("采用新铭文",646,453,189,work.bind("replace"),true)
 else:
  var names=batch.slice(0,9).map(func(i):return d.gear[i][0])
  text("、".join(names)+(" 等" if batch.size()>9 else ""),365,293,514,18,WHITE)
  label("共 %d 件 · 星砂 +%d　镶嵌的宝石退回"%[batch.size(),craft.returns(batch)],365,391,19,GOLD)
  choice("取消",447,458,143,back)
  choice("确认分解",648,458,174,recycle,true)

func draw():
 match pane:
  "desk": desk()
  "detail":
   desk()
   g.zones.clear()
   detail()
  "gem": workbench()
  _: confirm()
