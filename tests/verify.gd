extends SceneTree

var game
var failed=false
func check(ok,tag):
 if not ok:
  failed=true
  print("FAIL ",tag)

func _initialize():
 run.call_deferred()

func shot(label):
 game.timer=0
 game.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_webp("res://docs/"+label+".webp",true,0.88)

func run():
 game=load("res://valley.tscn").instantiate()
 game.save_root="user://test-"+str(Time.get_ticks_usec())+"-"
 root.add_child(game)
 game.audio.stop()
 await process_frame
 await shot("start")
 if FileAccess.file_exists("res://.godot/fixture.json"):
  game.import_html(["res://.godot/fixture.json"])
  check(game.slots[0].wear[0][0]==152 and game.slots[0].items[32]==4,"html import")
  game.home()
  game.import_html(["res://.godot/fixture.json"])
  check(game.slots[1]!=null,"empty slots only")
 game.close_book()
 game.prepare()
 await shot("field")
 var d=game.db
 var s=game.s
 check(d.gear.size()==160 and d.bagItems.size()==36,"catalog")
 for a in range(7):
  game.visit(a)
  game.prepare()
  paths(a)
  check(game.walkable(game.pos()),"entry"+str(a))
  for q in d.scenes9:
   if q.area==a:
    check(game.roads.any(func(e):return Geometry2D.get_closest_point_to_segment(game.xy(q.pos),e[0],e[1]).distance_to(game.xy(q.pos))<e[2]+100),q.title)
 game.visit(0)
 game.prepare()
 game.town_plot()
 game.forward()
 game.forward()
 game.town_plot()
 game.forward()
 check(s.phase==2,"opening")
 var grass=game.objects.filter(func(o):return o.type==19)[0]
 s.pos=[grass.x,grass.y]
 game.locate()
 game.interact()
 check(s.phase==3 and s.leaf==2,"herb")
 game.town_plot()
 game.forward()
 game.track()
 check(s.area==3 and s.phase==4,"rescue")
 game.purchase(28)
 game.consume(28)
 check(s.items[30]==1,"recipe")
 game.obtain(152)
 game.equipped(152)
 game.learn(0)
 check(game.stats(0)[4]>=111 and 0 in s.known[0],"equip+arts")
 game.store_slot(1)
 s.cash=0
 check(game.restore_slot(1) and game.s.cash>0 and game.s.wear[0][0]==152,"save")
 s=game.s
 game.talk()
 game.forward()
 game.forward()
 game.forward()
 await shot("fight")
 game.auto=true
 for j in range(80):
  if game.screen!="fight": break
  game.tick_fight(1)

 check(s.phase==5 and game.party_size()==2,"win")
 game.track()
 game.talk()
 game.forward()
 game.forward()
 game.town_plot()
 game.forward()
 game.forward()
 check(s.phase==7,"prologue")
 game.open_page(4)
 game.choose_cat(2)
 game.study(0)
 game.study(1)
 check(game.s.schools[0].size()==2,"school")
 game.purchase(32)
 game.open_quests()
 game.quest_action(0)
 for o in d.maps[0].things:
  if o.type==9: s.done["0:%d"%o.id]=true
 var coins=s.cash
 game.quest_action(0)
 game.quest_action(0)
 check(s.cash==coins+90,"one reward")
 await shot("quests")
 game.open_page(6)
 game.choose_cat(1)
 for i in range(28):
  game.play_song(i)
  game.sync_music()
  check(game.audio.stream!=null and game.song==i,"music")
 await shot("songs")
 for n in range(9):
  game.open_page(n)
  if n==2: game.row=game.options().find(152)
  if n==1: game.cat=3
  await shot("book"+str(n))
  for j in range(6):
   game.choose_cat(j)
   game.queue_redraw()
   await process_frame
 for i in range(35):
  game.rest()
  game.track()
  game.talk()
  for j in range(game.dialogue.size()): game.forward(0 if d.scenes9[i].choice!=null else -1)
  if game.screen=="fight":
   game.auto=true
   for turn_index in range(600):
    if game.screen!="fight": break
    game.tick_fight(1)
   if game.s.step!=i+1:
    print("Battle lost ",i," ",game.last_hit)
    quit(1)
    return
  check(s.step==i+1,"scene "+str(i))
 check(game.party_size()==4,"party")
 game.open_page(0)
 await shot("team")
 for i in [0,1,2]:
  DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_root+str(i)+".json"))
 print("RESULT ",not failed)
 game.queue_free()
 await process_frame
 quit(int(failed))

func paths(a):
 var queue=[game.pos()]
 var seen={game.pos():true}
 var idx=0
 while idx<queue.size():
  var at=queue[idx]
  idx+=1
  for dir in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
   var next=at+dir*12
   if not seen.has(next) and game.walkable(next):
    seen[next]=true
    queue.append(next)
 for obj in game.objects:
  check(queue.any(func(p):return p.distance_to(game.xy(obj))<89),"object %d %s"%[a,obj.key])
 for q in game.db.scenes9:
  if q.area==a: check(queue.any(func(p):return p.distance_to(game.xy(q.pos))<109),q.title)
 if a in [3,4]:
  var goal=Vector2(764,604) if a==3 else Vector2(774,666)
  check(queue.any(func(p):return p.distance_to(goal)<109),"prologue "+str(a))
