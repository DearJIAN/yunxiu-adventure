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
 # Mirror the bonus values of the archived HTML 28.0 equipment screen.
 g.modules.craft.piece(6).roll=[[11,6],[2,10]]
 g.person_page(1,2)
 g.row=g.options().find(6)
 await shot("gear")
 var cloud=g.modules.cloud
 var current=g.stats(1)
 var kit=s.wear[1].duplicate()
 kit[0]=6
 var sample=cloud.gear_preview(current,g.stats(1,kit))
 var changes=sample.entries.map(func(e):return e.value)
 check("精上限 156→166" in changes and "攻击 29→42" in changes,"gear absolute changes")
 check(changes.slice(2)==["暴击 7→10%","闪避 3→2%","风伤 5→0%","火伤 0→8%"],"gear percentage changes")
 check(cloud.gear_preview(current,current).entries[0].value=="属性无变化","worn gear preview")
 var peaks=[120,101,1250,131,9,28,14,5,8,7,12,3,20]
 var all=cloud.gear_preview(peaks,peaks.map(func(i):return i+10))
 check(all.entries.size()==13 and all.lines<=5,"show every changed attribute")
 var fits=true
 for entry in all.entries:
  var width=g.font.get_string_size(entry.value,HORIZONTAL_ALIGNMENT_LEFT,-1,all.size).x
  if entry.left+width>344: fits=false
 check(fits,"attribute rows stay to the left of the six slots")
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
