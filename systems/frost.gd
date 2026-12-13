extends "res://systems/page.gd"
## 寒渊和合击谱。每个阶段都限制单次伤害，避免多段招式越过过场。
const GATES=[0.70,0.40,0.15,0.0]
const LINES=["","听澜，月亮碎成了两半！别追水里的影子，先烧掉那两颗冰晶。","鳞片下刻着守灯人的名字。它守在这里，是为了等一艘永远不会来的船。","我听见冰下的钟声了。趁它昂首时打断龙吟，我们还有两次机会！"]
var page=0
var z={}
var prize=""
var heading=""
var outcome={}
var a: Dictionary:
 get: return x.union
var dragon: Dictionary:
 get: return g.mobs[0]

func enter(arg):
 page=1 if arg=="demo" else 0

func show_page(n):
 page=n

func key(k):
 if k==KEY_ESCAPE: back()
 if k==KEY_R: start(true)

func back():
 if page: page=0
 else: super.back()

func start(demo=false):
 var level=3 if demo else maxi(3,s.level)
 g.trial("frost",{"type":7,"size":1,"n":level,"dragon":true,"rehearse":demo,"trial":demo,"stage":"lake","song":10,"title":"寒渊 · 演练" if demo else "寒渊湖"})

func trial_start():
 var v=dragon
 v.name="玄霜蛟龙"
 v.dragon=true
 v.el=2
 v.spd=96+v.n
 v.next=g.period(v)
 v.atk=23+4*v.n
 v.max=800+210*v.n
 v.hp=v.max
 v.def=v.n+1
 v.trait=""
 z={"phase":0,"horn":ceili(v.max*0.12),"aim":false,"charge":0,"stagger":0,"limit":ceili(v.max*0.055),"fired":0,"broken":false}

func ice():
 return g.mobs.any(func(v):return v.crystal and v.hp)

func trial_immune(v,first):
 if v.get("dragon",false) and z.phase==1 and ice():
  if first: g.pop(v,"冰障","9bdcff")
  return true
 return false

func trial_down(v):
 if v.crystal and not ice():
  dragon.shield=0
  g.focus=0
  g.pop(dragon,"冰障破碎","9bf9ff",true)

func trial_hurt(v,n):
 if not v.get("dragon",false): return n
 if z.phase==1 and ice(): return 0
 return mini(n,maxi(0,v.hp-roundi(v.max*GATES[z.phase])))

func trial_phase():
 var v=dragon
 if not v.hp or z.phase>=3 or v.hp>roundi(v.max*GATES[z.phase]): return
 z.phase+=1
 g.modules.clash.clean(v)
 if z.phase==1:
  v.shield=roundi(v.max*0.4)
  for i in [1,2]:
   var crystal=g.unit(i+4,i,"朔冰晶" if i==1 else "望冰晶",1,roundi(v.max*0.079),0,1,0,0)
   crystal.crystal=true
   crystal.type=4
   crystal.n=v.n
   crystal.next=INF
   g.mobs.append(crystal)
  z.aim=false
  g.focus=1
 if z.phase==2:
  v.el=1
  v.spd+=12
 if z.phase==3:
  v.el=2
  v.spd+=8
  z.charge=2
  z.stagger=0
 g.pause_banner(LINES[z.phase],3.25)
 g.shake=g.clock
 g.modules.music.chime("magic",0.6)

func resume():
 g.pause_left=0

func trial_interlude():
 g.draw_rect(VIEW,Color("05172388"))
 g.zones.clear()
 dark(258,205,764,302)
 center(d.phases10[z.phase],283,263,712,24,GOLD)
 text("林月棠　"+LINES[z.phase],299,317,680,19,WHITE)
 center(d.clues10[z.phase],273,397,730,18,Color("93eddc"))
 choice("应　战　›",569,431,142,resume,true)
 return true

func trial_intent(v,turn):
 if v.crystal: return d.normal
 var q=d.normal.duplicate()
 q.el=2
 if z.phase==3:
  if z.broken:
   q.name="震断 · 气竭"
   q.power=0.32
  elif z.charge==1:
   q.name="万里冰封"
   q.power=3.6
   q.hits=4
   q.target="all"
   q.heavy=true
  else:
   q.name="寒渊蓄势"
   q.power=0.63
   q.target="all"
 elif z.phase==2:
  q.name="暴风雪"
  q.el=1
  q.power=0.93
  q.hits=3
  q.target="all"
  q.bad="ice"
  q.chance=0.18
 elif z.phase==1:
  q.name="冰镜折光"
  q.power=0.74
  q.hits=2
  q.target="all"
 elif turn%2:
  q.name="探爪"
  q.el=-1
 else:
  q.name="寒冰吐息"
  q.power=1.15
  q.bad="ice"
  q.chance=0.6
 return q

