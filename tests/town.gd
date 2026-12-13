extends "res://tests/suite.gd"

func run():
 var town=g.modules.town
 var land=g.modules.land
 town.enter(0)
 await shot("town")
 for entry in d.doors8:
  var door="door"+str(entry[2])
  town.find(door)
  for i in range(400):
   if not land.path: break
   land.move(0.05,Vector2.ZERO)
  check(town.room==entry[2],"arrive at "+door)
  town.up()
  check(town.room==0,"back to streets")
 town.enter(1)
 town.fade=0
 await shot("inn")
 town.find("door2")
 for j in range(120):
  if land.path: land.move(0.05,Vector2.ZERO)
 check(town.room==2,"upstairs")
 town.enter(3)
 town.up()
 check(town.room==2,"corridor")
 town.up()
 check(town.room==1,"downstairs")
 town.up()
 g.modules.land.take_break(3)
 town.populate()
 check(not town.sites.has("npc7") and town.sites.has("npc3"),"night patrol")
 g.modules.land.take_break(0)
 town.populate()
 check(town.sites.has("npc7") and not town.sites.has("npc3"),"morning")
 town.enter(-1)
 check(town.room==-1,"exit")
