extends "res://tests/cadence.gd"

func clear_transition():
 g.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw
 g.elapsed+=0.4

func run():
 g.set_process(false)
 s.area=3
 s.phase=7
 s.step=3
 s.party=[0,1]
 s.flags.intro=true
 s.pos=[1040,440]
 s.clock=390
 x.story.day=0
 x.story.room=-1
 g.resume_field()
 g.prepare()
 q=g.modules.clash
 var land=g.modules.land
 land.clear_view()
 await clear_transition()
 var anchor=Vector2(1168,440)
 check(g.plot_point()==anchor,"original story point")
 await shot("bamboo_root")
 g.modules.drama.perform()
 await clear_transition()
 g.modules.drama.stamp=4
 await shot("bamboo_before")
 check(g.screen=="dialogue" and g.modules.drama.after==g.modules.drama.scene_end,"prelude routes to the chapter battle")
 press(KEY_X)
 check(g.screen=="fight" and g.modules.arena.bamboo_slice(),"battle starts")
 for skill in ["逆竹生","裂竹穿云","百节回春","失势"]:
  setup([0,1])
  var boss=g.mobs[0]
  g.actor=boss
  g.hitstop=0.0
  boss.turns=3 if skill=="裂竹穿云" else 2
  if skill!="逆竹生":
   boss.hp=boss.max/2
   boss.bent=true
   s.clock=180
  if skill=="失势": boss.broken=true
  var move=q.intent(boss)
  check(move.name==skill and g.modules.strokes.bamboo_art(move.name),"painted "+skill)
  check(q.cast(move,g.allies[0]),"cast "+skill)
  await clear_transition()
  for i in range(100):
   if g.fx.hits>0: break
   g.tick_fight(0.02)
  await shot("bamboo_"+skill)
 g.resume_field()
 g.open_mode("shop",5)
 var shop=g.modules.shop
 await clear_transition()
 for j in range(16):
  var story=g.modules.craft.lore(j+144)
  var lines=shop.loose_lines(story)
  check("".join(lines)==story and lines.size()<=2,"complete lore")
  for line in lines: check(g.font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x<=331,"lore fits")
 for story in d.gifts28.values():
  for line in shop.loose_lines(story): check(g.font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x<=331,"owned lore fits")
 for start in [0,4,8,12]:
  shop.start=start
  await shot("loose_"+str(start))
 var forge=g.modules.forge
 var wear=s.wear.duplicate(true)
 if 6 not in s.owned: s.owned.append(6)
 g.open_mode("forge",0)
 await clear_transition()
 for id in [0,6,1]:
  forge.enter(id)
  check(forge.selected==id,"selection "+str(id))
  await shot("jade_"+str(id))
 check(s.wear==wear,"preview doesn't equip")
