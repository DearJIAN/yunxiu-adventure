extends "res://tests/suite.gd"
## Exercise a real scaled window. Inject mouse positions in window pixels.
func point_at(pt,down=false):
 var physical=root.get_final_transform()*pt
 if down:
  var ev=InputEventMouseButton.new()
  ev.button_index=MOUSE_BUTTON_LEFT
  ev.pressed=true
  ev.position=physical
  ev.global_position=physical
  root.push_input(ev,false)
  ev.pressed=false
  root.push_input(ev,false)
 else:
  var ev=InputEventMouseMotion.new()
  ev.position=physical
  ev.global_position=physical
  root.push_input(ev,false)

func still():
 await process_frame
 await RenderingServer.frame_post_draw
 return root.get_texture().get_image()

func run():
 g.prefs[3]=1
 g.resume_field()
 g.prepare()
 s.flags.intro=true
 g.open_page(1)
 var cloud=g.modules.cloud
 for size in [Vector2i(1280,720),Vector2i(1920,1080),Vector2i(1600,1200),Vector2i(3840,1906)]:
  root.size=size
  await process_frame
  var blank=await still()
  print("window ",size," physical ",root.size," texture ",blank.get_size()," transform ",root.get_final_transform())
  check(root.size==size,"window "+str(size))
  var pt=cloud.rect("footer button",0).get_center()
  point_at(pt)
  check(g.cursor.distance_to(pt)<1.5,"cursor scaled "+str(size))
  var lit=await still()
  check(g.page==1,"no hover selection "+str(size))
  # The captured viewport excludes any letterbox margins.
  var loc=Vector2i(root.get_final_transform().basis_xform(pt+Vector2(-51,-12)))
  if check(Rect2i(Vector2i.ZERO,lit.get_size()).has_point(loc),"sample inside viewport"):
   check(blank.get_pixelv(loc).is_equal_approx(lit.get_pixelv(loc)),"no hover panel "+str(size))
  point_at(cloud.rect("footer button",3).get_center(),true)
  check(g.page==3,"spell tab hit "+str(size))
  await still()
  point_at(cloud.rect("footer button",1).get_center(),true)
  check(g.page==1,"bag tab hit "+str(size))
  point_at(Vector2(18,30))
  await still()
 root.size=Vector2i(1280,720)
 await still()
