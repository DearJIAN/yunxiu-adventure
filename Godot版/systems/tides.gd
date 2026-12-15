extends "res://systems/page.gd"
## 归潮录。一卷前尘只用于与现世互换，三份手动存档独立。
const WARDS=["春灯","秋鼓","夜泉"]
const EFFECTS=["全队开场护盾 20%","全队首次行动提前 30%","每人行动前恢复 5 神"]
const WORDS="一二三四五六七八九十"
const DIR=[-3,1,3,-1]
const BODIES=[Rect2(0,90,762,842),Rect2(773,134,760,796)]
const STRENGTH=[0.8,1.12,1.64,2.9,1.27,1.25,2.13,2.3,2.17,2.65]
var view="hall"
var idx=0
var mark=0
var pact=0
var previous=null
var lit=[]
var letter=0
var total: int:
 get: return arc.marks.reduce(func(a,b):return a+b,0)
var arc: Dictionary:
 get: return x.tides
var records:
 get: return g.modules.records
var replayed=false
var hard=false
var count=0
var last=-1
var wake=0
var dead=null
var timeout=false
var result_text=""
var reward=""
var note=""
var stars=0
var won_last=false
var cleared: bool:
 get: return s.phase==7 and s.step==35

func enter(arg):
 previous=null
 go(arg if arg is String else "hall")

func go(dest):
 view=dest
 if dest in ["archive","new","swap","pact"]: previous=records.native(g.read_data(records.path("past")))

func back():
 match view:
  "hall": super.back()
  "thread": go("birds")
  "swap","end": go("archive")
  "pact": go("new")
  "hard","result": go("floor")
  _: go("hall")

func key(k):
 if k==KEY_ESCAPE: return back()
 if view=="floor":
  if k in [KEY_LEFT,KEY_RIGHT]: detail(cycle(idx+(1 if k==KEY_RIGHT else -1),10))
  if k==KEY_ENTER: begin()
 if view=="thread":
  if k in range(KEY_1,KEY_9+1): turn(k-KEY_1)
  if k==KEY_H: turn(-1)

func click(_at,b,pressed):
 if b==MOUSE_BUTTON_RIGHT and pressed: back()

func exchange(next):
 if not save(): return false
 var path=records.path("past")
 var prev=g.read_data(path)
 if not records.native(next) or not records.write_json(path,s):
  say("前尘卷保存失败，当前旅程未改动")
  return false
 if not records.write_slot(0,next):
  if prev!=null: records.write_json(path,prev)
  else: DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
  return false
 records.activate(next)
 g.prepare()
 g.modules.land.safe_time=2
 return true

func swap():
 if previous==null or not exchange(previous): return
 open("tides")
 say("已交换两段旅程")

func choose(i):
 if not cleared: return
 pact=i
 go("pact")

func new_cycle():
 if not cleared or arc.cycle>=999 or view!="pact" or g.practicing: return
 var next=s.duplicate(true)
 var r=next.ext.tides
 r.cycle+=1
 r.pact=pact
 r.birds=[]
 r.plates=d.initial.tides.plates.duplicate(true)
 r.rewatch=false
 r.past=d.vows13.map(func(i):return x.chronicle.ending if i==34 else x.chronicle.decisions.get(str(i),0))
 var blank=g.template.duplicate(true)
 for k in ["area","pos","done","time","phase","step","choices","quests","clock","checkpoints","deaths","weather"]: next[k]=blank[k]
 for k in ["story","chronicle","world","invites"]: next.ext[k]=blank.ext[k]
 # 保留随身旅具与图谱，新一轮仍由谷口出发、重新走驿道。
 for k in ["place","px","py","visited","ore","letter","replied","ferry_seen","egret_seen","stencil","hung","rubbing","relit"]: next.ext.travel[k]=blank.ext.travel[k]
 next.ext.life.quests=blank.ext.life.quests
 next.ext.life.timers=blank.ext.life.timers
 next.ext.workshop.hour=390
 next.flags.intro=true
 if not exchange(next): return
 g.rest()
 save()
 var dream=["我昨晚还在桥上守灯，刚要喊你多下碗面。","奇怪，渡口那两株柳树怎么不见了？","家家窗上的蓝线，怎么一夜之间全拆了？","昨夜我们明明还在同一张桌上吃饭。"][r.past[6]]
 g.modules.drama.chat(2,[[1,"今晨我开门，台阶上放了一只湿漉漉的纸燕。"],[0,dream,true],[1,"你又在说梦话。来，把它拆开，里面有你的字。"],[0,"“别让第三声钟替你作主。集齐七只燕子，把路接回家。”"]],func(_i):open("chapters","log"))

