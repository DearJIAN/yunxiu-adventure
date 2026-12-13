extends "res://tests/suite.gd"
func route():
 var land=g.modules.land
 for n in range(350):
  if not land.path: break
  land.move(0.05,Vector2.ZERO)
  if x.story.room>=0: g.modules.town.tick(0.05)
 check(not land.path,"arrived")

func run():
 var play=g.modules.drama
 var town=g.modules.town
 g.elapsed=1.0
 await shot("title")
 press(KEY_ENTER)
 await process_frame
 await RenderingServer.frame_post_draw
 play.stamp=1
 check(g.screen=="dialogue","opening")
 await shot("intro")
 press(KEY_X)
 await shot("opening")
 press(KEY_ENTER)
 check(x.story.room==3 and g.screen=="dialogue","dream")
 press(KEY_X)
 check(s.phase==1,"wake")
 for i in range(3):
  g.track()
  route()
 check(g.screen=="dialogue" and town.room==1,"talk granny")
 press(KEY_X)
 check(s.phase==2,"pick herbs")
 g.track()
 route()
 check(s.phase==3 and s.leaf>=2,"herb collected")
 for j in range(2):
  g.track()
  route()
 press(KEY_X)
 check(s.phase==4 and g.current=="drama","delivered")
 await shot("reward")
 press(KEY_ENTER)
 g.track()
 route()
 check(g.screen=="dialogue","bamboo talk")
 press(KEY_X)
 check(g.screen=="fight" and g.mobs.size()==2,"rescue battle")
 g.victory()
 check(g.screen=="dialogue" and x.story.recover,"promise")
 press(KEY_X)
 press(KEY_ENTER)
 await shot("join")
 check(x.story.bond==3 and 1 in s.party and s.phase==5,"join")
 press(KEY_ENTER)
 press(KEY_ENTER)
 g.track()
 check(s.area==3,"seal gate")
 s.done["3:4"]=true
 g.track()
 route()
 check(g.screen=="dialogue" and s.area==4,"found jade")
 press(KEY_X)
 check(s.phase==6,"take jade")
 press(KEY_ENTER)
 for i in range(2):
  g.track()
  route()
 press(KEY_X)
 check(s.phase==7 and x.story.history.size()>15,"end prologue")
 g.track()
 check(g.screen=="dialogue","first scene")
 press(KEY_X)
 check(g.modules.echoes.active,"party dispute")
 press(KEY_X)
 press(KEY_1)
 check(s.done.has("whistle32") and s.step==1 and x.chronicle.step==1,"advance scene")
 town.enter(0)
 play.speak(7)
 press(KEY_X)
 check(x.story.child,"child")
 town.enter(8,Vector2(155,288))
 town.activate("box")
 check(x.story.box,"box")
 town.enter(0)
 play.speak(1)
 press(KEY_X)
 check(x.story.friend,"friend")
 s.clock=1200
 s.ore=2
 town.enter(0)
 play.speak(3)
 press(KEY_X)
 check(x.story.night,"lantern")
 play.chat(9,[[1,"看那边。"],[0,"好。"]])
 await shot("late_chat")
 press(KEY_A)
 play.tick(4)
 play.tick(4)
 check(g.screen=="field","auto")
