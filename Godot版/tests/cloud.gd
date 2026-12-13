extends "res://tests/suite.gd"
func run():
 g.open_page(0)
 await shot("solo")
 s.hp[0]-=30
 s.items[1]+=1
 s.items[12]+=1
 g.open_page(1)
 g.row=1
 await shot("bag")
 s.phase=5
 s.rank[1]=4
 g.recruit()
 g.open_page(0)
 await shot("duo")
 g.modules.craft.receive(6)
 g.modules.craft.piece(6).roll=[[2,6]]
 g.person_page(1,2)
 g.row=g.options().find(6)
 await shot("gear")
 g.person_page(1,3)
 g.choose_cat(4)
 await shot("spell")
 s.phase=7
 s.step=33
 g.recruit()
 s.party=[0,1,2]
 g.rest()
 g.hero=0
 g.open_page(0)
 await shot("party")
 for i in range(4,7):
  g.open_page(i)
  if i==5: g.cat=1
  await shot(["","bag","gear","spell","grow","journal","save"][i])