func rewind():
 if not cleared or not g.modules.drama.homecoming(): return
 s.step=34
 arc.rewatch=true
 x.chronicle.decisions.erase("34")
 s.choices.erase("34")
 g.resume_field()
 save()
 g.track()

func scale_cycle():
 if arc.cycle<2 or g.battle.demo or g.fight_key=="mirror" or g.battle.has("ascend") or g.battle.trial: return
 var depth=mini(6,arc.cycle-1)
 for v in g.mobs:
  var n=mini(99,maxi(v.n,floori(s.level*0.82))+depth)
  v.max=roundi(maxi(v.max,(430+130*n if v.king else 70+44*n))*(1+0.14*depth))
  v.hp=v.max
  v.atk=maxi(v.atk,(26 if v.king else 12)+5*n)+depth*2
  v.def=maxi(v.def,n)
  v.spd=maxi(v.spd,90+2*n)+depth*3
  v.n=n
  v.next=g.period(v)
 for u in g.allies:
  match arc.pact:
   0: g.modules.clash.shield(u,0.2)
   1: u.next*=0.7
   2: u.spring=true

func available(i):
 return arc.cycle>1 and s.phase==7 and s.step>=d.chapterStart13[i]

func edges(k,angle=-1):
 var path=d.paths13[letter]
 var j=path.find(k)
 var a=DIR.find(path[j-1]-k) if j else 3
 var b=DIR.find(path[j+1]-k) if j!=8 else 1
 var delta=(arc.plates[letter][k] if angle<0 else angle)+7*k+5*letter+1
 return [(a+delta)%4,(b+delta)%4]

func trace():
 lit=[]
 var path=d.paths13[letter]
 var k=path[0]
 var entry=3
 while k in range(9) and k not in lit:
  var pair=edges(k)
  if entry not in pair: break
  lit.append(k)
  var exit_dir=pair[1] if pair[0]==entry else pair[0]
  if exit_dir==1 and k==path[8]: return lit.size()==9
  if (exit_dir==1 and k%3==2) or (exit_dir==3 and k%3==0): break
  k+=DIR[exit_dir]
  entry=(exit_dir+2)%4
 return false

func bird(i):
 if not available(i): return
 letter=i
 if i in arc.birds: return echo_letter()
 go("thread")
 turn(-2)

func turn(j):
 if view!="thread" or letter in arc.birds: return
 var plate=arc.plates[letter]
 if j in [-3,-1]:
  for k in d.paths13[letter]:
   var step=posmod(-7*k-5*letter-1,4)
   var real=edges(k,step)
   if real[0] in edges(k) and real[1] in edges(k): continue
   plate[k]=step
   if j==-1: break
 elif j>=0: plate[j]=(plate[j]+1)%4
 if trace():
  arc.birds.append(letter)
  s.dust+=45
  save()
  return echo_letter(true)
 if j!=-2:
  g.modules.music.chime("turn",0.81+lit.size()*0.046)
  save()

func echo_letter(fresh=false):
 var a=d.tales13[letter]
 var n=arc.past[letter]
 var first=d.finalEcho13[n] if letter==6 else a[3 if n==1 else 2]
 replayed=fresh
 g.modules.drama.chat(a[0],[[1,first,true],[1,a[4]],[0,a[5],true]],read_letter)

func read_letter(_i):
 open("tides","birds")
 if replayed: say("归燕 +1　星砂 +45")

func unlocked(i):
 return i%5==0 or arc.marks[i-1]>0

func detail(i):
 idx=i
 go("floor")

func begin(expert=false):
 if not unlocked(idx) or expert and not arc.marks[idx]: return
 hard=expert
 var q=d.trials13[idx]
 g.trial("tides",{"type":q[2],"n":maxi(q[4],s.level),"size":q[3],"title":("残灯 · " if hard else "")+q[0],"stage":["tides",0,513 if idx>=5 else 1,1536,510]})

