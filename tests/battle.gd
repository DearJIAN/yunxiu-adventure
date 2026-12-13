extends "res://tests/suite.gd"
func run():
 late()
 g.visit(0)
 g.prepare()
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
 await process_frame
 await RenderingServer.frame_post_draw
 g.begin(5,2,4,"0:6")
 var ui=g.modules.arena
 var q=g.modules.clash
 check(g.actor.id==0 and g.mobs.size()==4,"actor and foes")
 await shot("fight")
 press(KEY_TAB)
 check(g.focus==1,"Tab target")
 press(KEY_2)
 await shot("combat_skill")
 press(KEY_3)
 await shot("combat_art")
 press(KEY_R)
 await shot("combat_item")
 press(KEY_ESCAPE)
 press(KEY_ESCAPE)
 await shot("combat_help")
 press(KEY_ESCAPE)
 press(KEY_V)
 await shot("combat_joint")
 press(KEY_ESCAPE)
 press(KEY_2)
 ui.use(d.books[0][0])
 check(g.fx and g.actor.mp==g.actor.cap-12 and g.fx.targets[0].i==1,"pair attack drains")
 g.tick_fight(0.6)
 await shot("casting")
 g.tick_fight(1)
 var duration=0
 press(KEY_X)
 press(KEY_X)
 press(KEY_A)
 while g.screen=="fight" and duration<2000:
  g.tick_fight(0.2)
  duration+=1
 check(g.screen=="mode" and g.current=="outcome","outcome")
 await shot("settlement")
 check(s.fights>0 and s.done.has("0:6") and s.speed==4,"rewards")
 press(KEY_SPACE)
 check(g.screen=="field","battle exit")
