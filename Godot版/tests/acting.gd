extends "res://tests/cadence.gd"
var art
var sheet="react"
func row_view():
 g.draw_rect(Rect2(0,0,1280,720),Color("153842"))
 for h in range(4):
  for j in range(8):
   art.pose(sheet,h,j,Vector2(80+j*160,165+h*173),120)

func run():
 g.set_process(false)
 g.prepare()
 art=g.modules.acting
 q=g.modules.clash
 g.screen="sheet"
 g.draw.connect(row_view)
 for id in ["react","pair","folk","beast"]:
  sheet=id
  await shot("371_"+id)
  var rect=Rect2(Vector2.ZERO,g.picture(id+"371").get_size())
  for row in art.frames[id]:
   for r in row: check(rect.encloses(Rect2(r[0],r[1],r[2],r[3])),"atlas "+id)
 g.draw.disconnect(row_view)
 g.resume_field()
 s.clock=765
 g.modules.town.enter(0)
 g.modules.town.fade=0
 await shot("371_town")
 setup([0,1])
 var v=g.allies[0]
 q.hurt(v,5)
 check(art.reaction(v)==0,"hit")
 g.clock+=0.33
 check(art.reaction(v)==-1,"recovered")
 q.hurt(v,v.hp)
 for i in range(8):
  g.clock=v.hurt+(i+0.1)/15
  check(art.reaction(v)==i,"down "+str(i))
 await shot("371_down")
 q.heal(v,30)
 check(art.reaction(v)==7,"revive")
 g.clock+=0.51
 check(art.reaction(v)==-1,"upright")
 x.union.bond[0]=2
 for a in g.allies: a.mp=40
 check(q.cast(q.joint(4)),"joined")
 check(art.partner(v) and art.partner(g.allies[1]),"both performing")
 g.tick_fight(g.fx.hit-0.03)
 check(g.modules.arena.point(v).distance_to(Vector2(440,420))<1,"leader position")
 await shot("371_duo")
 press(KEY_S)
 g.tick_fight(0.04)
 check(not art.partner(v),"end")
 if OS.get_environment("YUNXIU_REEL")=="1": await reel()

func capture(i):
 g.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw
 var path="res://.godot/acceptance/reel371/%03d.jpg"%i
 root.get_texture().get_image().save_jpg(path,0.96)

func reel():
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.godot/acceptance/reel371"))
 setup([0,1])
 var v=g.allies[0]
 for j in range(48):
  if j==2: q.hurt(v,5)
  if j==13: q.hurt(v,v.hp)
  if j==31: q.heal(v,30)
  g.tick_fight(1.0/24)
  await capture(j)
 x.union.bond[0]=2
 for a in g.allies: a.mp=40
 check(q.cast(q.joint(4)),"reel duo")
 for j in range(48,96):
  g.tick_fight(1.0/24)
  await capture(j)
 setup([0,1])
 g.actor=g.mobs[1]
 check(q.cast(d.normal,g.allies[1]),"reel mob")
 for j in range(96,120):
  g.tick_fight(1.0/24)
  await capture(j)
 g.resume_field()
 s.clock=765
 g.modules.town.enter(0,Vector2(719,421))
 for j in range(120,168):
  s.clock+=2.0/24
  g.elapsed+=1.0/24
  g.modules.town.tick(1.0/24)
  await capture(j)
