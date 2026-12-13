extends "res://tests/cadence.gd"

func run():
 g.set_process(false)
 g.prepare()
 q=g.modules.clash
 var land=g.modules.land
 var e=g.modules.echoes
 var play=g.modules.drama
 g.resume_field()
 s.party=[0,1,2]
 g.rest()
 g.modules.town.enter(-1)
 var origin=land.pos()
 for i in range(27):
  land.trace_step(origin+Vector2(i*6-162,0),origin+Vector2(i*6-156,0),true)
 var rows=[]
 land.followers(rows)
 check(rows.size()==2 and rows[0].friend35==1 and rows[1].friend35==2,"party in order")
 g.walking=true
 await shot("35_walk")
 land.clear_view()
 for i in range(18):
  var a=origin+Vector2(mini(0,i-9)*10,maxi(-9,i-18)*10)
  var b=origin+Vector2(mini(0,i-8)*10,maxi(-9,i-17)*10)
  land.trace_step(a,b,false)
 rows.clear()
 land.followers(rows)
 check(rows.size()==2 and rows[0].x==origin.x and rows[1].y==origin.y-90,"follow bend")
 land.clear_view()
 check(not land.trail,"clear on travel")
 e.dispute(0)
 play.index=2
 play.stamp=4
 g.elapsed+=2
 check(e.expression()==2,"quarrel")
 await shot("35_dispute")
 g.resume_field()
 s.done.handle32=true
 e.after_battle()
 play.index=3
 play.stamp=5
 g.elapsed+=2
 await shot("35_rescue")
 g.resume_field()
 for i in range(5):
  setup([2,0,1])
  var m=d.books[2][[2,3,0,1,4][i]]
  g.actor.mp=999
  check(m.el==i and q.cast(m,g.mobs[0]),"element "+str(i))
  if not g.fx: continue
  g.fx.time=g.fx.hit+0.05
  await shot("36_spell"+str(i))
 setup([0,1])
 var boss=g.mobs[0]
 check(g.modules.strokes.bamboo(),"grove")
 await shot("36_grove")
 check(q.cast(d.normal,boss),"slash")
 g.fx.time=g.fx.hit+0.035
 await shot("36_slash")
 g.fx={}
 boss.hp=boss.max/2
 g.modules.cadence.phase(boss)
 g.pause_left=0
 g.actor=boss
 check(q.cast(q.intent(boss),g.allies[0]),"king attacks")
 g.fx.time=g.fx.hit+0.1
 await shot("36_king")
 g.prefs[3]=true
 await shot("36_static")