func trial_start():
 count=0
 last=-1
 dead=null
 wake=0
 timeout=false
 var n=g.battle.n
 for u in g.allies:
  u.hp=u.max
  u.mp=u.cap
 for v in g.mobs:
  v.trait=""
  if v.king:
   v.name=d.trials13[idx][0]
   v.tall=true
  if idx==4 and v.i: v.name=["","左灯侍","右灯侍"][v.i]
  if idx==8: v.name="昼潮" if v.i else "夜潮"
  if idx==9: v.el=2
  v.max=roundi(STRENGTH[idx]*(360+100*n if v.king else 66+41*n)*(0.85 if v.i and idx!=8 else 1.0))
  v.atk=roundi(25+n*5.3 if v.king else 11+n*4.6)
  if idx in [4,9]: v.atk=roundi(v.atk*(1.48 if idx==9 else 1.18))
  v.def=n
  v.spd=(113 if v.king else 87)+n*1.7-v.i*3
  if hard:
   v.max=roundi(v.max*1.7)
   v.atk=roundi(v.atk*1.3)
   v.spd=roundi(v.spd*1.1)
  v.hp=v.max
  v.next=g.period(v)

func trial_damage(u,v,f,n):
 var el=f.skill.el
 match idx:
  0:
   if not u.foe and not u.get("struck",false): return n*2
  4:
   if v.king and g.live(g.mobs.slice(1)): return n*0.3
  6:
   if el in [0,2]: return n*2
  7:
   if not u.foe and el>=0 and last==el:
    if f.hits==1: g.pop(v,"吸收","86ebea")
    return 0
  9:
   if v.foe:
    var k=g.modules.clash.factor(el,v.el)
    return n*(2.0 if k>1 else 0.4 if k<1 else 1.0)
 return n

func wound(v,frac,why):
 if not v.hp or (g.invincible() and not v.foe): return
 var n=ceili(v.max*frac)
 var absorb=mini(n,v.shield)
 v.shield-=absorb
 var amount=g.modules.clash.hurt(v,n-absorb)
 g.pop(v,why+(" −"+str(amount) if amount else " 护盾"),"ffbc94")

func trial_after(u,f):
 var q=f.skill
 var ally=not u.foe
 if ally:
  count+=1
  if hard and count%6==0 and g.live(g.mobs):
   if count>=30:
    timeout=true
    g.expired=true
   else:
    for v in g.allies: wound(v,0.15,"残灯")
  if not f.skip:
   if q.get("power",0)>0: u.struck=true
   if idx==1 and q.target=="all": wound(u,0.05*f.targets.size(),"拂火")
   if idx==2:
    if q.get("cost",0):
     u.mp=maxi(0,u.mp-8)
     g.pop(u,"烛 −8","cedaff")
    if q.name==d.normal.name: g.modules.clash.heal(u,0,16)
   if idx==7 and q.get("power",0)>0: last=q.el
 elif u.hp>0:
  if idx==3 and u.turns>=3 and not f.skip:
   g.modules.clash.hurt(u,u.hp)
   for v in g.allies: wound(v,0.32,"灯灭")
  if idx==4 and not u.king and not f.skip and g.mobs[0].hp: g.modules.clash.heal(g.mobs[0],ceili(g.mobs[0].max*0.14))
  if idx==9:
   u.el=(u.el+1)%5
   g.pop(u,["雷","风","水","火","土"][u.el]+"潮","ace6ef")
 if idx==8 and g.live(g.mobs).size()==1:
  if dead==null:
   dead=g.mobs[0] if not g.mobs[0].hp else g.mobs[1]
   wake=2
  elif ally:
   wake-=1
   if not wake:
    dead.hp=ceili(dead.max*0.38)
    dead.next=g.now+g.period(dead)
    dead.status={}
    dead.shield=0
    g.pop(dead,"还潮","83ffe0")
    dead=null
 if idx==5 and ally: return 0.5 if q.get("guard",false) else 1.3
 return 1.0

func trial_hint():
 var info=["首次出手翻倍","群攻反伤","普攻额外回神","第三动灯灭","先破灯侍","防御借力","水雷翻倍","回声 · "+(["雷","风","水","火","土"][last] if last>=0 else "无"),"还潮剩 %d 动"%wake if dead!=null else "双灵共命","第三动大潮"][idx]
 return info+"　"+("残灯 %d/30　灼伤 %d"%[count,6-count%6] if hard else "%d/%d 动"%[count,d.trials13[idx][5]])

func trial_portrait(v,p,r):
 if not v.king: return false
 crop("guardians",BODIES[int(idx==9)],Rect2(p-Vector2.ONE*r,Vector2.ONE*2*r))
 return true

