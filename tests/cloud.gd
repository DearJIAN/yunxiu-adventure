extends "res://tests/suite.gd"
func run():
 g.open_page(0)
 await shot("solo")
 s.phase=5
 await shot("duo")
 s.phase=7
 s.step=20
 g.recruit()
 s.party=[0,1,2]
 g.rest()
 await shot("party")
 for i in range(1,7):
  g.open_page(i)
  if i==1: g.row=1
  if i==2:
   s.owned.append(6)
   g.hero=1
   g.row=1
  if i==3: g.cat=4
  if i==5: g.cat=1
  await shot(["","bag","gear","spell","grow","journal","save"][i])
