extends "res://tests/suite.gd"

func run():
 var cloud=g.modules.cloud
 s.flags.intro=true
 g.start_trip()
 await process_frame
 await RenderingServer.frame_post_draw
 press(KEY_ESCAPE)
 await shot("team_entry")
 check(g.page==0 and g.screen=="album","menu")
 click(296,658)
 check(g.page==1,"bag")
 for n in range(1,9):
  press(KEY_RIGHT)
  check(g.cat==n%8,"category"+str(n))
 press(KEY_DOWN)
 await shot("bag_hover")
 check(g.row==1 and g.cat==0,"hover does not select")
 press(KEY_P)
 await process_frame
 g.slot_action(1,true)
 check(cloud.snaps.has(1),"thumbnail")
 await shot("thumbnail")
 g.slots.clear()
 cloud.snaps.clear()
 press(KEY_ESCAPE)
 press(KEY_P)
 check(g.slots[0]!=null and cloud.snaps.has(1),"disk thumbnail")
 s.cash=201
 g.slot_action(1,false)
 check(s.cash==201,"read confirm")
 g.slot_action(1,false)
 check(s.cash==180 and g.screen=="field","loaded")
 check(records.history().size()==1,"undo")
 press(KEY_I)
 await shot("music")
 for j in range(28):
  g.play_song(j)
  g.sync_music()
  check(g.song==j and g.audio.stream.get_length()>0,"song "+str(j))
 press(KEY_I)
 check(g.screen=="field","music back")
 press(KEY_M)
 await shot("map")
 check(g.screen=="mode" and g.current=="map","chart")
 g.modules.map.unseen()
 check(g.screen=="field" and g.modules.land.path,"survey")
 s.phase=7
 press(KEY_J)
 await shot("realm")
 var pt=s.pos.duplicate()
 g.modules.realm.go(3)
 check(s.area==3,"realm")
 g.return_realm()
 check(s.pos==pt and s.area==0,"return")
 press(KEY_N)
 await shot("log")
 press(KEY_N)
 press(KEY_Y)
 await shot("chapters")
 s.step=35
 await shot("ending")
