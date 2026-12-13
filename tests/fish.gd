extends "res://tests/suite.gd"
func run():
 late()
 g.resume_field()
 x.fishing=d.initial.fishing.duplicate(true)
 x.fishing.relax=false
 x.seaway.visits=[]
 press(KEY_Z)
 var a=g.modules.fish
 var f=x.fishing
 check(g.current=="fish","Z pier")
 await shot("fish")
 var wallet=x.seaway.coins
 a.cast(0)
 press(KEY_SPACE)
 check(a.phase=="cast","throw")
 for i in range(25): a.frame(0.1)
 check(a.phase=="bite","bite")
 await shot("fishing")
 for i in range(42): a.frame(0.1)
 check(a.view=="lost" and x.seaway.coins==wallet,"no cost for missed bite")
 a.easy()
 x.seaway.visits=range(6)
 var before=s.dust
 for i in range(16):
  a.cast(i)
  check(a.view=="angle" and a.chosen==i,"target "+str(i))
  a.action()
  for step in range(240):
   if a.view!="angle": break
   a.frame(0.07)
  check(a.view=="caught" and f.count[i]==1,"assisted catch "+str(i))
  if i==15: await shot("caught")
 check(s.dust==before+150 and f.pond.size()==6 and a.skill==2,"trophy, rod, pond")
 a.set_view("orders")
 await shot("observations")
 a.orders()
 var after=s.dust
 a.orders()
 check(f.mail.size()==16 and after==s.dust and after>before+150,"orders only once")
 a.book(2)
 await shot("fishbook")
 a.set_view("store")
 a.select_fish(11)
 check(not 11 in f.pond,"pool cap")
 a.select_fish(0)
 a.select_fish(11)
 a.theme(3)
 await shot("pond_store")
 a.tank()
 a.feed()
 for i in range(45): a.frame(1/60.0)
 check(a.school.size()==6 and a.food.size()<=6,"feed")
 await shot("pond")
 a.hide_ui()
 check(a.quiet,"hide UI")
 a.water_click()
 check(not a.quiet,"restore UI")
 check(g.store_slot(3) and g.restore_slot(3) and x.fishing.mail.size()==16,"recover")