func trial_sprite(v,p,h,pose,alpha):
 if not v.king: return false
 var sea=idx==9
 var pulse=g.clock*(2.2 if sea else 3.5)
 var action=sin(PI*g.fx.time/g.fx.len) if g.fx and g.actor.id==v.id else 0
 var size=h*Vector2(1.07 if sea else 0.986,1.09)
 var mid=p-Vector2(action*h*0.17,h*(0.62-0.048*sin(pulse)))
 for j in range(11):
  var t=fposmod(g.clock*0.46+j*0.618,1)
  var a=g.clock*(-0.67 if sea else 0.86)+j*2.4
  var tint=Color("bfeeff" if sea else "ffb541")
  tint.a=sin(PI*t)*0.72*alpha
  g.draw_circle(mid+Vector2.from_angle(a)*size*Vector2(0.42+t*0.2,0.4),1+t*2.1,tint,true,-1,true)
 g.draw_set_transform(mid,cos(pulse)*0.033-0.14*action+float(pose==2)*0.08)
 crop("guardians",BODIES[int(sea)],Rect2(-size*0.5,size),Color(1,1,1,alpha))
 g.draw_set_transform(Vector2.ZERO)
 return true

func trial_weather():
 for i in range(38):
  var v=fposmod(i*0.37+g.clock*(0.04 if idx>=5 else -0.037),1)
  g.draw_set_transform(Vector2(1280*fposmod(i*0.618+g.clock*0.016,1),720*v),i+g.clock*2.0,Vector2(1,0.4))
  var tint=Color("fff1fe" if idx>=5 else "ffd17c")
  tint.a=0.6+0.33*sin(i+g.clock*2.2)
  g.draw_circle(Vector2.ZERO,3+i%3,tint)
 g.draw_set_transform(Vector2.ZERO)

func result(won,rec):
 var q=d.trials13[idx]
 var loot=[]
 var old=arc.expert[idx] if hard else arc.marks[idx]
 won_last=won
 result_text=q[0]+" · "
 note=q[1]
 if hard:
  result_text+="挑灯成功" if won else "灯火已尽" if timeout else "未破残灯" if rec.lost else "暂离残灯"
  if won:
   if not old:
    s.dust+=100
    x.house.gems[idx%5]+=1
    loot.append(d.gems11[idx%5][0]+"宝石 × 1　星砂 +100")
   arc.expert[idx]=mini(old if old else 999,count)
   note="最佳 %d 动"%arc.expert[idx]
  else: note="在第 6、12、18、24 动前展开护盾，再将合击留给最后一程。"
 else:
  stars=1+int(rec.score.outs==0)+int(count<=q[5])
  result_text+="破境" if won else "灯尽" if rec.lost else "暂离"
  if won:
   var before=total
   arc.marks[idx]=maxi(old,stars)
   arc.best[idx]=mini(arc.best[idx] if arc.best[idx] else 9999,count)
   note=q[6]
   if stars>old:
    s.dust+=(stars-old)*35
    loot.append("星砂 +%d"%((stars-old)*35))
   if not old:
    s.cash+=80
    loot.append("铜钱 +80")
   for pair in [[15,16,2],[30,17,0]]:
    if before<pair[0] and total>=pair[0]:
     var id=d.suits[pair[1]].ids[pair[2]]
     g.modules.craft.receive(id)
     loot.append(d.gear[id][0])
 reward="　".join(loot) if loot else "本关奖励已领取" if won else ""
 note+="\n我方出手 %d 次　队员倒下 %d 次　·　已还原精、神与丹药"%[count,rec.score.outs]
 if won: save()
 dead=null
 go("result")

func draw():
 match view:
  "hall": hall()
  "floor","hard": floor_info()
  "result": settlement()
  "birds": birds()
  "thread": thread()
  "archive": archive()
  "end": ending()
  "new": new_page()
  "prizes","pact","swap","rewind": dialog()

func stage(i,r):
 var a=Rect2(0,1+i*512,1536,510)
 var ratio=r.size.x/r.size.y
 if ratio<1536.0/510:
  a.position.x=(1536-510*ratio)/2
  a.size.x=510*ratio
 crop("tides",a,r)
 shade_rect(r,Color("05132200"),Color("051322bb"))
 g.draw_rect(r,GOLD if r.has_point(mouse) else Color("997954"),false,1)

