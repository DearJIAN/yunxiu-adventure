extends "res://tests/cadence.gd"
## 只改视觉：过半触发一次、可以略过、不会把按键或点击传给下层指令。
func run():
 g.set_process(false)
 s.area=3
 g.prepare()
 q=g.modules.clash
 seed(382)
 setup([0,1])
 g.hitstop=0.0
 var boss=g.mobs[0]
 boss.hp=boss.max/2+1
 boss.turns=3
 var cadence=g.modules.cadence
 cadence.phase(boss)
 check(g.pause_left==0,"no early note")
 boss.hp=boss.max/2
 cadence.phase(boss)
 check(is_equal_approx(g.pause_left,1.35) and g.pause_text=="逆竹折腰　·　穿云单攻与群毒交替，流风诀可破势","phase rule and exact text")
 g.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw
 g.elapsed+=0.35
 g.tick_fight(0.30)
 var left=g.pause_left
 cadence.phase(boss)
 check(is_equal_approx(g.pause_left,left),"once only")
 await shot("bamboo_note")
 check(g.zones.size()==1 and g.zones[0][0]==Rect2(0,0,1280,720),"dismiss owns screen")
 var round_number=g.score.round
 click(830,673)
 check(g.pause_left<=0 and not g.fx and g.score.round==round_number,"click closes, never casts")
 for k in [KEY_ENTER,KEY_ESCAPE,KEY_SPACE]:
  g.pause_left=1.35
  press(k)
  check(g.pause_left<=0 and not g.fx and g.score.round==round_number,"key only dismisses")
 g.prefs[3]=1
 g.pause_left=1.35
 await shot("bamboo_note_reduced")
 g.tick_fight(1.36)
 check(g.pause_left<=0,"timeout at original duration")
