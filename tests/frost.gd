extends "res://tests/suite.gd"
func run():
 late()
 s.level=6
 s.party=[0,1,2]
 g.rest()
 g.resume_field()
 await process_frame
 await RenderingServer.frame_post_draw
 press(KEY_R)
 check(g.current=="frost","R gate")
 await shot("frost")
 var hall=g.modules.frost
 var q=g.modules.clash
 hall.show_page(1)
 await shot("joints")
 var snapshot=JSON.stringify(s)
 hall.start(true)
 g.auto=false
 await shot("dragon")
 hall.aim()
 var z=hall.z
 var d1=g.mobs[0]
 var fake={"skill":d.books[0][0],"skip":false}
 var n=hall.trial_damage(g.actor,d1,fake,5000)
 check(z.horn==0 and n<d1.max*0.31,"single target horn")
 q.hurt(d1,5000)
 g.next_actor()
 check(z.phase==1 and g.mobs.size()==3 and q.hurt(d1,99)==0,"ice wall")
 await shot("dragon_chat")
 press(KEY_ENTER)
 await shot("crystals")
 check(hall.trial_damage(g.actor,g.mobs[1],{"skill":{"el":3}},100)==170,"fire against crystal")
 q.hurt(g.mobs[1],999)
 q.hurt(g.mobs[2],999)
 check(d1.shield==0 and not hall.ice(),"clear crystals")
 q.hurt(d1,5000)
 g.next_actor()
 check(z.phase==2 and d1.el==1 and q.intent(d1).name=="暴风雪","snow")
 q.hurt(d1,5000)
 g.next_actor()
 check(z.phase==3 and z.charge==2,"charge")
 fake.skill=d.books[0][1]
 hall.trial_damage(g.actor,d1,fake,450)
 check(z.broken and g.score.breaks==1,"break")
 g.victory()
 check(JSON.stringify(s)==snapshot and hall.page==2,"rehearsal isolated")
 hall.start(false)
 var prev=x.union.victories
 g.victory()
 check(x.union.victories==prev+1 and d.suits[10].ids[0] in s.owned,"first victory")
 await shot("dragon_reward")
 hall.start(true)
 g.auto=true
 for turn in range(2600):
  if g.screen!="fight": break
  g.tick_fight(0.35)
 check(g.screen=="mode" and hall.page==2 and hall.heading=="演练完成","AI rehearsal end")
