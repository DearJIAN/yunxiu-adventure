extends "res://tests/support/street.gd"

func run():
 start_street()
 var p=g.modules.playhouse
 s.clock=720
 town.enter(9)
 approach("boat34")
 check(town.room==17,"boat")
 load_back(1)
 await shot("34_stage")
 approach("gift34")
 check(s.items[39]==2 and not town.sites.has("gift34"),"basket")
 approach("path34")
 check(town.room==14,"path")
 approach("via34")
 check(town.room==17,"return path")
 approach("back34")
 check(town.room==9,"ferry back")
 town.enter(1)
 await shot("34_inn")
 approach("door2")
 check(town.room==2,"stairs")
 approach("back")
 check(town.room==1,"downstairs")
 talk(p.tag(0))
 press(KEY_ESCAPE)
 check(p.state(0)==0,"decline")
 town.enter(7)
 s.clock=1210
 await shot("34_herb")
 talk("parcel",4)
 press(KEY_ESCAPE)
 s.clock=730
 for i in range(12):
  var b=p.BOOK[i]
  for n in range(3):
   var a=b[n+1]
   town.enter(a[0])
   talk(p.tag(i),a[4])
   if i==0 and n==2: await shot("33_gong")
   if n<2:
    press(KEY_1)
    check(p.state(i)==n+1 and river.logs().any(func(row):return row[2]==p.tag(i)),"clue "+b[0])
    if i==2: load_back(1)
   else:
    var prior=s.duplicate(true)
    for j in range(2):
     if j==1:
      g.s=prior.duplicate(true)
      town.populate()
      talk(p.tag(i),a[4])
     var count=s.items[b[6]]
     press(KEY_1+j)
     check(p.state(i)==3+j and b[j+4][1] in chat.line,"ending "+b[0])
     p.advance(i,2,j)
     check(s.items[b[6]]==count+1,"gift once")
     press(KEY_1)
     check(not town.sites.has(p.tag(i)),"removed")
 town.enter(5)
 talk("return33_2",2)
 check("徒弟" in chat.line,"smith remembers")
 press(KEY_ESCAPE)
 check(river.logs().is_empty(),"no pending")
 s.step=5
 x.chronicle.step=5
 s.clock=1340
 g.elapsed=3.3
 town.enter(17,Vector2(755,590))
 await shot("34_night")
 talk("show34")
 check(p.performing(),"show in progress")
 await shot("33_curtain")
 for j in range(10):
  if g.screen=="field": break
  press(KEY_1)
 check(s.done.has("play34"),"finale")
 load_back(2)
 check(s.done.has("play34") and p.state(11)==4,"saved")
