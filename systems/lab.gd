extends "res://systems/page.gd"
## 观星台只写独立试演卷。每次换卷重新从原表应用装备改动。
const TABS=["人物与物资","定制装备","试战沙盘","地图与任务","画面诊断","装备库"]
const REALMS=["炼气","筑基","金丹","元婴","化神","炼虚","合体","大乘","渡劫","飞升"]
const WEATHER=["晴","雨","雪","雷暴","雾"]
const SWITCHES={"god":"无敌","mana":"无限神","peace":"免遇敌","allSkills":"全技能","instant":"无冷却","nav":"可通行道路","collide":"碰撞范围","triggers":"互动范围","monitor":"帧率与坐标"}
var original={}
var old_failure=false
var templates={}
var tab=0
var group=0
var offset=0
var id=0
var draft={}
var fields={}
var editor: LineEdit
var editing: Rect2
var update: Callable
var w: Dictionary:
 get: return x.workshop

func bind_templates():
 if not templates:
  templates={"gear":d.gear.duplicate(true),"relic":d.relic.duplicate(true)}
 d.gear=templates.gear.duplicate(true)
 d.relic=templates.relic.duplicate(true)
 if not g.laboratory: return
 for key in w.gear:
  var i=int(key)
  var b=w.gear[key]
  var r=d.relic[i]
  d.gear[i]=[b.name,d.gear[i][1],b.value]
  r.q=b.q
  r.fx=b.fx.duplicate(true)
  if not r.get("loose",false):
   r.s=b.s
   r.color=d.suits[r.s].color
   r.el=d.suits[r.s].el

func enter(_arg):
 if g.practicing or not g.temporary.is_empty():
  g.leave_mode()
  return say("请先结束试游或试炼")
 if not g.laboratory:
  var records=g.modules.records
  if not records.failed_auto: save()
  original=s.duplicate(true)
  old_failure=records.failed_auto
  g.laboratory=true
  g.save_root=g.original_root+"lab-"
  var prev=records.slot(0)
  records.activate(prev if prev else original)
  g.prepare()
  g.origin="field"
  g.screen="mode"
  g.current="lab"
  save()
 select(tab)

func finish_lab():
 if not g.laboratory: return
 dismiss(true)
 save()
 g.laboratory=false
 g.save_root=g.original_root
 g.modules.records.failed_auto=old_failure
 g.modules.records.activate(original)
 original={}
 g.prepare()
 g.modules.land.safe_time=1.25
 say("已回到普通存档")

func back():
 dismiss(true)
 save()
 super.back()

func key(k):
 if k in [KEY_F2,KEY_ESCAPE]: back()
 if k==KEY_TAB: select((tab+1)%6)
 if k in range(KEY_1,KEY_6+1): select(k-KEY_1)

func select(n):
 dismiss(true)
 tab=n
 var h=s.lead
 fields={"level":s.level,"xp":s.xp,"rank":int(s.rank[h]/3),"points":s.points[h],"plus":x.plus.duplicate(),"cash":s.cash,"dust":s.dust,"leaf":s.leaf,"ore":s.ore,"herb":s.items[0],"pace":s.pace,
 "area":s.area,"px":roundi(s.pos[0]),"py":roundi(s.pos[1]),"quest":0,"state":s.quests[0],"story":s.phase,"step":mini(34,s.step),"trip":mini(18,x.seaway.phase),"animal":0,
 "hour":int(s.clock/60)%24,"minute":int(s.clock)%60,"rate":w.rate,"sky":w.sky,"kind":0,"lv":s.level}
 edit_gear(id)

func edit_gear(i):
 id=posmod(i,d.gear.size())
 var r=d.relic[id]
 draft={"name":d.gear[id][0],"q":r.q,"s":maxi(0,r.s),"value":d.gear[id][2],"up":s.up.get(str(id),0),"hero":s.lead,"fx":r.fx.slice(0,3,true)}
 while draft.fx.size()<3: draft.fx.append([5,0])

