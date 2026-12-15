extends "res://tests/town_desktop.gd"
## 实窗缩放的键鼠交替；沿正式寻路推进时钟，交易全程使用新档的铜钱。
var trip:
 get: return g.modules.travel
var route_map:
 get: return g.modules.worldmap

func run():
 if not check(g.screen=="title","fresh title"): return
 await settle()
 type_key(KEY_ENTER)
 await settle()
 await settle()
 if not check(g.screen=="dialogue","opening"): return
 type_key(KEY_ESCAPE)
 type_key(KEY_2)
 type_key(KEY_C)
 await settle()
 if not check(g.screen=="field" and x.story.room==0,"arrive at Yunqiao"): return
 var old=s.duplicate(true)
 old.ext.erase("travel")
 if not check(records.write_json(records.path(0),old),"store legacy autosave"): return
 var original=FileAccess.get_sha256(records.path(0))
 if not check(g.restore_slot(0) and trip.location()=="cloud","restore legacy autosave"): return
 check(not original.is_empty() and FileAccess.get_sha256(records.path(0))==original,"opening old autosave does not rewrite it")
 if not check(records.write_json(records.path(1),old),"store legacy fixture"): return
 var hash_before=FileAccess.get_sha256(records.path(1))
 for size in [Vector2i(1280,720),Vector2i(1024,576)]:
  root.size=size
  if not check(g.restore_slot(1),"load pre-travel slot"): return
  await settle()
  check(root.size==size,"window "+str(size))
  check(not x.travel.visited and not x.travel.boots and trip.location()=="cloud","legacy defaults")
  check(s.cash==old.cash and s.items==old.items and s.area==old.area,"legacy balance and position")
  await journey()
  if errors: return
 check(not hash_before.is_empty() and FileAccess.get_sha256(records.path(1))==hash_before,"legacy file untouched")
 for pair in [["place","nowhere"],["visited",1],["boots","yes"],["px",[]],["py",9999]]:
  var bad=s.duplicate(true)
  bad.ext.travel[pair[0]]=pair[1]
  check(records.native(bad)==null,"reject invalid "+pair[0])
 late()
 check(not x.travel.visited and x.travel.place=="" and s.step==35,"HTML archive does not unlock travel")

func tap(pt):
 point_at(pt)
 point_at(pt,true)
 await settle()

func step_to(id):
 if not check(trip.sites().has(id),"landmark "+id): return
 await walk_to(trip.sites()[id],id)

func walk_to(pt,id):
 await tap(pt)
 for i in range(260):
  if not g.modules.land.path or g.screen!="field": break
  g.modules.land.tick(0.05)
 check(not g.modules.land.path,"walked to "+id)
 await settle()

