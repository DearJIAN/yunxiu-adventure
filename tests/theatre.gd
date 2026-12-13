extends "res://tests/suite.gd"
func run():
 late()
 x.theatre=d.initial.theatre.duplicate(true)
 g.resume_field()
 press(KEY_5)
 check(g.current=="theatre","5")
 var v=g.modules.theatre
 var dust=s.dust
 await shot("theatre")
 for i in range(4):
  v.begin(i)
  if i==0: await shot("puppets")
  for j in range(3):
   press(KEY_2)
   press(KEY_RIGHT)
   press(KEY_F)
   var before=v.poses.duplicate()
   press(KEY_ESCAPE)
   v.begin(i)
   check(v.poses==before,"continue")
   if j==0:
    for k in range(3): v.adjust("hint")
   elif j==1:
    v.adjust("assist")
   else:
    for k in range(3):
     v.select(k)
     if not v.synced() and ((v.poses[k]^v.target(v.n,k))&4):press(KEY_F)
     for turn in range(3):
      if v.poses[k]==v.target(v.n,k):break
      v.select(k)
      press(KEY_RIGHT)
   if not check(v.synced(),"matched "+str(v.n)):return
   if i==1 and j==1:await shot("curtain")
   press(KEY_ENTER)
  v.tail(0)
  v.fork()
  v.tail(1)
  v.home()
 check(v.count==12 and v.tails==8 and s.dust-dust==216,"rewards")
 v.begin(0,true)
 for i in range(3):
  v.adjust("assist")
  v.advance()
 v.tail(1)
 check(s.dust-dust==216,"repeat")
 v.curtain()
 await shot("afterplay")
 v.wear()
 check(s.nameplate=="掌灯人","title")
