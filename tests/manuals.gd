extends "res://tests/suite.gd"
func run():
 late()
 g.resume_field()
 s.level=6
 s.party=[0,1,2]
 s.heart=[]
 s.speed=4
 press(KEY_6)
 var lessons=g.modules.manuals
 check(g.current=="manuals","open tutorials")
 await shot("heart")
 lessons.start()
 g.victory()
 check(not s.heart and not lessons.learned,"miss if not used")
 await shot("lesson_retry")
 for i in range(12):
  lessons.choose(i)
  var before=s.items.duplicate()
  lessons.start()
  check(g.actor.id==i/3 and g.modules.clash.exclusives()[0].art22==i,"lesson first "+str(i))
  if i==4: await shot("lesson")
  g.auto=true
  for turn in range(1400):
   if g.screen!="fight": break
   g.tick_fight(0.15)
  check(g.screen=="mode" and lessons.reward and lessons.learned and i in s.heart,"learn "+str(i))
  check(before==s.items and x.heart.merit[i]==0,"lesson isolated")
 await shot("lesson_ok")
 check(g.store_slot(3) and g.restore_slot(3) and g.exclusive(2).has(d.heart22[7]),"ready in real battle")
