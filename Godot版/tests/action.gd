extends "res://tests/cadence.gd"
var moves=[]
var art
var start=0
var t=0.0

func view():
 g.draw_rect(Rect2(0,0,1280,720),Color("102733"))
 for j in range(8):
  var skill=moves[start+j]
  var p=Vector2(160+320*(j%4),179+350*(j/4))
  var h=maxi(0,art.lookup(skill)[1])
  art.actor(h,skill,t,p+Vector2(-74,55),105,1)
  art.effect(skill,p-Vector2(74,0),p+Vector2(56,0),t)
  art.center(skill.name,p.x-146,p.y+122,292,23,Color.WHITE)

func record_frame(path,i):
 g.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw
 check(root.get_texture().get_image().save_jpg(path+"%03d.jpg"%i,0.96)==OK,"capture")

func run():
 g.set_process(false)
 g.prepare()
 q=g.modules.clash
 art=g.modules.action
 for h in range(4):
  moves.append_array(d.books[h])
 for h in range(4):
  for m in d.scrolls9[h]:
   if not m.get("passive",false): moves.append(m)
 moves.append_array(d.heart22)
 moves.append_array(d.artsList4)
 var seen={}
 for m in moves:
  var code=":".join(art.lookup(m)[0])
  check(not seen.has(code),m.name+" "+code)
  seen[code]=1
 check(seen.size()==104,"all active profiles")
 check(g.picture("motif8").get_size()==Vector2(2048,1280),"framed motif atlas")
 check(g.picture("motif8b").get_size()==Vector2(2048,2816),"framed motif atlas b")
 check(g.picture("motif8c").get_size()==Vector2(2048,2816),"framed motif atlas c")
 g.screen="sheet"
 g.draw.connect(view)
 for i in range(0,104,8):
  start=i
  for dt in [-0.16,0.09]:
   t=dt
   await shot("373_%d_%d"%[i,int(dt*100)])
 var path="res://.godot/acceptance/reel373/"
 if OS.get_environment("REEL373")=="1":
  DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
  for i in range(192):
   start=[0,8,16,24,40,56,72,88][i/24]
   t=(i%24)/24.0-0.47
   await record_frame(path,i)
 g.draw.disconnect(view)
 g.resume_field()
 g.person_page(0,3)
 g.cast_preview()
 g.preview=0.82
 await shot("373_preview")
 setup([0,1])
 check(q.cast(d.books[0][0],g.mobs[0]),"cast")
 g.tick_fight(g.fx.hit+0.05)
 await shot("373_strike")
 for dragon in [false,true]:
  setup([0,1])
  if dragon:
   g.resume_field()
   g.modules.frost.start(true)
  g.actor=g.mobs[0]
  g.fx={}
  check(q.cast(d.normal,g.allies[0]),"boss")
  for i in range(6):
   g.fx.time=g.fx.hit+[-0.38,-0.29,-0.17,-0.05,0.04,0.36][i]
   await shot("373_boss%d_%d"%[int(dragon),i])
  if OS.get_environment("REEL373")=="1":
   for i in range(24):
    g.fx.time=i/24.0
    await record_frame(path,192+int(dragon)*24+i)