func input(e):
 if not is_instance_valid(editor): return false
 if e is InputEventMouseButton and e.pressed:
  if editing.has_point(e.position): return true
  dismiss(true)
  return false
 if e is InputEventKey:
  if e.pressed and e.keycode in [KEY_ESCAPE,KEY_ENTER,KEY_KP_ENTER,KEY_TAB]:
   dismiss(e.keycode!=KEY_ESCAPE)
   g.get_viewport().set_input_as_handled()
  return true
 return false

func dismiss(commit):
 if not is_instance_valid(editor): return
 var old=editor
 editor=null
 if commit: update.call(old.text.strip_edges())
 update=Callable()
 old.hide()
 old.queue_free()

func edit(r,value,fn):
 dismiss(true)
 editing=r
 update=fn
 editor=LineEdit.new()
 editor.add_theme_font_override("font",g.font)
 editor.add_theme_font_size_override("font_size",18)
 editor.position=r.position
 editor.size=r.size
 editor.alignment=HORIZONTAL_ALIGNMENT_CENTER
 editor.max_length=14
 editor.text=str(value)
 g.add_child(editor)
 editor.grab_focus()
 editor.select_all()

func number(t,model,k,left,y,width,low=0,high=999999):
 label(t,left+2,y,16,WHITE)
 var r=Rect2(left,y+7,width,34)
 var accept=func(v):
  if v.is_valid_int(): model[k]=clampi(int(v),low,high)
 choice(str(model[k]),left,y+7,width,edit.bind(r,model[k],accept),false,34,18)

func select_box(t,values,model,k,left,y,width,start=0,on_change=Callable()):
 label(t,left+2,y,16,WHITE)
 var change=func(delta):
  model[k]=start+cycle(model[k]-start+delta,values.size())
  if on_change.is_valid(): on_change.call()
 choice("‹",left,y+7,29,change.bind(-1),false,34,22)
 choice(values[model[k]-start],left+29,y+7,width-58,change.bind(1),false,34,16)
 choice("›",left+width-29,y+7,29,change.bind(1),false,34,22)

func switches(keys,left,y,width):
 for j in range(keys.size()):
  var k=keys[j]
  var v=s.flags if k in ["god","peace","mana"] else w
  var on=v.get(k,false)
  choice(("✓ " if on else "○ ")+SWITCHES[k],left+j*width,y,width-10,func():v[k]=not on;save(),on,36)

func draw():
 shell("观星台 · 开发者控制台",1110,674)
 for i in range(6): choice(TABS[i],113+i*177,87,168,select.bind(i),tab==i)
 match tab:
  0: people()
  1: gear()
  2: fights()
  3: tasks()
  4: inspect()
  5: library()
 g.draw_line(Vector2(111,603),Vector2(1168,603),Color("d6b6775f"))
 choice("退出并恢复普通档",114,623,188,finish_lab)
 center("独立测试档",320,648,135,17,GOLD)
 choice("测试档备份与恢复",750,623,205,open.bind("records"))
 choice("继续测试",969,623,192,back,true)

func restore():
 g.rest()
 save()
 say("精神已回满")

func apply_people():
 s.level=fields.level
 s.xp=mini(fields.xp,44+25*(s.level-1))
 s.rank[s.lead]=fields.rank*3+s.rank[s.lead]%3
 w.rank=fields.rank
 s.points[s.lead]=fields.points
 w.points=fields.points
 x.plus=fields.plus.duplicate()
 for k in ["cash","dust","leaf","ore","pace"]: s[k]=fields[k]
 s.items[0]=fields.herb
 restore()
 select(0)

