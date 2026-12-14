extends "res://tests/cadence.gd"
var art
var frame=0
func view():
 g.draw_rect(Rect2(0,0,1280,720),Color("193941"))
 var block=frame/48
 var k=frame%48
 for h in range(4):
  if block==0:
   var heading=k/6
   g.draw_set_transform(Vector2(160+320*h,254),0,Vector2(-1 if heading>4 else 1,1))
   art.idle(h,absi(4-heading),230,Color.WHITE)
   g.draw_set_transform(Vector2.ZERO)
   for i in range(3):
    art.pose("life"+str(i),h,k/3%4,Vector2(160+320*h,405+i*150),135)
  elif block==1:
   for j in range(6):
    var v={"id":h}
    g.fx={"skill":d.books[h][j],"time":float(k%16)/20,"hit":0.38}
    check(art.technique(v,Vector2(100+210*j,170+h*175),124,1),"art")
  else:
   for b in range(2):
    art.pose("boss"+str(b),h,k/3%4,Vector2(160+320*h,320+b*350),225)

func run():
 g.set_process(false)
 g.prepare()
 q=g.modules.clash
 art=g.modules.direction
 g.screen="sheet"
 g.draw.connect(view)
 g.elapsed=1
 check(art.turn(4)==4 and art.turn(0)==5,"turn")
 for i in range(3):
  g.elapsed+=0.05
  check(art.turn(0)==(6+i)%8,"heading")
 var reel=OS.get_environment("REEL372")=="1"
 var path="res://.godot/acceptance/reel372/"
 if reel: DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
 for i in range(144):
  frame=i
  g.elapsed=i/24.0
  if i in [6,55,102]: await shot("372_"+["rest","arts","boss"][i/48])
  if reel:
   g.queue_redraw()
   await process_frame
   await RenderingServer.frame_post_draw
   check(root.get_texture().get_image().save_jpg(path+"%03d.jpg"%i,0.96)==OK,"capture")
 g.draw.disconnect(view)
 g.fx={}
 check(art.frames.size()==10,"atlas count")
 for id in art.frames:
  var bounds=Rect2(Vector2.ZERO,g.picture(id+"372").get_size())
  for row in art.frames[id]:
   for r in row: check(bounds.encloses(Rect2(r[0],r[1],r[2],r[3])),"atlas "+id)
 setup([0,1])
 check(q.cast(d.books[0][0],g.mobs[0]),"cast")
 g.tick_fight(g.fx.hit-0.04)
 await shot("372_king")
 g.resume_field()
 g.modules.frost.start(true)
 await shot("372_dragon")
