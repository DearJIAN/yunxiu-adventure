extends "res://tests/suite.gd"
func run():
 late()
 s.phase=7
 s.step=35
 x.chronicle.ending=3
 x.invites=d.initial.invites.duplicate(true)
 g.resume_field()
 press(KEY_8)
 check(g.current=="feast","8")
 await shot("feast")
 var v=g.modules.feast
 var money=s.cash
 var dust=s.dust
 for i in range(7):
  v.place(i)
  if not i: await shot("invitation")
  for j in range(3):press(KEY_1+j)
  check(v.card.seen==7,"all objects")
  v.problem()
  v.nudge()
  if i==1:await shot("loom")
  if i==3:await shot("lamps")
  if i==6:
   v.ask()
   v.assist()
   check(v.card.help,"help")
   check(v.remembered()==v.q.reply[3],"ending influences letter")
  else:
   for j in range(30):
    if v.card.solved: break
    v.nudge()
    if not check(v.hint in range(9),"hint "+str(i)):return
    v.move(v.hint)
   if not check(v.card.solved,"board "+str(i)):return
   v.decision()
  v.choose(i%2)
  v.choose(1-i%2)
  check(v.card.end==i%2,"locked")
  if i==2:await shot("reply")
  v.home()
 v.feast()
 for i in range(7): press(KEY_1+i)
 await shot("banquet")
 check(v.table==6 and v.iv.served and s.cash==money+780 and s.dust==dust+281,"banquet only once")