func people():
 var v=g.stats(s.lead)
 g.modules.cloud.face(s.lead,Rect2(132,154,80,80))
 label(d.people[s.lead]+"　·　"+REALMS[int(s.rank[s.lead]/3)]+"　Lv. %d"%s.level,239,179,23,GOLD)
 label("攻击 %d　防御 %d　精 %d　神 %d"%v.slice(0,4),240,213,18,WHITE)
 choice("换装与换人",969,172,170,g.open_page.bind(2))
 number("队伍等级",fields,"level",132,274,145,1,99)
 number("当前等级经验",fields,"xp",300,274,145,0,99999)
 select_box("境界",REALMS,fields,"rank",468,274,161)
 number("技能点",fields,"points",653,274,153,0,9999)
 number("凝露丹",fields,"herb",831,274,148,0,1000000000)
 number("步速 %",fields,"pace",1002,274,136,50,300)
 for i in range(4):
  number("附加"+d.marks[i],fields.plus,i,132+256*i,352,236)
  number(["铜钱","星砂","月露草","青晶矿"][i],fields,["cash","dust","leaf","ore"][i],132+256*i,430,236,0,1000000000)
 switches(["god","mana","peace"],132,500,142)
 choice("回满精神",571,500,145,restore)
 choice("应用人物与物资",913,500,220,apply_people,true)
 label("点选数字直接输入，回车确认。队伍共享等级，应用后全队回满精和神。",132,573,17,WHITE)

func rename_item(v):
 var regex=RegEx.create_from_string("[^一-鿿㐀-䶿A-Za-z0-9 ·_-]")
 var name_text=regex.sub(v,"",true).strip_edges().left(14)
 if name_text: draft.name=name_text

func factory():
 w.gear.erase(str(id))
 s.up.erase(str(id))
 bind_templates()
 edit_gear(id)
 restore()

func store_gear(equip):
 var b=draft.duplicate(true)
 b.erase("hero")
 b.erase("up")
 b.fx=b.fx.filter(func(v):return v[1]>0)
 w.gear[str(id)]=b
 bind_templates()
 g.modules.craft.receive(id)
 s.up[str(id)]=draft.up
 if equip: s.wear[draft.hero][d.gear[id][1]]=id
 g.rest()
 save()
 say("已保存 "+draft.name+("　·　"+d.people[draft.hero]+"已穿戴" if equip else ""))

func gear():
 g.gear_icon(id,Vector2(184,195),88)
 choice("‹",244,169,52,edit_gear.bind(id-1))
 choice("%03d　%s / %s"%[id+1,d.slots[d.gear[id][1]],d.gear[id][0]],296,169,330,edit_gear.bind(id+1))
 choice("›",626,169,52,edit_gear.bind(id+1))
 choice("还原模板",951,169,184,factory)
 label("装备名",133,264,16,WHITE)
 var r=Rect2(132,271,255,34)
 choice(draft.name,132,271,255,edit.bind(r,draft.name,rename_item),false,34)
 select_box("品质",d.ranks,draft,"q",411,264,150)
 if d.relic[id].get("loose",false): label("独立散件",607,294,18,GOLD)
 else: select_box("套装",d.suits.map(func(a):return a.name),draft,"s",587,264,203)
 number("强化",draft,"up",812,264,92,0,15)
 number("基础数值",draft,"value",925,264,210,0,9999)
 label("额外词条　·　数值为零时忽略",132,357,20,GOLD)
 for j in range(3):
  select_box("属性 %d"%(j+1),d.marks,draft.fx[j],0,132+j*337,393,188)
  number("加成",draft.fx[j],1,333+j*337,393,121,0,999)
 select_box("穿戴角色",d.people,draft,"hero",132,488,242)
 choice("保存到行囊",696,493,208,store_gear.bind(false))
 choice("保存并穿戴",921,493,213,store_gear.bind(true),true)
 label("定制只作用于测试档。可在装备库按部位查找模板，再点选「改」。",132,573,17,WHITE)

func add_foe():
 if w.lineup.size()>=5: return
 w.lineup.append({"type":4,"level":clampi(s.level,1,99),"el":-1,"stats":[0,0,0,0]})

