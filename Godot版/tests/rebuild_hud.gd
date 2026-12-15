extends "res://tests/joint_cinema.gd"

func run():
 g.set_process(false)
 g.prepare()
 q=g.modules.clash
 arrange(0,[0,1,2],5)
 var ui=g.modules.arena
 s.known[0]=[4,5,6,7]
 g.actor=g.allies[0]
 check(not ui.bamboo_slice(),"ordinary combat uses its own list")
 check(ui.SKILL_BOX.end.x<430 and ui.SKILL_BOX.position.y>=300,"compact list clear of target side")
 for v in g.mobs:
  v.name="青芽灵"
  v.el=4
 check(ui.visible_name(g.mobs[0])=="青芽灵·甲" and ui.visible_name(g.mobs[4])=="青芽灵·戊","same-name ordinals")
 press(KEY_TAB)
 check(g.focus==1 and ui.visible_name(g.mobs[g.focus])=="青芽灵·乙","locking remains on the chosen combatant")
 var first=g.actor.mp
 press(KEY_2)
 check(ui.menu==1 and ui.skill_entries().size()>=4,"keyboard opens techniques")
 for i in 3: press(KEY_DOWN)
 check(ui.skill_row==3 and ui.offset==1,"three visible rows follow key focus")
 await shot("rebuild_compact")
 var chosen=ui.skill_entries()[3]
 if not check(not q.blocked(chosen),"highlighted move available"): return
 press(KEY_ENTER)
 check(g.fx and g.fx.skill==chosen,"enter confirms highlighted move")
 check(g.actor.mp==first-chosen.cost,"one normal cost")
 arrange(0,[0,1,2],5)
 g.actor=g.allies[0]
 press(KEY_3)
 var el=ui.el
 press(KEY_RIGHT)
 check(ui.menu==2 and ui.el==posmod(el+1,5) and ui.offset==0 and ui.skill_row==0,"element tab and initial scroll")
 press(KEY_ESCAPE)
 check(ui.menu<0 and not ui.paused,"escaping the list does not pause")
