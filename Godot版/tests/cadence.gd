extends "res://tests/suite.gd"
var q
func setup(party):
 s.party=party
 s.lead=party[0]
 s.step=3
 s.phase=7
 s.auto_battle=false
 s.speed=1
 s.level=4
 s.wear=d.starting.duplicate(true)
 g.rest()
 g.resume_field()
 g.begin(5,3,3,"plot",d.scenes9[3].foe)
 g.clock=3
 g.actor=g.allies[0]
 g.pause_left=0
 g.fx={}
 g.pops.clear()

func duel(speed,skip):
 seed(317)
 setup([0,1])
 x.union.bond[0]=2
 g.pace=speed
 var trace=[]
 var boss=g.mobs[0]
 boss.turns=1
 check(q.intent(boss,true).heavy,"read windup")
 check(q.cast(d.books[0][0],boss),"interrupt")
 for j in range(4):
  if skip: press(KEY_S)
  for t in range(300):
   if not g.fx: break
   g.tick_fight(0.02)
  trace.append([g.actor.id,g.score.round,boss.hp,boss.pierce,g.allies[0].mp,g.allies[1].mp,g.score.breaks])
  if j==0: check(g.score.breaks==1 and q.intent(boss,true).name=="失势","broken")
  if j==3: break
  if g.actor.foe: q.cast(q.intent(g.actor),g.allies[0])
  else: q.cast(d.guard,g.actor)
 return trace

func run():
 g.set_process(false)
 g.prepare()
 q=g.modules.clash
 var original=s.duplicate(true)
 s.phase=5
 x.union.bond[0]=0
 g.modules.drama.promise(1)
 check(x.union.bond[0]>=2,"bamboo promise unlocks pair")
 g.s=original.duplicate(true)
 g.resume_field()
 g.begin(4,1,1,"spar")
 g.actor=g.allies[0]
 var foe=g.mobs[0]
 foe.turns=2
 check(q.intent(foe,true).heavy and q.cast(d.books[0][0],foe),"single hero ordinary windup")
 g.tick_fight(0.64)
 check(foe.get("broken",false) and foe.pierce==2,"ordinary interrupted")
 g.retreat()
 g.s=original.duplicate(true)
 var fast=resolve(true,4)
 g.s=original.duplicate(true)
 var slow=resolve(true,1)
 check(fast==slow,"same victory rewards and sequence")
 g.s=original.duplicate(true)
 resolve(false,1)
 g.s=original.duplicate(true)
 var normal=duel(1,false)
 check(duel(4,false)==normal and duel(1,true)==normal,"same actions, status and cost")
 setup([0,1])
 var boss=g.mobs[0]
 boss.turns=1
 await shot("31_warning")
 check(q.cast(d.books[0][0],boss),"sword")
 g.tick_fight(0.55)
 await shot("31_sword")
 boss.hp=boss.max/2
 g.modules.cadence.phase(boss)
 check(g.pause_left>0 and q.intent(boss).name=="裂竹穿云" and q.intent(boss,true).name=="百节回春","phase change")
 await shot("31_phase")
 g.pause_left=0
 g.fx={}
 g.actor=g.allies[1]
 g.actor.mp=36
 var hero=g.allies[0]
 hero.status.poison=2
 hero.hp=7
 var art=d.books[1][1]
 check(q.cast(art,hero),"clean")
 g.tick_fight(0.68)
 check(not q.afflicted(hero) and hero.hp>7 and g.actor.mp==41-art.cost,"clean reward")
 await shot("31_clean")
 g.fx={}
 x.union.bond[0]=2
 var duo=q.joint(4)
 for v in g.allies: v.mp=40
 check(q.cast(duo),"pair")
 g.tick_fight(0.45)
 await shot("31_pair")
 check(g.allies.all(func(v):return v.mp==40-duo.cost) and q.blocked(duo)=="本场已用","shared cost once")
 g.retreat(true)
 press(KEY_R)
 check(g.screen=="fight" and g.mobs[0].trait=="逆生竹王" and g.mobs.size()==3,"retry")
 setup([3,0,2])
 var guard=g.actor
 hero=g.allies[1]
 check(q.cast(d.books[3][4],hero),"protection")
 g.tick_fight(0.65)
 check(hero.get("ward",-1)==3,"ward set")
 g.fx={}
 g.actor=g.mobs[1]
 var life=hero.hp
 var before=g.actor.hp
 guard.v[7]=0
 check(q.cast(d.normal,hero),"incoming")
 g.tick_fight(0.41)
 check(not hero.has("ward") and hero.hp==life and guard.hp<guard.max and g.actor.hp<before,"redirect once and counter")
 await shot("31_ward")
 g.fx={}
 g.actor=g.allies[2]
 g.actor.mp=100
 q.cast(d.books[2][0],g.mobs[0])
 g.tick_fight(0.68)
 g.fx={}
 check(q.cast(d.books[2][1],g.mobs[1]) and g.fx.has("shift"),"element switch")
 g.tick_fight(0.56)
 await shot("31_shift")
 g.retreat()
 s.party=[0,1]
 s.lead=0

func resolve(interrupt,speed):
 seed(317)
 setup([0,1])
 g.pace=speed
 var trace=[]
 var guards=0
 for tick in range(6000):
  if g.screen!="fight": break
  if not g.fx and not g.actor.foe and g.pause_left<=0:
   var hero=g.actor
   var boss=g.mobs[0]
   var skill=d.normal
   var aim=g.live(g.mobs)[0]
   var low=g.weakest(g.live(g.allies))
   if hero.id==1 and low.hp<low.max*0.64 and not q.blocked(d.books[1][1]):
    skill=d.books[1][1]
    aim=low
   elif hero.id==0 and boss.hp and q.intent(boss,true).get("heavy",false):
    if interrupt and not q.blocked(d.books[0][0]): skill=d.books[0][0]
    elif not interrupt and guards<3:
     skill=d.guard
     aim=hero
     guards+=1
   elif hero.id==0 and boss.hp and not interrupt and not q.blocked(d.books[0][4]): skill=d.books[0][4]
   if not q.cast(skill,aim): break
   trace.append(skill.name)
  g.tick_fight(0.03)
 check(g.modules.echoes.active and s.step==3,"rescue before settlement")
 press(KEY_X)
 check(s.done.has("crossed32"),"party safely across")
 print("竹王 ",speed,"x ",trace," step ",s.step," breaks ",g.score.breaks)
 check(s.step==4 and (g.score.breaks>0 if interrupt else guards>0),"bamboo victory")
 return [trace,s.cash,s.dust,s.xp,s.items.duplicate(),g.score.round,g.score.damage]
