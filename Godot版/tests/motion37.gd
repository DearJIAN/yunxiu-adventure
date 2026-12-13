extends "res://tests/cadence.gd"
var page=0
var motion

func sample_sheet():
 g.draw_rect(Rect2(0,0,1280,720),Color("163438"))
 for h in range(4):
  var y=176+h*170
  g.draw_line(Vector2(0,y),Vector2(1280,y),Color("557568"),1)
  for j in range(8):
   var feet=Vector2(79+j*160,y)
   if page==0:
    g.modules.land.face_time=1.0
    g.modules.land.walker(h,feet,144,j,true,true)
   else: motion.sprite(h,j+(8 if page==2 else 0),feet,128,Color.WHITE)

func preview():
 var land=g.modules.land
 g.draw_texture_rect(g.picture("bamboo36"),Rect2(0,0,1280,720),false)
 g.draw_rect(Rect2(0,0,1280,720),Color("06152055"))
 for h in range(4):
  var feet=Vector2(250+h*238+126*page/30.0,423)
  land.face_time=page*0.33+h*0.46
  land.walker(h,feet,187,2,true,true)

func capture(n):
 g.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw
 var dest="res://.godot/acceptance/reel37/%03d.png"%n
 root.get_texture().get_image().save_png(dest)

func reel():
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.godot/acceptance/reel37"))
 g.screen="sheet"
 g.draw.connect(preview)
 for i in range(60):
  page=i
  await capture(i)
 g.draw.disconnect(preview)
 for h in range(4):
  setup([h])
  q.cast(d.normal,g.mobs[0])
  for j in range(30):
   await capture(60+h*30+j)
   if g.fx: g.tick_fight(1.0/30)

func run():
 g.set_process(false)
 g.prepare()
 motion=g.modules.motion37
 q=g.modules.clash
 var seen=[]
 for t in range(-39,58):
  var frame=motion.attack(t*0.01)
  if frame not in seen: seen.append(frame)
 check(seen==range(8,16) and motion.attack(0)==11,"eight attack poses, contact at zero")
 g.screen="sheet"
 g.draw.connect(sample_sheet)
 for j in range(3):
  page=j
  await shot(["37_angles","37_run","37_attack"][j])
 g.draw.disconnect(sample_sheet)
 for h in range(4):
  var size=g.picture("stride37_"+str(h)).get_size()
  for r in motion.bounds[h]:
   check(r[0]>=0 and r[1]>=0 and r[0]+r[2]<=size.x and r[1]+r[3]<=size.y,"sprite bounds")
  setup([h])
  check(q.cast(d.normal,g.mobs[0]),"basic attack")
  g.tick_fight(0.4)
  check(g.fx.hits==1,"one impact")
  await shot("37_hit"+str(h))
 if OS.get_environment("YUNXIU_REEL")=="1": await reel()
