extends "res://tests/cadence.gd"
## The mirror reacts to the actual shield balance, not to guessed damage.
func cast_to_hit(caster,move,victim=null):
 g.actor=caster
 g.hitstop=0.0
 g.pause_left=0.0
 g.wait_timer=0
 g.fx={}
 g.modules.arena.reset()
 if not check(q.cast(move,victim),move.name+" cast"): return
 g.tick_fight(g.fx.hit+0.025)
 check(g.fx.hits==1,move.name+" impact")

func run():
 g.set_process(false)
 seed(426)
 s.area=0
 s.clock=390
 x.story.day=2
 s.party=[0,1,2]
 s.lead=0
 s.level=4
 s.auto_battle=false
 s.speed=1
 s.wear=d.starting.duplicate(true)
 g.rest()
 g.resume_field()
 g.prepare()
 g.begin(5,7,3,"spar")
 g.trans_key=g.screen+"/"+str(g.current)
 g.trans_at=g.elapsed-1.0
 g.clock=3
 q=g.modules.clash
 var art=g.modules.action
 var hero=g.allies[0]
 var healer=g.allies[1]
 var caster=g.allies[2]
 var foe=g.mobs[0]
 for v in g.allies:
  v.hp-=55
  v.status.poison=2
 hero.v[7]=0
 hero.mp=0
 var target=g.mobs[1]
 var start_hp=target.hp
 cast_to_hit(caster,d.books[2][0],target)
 check(target.hp<start_hp and caster.shield>0,"霜河引 hits once and shields its caster")
 check(not art.mirror_wards.has(caster.id),"not a 水月镜")
 if DisplayServer.get_name()!="headless": await shot("water_frost")
 cast_to_hit(healer,d.books[1][2])
 for v in g.allies: check(not v.status.get("poison",0) and v.hp>v.max-55,"净泉雨 "+v.name)
 if DisplayServer.get_name()!="headless": await shot("water_rain")
 var mirror=d.scrolls9[1][14]
 cast_to_hit(healer,mirror,hero)
 check(hero.shield>0 and hero.mp==32 and art.mirror_wards.has(hero.id),"水月镜 binds one ward")
 check(not art.mirror_visible(hero),"cast is not a shatter")
 if DisplayServer.get_name()!="headless": await shot("water_close")
 var old=hero.shield
 foe.atk=hero.def+10
 cast_to_hit(foe,d.normal,hero)
 check(hero.shield>0 and hero.shield<old,"shield absorbed a partial hit")
 check(art.mirror_visible(hero) and not art.mirror_contacts[hero.id].broken,"intact pulse")
 check(not art.mirror_visible(healer),"no feedback on a bystander")
 if DisplayServer.get_name()!="headless": await shot("water_absorb")
 foe.atk=hero.def+hero.shield+7
 cast_to_hit(foe,d.normal,hero)
 check(not hero.shield and not art.mirror_wards.has(hero.id),"ward consumed at zero")
 check(art.mirror_visible(hero) and art.mirror_contacts[hero.id].broken,"actual shatter")
 if DisplayServer.get_name()!="headless":
  g.hitstop=0
  g.tick_fight(0.12)
  await shot("water_break")
 g.fx.skip=true
 check(not art.mirror_visible(hero),"skipped feedback hidden")
 g.fx={}
 q.shield(hero,0.15)
 cast_to_hit(foe,d.normal,hero)
 check(not art.mirror_visible(hero),"unrelated new shield stays ordinary")
 g.resume_field()
 art.prune_mirrors()
 check(art.mirror_contacts.is_empty() and art.mirror_wards.is_empty(),"no stale ward references after battle")
