extends "res://tests/support/street.gd"

func run():
 start_street()
 var drama=g.modules.drama
 var e=g.modules.echoes
 s.party=[0,1]
 s.phase=7
 x.story.phase=7
 g.rest()
 var baseline=s.duplicate(true)
 for i in range(3):
  g.s=baseline.duplicate(true)
  g.resume_field()
  town.enter(1)
  s.clock=1200
  town.populate()
  var cash=s.cash
  talk("inn",0)
  press(KEY_1)
  press(KEY_X)
  check(e.active and drama.options.size()==3,"roof options")
  if i==0: await shot("32_roof")
  press(KEY_1+i)
  if i==0:
   drama.index=2
   drama.stamp=10
   await shot("32_cup")
   press(KEY_X)
  check(s.cash==cash-20 and s.clock==390 and s.done.has("night32"),"sleep once")
  load_back(1)
  town.enter(0)
  if i<2:
   approach("bridge32")
   check(e.active and ("煮茶" if i==0 else "透着光") in drama.lines[0][1],"bridge memory")
   press(KEY_X)
   check(s.done.has("reply32"),"reply")
  check(not town.sites.has("bridge32"),"no repeat")
  var logs=[]
  e.journal(logs)
  check(logs.size()==(2 if i<2 else 0),"journal")
  g.resume_field()
  s.step=0
  drama.perform()
  press(KEY_X)
  press(KEY_X)
  press(KEY_1+i%2)
  check(s.step==1,"promise")
  g.resume_field()
  load_back(2)
  s.step=3
  drama.perform()
  press(KEY_X)
  check(g.screen=="fight","boss")
  if i==0:
   g.retreat(true)
   press(KEY_R)
   check(g.screen=="fight" and s.step==3 and not s.done.has("crossed32"),"retry")
  if i==2: s.done.erase("whistle32")
  g.victory()
  check(e.active and s.step==3 and ["嘘","伞尾","袖子"][i] in drama.lines[1][1],"rescue")
  drama.index=2
  drama.stamp=10
  if i==0: await shot("32_after")
  press(KEY_X)
  if i==0: s.quay.bell=4
  check(s.step==4 and s.done.has("crossed32"),"landed")
  g.resume_field()
  drama.perform()
  check(("最后一船" in str(drama.lines))==(i==0),"bell outcome")
  var coins=s.cash
  press(KEY_X)
  e.landed(0)
  check(s.cash==coins+200,"chapter gold once")
  check(s.step==5,"finish")
  g.resume_field()
  drama.perform()
  check(["茶壶","留了门","应一声"][i] in drama.lines[0][1],"next chapter")