func place_foe():
 if x.story.room>=0: return say("请先前往野外，再放置测试怪")
 if w.placed.size()>=24: return say("已达到测试档放置上限")
 for i in range(16):
  var p=g.modules.land.confine(g.pos()+Vector2.from_angle(i*PI/4)*(75 if i<8 else 120))
  if p.distance_to(g.pos())<37 or g.objects.any(func(o):return p.distance_to(g.xy(o))<=34): continue
  w.placed.append({"type":fields.kind+4,"level":fields.lv,"el":-1,"stats":[0,0,0,0],"area":s.area,"x":p.x,"y":p.y})
  g.prepare()
  save()
  return say("已在附近道路放置测试怪")
 say("附近没有空位，请沿道路走一段后再试")

func clear_foes():
 w.placed=w.placed.filter(func(o):return o.area!=s.area)
 g.prepare()
 save()

func encounter(o=null):
 var lineup=[w.placed[o.lab]] if o else w.lineup
 save()
 g.trial("lab",{"type":lineup[0].type,"n":lineup[0].level,"size":lineup.size(),"title":"观星台 · 试战","lineup":lineup})

func result(won,rec):
 say(("胜出" if won else "败北" if rec.lost else "已退出")+"　·　试战结束，已恢复战前状态")

func fights():
 label("试战编队　%d / 5　　属性填零时按等级取值"%w.lineup.size(),126,164,17,GOLD)
 choice("开始试战",736,139,130,encounter,true,34)
 choice("玄霜蛟龙",878,139,130,open.bind("frost"),false,34)
 choice("合击谱",1020,139,130,open.bind("frost","demo"),false,34)
 for i in range(w.lineup.size()):
  var a=w.lineup[i]
  var y=195+i*64
  select_box("敌方 %d"%(i+1),d.titles.slice(4,8),a,"type",127,y,176,4)
  number("等级",a,"level",314,y,78,1,99)
  select_box("灵属",["默认"]+d.disciplines,a,"el",403,y,126,-1)
  for j in range(4): number(["精","攻击","防御","身法"][j],a.stats,j,543+j*127,y,117)
  choice("移除",1055,y+7,94,func():w.lineup.remove_at(i),false,34,15,w.lineup.size()>1)
 choice("添加敌人",126,497,119,add_foe,false,34,16,w.lineup.size()<5)
 choice("恢复默认编队",254,497,136,func():w.lineup=d.initial.workshop.lineup.duplicate(true),false,34)
 switches(["allSkills","instant","mana","god"],505,497,164)
 select_box("场景放置",d.titles.slice(4,7),fields,"kind",128,552,181)
 number("小怪等级",fields,"lv",324,552,100,1,99)
 choice("在附近道路放置",454,556,202,place_foe)
 choice("清除本场景测试怪",671,556,209,clear_foes)
 label(d.names[s.area]+"　·　%d 只"%w.placed.filter(func(o):return o.area==s.area).size(),931,581,18,GOLD)

func jump_area(chapter=false):
 if chapter:
  for i in range(mini(3,fields.area)):
   for obj in d.maps[i].things:
    if obj.type==9: s.done["%d:%d"%[i,obj.id]]=true
 g.visit(fields.area)
 g.prepare()
 if not chapter: g.modules.land.set_pos(g.modules.land.confine(Vector2(fields.px,fields.py)))
 save()

func jump_story():
 var phase=fields.story
 s.phase=phase
 s.step=0
 s.choices={}
 x.chronicle=d.initial.chronicle.duplicate(true)
 x.story.recover=false
 x.story.choice=false
 x.story.bond=int(phase>=5)
 x.story.history=[]
 if phase==3: s.leaf=maxi(s.leaf,2)
 g.visit(3 if phase==4 else 4 if phase==5 else 0)
 g.prepare()
 if phase in [1,3,6]: g.modules.town.enter({1:3,3:1,6:4}[phase])
 save()

func jump_scene():
 s.phase=7
 s.step=fields.step
 s.choices={}
 x.story.recover=false
 x.chronicle.decisions={}
 for i in range(3,d.scenes9[s.step].area):
  for obj in d.maps[i].things:
   if obj.type==15: s.done["%d:%d"%[i,obj.id]]=true
 save()
 open("chapters")