func hall():
 shell("归 潮 录",750,489)
 label("第 %d 周目　·　"%arc.cycle+("初渡" if arc.cycle==1 else WARDS[arc.pact]),298,209,15,GOLD)
 label("试炼星数　%d / 30"%total,821,209,15,GOLD,163,HORIZONTAL_ALIGNMENT_RIGHT)
 for j in range(2):
  var left=298+j*349
  var r=Rect2(left,225,338,191)
  var ct=5-arc.marks.slice(j*5,j*5+5).count(0)
  stage(j,r)
  label("秘境 "+("贰" if j else "壹")+"　/　%d 关已破"%ct,left+20,329,15,WHITE)
  label(d.stages13[j],left+20,363,26,GOLD)
  for k in range(5):
   var n=arc.marks[j*5+k]
   g.draw_arc(Vector2(left+31+29*k,388),11,0,TAU,27,GOLD if n else Color("98bcb7"),1.1,true)
   center(str(n) if n else "◇",left+19+29*k,393,24,15,GOLD if n else WHITE)
  g.hit(r,detail.bind(j*5+mini(4,ct)))
 choice("七封归燕　"+("二周目开启" if arc.cycle==1 else "已拆 %d / 7"%arc.birds.size()),298,430,338,go.bind("birds"),false,44)
 choice("往事灯谱　结局 %d / 4　·　前尘卷"%arc.ends.size(),647,430,338,go.bind("archive"),false,44)
 var hint="两处秘境随时可战。通关七章后，可带着同伴重游云桥。" if arc.cycle==1 else "七燕回巢，十境皆明。钟响前有新的路可选。" if g.modules.drama.homecoming() else "每到新的一章，记得来拆一封旧信。"
 if cleared: hint="此程已达「"+d.endings9[x.chronicle.ending][0]+"」。可以继续游历，或封存这一程。"
 center(hint,274,507,730,15,WHITE)
 var show_rewind=cleared and g.modules.drama.homecoming()
 var left=380 if show_rewind else 461
 choice("星等奖励",left,537,123,go.bind("prizes"),false,37,16)
 if show_rewind: choice("重返钟前",left+134,537,124,go.bind("rewind"))
 left+=268 if show_rewind else 135
 choice("开启下一周目" if cleared else "寻访主线",left,537,141,go.bind("new") if cleared else open.bind("chapters"),true,37,16)
 choice("返回",left+153,537,87,back,false,37,16)

func badges(n):
 return "★".repeat(n)+"☆".repeat(3-n)

func floor_info():
 var q=d.trials13[idx]
 var j=idx/5
 var more=view=="hard"
 shell("残灯 · "+q[0] if more else d.stages13[j],853,607)
 stage(j,Rect2(248,124,784,175))
 var info="第%s关　/　%d 敌　Lv. %d"%[WORDS[idx%5],q[3],maxi(s.level,q[4])]
 label("残灯已破 %d / 10"%(10-arc.expert.count(0)) if more else info,273,201,18,WHITE)
 label(("最佳 %d 动"%arc.expert[idx] if arc.expert[idx] else "孤灯未灭") if more else q[0],273,242,28,GOLD)
 if arc.marks[idx]: label(q[6],273,279,17,WHITE)
 if more:
  text("满状态入战。敌方精提升 70%，攻击提升 30%，身法提升 10%。我方每行动六次，全队受一次上限 15% 的灼伤，可用护盾抵挡。第 30 动结束前必须击败全部敌人。",263,351,745,20,WHITE)
  label("此关首胜奖励已领取。可再挑战，刷新纪录。" if arc.expert[idx] else "首次破关可得 "+d.gems11[idx%5][0]+"宝石一颗，星砂 100。",263,476,19,GOLD)
  label("残灯单独计分，不影响归燕与结局。",263,525,18,WHITE)
  choice("普通关卡",470,584,160,back)
  choice("挑灯一试",646,584,160,begin.bind(true),true)
  return
 for k in range(j*5,j*5+5):
  var left=248+k%5*158
  row(d.trials13[k][0],badges(arc.marks[k]) if unlocked(k) else "未开启",left,314,151,detail.bind(k),k==idx)
 label("战局",265,419,19,GOLD)
 text(q[1],336,419,649,19,WHITE)
 label("摘星",265,491,19,GOLD)
 label("击败全部敌人　·　无人倒下　·　我方 %d 动内胜利"%q[5],336,491,19,WHITE)
 center(("最佳 %d 动。"%arc.best[idx] if arc.best[idx] else "")+("全队满状态入场，离开后恢复战前精、神与丹药。" if unlocked(idx) else "需先通过上一关。"),241,545,800,17,WHITE)
 choice("返回",334,583,103,back)
 choice(d.stages13[1-j],450,583,154,detail.bind(0 if j else 5))
 choice("残灯 · %d 动"%arc.expert[idx] if arc.expert[idx] else "残灯挑战",617,583,152,go.bind("hard"),false,39,17,arc.marks[idx]>0)
 choice("再次挑战" if arc.marks[idx] else "入境",782,583,160,begin,true,39,17,unlocked(idx))

