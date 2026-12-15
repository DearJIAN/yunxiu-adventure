extends "res://tests/desktop.gd"
## 从标题自由游历进城。用实窗坐标点击人物、候时、街巷图与门店，经过实际渲染帧。
func type_key(k):
 var ev=InputEventKey.new()
 ev.keycode=k
 ev.pressed=true
 root.push_input(ev,true)
 ev.pressed=false
 root.push_input(ev,true)

func settle():
 await process_frame
 await RenderingServer.frame_post_draw

func finish_walk():
 var deadline=Time.get_ticks_msec()+10500
 while g.screen=="field" and g.modules.land.path and Time.get_ticks_msec()<deadline:
  await process_frame
 print("route · ",g.modules.town.room," · ",g.screen," ",g.current," · ",g.modules.land.pos())
 check(not g.modules.land.path,"walked with the game clock")
 await settle()

func run():
 var town=g.modules.town
 var land=g.modules.land
 var panel=g.modules.village
 var chat=g.modules.neighbors
 check(g.screen=="title","new desktop session")
 await settle()
 type_key(KEY_ENTER)
 await settle()
 await settle()
 if not check(g.screen=="dialogue","opening"): return
 type_key(KEY_ESCAPE)
 type_key(KEY_2)
 check(g.screen=="field" and town.room==-1,"free travel")
 type_key(KEY_C)
 await settle()
 if not check(town.room==0 and town.sites.has("washer"),"C enters at sunrise"): return
 var washer=land.view(town.sites.washer.at-Vector2(0,38))
 point_at(washer)
 point_at(washer,true)
 await finish_walk()
 if not check(g.current=="neighbors" and chat.speaker==7,"walk to washer by clicking the person"): return
 type_key(KEY_ESCAPE)
 check(s.quay.search==0,"not obliged to take request")
 for size in [Vector2i(1280,720),Vector2i(1920,1080),Vector2i(1600,1200),Vector2i(3840,1906)]:
  root.size=size
  await settle()
  check(root.size==size,"window size "+str(size))
  point_at(Vector2(760,680),true)
  await settle()
  if not check(g.current=="village" and panel.pane=="wait","mouse opens wait "+str(size)): return
  var target=panel.wait_card(1).get_center()
  point_at(target)
  check(panel.selected==1 and g.cursor.distance_to(target)<1.5,"wait mouse transformed")
  type_key(KEY_RIGHT)
  await settle()
  check(panel.selected==2,"wait keyboard selection stays on sundown")
  type_key(KEY_ESCAPE)
  await settle()
  point_at(Vector2(549,680),true)
  await settle()
  if not check(g.current=="village" and panel.pane=="map","street map hit "+str(size)): return
  point_at(Vector2(289,95),true)
  await settle()
  check(panel.side==1,"east tab")
  point_at(panel.door_card(1).get_center())
  type_key(KEY_DOWN)
  await settle()
  check(panel.selected==2,"stationary mouse does not steal bookshop selection")
  type_key(KEY_ESCAPE)
  await settle()
  point_at(Vector2(1115,36),true)
  await settle()
  check(town.scenic and not g.zones,"hide all street controls")
  type_key(KEY_ESCAPE)
  await settle()
  check(g.screen=="field" and not town.scenic and g.zones.size()>=8,"restore HUD before opening menu")
 root.size=Vector2i(1920,1080)
 await settle()
 type_key(KEY_TAB)
 await settle()
 point_at(panel.wait_card(3).get_center(),true)
 await settle()
 check(g.screen=="field" and g.modules.river.period==3,"lamp hour by mouse")
 type_key(KEY_F3)
 await shot("29_scenic")
 type_key(KEY_F3)
 type_key(KEY_M)
 await settle()
 type_key(KEY_RIGHT)
 await settle()
 point_at(panel.door_card(0).get_center(),true)
 await finish_walk()
 if not check(town.room==9 and g.current=="neighbors" and chat.closed_id==10,"go to closed pawn by map"): return
 point_at(chat.answer_rect(0).get_center(),true)
 await settle()
 check(town.room==10 and s.clock>=420 and s.clock<425,"wait until opening by mouse")
 type_key(KEY_F5)
 check(records.slot(0).ext.story.room==10,"quick save indoors")
 type_key(KEY_M)
 await settle()
 point_at(Vector2(1100,483),true)
 await settle()
 check(town.room==-1 and g.screen=="field" and s.area==0 and not s.quay.search,"return to field without a quest")
 await visit_family()
 if errors.is_empty(): await return_bell()

