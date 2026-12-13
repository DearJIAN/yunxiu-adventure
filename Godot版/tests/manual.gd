extends "res://tests/suite.gd"
func run():
 var guide=g.modules.guide
 var before=s.duplicate(true)
 g.open_mode("guide")
 check(g.practicing and not g.store_slot(),"isolated")
 await shot("lesson")
 for j in range(2):
  press(KEY_G)
  for i in range(150):
   if not g.modules.land.path: break
   g.modules.land.move(0.025,Vector2.ZERO)
   guide.tick()
  check(guide.step==j+1,"move and loot")
 await shot("treasure")
 press(KEY_ENTER)
 check(guide.step==3 and s.wear[0][0]==3,"equip")
 press(KEY_ENTER)
 check(guide.step==4 and g.screen=="fight","lesson battle")
 g.victory()
 for key in s:
  if before[key]!=s[key]:
   if key=="ext": print("changed ",x.keys().filter(func(k):return before.ext[k]!=x[k]))
   else: print("changed ",key)
 check(before==s and not g.practicing,"restored")
 check(not FileAccess.file_exists(records.path(0)),"no writes")
 press(KEY_ESCAPE)
 s.phase=7
 s.step=32
 press(KEY_H)
 var book=g.modules.manual
 check(book.available.size()==24,"handbook")
 await shot("manual")
 for n in range(d.lessons.size()):
  var q=d.lessons[n]
  check(g.picture(q[2])!=null,q[2])
  press(KEY_RIGHT)
  press(KEY_DOWN)
  await process_frame
 press(KEY_H)
 check(g.screen=="field","back")