func settlement():
 shell(result_text,794,433)
 center("%d / 10"%(10-arc.expert.count(0)) if hard else badges(stars) if won_last else "◇",248,271,784,39,GOLD)
 text(note,307,333,676,19,WHITE)
 center(reward,253,450,774,21,GOLD)
 choice("归潮录",321,501,140,go.bind("hall"))
 choice("关卡详情",474,501,140,back)
 choice("再试一次",627,501,140,begin.bind(hard),not won_last)
 if won_last: choice("下一关" if idx%5!=4 else "另一处秘境",780,501,164,detail.bind((idx+1)%10),true)

func birds():
 shell("旧雨 · 七封归燕",855,490)
 center("通关后开启下一周目，重回旧地。上一次你怎样回答，他们都还记得。" if arc.cycle==1 else "本周目每进入一章，便可拆一封旧信。已经拆过的信可随时重读。",222,216,830,18,WHITE)
 for i in range(7):
  var left=244+i*115
  var done=i in arc.birds
  var enabled=available(i)
  var r=Rect2(left,249,102,134)
  g.draw_rect(r,Color("264642") if done else Color("122c34"))
  g.draw_rect(r,GOLD if done or (enabled and r.has_point(mouse)) else Color("a6896088"),false,1)
  center(WORDS[i],left,282,102,16,GOLD)
  center(d.tales13[i][1],left,320,102,19,GOLD if enabled else Color("b3b8ad"))
  center("重读" if done else "拆信" if enabled else "待启",left,361,102,15,WHITE)
  if enabled: g.hit(r,bird.bind(i))
 center("归燕 %d / 7　·　破境 %d / 10"%[arc.birds.size(),10-arc.marks.count(0)],225,425,830,18,GOLD)
 text("二周目起，集齐归燕并通过两境十关，可在第三声钟响前另作一次选择。若已结局，可以从归潮录重返最后一幕。",252,467,788,18,WHITE)
 choice("归潮录",483,535,146,back)
 choice("前往故事",643,535,149,open.bind("chapters"),true)

func thread():
 shell("第"+WORDS[letter]+"封 · "+d.tales13[letter][1],826,480)
 var path=d.paths13[letter]
 for k in range(9):
  var r=Rect2(282+k%3*106,229+k/3*106,102,102)
  var tint=GOLD if k in lit else Color("77b6b4")
  g.draw_rect(r,Color("29493f") if k in lit else Color("12323b"))
  g.draw_rect(r,GOLD if r.has_point(mouse) else Color("ccbd8f77"),false)
  var pts=edges(k).map(func(side):return r.get_center()+Vector2.from_angle((side-1)*PI/2)*51)
  var path_pts=PackedVector2Array()
  for t in range(21):
   var a=t*0.05
   path_pts.append(pts[0].lerp(r.get_center(),a).lerp(r.get_center().lerp(pts[1],a),a))
  g.draw_polyline(path_pts,Color(tint,0.15),11,true)
  g.draw_polyline(path_pts,tint,4,true)
  if k in [path[0],path[8]]: center("入" if k==path[0] else "出",r.position.x,r.position.y+25,102,17,GOLD)
  g.hit(r,turn.bind(k))
 label("归燕传书　%d / 7"%(letter+1),648,252,16,WHITE)
 label(d.chapters9[letter][0],648,297,26,GOLD)
 text("点一下顺时针转九十度。从「入」到「出」连成一条经过全部九片的线。",648,346,325,18,WHITE)
 label("已接 %d / 9 片"%lit.size(),648,422,19,GOLD)
 choice("暂离",648,450,147,back)
 choice("校正一片",808,450,160,turn.bind(-1))
 choice("请同伴相助",648,502,320,turn.bind(-3),true)

