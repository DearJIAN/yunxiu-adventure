extends "res://tests/joint_cinema.gd"
## 从合击菜单进入五灵镇魔阵；同一实战时钟上检查收链、封印、弱动效与跳过。
func run():
 g.set_process(false)
 g.prepare()
 q=g.modules.clash
 var film=g.modules.acting.film
 for count in [1,3,5]:
  g.prefs[3]=0
  arrange(6,[0,1,3],count)
  g.queue_redraw()
  await process_frame
  await RenderingServer.frame_post_draw
  g.elapsed+=0.4
  press(KEY_V)
  press(KEY_7)
  check(g.modules.acting.painted_combo() and film.bindings.size()==3,"both layers and jade lock available")
  var f=g.fx
  var captured=false
  for i in range(460):
   if f.hits==5: break
   g.tick_fight(0.01)
   if f.hits==4 and film.frame_number()>76 and not captured:
    captured=true
    check(not f.targets.any(film.lockable),"before contact: no lock")
    if count==3: await shot("binding_cast")
  check(f.hits==5 and f.targets.all(film.lockable),"bind living sealed targets")
  await shot("binding_hit_%d"%count)
  if count==3:
   for i in range(26): g.tick_fight(0.01)
   await shot("binding_hold")
   var resisted=f.targets[0].duplicate(true)
   resisted.status.erase("seal")
   var fallen=f.targets[1].duplicate(true)
   fallen.hp=0
   check(not film.lockable(resisted) and not film.lockable(fallen),"no padlock on resisted or fallen targets")
  press(KEY_S)
  for i in range(50):
   if not g.fx: break
   g.tick_fight(0.02)
  check(not g.fx and f.hits==5,"return after fifth hit")
 var normal=play(6)
 check(play(6,1,2)==normal and play(6,1,-1,true)==normal,"reduced and skipped outcomes unchanged")
