extends "res://tests/suite.gd"
func run():
 late()
 s.level=9
 s.party=[0,1,2]
 g.rest()
 s.phase=7
 s.step=35
 x.tides=d.initial.tides.duplicate(true)
 x.tides.ends=[0]
 x.chronicle.ending=0
 x.progress.legacy=false
 g.resume_field()
 await process_frame
 await RenderingServer.frame_post_draw
 press(KEY_K)
 check(g.current=="tides","K")
 var v=g.modules.tides
 await shot("tides")
 check(not v.unlocked(1) and v.unlocked(5),"gates")
 for i in range(10):
  v.detail(i)
  if i==0: await shot("trial")
  var old=s.hp.duplicate()
  v.begin()
  g.auto=true
  if i==4: await shot("lantern")
  if i==9: await shot("mirage")
  for turn in range(2800):
   if g.screen!="fight": break
   g.tick_fight(0.4)
  check(g.screen=="mode" and old==s.hp,"trial end "+str(i))
  if g.screen=="fight": g.retreat(false)
  if v.arc.marks[i]<3:
   v.begin()
   v.count=2
   g.victory()
  check(v.arc.marks[i]==3,"stars")
 check(v.total==30 and d.suits[17].ids[0] in s.owned and d.suits[16].ids[2] in s.owned,"star gear")
 v.go("prizes")
 await shot("prizes")
 v.detail(8)
 v.begin()
 var u=g.allies[0]
 var f={"skill":d.normal,"skip":false,"targets":[g.mobs[0]]}
 g.modules.clash.hurt(g.mobs[0],g.mobs[0].hp)
 for i in range(3):v.trial_after(u,f)
 check(g.mobs[0].hp>0,"duality")
 g.retreat(false)
 var dust=s.dust
 v.detail(1)
 v.go("hard")
 v.begin(true)
 v.count=3
 g.victory()
 v.begin(true)
 v.count=4
 g.victory()
 check(s.dust==dust+100 and v.arc.expert[1]==3,"expert paid once")
 v.begin(true)
 v.count=29
 v.trial_after(g.allies[0],f)
 g.next_actor()
 check(v.timeout and g.screen=="mode","30 turn expiry")
 v.go("archive")
 await shot("archive")
 g.store_slot(1)
 var prev=s.cash
 v.choose(2)
 v.new_cycle()
 if not check(g.screen=="dialogue" and x.tides.cycle==2 and s.phase==0 and s.cash==prev,"cycle"):return
 g.modules.drama.forward(true)
 g.resume_field()
 press(KEY_K)
 v.go("archive")
 await shot("past")
 check(v.previous!=null,"past copy")
 var both=g.read_data(records.export_pack(true))
 var option=records.read_pack(both)
 check(option.size()==3 and both.records.back().slot==4 and option.back().data.step==35,"backup includes previous journey")
 v.swap()
 check(s.step==35 and x.tides.cycle==1,"original")
 v.go("archive")
 v.swap()
 check(s.phase==0 and x.tides.cycle==2 and records.slot(1).step==35,"new journey")
 g.begin(5,1,2,"plot",{})
 check(g.allies[0].get("spring",false) and g.mobs[0].n>1,"pact")
 g.retreat(false)
 s.phase=7
 g.resume_field()
 press(KEY_K)
 for i in range(7):
  s.step=d.chapterStart13[i]
  v.bird(i)
  if i==0: await shot("swallow")
  v.turn(-1)
  v.turn(-3)
  check(i in v.arc.birds,"letter "+str(i))
  g.modules.drama.forward(true)
 check(g.modules.drama.homecoming(),"hidden end")
 s.step=35
 v.rewind()
 check(s.step==34 and x.tides.rewatch,"return to final")
 var xp=s.xp
 g.modules.drama.perform()
 g.modules.drama.forward(true)
 var pos=g.modules.drama.options.find("把七只燕子放回河上")
 if check(pos>=0,"last choice"):
  g.modules.drama.answer(pos)
  g.modules.drama.forward(true)
  check(x.chronicle.ending==3 and s.step==35 and s.xp==xp,"home")
