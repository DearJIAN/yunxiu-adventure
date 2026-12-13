extends "res://tests/suite.gd"
func run():
 late()
 x.starlit=d.initial.starlit.duplicate(true)
 s.level=9
 s.party=[0,1,2]
 s.lead=0
 g.rest()
 g.resume_field()
 press(KEY_9)
 check(g.current=="spire","9")
 var v=g.modules.spire
 await shot("spire")
 var items=s.items.duplicate()
 var hp=s.hp.duplicate()
 for rank in range(3):
  v.start(rank,553)
  if not rank:
   await shot("star_pick")
   v.roll()
   var rolled=v.r.offered.duplicate()
   v.roll()
   v.back()
   press(KEY_9)
   check(v.r.offered==rolled and not v.r.reroll,"reroll persists")
   v.take(rolled[0])
   await shot("tower_steps")
   v.step("road")
   s.items[0]=0
   g.retreat()
   check(items==s.items and v.r.herb==3 and v.r.floor==0,"retreat")
   v.step("road")
   g.retreat(true)
   await shot("tower_retry")
   v.revive()
   check(not v.r.grace and v.r.health[0][0]==1000,"once")
  else:v.take(0)
  for i in range(9):
   var options=d.paths19[i]
   var key=options[0] if not rank or options.size()==1 else options[1]
   v.step(key)
   if key in ["king","risk","road"]:
    if not check(g.screen=="fight","entry"):return
    if not rank and i==8:await shot("eclipse")
    if not rank and not i:
     g.auto=true
     for frame in range(2000):
      if g.screen!="fight":break
      g.tick_fight(0.32)
     if not check(v.view=="pick","AI first victory"):return
    else:g.victory()
    check(items==s.items and hp==s.hp,"temporary")
   if v.view=="pick":
    check(v.r.offered.size()==(4 if key=="risk" else 3),"choice qty")
    v.take(v.r.offered[0])
   elif v.view=="dream":
    await shot("star_dream")
    v.take(v.r.offered[0])
   elif v.view=="shop":
    var prev=v.r.gold
    v.buy("heal")
    v.buy("heal")
    check(v.r.gold==prev-38,"once per shop")
    if rank==1 and i==4:await shot("star_store")
    if v.r.gold>=65:v.take(v.r.offered[0])
    v.advance()
   if i<8 and not check(v.r.floor==i+1,"advance"):return
  check(v.r==null and v.tower.record[rank]==9 and v.tower.wins[rank]==1,"clear")
  v.resume()
 v.archive()
 await shot("star_gallery")
 v.archive(1)
 await shot("star_beasts")
 v.resume()
 v.start(1,333)
 v.take(6)
 v.step("risk")
 g.retreat(true)
 v.finish()
 check(v.view=="end" and v.r==null and v.tower.attempts==4,"drop")
