extends "res://tests/suite.gd"
func run():
 late()
 x.wildbook=d.initial.wildbook.duplicate(true)
 s.area=0
 s.clock=390
 g.prepare()
 g.resume_field()
 press(KEY_7)
 var v=g.modules.album
 check(g.current=="album","7")
 await shot("photo")
 v.depart(0)
 v.route()
 check(g.screen=="field" and not g.modules.land.path.is_empty(),"route")
 g.modules.land.stop()
 g.open_mode("album",0)
 v.f.x=10
 v.shoot()
 check(v.album.count==0,"out of focus")
 for i in range(14):
  v.lens(i)
  v.f.hour=d.species21[i][2]
  press(KEY_A)
  press(KEY_S)
  press(KEY_Z)
  check(v.f.zoom>1.1 and v.f.slow and v.f.assist,"lens controls")
  for k in range(2000):
   v.frame(0.01)
   if v.grade(v.f).stance==25:break
  if i==0 or i==7:
   await shot("lens" if i==0 else "forest")
  press(KEY_SPACE)
  if not check(v.view=="taken" and v.f.score>=90,"frame "+str(i)): return
  if i==0:
   await shot("photo_score")
   check(await v.export_picture(root_path),"write")
   var img=Image.load_from_file(v.last_file)
   check(img!=null and img.get_size()==Vector2i(960,600) and img.get_pixel(40,60)!=img.get_pixel(580,324),"clean render")
  v.back()
 v.book(4)
 await shot("wildbook")
 check(v.album.count==14 and v.golden==14,"gold")
 var old=v.album.best[0].duplicate(true)
 v.lens(0)
 v.f.clock=1.9
 v.assist()
 v.shoot()
 check(v.album.best[0]==old,"does not overwrite")
 v.honors()
 var dust=s.dust
 for i in range(4):
  v.award_photo(i)
  v.award_photo(i)
 check(s.dust==dust+495 and records.slot(0).ext.wildbook.awards.size()==4,"laurels")