func trial_damage(_u,v,f,n):
 if v.crystal: return roundi(n*1.7) if f.skill.el==3 else n
 if not v.get("dragon",false): return n
 if z.phase==1 and ice(): return 0
 if z.aim and z.horn and f.skill.target=="foe":
  z.horn=maxi(0,z.horn-n)
  if not z.horn:
   v.atk=floori(v.atk*0.8)
   z.aim=false
   g.pop(v,"龙角破坏","ffca6b",true)
   g.modules.music.chime("confirm")
 if z.charge and (f.skill.el in [0,3] or f.skill.get("breakShield",false) or f.skill.has("duo")):
  z.stagger+=n
  if z.stagger>=z.limit:
   z.charge=0
   z.stagger=0
   z.broken=true
   g.score.breaks+=1
   g.pop(v,"龙吟打断","ffeb94",true)
 return trial_hurt(v,n)

func trial_after(v,f):
 if v.get("dragon",false) and not f.skip and z.phase==3:
  if z.broken:
   z.broken=false
   z.charge=2
  else:
   z.charge-=1
   if z.charge==0:
    z.fired+=1
    z.charge=2
    z.stagger=0
 return 1.0

func trial_auto(options,_low):
 z.aim=z.horn>0 and z.phase!=1
 var q=g.modules.clash
 var moves=options.filter(func(m):return m.power)
 moves.sort_custom(func(i,j):return i.power>j.power)
 if ice() or z.charge:
  for v in g.live(g.mobs):
   if v.crystal: g.focus=v.i
  for m in moves:
   if m.el==3 or (not ice() and (m.el==0 or m.get("breakShield",false))): return q.cast(m)
  if ice(): return q.cast(moves[0] if moves else d.normal)
 if z.aim and z.phase==0 and g.actor.mp>=8:
  for m in moves:
   if m.target=="foe": return q.cast(m,dragon)
 if z.charge==1 and g.actor.hp<g.actor.max*0.5: return q.cast(d.guard)
 return false

func aim():
 z.aim=not z.aim
 g.focus=0

func trial_hint():
 return "龙角剩余 "+str(z.horn)+" · "+d.clues10[z.phase]

func trial_weather():
 var canvas=g.modules.arena.background.get_canvas_item()
 if z.phase>=2: RenderingServer.canvas_item_add_rect(canvas,VIEW,Color("41225469" if z.phase==3 else "5787ba55"))
 var wind=310 if z.phase>=2 else 19
 for i in range(155 if z.phase>=2 else 45):
  var p=Vector2(1280-fposmod(i*179+g.clock*wind*(1+i%7/7.0),1280),fposmod(i*129+g.clock*(52+i%8*12),720))
  RenderingServer.canvas_item_add_line(canvas,p,p+Vector2(-wind*0.037,3),Color("e5fbffcc"),1.0,true)

func trial_overlay():
 var hint=["单体瞄准龙角可破坏" if z.horn else "破角 · 龙攻 −20%","火克冰晶 · 击破双晶解除冰障","暴风雪 · 开盾防御","冰封倒数 %d　打断 %d / %d"%[z.charge,z.stagger,z.limit] if z.charge else "已打断 · 下次气竭"][z.phase]
 g.draw_rect(Rect2(32,92,373,43),Color("071820c7"))
 label(d.phases10[z.phase]+"　"+hint,46,120,16,GOLD)
 if z.phase!=1 and z.horn:
  g.modules.arena.tab("龙角 "+str(z.horn)+("　瞄准中" if z.aim else "　瞄准"),Rect2(33,145,203,37),aim,z.aim)

func trial_portrait(v,p,r):
 if v.crystal: return false
 pic("dragon",p.x-r,p.y-r,r*2,r*2)
 return true

func trial_sprite(v,p,h,_pose,alpha):
 if v.crystal:
  var origin=p-Vector2(0,6+2*sin(g.clock*4+v.i))
  for angle in [-0.42,0.42,0.0]:
   var size=h if angle==0 else h*0.74
   var top=origin+Vector2(0,-size).rotated(angle)
   var left=origin+Vector2(-0.17*size,-0.65*size).rotated(angle)
   var right=origin+Vector2(0.16*size,-0.63*size).rotated(angle)
   g.draw_colored_polygon(PackedVector2Array([origin,left,top]),Color(0.24,0.73,0.93,alpha))
   g.draw_colored_polygon(PackedVector2Array([origin,top,right]),Color(0.72,0.94,1,alpha))
   g.draw_polyline(PackedVector2Array([origin,left,top,right,origin,top]),Color(1,1,1,alpha),1,true)
 else:
  var breath=sin(g.clock*2.35)*0.04
  var n=h*(1+breath+(0.035 if z.phase>=2 else 0))
  pic("dragon",p.x-n*0.5,p.y-n,n,n,Color(1,0.86 if z.phase>=3 else 1,1,alpha))
 return true

