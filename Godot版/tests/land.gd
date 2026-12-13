extends "res://tests/suite.gd"
func run():
 var world=g.modules.land
 g.close_book()
 g.prepare()
 await shot("valley")
 for a in range(7):
  g.visit(a)
  g.prepare()
  var start=g.pos()
  for o in g.objects.duplicate():
   if o.type in [15,18]: continue
   check(world.route(start,g.xy(o)).size()>0,"route "+o.key)
  if a>=3:
   for o in d.maps[a].things:
    if o.type==13:
     s.done["%d:%d"%[a,o.id]]=true
   g.prepare()
   var treasure=d.maps[a].things[4]
   check(world.pursue(g.xy(treasure)),"secret path "+str(a))
   for i in range(1600):
    if not world.path: break
    world.move(0.03,Vector2.ZERO)
   check(g.pos().distance_to(g.xy(treasure))<5,"walk "+str(a))
   g.locate()
   g.interact()
   check(g.count_done(a,15)==1,"seal "+str(a))
 g.visit(0)
 g.prepare()
 var herb=d.matSites[0][0]
 world.pursue(g.xy(herb),"grass0:0")
 for i in range(300):
  if not world.path: break
  world.move(0.03,Vector2.ZERO)
 check(s.leaf==2 and s.items[12]==1,"gather by mouse path")
