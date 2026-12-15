extends "res://tests/cadence.gd"
## Use the actual joint menu, keeping the visual timeline separate from combat state.
var arena

func ready_thunder():
 seed(317)
 s.area=3
 s.phase=7
 s.step=20
 s.party=[0,3,1]
 s.lead=0
 s.level=4
 s.wear=d.starting.duplicate(true)
 s.clock=390
 x.story.day=0
 s.auto_battle=false
 s.speed=1
 x.union.bond[2]=4
 g.rest()
 g.resume_field()
 g.begin(5,5,3,"spar")
 g.actor=g.allies[0]
 g.hitstop=0.0
 press(KEY_TAB)

func allies_state():
 return g.allies.map(func(v):return [v.id,v.hp,v.mp,v.next,v.turns])

func foes_state():
 return g.mobs.map(func(v):return [v.id,v.hp,v.shield,v.next,v.turns,v.status.duplicate(true)])

func bystanders():
 return [g.mobs[0],g.mobs[2]].map(func(v):return [v.hp,v.shield,v.status.duplicate(true)])

func open_and_cast():
 press(KEY_V)
 press(KEY_3)

func invalid_inputs():
 ready_thunder()
 var move=q.joint(2)
 var before=allies_state()
 var foes=foes_state()
 var hand=g.score.round
 press(KEY_V)
 check(arena.joint and g.focus==1,"V opens the joint menu and keeps the selected enemy")
 press(KEY_ESCAPE)
 check(not arena.joint and not arena.guide and not g.fx,"Escape closes the joint menu without starting a cast")
 x.union.bond[2]=3
 check(q.blocked(move)=="好感不足","bond below four is rejected")
 open_and_cast()
 check(arena.joint and not g.fx,"selecting a locked technique leaves the menu open")
 press(KEY_ESCAPE)
 x.union.bond[2]=4
 g.actor=g.allies[2]
 check(q.blocked(move)=="等待同伴回合","Lin cannot initiate the other pair's joint attack")
 open_and_cast()
 press(KEY_ESCAPE)
 check(not g.fx and allies_state()==before and foes_state()==foes and g.focus==1 and g.score.used.is_empty() and g.score.joints==0 and g.score.round==hand,"cancelling and invalid input preserve both sides, focus and action order")

func play_thunder(speed,skip_after=-1):
 ready_thunder()
 if speed==4:
  press(KEY_X)
  press(KEY_X)
 check(g.pace==speed,"selected presentation speed")
 var move=q.joint(2)
 var target=g.mobs[1]
 var before_hp=target.hp
 var before=allies_state()
 var others=bystanders()
 var hand=g.score.round
 var delayed=g.allies[1].next+g.period(g.allies[1])*0.25
 open_and_cast()
 if not check(g.fx and g.fx.skill==move and g.fx.targets==[target],"V then 3 uses Nine-Sky Thunder only on the locked enemy"): return []
 var fx=g.fx
 check(target.hp==before_hp and fx.hits==0 and is_equal_approx(fx.hit,1.38) and is_equal_approx(fx.len,2.60),"no early damage and unchanged five-strike schedule")
 check(g.allies[0].mp==before[0][2]-19 and g.allies[1].mp==before[1][2]-19 and g.allies[2].mp==before[2][2],"both participants pay 19, Lin pays nothing")
 check(is_equal_approx(g.allies[1].next,delayed) and g.score.round==hand and allies_state()[2]==before[2],"only the supporting participant is delayed; no turn advances on cast")
 check(g.score.used==[2] and g.score.moves==1 and g.score.joints==1 and q.blocked(move)=="本场已用","one action, once per fight")

 var shortened=false
 var damage_steps=[]
 for i in range(220):
  if not g.fx: break
  if skip_after>=0 and not shortened and fx.hits>=skip_after:
   check(fx.hits==skip_after,"skip requested at the intended beat")
   press(KEY_S)
   shortened=true
  var prior=fx.hits
  g.tick_fight(0.02)
  if speed==1 and skip_after<0 and fx.hits>prior:
   check(fx.hits==prior+1,"normal presentation resolves strikes one at a time")
   check(target.status.get("stun",0)==int(fx.hits==5),"only the final strike stuns")
   damage_steps.append(target.hp)
 if skip_after>=0: check(shortened,"S reached this case")
 if speed==1 and skip_after<0:
  var fall=[before_hp]+damage_steps
  check(damage_steps.size()==5,"five visible damage beats at normal speed")
  for j in range(1,fall.size()): check(fall[j]<fall[j-1],"each of the five beats damages the target")
 check(not g.fx and fx.hits==5 and g.score.round==hand+1 and g.score.moves==1 and g.score.joints==1,"all five strikes resolve and only one action hands off")
 check(target.hp>0 and target.hp<before_hp and target.status.get("stun",0)==1,"live selected enemy is damaged and stunned")
 check(bystanders()==others,"neither bystander takes damage or a status from the attack")
 check(g.allies[0].mp==before[0][2]-19 and g.allies[1].mp==before[1][2]-19,"remaining strikes never charge another cost")
 return [allies_state(),foes_state(),g.actor.id,g.score.round,g.score.damage,g.score.peak,g.score.joints,g.score.used.duplicate(),fx.hits]

func run():
 g.set_process(false)
 g.prepare()
 q=g.modules.clash
 arena=g.modules.arena
 invalid_inputs()
 var normal=play_thunder(1)
 check(not normal.is_empty() and play_thunder(4)==normal,"4x preserves damage, status, MP and handoff")
 check(not normal.is_empty() and play_thunder(1,0)==normal,"S before first contact preserves all five strikes and the result")
 check(not normal.is_empty() and play_thunder(1,2)==normal,"S between strikes preserves exactly the remaining strikes and the result")

 ready_thunder()
 g.actor=g.allies[1]
 var shen=g.allies[0]
 var due=shen.next+g.period(shen)*0.25
 open_and_cast()
 check(g.fx and g.fx.skill.duo==2 and g.fx.targets==[g.mobs[1]] and is_equal_approx(shen.next,due),"Lu can initiate the same move, in which case Shen is the delayed partner")