func result(won,rec):
 if not won and not rec.lost:
  page=0
  return
 outcome=rec.score
 prize="演练不结算奖励，已还原战前状态。"
 if not rec.rehearse:
  s.items=rec.items
  if won:
   for member in rec.remaining:
    s.hp[member[0]]=maxi(1,member[1])
    s.mp[member[0]]=member[2]
   a.victories+=1
   a.scale+=1
   if not z.horn: a.horn+=1
   if not a.grade or "SABC".find(outcome.grade)<"SABC".find(a.grade): a.grade=outcome.grade
   var coins=150+rec.n*12
   var dust=55+(45 if outcome.grade=="S" else 0)
   s.cash+=coins
   s.dust+=dust
   g.gain(88)
   g.record_team()
   prize="龙鳞 +1　"+("霜角 +1　" if not z.horn else "")+"铜钱 +%d　星砂 +%d"%[coins,dust]
   if a.victories==1:
    g.obtain(d.suits[10].ids[0])
    prize+="　首胜 · "+d.gear[d.suits[10].ids[0]][0]
  else:
   g.rest()
   prize="全队精、神已恢复。建议先破角再集火冰晶。"
  save()
 heading="雪尽再来" if rec.lost else ("演练完成" if rec.rehearse else "冰河解封")
 page=2
 if won: g.modules.music.chime("win")

func draw():
 if page==1:
  shell("同 心　·　合 击 谱",824,663)
  center("同场正式胜利让每对同伴好感 +1。三人阵取最低一对。每式每战一次。",239,119,802,16,WHITE)
  for i in range(7):
   var m=d.joint10[i]
   var party=s.party if i==6 else m.party
   var y=137+i*67
   var bond=g.modules.clash.bond(party)
   g.modules.cloud.glyph(m,Vector2(292,y+30),47)
   label(m.name+("　已施展" if i in a.uses else "")+"　·　"+(" · ".join(party.map(func(h):return d.people[h]))),339,y+23,17,GOLD)
   label(m.desc+"　每人 %d 神"%m.cost,339,y+48,15,WHITE)
   label("好感 %d / %d"%[bond,m.need],879,y+32,16,Color("95e9ce") if bond>=m.need else GOLD)
   g.draw_line(Vector2(258,y+62),Vector2(1021,y+62),Color("a49c6d55"))
  choice("调整出战",402,623,142,g.open_page.bind(0))
  choice("寒渊",554,623,122,back)
  choice("直接演练",686,623,155,start.bind(true),true)
 elif page==2:
  shell(heading,700,465)
  center(outcome.grade+"　·　%d 手　伤害 %d　合击 %d　打断 %d"%[outcome.round,outcome.damage,outcome.joints,outcome.breaks],315,274,650,23,GOLD)
  center(("龙角完好" if z.horn else "龙角已破")+"　·　冰封释放 "+str(z.fired)+" 次",315,337,650,19,WHITE)
  center(prize,299,398,682,18,GOLD)
  choice("寒渊挑战",458,498,166,back)
  choice("返回探索",650,498,166,g.resume_field,true)
 else:
  shell("玄 霜 蛟 龙",846,628)
  cover("lake",Rect2(249,123,782,216))
  g.draw_rect(Rect2(249,123,782,216),Color("05163461"))
  pic("dragon",720,109,242,242)
  label("照雪峰　/　寒渊",283,171,16,WHITE)
  label("逆鳞之约",283,215,31,GOLD)
  label("上一次冰湖解封，距今已有七百年。",283,261,16,WHITE)
  label("这回，龙角上又系着一缕蓝线。",283,286,16,WHITE)
  for j in range(4):
   var left=251+j%2*394
   var y=354+j/2*72
   g.draw_rect(Rect2(left,y,384,65),Color("112b39bb"))
   g.draw_line(Vector2(left,y),Vector2(left,y+65),Color("b3e6ea"),2)
   label(str([100,70,40,15][j])+"%　·　"+d.phases10[j],left+16,y+25,17,GOLD)
   label(d.clues10[j],left+16,y+47,14,WHITE,366)
  center("首胜赠飞霜剑　·　胜场 %d　龙鳞 %d　霜角 %d　最高 %s"%[a.victories,a.scale,a.horn,a.grade if a.grade else "—"],245,527,790,16,GOLD)
  choice("合击谱",363,552,104,show_page.bind(1))
  choice("队伍",477,552,89,g.open_page.bind(0))
  choice("合击演练",576,552,122,start.bind(true))
  choice("正式挑战　·　Lv. %d"%maxi(3,s.level),708,552,211,start,true)
  center("演练免好感与神消耗，结束还原。正式战按当前队伍出战，建议三级后挑战。战斗中按 V 选合击。",236,626,808,15,WHITE)