func feature(k):
 match k:
  0:
   for i in range(16): x.fishing.best[i]=d.breeds17[i].size*10
   x.fishing.count.fill(1)
   x.fishing.pond=[8,10,12,13,14,15]
   x.fishing.biome=3
   open("fish","pond")
  1:
   for a in x.rainCase.cases:
    a.seen=range(6)
    a.asks=[0,1]
    a.told=[0,1]
    a.proved=true
   open("case")
  2: open("spire","demo")
  3:
   s.phase=7
   s.step=35
   open("feast")
  4:
   s.heart=range(12)
   x.heart.merit.fill(7)
   open("manuals")
  5:
   s.phase=7
   s.step=35
   x.chronicle.ending=0
   if 0 not in x.tides.ends: x.tides.ends.append(0)
   open("tides","new")
  6:
   x.tides.marks.fill(1)
   open("tides")
  7:
   for a in x.seasons:
    a.step=7
    a.clues=range(3)
    a.opened=[0,1]
   open("seasons")
  8:
   var i=fields.animal
   s.flags.peace=true
   g.visit(i>>1)
   g.prepare()
   g.modules.house.track_wild(i>>1,d.homes21[i>>1][i%2],d.species21[i][0])
  9:
   var n=fields.trip
   x.seaway.phase=n
   x.seaway.best=int(n>=7)+int(n>=11)+int(n>=14)
   var port=d.story16[n].place
   x.seaway.p=d.bays16[port].p.duplicate()
   open("sail",port)
  10:
   x.seaway.coins=2000
   x.seaway.ship=2
   x.seaway.level=2
   open("sail","yard")
 save()

func mark_location(rect):
 var p=(mouse-rect.position)/rect.size
 fields.px=roundi(1536*p.x)
 fields.py=roundi(1024*p.y)

func tasks():
 var r=Rect2(129,149,396,264)
 cover(d.scenes[fields.area],r)
 g.draw_circle(r.position+Vector2(fields.px/1536.0,fields.py/1024.0)*r.size,6,GOLD)
 g.draw_rect(r,GOLD,false,1)
 g.hit(r,mark_location.bind(r))
 select_box("场景",d.names,fields,"area",128,439,170)
 number("横坐标",fields,"px",312,439,100,0,1536)
 number("纵坐标",fields,"py",424,439,100,0,1024)
 choice("传送至坐标",128,495,194,jump_area)
 choice("跳至本章",333,495,191,jump_area.bind(true))
 label("点选预览图设置坐标，落点会就近吸附至道路。",128,574,16,WHITE)
 for i in range(8):
  var t=["水族全开","查完三幕","登临九重","七席全开","心诀全满","预览周目","试炼一星","同游全开"][i]
  choice(t,551+(i%4)*152,149+int(i/4)*43,143,feature.bind(i),false,36)
 select_box("灵兽出没",d.species21.map(func(v):return v[0]),fields,"animal",551,253,390)
 choice("和平循迹",956,259,191,feature.bind(8),false,35)
 select_box("潮生六屿",d.story16.map(func(v):return v.name),fields,"trip",551,322,290)
 choice("海上试演",852,328,140,feature.bind(9),false,35)
 choice("全部船只",1003,328,144,feature.bind(10),false,35)
 select_box("问道长生",d.scenes9.map(func(v):return v.name+" · "+v.title),fields,"step",551,391,427)
 choice("跳转章节",992,397,155,jump_scene,false,35)
 select_box("云桥旧梦",d.aims8,fields,"story",551,460,427)
 choice("切换剧情节点",992,466,155,jump_story,false,35)
 select_box("委托",d.commissions.map(func(v):return v[0]),fields,"quest",551,536,182,0,func():fields.state=s.quests[fields.quest])
 select_box("进度",["未接取","进行中","已交付"],fields,"state",743,536,184)
 choice("重置",937,542,85,func():fields.state=0;s.quests[fields.quest]=0;save(),false,35)
 choice("应用进度",1032,542,115,func():s.quests[fields.quest]=fields.state;save();say("委托已更新"),false,35)

func set_time():
 w.hour=fields.hour*60+fields.minute
 s.clock=float(w.hour)
 w.sky=fields.sky
 w.rate=fields.rate
 save()
 say("已应用天象与时辰")

