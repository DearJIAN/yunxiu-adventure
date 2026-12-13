extends "res://systems/page.gd"
const SIZES=[2,1,1,2,2,3,3,1,3,3,2,3]
const PATHS=["逐风","济世","御灵","回天"]
var id=0
var reward=false
var learned=false
var h: int:
 get: return id/3
var art: Dictionary:
 get: return d.heart22[id]

func enter(arg):
 choose(arg if arg is int else s.lead*3)

func choose(i):
 reward=false
 id=clampi(i,0,3*g.party_size()-1)

func back():
 if reward: reward=false
 else: super.back()

func key(k):
 match k:
  KEY_UP,KEY_DOWN: choose(h*3+cycle(id+(1 if k==KEY_DOWN else -1),3))
  KEY_LEFT,KEY_RIGHT: choose(cycle(h+(1 if k==KEY_RIGHT else -1),g.party_size())*3)
  KEY_ENTER: start()
  KEY_ESCAPE,KEY_6: back()

func rank(i):
 return d.ranks22[2 if x.heart.merit[i]>=7 else 1 if x.heart.merit[i]>=3 else 0]

func start():
 var party=[h]+s.party.filter(func(i):return i!=h)
 for i in range(g.party_size()):
  if not i in party: party.append(i)
 reward=false
 g.trial("manuals",{"lesson":id,"party":party.slice(0,3),"size":SIZES[id],"type":4,"n":s.level,"title":"演武 · "+art.name,"stage":"court22","song":25})

func trial_start():
 g.auto=false
 for v in g.allies:
  v.max=maxi(160,v.max)
  v.hp=v.max
  v.cap=maxi(65,v.cap)
  v.mp=v.cap
  v.atk=maxi(32,v.atk)
  v.next=0 if v.i==0 else g.period(v)
  if v.i==1 and id==4: v.hp=0
  if v.i and id in [3,5,11]: v.hp=ceili(v.max*0.4)
  if v.i==1 and id==10: v.status.seal=2
  if v.i==2 and id==10: v.status.poison=3
 for v in g.mobs:
  v.max=96+14*s.level
  v.hp=v.max
  v.atk=16+s.level*2
  v.def=s.level
  v.next=68+v.i*11
 if id in [1,9]: g.mobs[0].next=7
 if id==2: g.modules.clash.shield(g.mobs[0],0.65)
 if id==7: g.mobs[0].status.poison=3

func trial_weather():
 if g.prefs[3]: return
 for i in range(42):
  var t=fposmod(g.clock*0.16+i*0.363,1)
  var p=Vector2(fposmod(1280*(i*0.481+0.2*t),1280),720*t)
  g.draw_line(p,p+Vector2.from_angle(i+8*t)*6,Color("ffc5badc" if i%2 else "fff0dfda"),3,true)

func trial_hint():
 return d.tests22[id]

func result(won,rec):
 reward=won
 learned=id in rec.score.arts
 if won and learned and not id in s.heart:
  s.heart.append(id)
  g.modules.music.chime("confirm")
  save()

func training():
 g.hero=h
 if g.trail and g.trail.back()=="practice": g.leave_mode()
 else: open("practice")

func draw():
 if reward:
  shell("心诀已领悟" if learned else "还差一式",670,435,"court22")
  g.modules.cloud.glyph(art,Vector2(640,271),90)
  center(art.name,329,364,622,25,GOLD)
  text(art.desc if learned else "这一场赢了，但没有使出要学的心诀。再试一次，先在专属技能中施展此式。",361,414,567,18,WHITE)
  choice("演武台",560 if learned else 478,489,160,back,true)
  if not learned: choice("再试一次",649,489,160,start)
  return
 shell("十 二 心 诀",810,537,"court22")
 for j in range(g.party_size()):
  var left=267+j*190
  var rect=Rect2(left,171,182,67)
  g.draw_rect(rect,Color("5e523a99" if j==h else "132d38aa"))
  g.modules.cloud.face(j,Rect2(left+20,180,50,50))
  label(d.people[j],left+82,200,16,GOLD)
  label(d.roles[j]+" · "+PATHS[j],left+82,222,13,WHITE)
  g.hit(rect,choose.bind(j*3))
 for j in range(3):
  var i=h*3+j
  var top=276+j*84
  var rect=Rect2(268,top,286,75)
  g.draw_rect(rect,Color("56483599" if i==id else "152c36aa"))
  g.modules.cloud.glyph(d.heart22[i],Vector2(301,top+37),54)
  label(d.heart22[i].name,341,top+45,17,GOLD)
  label(rank(i) if i in s.heart else "去试招",485,top+45,14,WHITE)
  g.hit(rect,choose.bind(i))
 var mer=x.heart.merit[id]
 var power="威力 "+str(roundi(art.power*100)) if art.power else "辅助"
 g.draw_rect(Rect2(573,252,441,286),Color("081921b9"))
 center(d.disciplines[art.el]+"　"+art.name+"　"+power+" · %d 神"%art.cost,577,293,433,20,GOLD)
 center(art.desc,576,329,435,15,WHITE)
 for j in range(7): g.draw_rect(Rect2(593+j*58,352,54,10),Color("f0c676" if j<mer else "435860"))
 center((rank(id)+" · %d / 7 场"%mer) if id in s.heart else "在演武台施展此式并获胜即可领悟。",574,388,441,14,WHITE)
 text("在野外或主线战斗中使用并获胜。三场后每次施法回 3 神，七场后加 12% 自身护盾。心诀之间共用一回合调息。",592,421,404,15,Color("b4cace"))
 choice("再练一场" if id in s.heart else "上演武台",727,477,136,start,not id in s.heart,39,16)
 choice("图解",480,560,88,open.bind("manual",19))
 choice("回到修行",576,560,125,training)
 choice("离开",710,560,89,back)
