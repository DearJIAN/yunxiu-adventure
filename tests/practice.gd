extends "res://tests/suite.gd"

func run():
 late()
 g.resume_field()
 await process_frame
 await RenderingServer.frame_post_draw
 press(KEY_U)
 var a=g.modules.practice
 check(g.current=="practice","U opens cultivation")
 await shot("practice")
 s.cult.fill(9999)
 s.points.fill(300)
 s.ore=99
 s.leaf=99
 a.choose(0)
 s.rank[0]=0
 a.rise()
 a.rise()
 check(s.rank[0]==2 and s.cult[0]==9931 and s.leaf==97,"two levels paid")
 a.rise()
 check(g.screen=="fight" and not g.store_slot() and s.leaf==97,"trial before payment")
 g.retreat()
 check(s.rank[0]==2 and s.leaf==97 and s.points[0]==304 and g.current=="practice","failure retains supplies")
 a.rise()
 g.victory()
 check(s.rank[0]==3 and s.leaf==96 and s.points[0]==308,"trial advances once")
 s.schools=[[],[],[],[]]
 for h in range(4):
  a.choose(h)
  a.set_page(1)
  for i in range(6):
   s.veins[h][i]=0
   for b in range(6): a.learn(i)
   check(s.veins[h][i]==5,"veins %d.%d"%[h,i])
  if h==0: await shot("veins")
  a.set_page(2)
  a.learn(2)
  check(s.schools[h].is_empty(),"requires previous")
  for j in range(16):
   a.choose_branch(j/4)
   if h==1 and j==6: await shot("schools")
   a.learn(j)
   check(j in s.schools[h],"school %d.%d"%[h,j])
  check(g.exclusive(h).size()>=16,"expanded skills")
  a.set_page(3)
  if h==0: await shot("abilities")
 check(g.store_slot(3) and g.restore_slot(3),"round trip")
 check(s.schools[1]==x.training[1].known and x.training[1].known.size()==16,"all learned")
 g.open_mode("practice",4)
 s.quests.fill(0)
 s.picked=3
 var coins=s.cash
 g.quest_action(3)
 g.quest_action(3)
 g.quest_action(3)
 check(s.cash==coins+d.commissions[3][4] and s.quests[3]==2,"commission one payment")
 await shot("commission")