func answer(index):
 var chat=g.modules.neighbors
 if not check(g.current=="neighbors" and chat.answers.size()>index,"valid answer "+str(index)): return
 print("choose · ",chat.answers[index][0])
 var spot=chat.answer_rect(index).get_center()
 point_at(spot)
 point_at(spot,true)
 await settle()

# 按正常速度走路，只通过实际菜单候时，不预设物品、任务阶段或地点。
func visit_family():
 var town=g.modules.town
 var land=g.modules.land
 var chat=g.modules.neighbors
 type_key(KEY_C)
 await settle()
 if not check(town.sites.has("washer"),"find washer again after morning at pawn"): return
 var person=land.view(town.sites.washer.at-Vector2(0,42))
 point_at(person)
 point_at(person,true)
 await finish_walk()
 if not check(g.current=="neighbors" and chat.speaker==7,"hear the story at normal speed"): return
 await answer(0)
 await answer(1)
 await finish_walk()
 if not check(town.room==9 and g.current=="neighbors" and chat.speaker==8,"find the boat via the reply"): return
 await answer(0)
 await answer(0)
 await finish_walk()
 if not check(town.room==7 and g.current=="neighbors" and chat.speaker==4,"meet the apothecary via the boat"): return
 await answer(0)
 await answer(0)
 await finish_walk()
 if not check(town.room==-1 and g.current=="neighbors" and chat.speaker==9,"walk to the gatherer without a detour"): return
 await answer(1)
 if not check(town.room==8 and g.current=="neighbors" and chat.speaker==7 and s.quay.search==4,"mother calls everyone straight to dinner"): return
 await shot("29_homecoming")
 var bread=s.items[37]
 await answer(0)
 check(s.items[37]==bread+2 and s.quay.search==5,"one dinner")
 await answer(1)
 check(town.room==1 and g.screen=="field","go to inn")
 type_key(KEY_TAB)
 await settle()
 type_key(KEY_1)
 await settle()
 check(x.story.day>s.quay.supper_day,"following morning")
 type_key(KEY_N)
 await settle()
 point_at(Vector2(822,179),true)
 await settle()
 var logbook=g.modules.chapters
 if not check(logbook.picked==1 and logbook.rows()[logbook.picked][2]=="search29","choose the family request from the journal"): return
 point_at(Vector2(365,521),true)
 await finish_walk()
 if not check(g.current=="neighbors" and town.room==0 and chat.speaker==9,"journal to morning reunion"): return
 await answer(0)
 await answer(0)
 type_key(KEY_F5)
 check(g.screen=="field" and records.slot(0).quay.search==6,"saved completed visit")
 print("desktop visit complete · day ",x.story.day," · active seconds ",s.time)

func visit_counter(id):
 var town=g.modules.town
 if not check(id in town.sites,"can see "+id): return
 var counter=town.sites[id]
 var target=g.modules.land.view(counter.at-Vector2(0,counter.h*0.48))
 point_at(target)
 point_at(target,true)
 await finish_walk()

func return_bell():
 var town=g.modules.town
 var chat=g.modules.neighbors
 var cash=s.cash
 type_key(KEY_TAB)
 await settle()
 type_key(KEY_2)
 await settle()
 type_key(KEY_M)
 await settle()
 type_key(KEY_RIGHT)
 await settle()
 type_key(KEY_1)
 await finish_walk()
 if not check(town.room==10,"walk into pawn by street map"): return
 await visit_counter("pawn")
 if not check(g.current=="neighbors" and chat.speaker==12,"pawn counter"): return
 await answer(0)
 await answer(1)
 await finish_walk()
 if not check(town.room==12 and s.quay.bell==1,"walk to bookshop with ticket"): return
 await visit_counter("book")
 if not check(g.current=="neighbors" and chat.speaker==14,"bookshop counter"): return
 await answer(0)
 await answer(0)
 await finish_walk()
 if not check(town.room==5 and g.current=="neighbors" and chat.speaker==2 and s.quay.bell==2,"take bell to smith"): return
 await answer(0)
 await answer(1)
 if not check(town.room==13 and s.quay.bell==3,"from smith to shrine"): return
 await visit_counter("keeper")
 if not check(g.current=="neighbors" and chat.speaker==15,"keeper at shrine"): return
 await answer(0)
 await answer(1)
 type_key(KEY_F5)
 var saved=records.slot(0)
 check(g.screen=="field" and town.sites.has("chime") and s.cash==cash,"hang bell free of charge")
 check(saved.quay.bell==5 and saved.quay.pledge==2 and saved.quay.search==6,"both stories recorded, same journey")
