extends "res://tests/suite.gd"
## One continuous new game, no author tools, scripted kills, or prefilled rewards.
var encounters=0
var losses=0
var visits=[]
var reached=[]
var repeat=0
var previous=""

func state():
 return "%d/%d · %d/%d · %s %s · %s · %d · %d · %d"%[s.phase,s.step,s.area,x.story.room,g.screen,g.current,g.pos(),s.done.size(),s.fights,s.level]

func run():
 var land=g.modules.land
 var drama=g.modules.drama
 press(KEY_ENTER)
 await process_frame
 await RenderingServer.frame_post_draw
 for move in range(330):
  if g.map_id!=s.area: g.prepare()
  if s.step==35: break
  var place=state()
  if s.step not in reached:
   reached.append(s.step)
   print("幕 ",place)
   check(records.slot(0)!=null or not s.step,"readable save "+str(s.step))
  repeat=repeat+1 if place==previous else 0
  previous=place
  if repeat>4 or losses>3:
   print("stop ",place," ",g.toast)
   break
  match g.screen:
   "field":
    if s.area not in visits: visits.append(s.area)
    press(KEY_N)
    press(KEY_ENTER)
    if g.map_id!=s.area: g.prepare()
    for tick in range(970):
     if not land.path or g.screen!="field": break
     land.tick(0.05)
    check(not land.path or g.screen!="field","can reach "+place)
   "dialogue":
    press(KEY_X)
    if drama.complete and g.screen=="dialogue": press(KEY_ENTER)
   "mode":
    if g.current=="drama" and drama.other=="pattern":
     await process_frame
     await RenderingServer.frame_post_draw
     click(615,499)
    else: press(KEY_ENTER)
   "fight":
    encounters+=1
    print("战 ",place," ",g.fight_key," ",g.battle.n,"×",g.mobs.size())
    if not g.auto: press(KEY_A)
    if g.pace==1: press(KEY_X)
    for tick in range(7500):
     if g.screen!="fight": break
     g.tick_fight(0.10)
    if not check(g.screen!="fight","ended combat"): return
    losses=s.deaths
   _: break
 print("route ",state()," areas ",visits," deaths ",losses," encounters ",encounters)
 check(s.step==35 and s.phase==7 and reached.size()==35,"finish seven chapters")
 check(s.party.size()==3 and x.tides.ends.has(0),"team & first ending")
 check(g.store_slot(1) and g.restore_slot(1) and s.step==35,"reload after finale")