func journey():
 type_key(KEY_0)
 await settle()
 if not check(g.current=="hub" and g.modules.hub.atlas,"old atlas"): return
 await tap(Vector2(240,650))
 if not check(g.current=="worldmap","open world map from atlas"): return
 await tap(route_map.SITES[2].get_center())
 check(route_map.selected==2 and not x.travel.visited,"preview locked destination without discovering")
 type_key(KEY_ENTER)
 check(g.current=="worldmap" and not trip.can_go("gate"),"no shortcut before first visit")
 type_key(KEY_LEFT)
 await settle()
 if not check(route_map.selected==1,"keyboard can switch to road"): return
 await tap(route_map.CONFIRM.get_center())
 if not check(g.screen=="field" and trip.location()=="road","mouse departs for road"): return
 check(not x.travel.visited and not g.modules.gate_shop.has_boots(),"no free arrival or boots")
 var origin=s.pos.duplicate()
 var seen=x.world.duplicate(true)
 await step_to("shortcut")
 check(trip.location()=="road" and not x.travel.visited,"no shortcut without boots")
 var on_road=trip.pos()
 if not check(g.store_slot(2) and g.restore_slot(2),"road travel manual slot"): return
 await settle()
 check(trip.pos().distance_to(on_road)<0.1 and trip.location()=="road" and not x.travel.visited,"road location preserved, still locked")
 await step_to("gate")
 if not check(g.screen=="field" and trip.location()=="gate" and trip.can_go("gate") and x.travel.visited,"walk into gate"): return
 check(x.world==seen and s.pos==origin,"separate from seven area exploration")
 type_key(KEY_F3)
 await settle()
 check(trip.scenic and not g.zones,"no live controls in scenic view")
 type_key(KEY_ESCAPE)
 await settle()
 await step_to("courier")
 check(trip.visiting and x.travel.letter,"courier available before shopping")
 type_key(KEY_ESCAPE)
 await settle()
 type_key(KEY_M)
 await settle()
 check(g.current=="travel","local map in Danfeng")
 type_key(KEY_ESCAPE)
 await settle()
 await step_to("smith")
 if not check(g.current=="gate_shop","walk into smith"): return
 var purse=s.cash
 await tap(Vector2(880,510))
 check(s.cash==purse-58 and x.travel.boots,"purchase boots once")
 type_key(KEY_ENTER)
 check(s.cash==purse-58,"already owned, no second debit")
 type_key(KEY_DOWN)
 type_key(KEY_ENTER)
 check(x.travel.pattern and s.cash==purse-70,"buy recipe")
 type_key(KEY_DOWN)
 type_key(KEY_ENTER)
 check(s.cash==purse-70 and not 32 in s.owned,"cannot forge without ore")
 type_key(KEY_ESCAPE)
 await settle()
 await step_to("inn")
 if not check(g.current=="gate_shop","walk into inn"): return
 var old_stack=s.items[31]
 type_key(KEY_ENTER)
 check(s.items[31]==old_stack+1 and s.cash==purse-90,"balanced inn purchase")
 type_key(KEY_ESCAPE)
 await settle()
 type_key(KEY_F5)
 var saved=records.slot(0)
 if not check(saved!=null and saved.ext.travel.place=="gate","gate quicksave"): return
 check(g.modules.cloud.location(saved).contains("丹枫关"),"location on save card")
 if not check(g.restore_slot(0),"load at gate"): return
 await settle()
 check(x.travel.boots and x.travel.pattern and s.cash==purse-90 and s.items[31]==old_stack+1,"purchases persist")
 check(trip.pos().distance_to(Vector2(saved.ext.travel.px,saved.ext.travel.py))<1,"restored street position")
 await step_to("road")
 if not check(trip.location()=="road","walk out of gate"): return
 await step_to("ore")
 var ore=s.ore
 check(ore>=1 and x.travel.ore,"collect ore on way back")
 if trip.sites().has("ore"): await step_to("ore")
 check(s.ore==ore,"no double ore")
 await step_to("shortcut")
 if not check(trip.location()=="gate" and s.ore==ore and x.travel.boots,"boots open optional route"): return
 await step_to("road")
 await step_to("cloud")
 if not check(trip.location()=="cloud" and x.story.room==0,"walk back to town"): return
 var town=g.modules.town
 if not check(town.sites.has("homeletter"),"letter marker in Yunqiao"): return
 await walk_to(g.modules.land.view(town.sites.homeletter.at),"homeletter")
 if not check(x.travel.replied and records.slot(0).ext.travel.replied,"letter delivered and saved"): return
 type_key(KEY_C)
 check(g.current=="shop","C returns to original shop")
 type_key(KEY_ESCAPE)
 await settle()
 type_key(KEY_J)
 check(g.current=="village","J returns to original street map")
 type_key(KEY_ESCAPE)
 await settle()
 type_key(KEY_4)
 await settle()
 if not check(g.current=="worldmap","world map shortcut"): return
 await tap(route_map.SITES[2].get_center())
 check(trip.location()=="cloud" and route_map.selected==2,"preview is not arrival")
 type_key(KEY_ENTER)
 await settle()
 if not check(trip.location()=="gate" and g.screen=="field","return express after discovery"): return
 type_key(KEY_C)
 await settle()
 if not check(g.current=="gate_shop","C uses local shop"): return
 type_key(KEY_DOWN)
 type_key(KEY_DOWN)
 type_key(KEY_ENTER)
 check(s.cash==purse-112 and s.ore==ore-1 and 32 in s.owned,"return to forge item")
 type_key(KEY_ENTER)
 check(s.cash==purse-112 and s.owned.count(32)==1,"no double forging")
 type_key(KEY_ESCAPE)
 await settle()
 type_key(KEY_4)
 await settle()
 await tap(route_map.SITES[0].get_center())
 type_key(KEY_ENTER)
 await settle()
 check(trip.location()=="cloud" and g.screen=="field" and x.story.room==0,"express to Yunqiao")
 check(not town.sites.has("homeletter") and x.travel.replied,"completed letter no longer active")
 if not check(town.sites.has("postroad"),"street exit available"): return
 await walk_to(g.modules.land.view(town.sites.postroad.at),"postroad")
 check(trip.location()=="road","reach post road from street without world map")
