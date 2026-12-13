extends "res://tests/suite.gd"
func run():
 var hub=g.modules.hub
 g.start_trip()
 s.flags.intro=true
 await RenderingServer.frame_post_draw
 g.resume_field()
 press(KEY_O)
 await shot("drawer")
 check(not hub.allowed(4),"gated")
 hub.go(4)
 check(g.current=="hub","locked")
 press(KEY_ESCAPE)
 s.phase=7
 s.step=31
 press(KEY_O)
 await shot("hub")
 press(KEY_0)
 await shot("atlas")
 for i in range(20):
  hub.show_card(i)
  check(hub.active_id==i,"all cards")
 hub.pin()
 check(x.album23.pin==19 and x.album23.visited.size()==8,"visited & pin")
 hub.set_pane("titles")
 hub.wear(0)
 await shot("titles")
 check(s.nameplate=="初过云桥","earned")
 hub.wear(1)
 check(s.nameplate=="初过云桥","locked title")
 late()
 hub.recount()
 check(hub.badges[10] and not hub.badges[9] and hub.values[9]==[2,4],"epilogues and endings")
 x.tides.ends=[0,1,2,3]
 hub.recount()
 check(hub.badges[9],"all four endings")
