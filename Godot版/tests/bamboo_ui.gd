extends "res://tests/cadence.gd"
## Exercise the real keyboard and mouse handlers in the isolated Bamboo King fixture.
var arena

func ready_bamboo():
 seed(317)
 setup([0,1])
 g.mobs[0].turns=1
 g.hitstop=0.0
 g.cursor=Vector2(-100,-100)
 return g.mobs[0]

func redraw():
 g.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw

func finish_action():
 for j in range(200):
  if not g.fx: return true
  g.tick_fight(0.02)
 return false

func wait_enemy():
 for j in range(40):
  if g.fx: return true
  g.tick_fight(0.02)
 return false

func run():
 g.set_process(false)
 s.area=3
 g.prepare()
 arena=g.modules.arena
 q=g.modules.clash
 var boss=ready_bamboo()
 var wind=d.books[0][0]
 var ember=d.books[0][4]
 var mp=g.actor.mp
 var round_number=g.score.round
 var boss_hp=boss.hp
 check(arena.bamboo_slice() and q.intent(boss,true).name=="逆竹生" and q.intent(boss,true).heavy,"Bamboo King is charging its group attack")

 # First draw records the fight transition. Move past its jade overlay without ticking combat.
 await redraw()
 g.elapsed+=0.34
 press(KEY_2)
 check(arena.menu==1 and arena.skill_row==0 and arena.offset==0,"2 opens the list at Flow Wind")
 for j in range(4): press(KEY_DOWN)
 var chosen_row=arena.skill_row
 var chosen_offset=arena.offset
 check(chosen_row==4 and chosen_offset>0,"keyboard scrolls to the hidden fifth technique")
 press(KEY_SPACE)
 check(arena.menu==1 and not g.fx,"Space cannot cast a basic attack while browsing")
 press(KEY_ENTER)
 check(arena.pending==ember and arena.aim_target==boss and not g.fx,"Enter arms the selected attack without spending it")
 press(KEY_RIGHT)
 check(arena.aim_target==g.mobs[1] and g.focus==0,"arrow cycles preview without moving the original lock")
 press(KEY_TAB)
 check(arena.aim_target==g.mobs[2] and g.focus==0,"Tab cycles to the next legal preview target")
 press(KEY_ESCAPE)
 check(arena.pending==null and arena.menu==1 and arena.skill_row==chosen_row and arena.offset==chosen_offset,"Escape restores the exact list row and scroll")
 check(not g.fx and g.focus==0 and g.actor.mp==mp and g.score.moves==0 and g.score.round==round_number and boss.hp==boss_hp,"cancel preserves lock, MP, actions, round and health")

 for j in range(4): press(KEY_UP)
 check(arena.skill_row==0 and arena.offset==0,"going back re-exposes Flow Wind")
 await shot("bamboo_ui_1_techniques")
 press(KEY_ENTER)
 check(arena.pending==wind and arena.aim_target==boss and g.actor.mp==mp,"confirm technique opens target selection, not a cast")
 await shot("bamboo_ui_2_target")
 press(KEY_ENTER)
 if not check(g.fx and g.fx.skill==wind and g.fx.targets==[boss],"confirm target casts Flow Wind at the Bamboo King"): return
 press(KEY_ENTER)
 check(g.actor.mp==mp-wind.cost and g.score.moves==1 and g.fx.hits==0,"repeated confirm cannot double-cast or spend MP twice")
 g.tick_fight(g.fx.hit+0.02)
 check(g.fx.hits==1 and boss.hp<boss_hp and boss.pierce==2 and g.score.breaks==1,"first contact deals damage and breaks the charge once")
 var weak=q.intent(boss,true)
 check(weak.name=="失势" and weak.target=="foe" and weak.power==0.45 and weak.hits==1 and not weak.has("bad"),"break replaces group poison with one weak single-target blow")
 var after_first=boss.hp
 await shot("bamboo_ui_3_impact")
 if not check(finish_action() and g.actor.id==1 and g.score.round==round_number+1,"two-hit technique finishes and hands control to Lin"): return
 check(boss.hp<after_first and g.allies[0].mp==mp-wind.cost and g.score.breaks==1,"second hit deals damage without spending or breaking again")
 press(KEY_D)
 if not check(finish_action() and g.actor.id==5,"Lin defends; the fox still acts before the king"): return
 if not check(wait_enemy() and finish_action() and g.actor==boss,"the king's place in the order is preserved"): return
 if not check(wait_enemy(),"the king takes its turn after being broken"): return
 check(g.fx.skill.name=="失势" and g.fx.targets.size()==1 and not boss.get("broken",false),"king actually casts the single weak attack and consumes break")

 ready_bamboo()
 press(KEY_2)
 press(KEY_ESCAPE)
 check(arena.menu==-1 and arena.pending==null,"Escape from the list returns to the command bar")
 press(KEY_SPACE)
 check(g.fx and g.fx.skill==d.normal,"Space at the command bar still quick-casts a basic attack")
 ready_bamboo()
 press(KEY_TAB)
 check(g.focus==1,"Tab can still change the locked target from the command bar")
 press(KEY_2)
 await redraw()
 click(806,385)
 check(g.focus==0 and arena.menu==1 and not g.fx,"the open list leaves the Bamboo King clickable")
 await redraw()
 click(180,458)
 check(g.fx and g.fx.skill==wind and g.fx.targets==[g.mobs[0]] and g.score.moves==1,"mouse click on a technique still quick-casts at the locked target")

 g.resume_field()
 g.begin(5,2,4,"0:6")
 check(not arena.bamboo_slice(),"ordinary encounter is outside the Bamboo King UI slice")
 press(KEY_TAB)
 press(KEY_2)
 press(KEY_ENTER)
 check(g.focus==1 and arena.pending==null and not g.fx,"ordinary battle keeps legacy Tab, 2 and Enter behavior")
 await redraw()
 click(180,int(arena.SKILL_BOX.position.y+52))
 check(g.fx and g.fx.skill==wind and g.fx.targets==[g.mobs[1]],"ordinary battle keeps the original mouse list and target lock")