func inspect():
 label("野外预览　·　只影响测试档",139,194,23,GOLD)
 switches(["nav","collide","triggers","monitor"],139,221,250)
 number("小时",fields,"hour",139,320,224,0,23)
 number("分钟",fields,"minute",392,320,224,0,59)
 number("分钟 / 秒",fields,"rate",645,320,224,0,60)
 select_box("天象",WEATHER,fields,"sky",898,320,228)
 label("时间倍率为零可定格。时辰与天象会在野外预览，雷暴增强雷伤。",139,415,18,WHITE)
 label("青色显示道路，橙色表示碰撞范围，金圈标出可交互区域。",139,457,18,WHITE)
 choice("应用时辰与天象",139,513,241,set_time,true)
 label("%s　%02d 时 %02d 分　%s　　%d 帧/秒"%[d.names[s.area],s.clock/60,int(s.clock)%60,WEATHER[w.sky],Engine.get_frames_per_second()],560,540,19,GOLD)

func overlay():
 var land=g.modules.land
 if w.nav:
  for e in g.roads:
   g.draw_line(land.view(e[0]),land.view(e[1]),Color("52ebdf32"),e[2]*2*land.zoom)
   g.draw_line(land.view(e[0]),land.view(e[1]),Color("46fcea88"),2)
 if w.collide or w.triggers:
  for o in g.objects:
   if not land.available(o): continue
   var pt=land.view(g.xy(o))
   if w.collide: g.draw_circle(pt,land.zoom*18,Color("ff9a62c4"),false,2)
   if w.triggers: g.draw_circle(pt,land.zoom*(32 if o.type in [4,5,6] else 76),Color("fbe669c4"),false,1)
 if w.monitor:
  dark(23,340,285,54,0.88)
  center("%d 帧/秒　坐标 %d, %d"%[Engine.get_frames_per_second(),s.pos[0],s.pos[1]],23,374,285,18,GOLD)

func obtain(i):
 if g.modules.craft.receive(i):
  save()
  say("已领取 "+d.gear[i][0])

func all_gear():
 for i in range(d.gear.size()): g.modules.craft.receive(i)
 save()
 say("已收齐测试装备")

func best():
 for i in d.suits[17].ids:
  g.modules.craft.receive(i)
  s.up[str(i)]=15
 s.wear[s.lead]=d.suits[17].ids.duplicate()
 g.rest()
 save()
 g.open_page(2)
 say("已领取并穿戴应龙六件 +15")

func library():
 for i in range(6): choice(d.slots[i],130+i*171,149,161,func():group=i;offset=0,group==i)
 var ids=range(d.gear.size()).filter(func(i):return d.gear[i][1]==group)
 for j in range(mini(16,ids.size()-offset)):
  var i=ids[j+offset]
  var left=130+j%4*258
  var y=208+79*int(j/4)
  var has=i in s.owned
  var r=Rect2(left,y,201,66)
  g.draw_rect(r,Color("264441" if r.has_point(mouse) else "112c33"))
  g.gear_icon(i,Vector2(left+35,y+33),58)
  label(d.gear[i][0],left+72,y+29,17,GOLD,124)
  label("已拥有" if has else "点选领取",left+72,y+51,14,WHITE)
  if not has: g.hit(r,obtain.bind(i))
  choice("改",left+204,y+11,39,func():id=i;select(1))
 choice("上一页",130,535,93,func():offset-=16,false,37,16,offset>0)
 center("%d / %d"%[int(offset/16)+1,ceili(ids.size()/16.0)],223,561,75,17,WHITE)
 choice("下一页",298,535,93,func():offset+=16,false,37,16,offset+16<ids.size())
 label("装备库　%d / %d"%[s.owned.size(),d.gear.size()],422,560,17,GOLD)
 choice("领取全部",614,533,139,all_gear,true)
 choice("应龙全套 +15",770,533,180,best)
 choice("换装与换人",963,533,180,g.open_page.bind(2))
