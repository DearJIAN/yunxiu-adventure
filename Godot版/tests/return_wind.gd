extends "res://tests/cadence.gd"
## Exercise the real four-target cast, including its second 0.16 s beat.
func run():
 g.set_process(false)
 g.prepare()
 q=g.modules.clash
 var art=g.modules.action
 art.prepare()
 check(art.moves.size()==112,"104 profiles plus eight 四时传承")
 var seen={}
 for name in art.moves:
  var pair=art.moves[name][0]
  var key=":".join(pair)
  check(not seen.has(key) and pair[0] in art.FRAMED and pair[1] in art.FRAMED,name+" painted pair")
  seen[key]=true
 for h in range(4):
  for m in d.skills14[h]:
   var profile=art.lookup(m)
   check(profile and profile[3]==4 and profile[1]==h,m.name+" uses the correct hero")
 check(art.wind_ready(),"eight wind cels, 4 × 2")
 seed(317)
 late()
 g.visit(0)
 s.party=[0,1,2]
 s.lead=0
 s.level=1
 s.xp=0
 s.clock=390
 x.story.day=0
 x.union.bond.fill(0)
 s.known[0]=[4,5,6,7]
 s.wear=d.starting.duplicate(true)
 s.rank.fill(0)
 s.schools=[[],[],[],[]]
 s.heart=[]
 x.sword4.fill(0)
 x.affinity4.fill(0)
 s.auto_battle=false
 s.speed=1
 g.rest()
 g.resume_field()
 g.begin(5,2,4,"0:6")
 g.trans_key=g.screen+"/"+str(g.current)
 g.trans_at=g.elapsed-1.0
 g.hitstop=0.0
 var caster=g.actor
 var before=caster.mp
 var move=d.books[0][3]
 if not check(caster.id==0 and q.cast(move),"回风舞"): return
 var cast=g.fx
 check(cast.targets.size()==4 and cast.hit==0.62 and cast.skill.hits==2,"four enemies, two beats")
 check(caster.mp==before-move.cost,"charge mana once")
 var first_hp=g.mobs.map(func(v): return v.hp)
 g.tick_fight(cast.hit-0.05)
 check(cast.hits==0 and first_hp==g.mobs.map(func(v): return v.hp),"no early damage")
 if DisplayServer.get_name()!="headless": await shot("wind_approach")
 for beat in [1,2]:
  g.hitstop=0.0
  g.tick_fight(cast.hit+0.16*(beat-1)-cast.time+0.015)
  check(cast.hits==beat and g.combo==4*beat,"all four targets struck on beat %d"%beat)
  var now=g.mobs.map(func(v): return v.hp)
  for i in range(4): check(now[i]<first_hp[i],"sweep %d target %d"%[beat,i])
  first_hp=now
  if DisplayServer.get_name()!="headless": await shot("wind_strike%d"%beat)
 g.hitstop=0.0
 g.tick_fight(0.19)
 if DisplayServer.get_name()!="headless": await shot("wind_leaves")
 check(cast.hits==2 and first_hp==g.mobs.map(func(v): return v.hp),"no third impact in leaf trail")