func archive():
 shell("往事 · 四盏灯",824,492)
 for i in range(4):
  var left=265+i*191
  var open_end=i in arc.ends
  var r=Rect2(left,196,177,134)
  g.draw_rect(r,Color("522e24") if open_end else Color("132b33"))
  g.draw_rect(r,GOLD if open_end else Color("9e805e99"),false,1)
  center("灯舟城家"[i],left,255,177,32,GOLD if open_end else Color("ac9f84"))
  center(d.endings9[i][0] if open_end else "尚未点亮",left,298,177,17,WHITE)
  if open_end: g.hit(r,light.bind(i))
 label("第 %d 周目"%arc.cycle+("　·　"+WARDS[arc.pact]+"相伴" if arc.cycle>1 else "")+"。留影记录已抵达的结局，点击灯笼可重读。",273,370,18,WHITE)
 label("前尘卷",273,417,21,GOLD)
 var detail_text="开启下一周目时，自动封存当前旅程。"
 if previous!=null:
  detail_text="第 %d 周目　Lv. %d　"%[previous.ext.tides.cycle,previous.level]+("终章 · "+d.endings9[previous.ext.chronicle.ending][0] if previous.step==35 else "已过 %d 幕"%previous.step)+"。交换后，当前旅程会存入前尘卷，可以再次切回。"
  choice("交换两段旅程",832,390,168,go.bind("swap"))
 text(detail_text,273,466,715,18,WHITE)
 choice("返回",402,535,114,back)
 choice("手动备份",532,535,145,g.open_page.bind(6))
 choice("再赴云桥" if cleared else "继续主线",693,535,177,go.bind("new") if cleared else open.bind("chapters"),true)

func light(i):
 if i not in arc.ends: return
 mark=i
 go("end")

func ending():
 shell("结局 · "+d.endings9[mark][0],744,352)
 text(d.endings9[mark][1],330,305,626,22,WHITE)
 choice("往事灯谱",558,463,164,back,true)

func new_page():
 shell("再赴云桥 · 第 %d 周目"%(arc.cycle+1),792,418)
 text("继承等级、修为、已学仙术、装备、钱物、灵兽、洞府、图鉴和挑战记录。剧情、支线、地图探索、委托和归燕重新开始。野外与剧情敌人会随等级增强。",286,246,707,18,WHITE)
 text("当前进度会写入前尘卷"+("，覆盖上一份前尘卷" if previous!=null else "")+"。需要保留多份时，先按存档另存一卷。",286,331,711,18,GOLD)
 for i in range(3): row(WARDS[i],EFFECTS[i],285+i*240,395,226,choose.bind(i))
 choice("返回",490,492,140,back)
 choice("存档",644,492,146,g.open_page.bind(6))

func dialog():
 var title=""
 var msg=""
 var fn=Callable()
 match view:
  "prizes":
   title="星等奖励 · %d / 30"%total
   msg="每新摘一星可获 35 星砂，每关首胜再得 80 铜钱。\n\n十五颗星　　九曜 · %s%s\n三十颗星　　应龙 · %s%s\n\n残灯每关首胜另赠一颗宝石与 100 星砂。"%[d.gear[d.suits[16].ids[2]][0],"　已得" if total>=15 else "",d.gear[d.suits[17].ids[0]][0],"　已得" if total==30 else ""]
  "swap":
   title="交换两段旅程"
   msg="当前旅程与前尘卷将互换。你可以随时返回归潮录再次交换。三卷手动存档不受影响。"
   fn=swap
  "pact":
   title="携"+WARDS[pact]+"渡河"
   msg="将把当前旅程封入前尘卷"+("，替换其中的旧记录" if previous!=null else "")+"。新的旅程会从听泉谷重新开始。三卷手动存档不受影响。"
   fn=new_cycle
  "rewind":
   title="重返钟前"
   msg="新的归路已开启。将回到终章最后一幕，重新选择钟声响起后的归宿。已点亮的结局仍会保留。"
   fn=rewind
 shell(title,697,357)
 text(msg,334,285,607,19,WHITE)
 choice("返回",477 if fn.is_valid() else 573,466,136,back,true)
 if fn.is_valid(): choice("确认启程" if view=="pact" else "确认",632,466,153,fn)
