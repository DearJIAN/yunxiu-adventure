extends "res://tests/suite.gd"
func run():
 late()
 s.level=8
 s.party=[0,1,2]
 x.seasons=d.initial.seasons.duplicate(true)
 g.rest()
 g.resume_field()
 await process_frame
 await RenderingServer.frame_post_draw
 press(KEY_E)
 var v=g.modules.seasons
 check(g.current=="seasons","E")
 await shot("seasons")
 for i in range(4):
  v.visit(i)
  if i==0: await shot("spring")
  for j in range(3):v.inspect(j)
  for p in range(7):
   if not check(v.st.step==p,"chapter %d %d"%[i,p]):return
   v.episode()
   match p:
    1,3:
     if p==1: await shot(["cook","weigh","bells","cross"][i])
     if p==1:
      match i:
       0:
        for o in d.orders14[0]:
         for j in range(3): v.ingredient(j,o[j+1])
         v.serve()
       1:
        v.spice(2)
        v.spice(3)
        v.weigh()
       2:
        v.play()
        for t in range(9):v.frame(0.5)
        for j in v.song:press(KEY_1+j)
       3:
        check(v.plan(0)[0]==7,"ferry short")
        for pair in [[0,1],[0],[0,2]]:
         for j in pair:v.rider(j)
         v.cross()
      check(v.st.best==3 and v.view=="won","normal win")
     else:
      if i==3:check(v.plan(0)[0]==17,"ferry long")
      v.help()
      v.assist()
      check(v.view=="won" and v.stars==1,"guided")
     v.back()
    5:
     if i==1:await shot("butterfly")
     g.auto=true
     for frame in range(2000):
      if g.screen!="fight":break
      g.tick_fight(0.32)
     check(v.st.step==6,"episode win "+str(i))
    6:
     if i==2:await shot("winter")
     v.choose(0)
     v.forward(true)
     v.back()
    _:
     v.forward(true)
  var money=s.cash
  v.episode("branch")
  v.choose(1)
  v.forward(true)
  v.back()
  v.pastime(1)
  v.assist()
  v.back()
  v.episode("replay")
  v.forward(true)
  check(s.cash==money and v.st.opened==[0,1] and v.st.path==1,"unlock both once")
  v.book(i)
  v.set_skill(0)
  check(v.st.path==0,"switch")
 await shot("travel_skills")
 g.resume_field()
 for i in range(4):
  s.party=[i]
  s.lead=i
  g.rest()
  g.trial("seasons",{"type":5,"n":8,"size":1})
  g.actor=g.allies[0]
  check(g.modules.clash.unique()==d.skills14[i][0],"available")
  g.retreat(false)
