extends "res://tests/travel.gd"
## 实窗往返三城，沿用正式点击、行走与存读档入口。两次分别先还灯版、先见灯匠。
const RIVERSIDE=["ferry_seen","egret_seen","stencil","hung","rubbing","relit"]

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
 if not check(g.screen=="field" and trip.location()=="cloud","arrive at Yunqiao"): return
 if not check(g.store_slot(1),"keep a fresh start"): return
 for size in [Vector2i(1280,720),Vector2i(1024,576)]:
  root.size=size
  if not check(g.restore_slot(1),"restart from Yunqiao"): return
  await settle()
  check(root.size==size,"window "+str(size))
  await riverside(size.x==1280)
  if errors: return
 # 已收齐的进度反向删掉必要前提，损坏的原生档不能靠补默认值变成可用档。
 for pair in [["visited",false],["ferry_seen",false],["egret_seen",false],["stencil",false],["rubbing",false],["lamp",false],["hung",1],["relit","yes"]]:
  var bad=s.duplicate(true)
  bad.ext.travel[pair[0]]=pair[1]
  check(records.native(bad)==null,"reject broken dependency or type: "+pair[0])
 next_journey()

func riverside(early):
 var purse=s.cash
 var origin=s.pos.duplicate()
 var seen=x.world.duplicate(true)
 type_key(KEY_4)
 await settle()
 if not check(g.current=="worldmap" and route_map.IDS==["cloud","road","gate","ferry","egret"],"five map stops"): return
 await tap(route_map.SITES[4].get_center())
 check(route_map.selected==4 and not trip.can_go("egret"),"preview locked town")
 type_key(KEY_ENTER)
 check(g.current=="worldmap" and trip.location()=="cloud" and not x.travel.egret_seen,"no shortcut to Egret")
 type_key(KEY_LEFT)
 await settle()
 check(route_map.selected==3 and not trip.can_go("ferry"),"preview locked ferry")
 await tap(route_map.CONFIRM.get_center())
 check(g.current=="worldmap" and trip.location()=="cloud" and not x.travel.ferry_seen,"no shortcut to ferry")
 await tap(route_map.SITES[1].get_center())
 await tap(route_map.CONFIRM.get_center())
 if not check(g.screen=="field" and trip.location()=="road","depart by post road"): return
 await step_to("gate")
 if not check(trip.location()=="gate" and x.travel.visited,"walk into Danfeng"): return
 # 用实际抵达后的存档，去掉三城版新增字段，模拟双城旧档。
 var old=s.duplicate(true)
 for k in RIVERSIDE+["lamp"]: old.ext.travel.erase(k)
 if not check(records.write_json(records.path(2),old),"legacy two-town save"): return
 var digest=FileAccess.get_sha256(records.path(2))
 if not check(g.restore_slot(2),"load legacy gate save"): return
 await settle()
 check(trip.location()=="gate" and trip.pos().distance_to(Vector2(old.ext.travel.px,old.ext.travel.py))<0.1,"legacy gate position")
 check(s.cash==purse and not x.travel.lamp and not trip.can_go("ferry") and not trip.can_go("egret"),"old save gets no free goods or visits")
 await step_to("ferry")
 if not check(trip.location()=="ferry" and trip.can_go("ferry") and not trip.can_go("egret"),"walk onto ferry road only"): return
 var ferry=records.slot(0)
 if not check(ferry!=null and ferry.ext.travel.place=="ferry" and g.modules.cloud.location(ferry).contains("芦湾"),"ferry arrival autosave"): return
 type_key(KEY_M)
 await settle()
 if not check(g.current=="travel" and trip.location()=="ferry","ferry route sheet"): return
 type_key(KEY_ESCAPE)
 await settle()
 await step_to("reeds")
 check(not x.travel.rubbing and not x.travel.hung and s.cash==purse,"no rubbing without the lamp")
 if early:
  await step_to("stencil")
  check(x.travel.stencil and not x.travel.hung and s.cash==purse,"recover free plate")
 await step_to("egret")
 if not check(g.screen=="field" and trip.location()=="egret" and trip.can_go("egret"),"arrive without a purchase"): return
 check(s.pos==origin and x.world==seen,"travel does not move the seven-region anchor")
 type_key(KEY_F3)
 await settle()
 check(trip.scenic and g.zones.is_empty(),"no active controls in scenic mode")
 type_key(KEY_ESCAPE)
 await settle()
 await step_to("maker")
 if not check(trip.visiting and x.travel.hung==early and not x.travel.relit and s.cash==purse,"first visit to lamp maker"): return
 type_key(KEY_ESCAPE)
 await settle()
 await step_to("paper")
 if not check(g.current=="gate_shop" and g.modules.gate_shop.venue=="egret","walk to paper shop"): return
 for k in [KEY_TAB,KEY_RIGHT,KEY_LEFT]:
  type_key(k)
  check(g.modules.gate_shop.venue=="egret","cannot switch towns at the counter")
 await tap(Vector2(880,510))
 if not check(x.travel.lamp and s.cash==purse-42,"buy paper lamp"): return
 type_key(KEY_ENTER)
 check(s.cash==purse-42,"cannot pay twice for lamp")
 var before=s.items[17]
 type_key(KEY_DOWN)
 type_key(KEY_DOWN)
 type_key(KEY_ENTER)
 check(s.items[17]==before+1 and s.cash==purse-60,"local tea purchase")
 type_key(KEY_ESCAPE)
 await settle()
 var at=trip.pos()
 if not check(g.store_slot(3) and g.restore_slot(3),"reload after shopping"): return
 await settle()
 check(trip.location()=="egret" and g.modules.cloud.location(s).contains("白鹭汀") and trip.pos().distance_to(at)<0.1,"restore the right street and position")
 check(x.travel.lamp and x.travel.hung==early and s.cash==purse-60 and s.items[17]==before+1,"restore quest and inventory")
 await step_to("ferry")
 if not check(trip.location()=="ferry","walk back along the shore"): return
 await step_to("reeds")
 if not check(x.travel.rubbing and not x.travel.relit,"discover the print using the lamp"): return
 if not early:
  # 先单独交刻字；再读回同一档，从渡路带着两条线索一起去见青禾。
  if not check(g.store_slot(3),"save with the inscription alone"): return
  await step_to("egret")
  await step_to("maker")
  if not check(trip.visiting and x.travel.relit and not x.travel.hung,"inscription alone relights the pier"): return
  type_key(KEY_ESCAPE)
  if not check(g.restore_slot(3),"restore at the reeds"): return
  await settle()
  check(trip.location()=="ferry" and x.travel.rubbing and not x.travel.relit and not trip.visiting,"no lantern or dialogue leaks across saves")
  await step_to("stencil")
 await step_to("egret")
 await step_to("maker")
 if not check(trip.visiting and x.travel.hung and x.travel.relit,"both lights restored"): return
 check(s.cash==purse-60 and s.items[17]==before+1 and s.step==old.step,"lighting the shore is free and does not advance the main plot")
 type_key(KEY_ESCAPE)
 await settle()
 var goods=s.items.duplicate()
 var balance=s.cash
 await step_to("maker")
 check(trip.visiting and s.items==goods and s.cash==balance,"no repeat reward")
 type_key(KEY_ESCAPE)
 await settle()
 var auto_slot=records.slot(0)
 check(auto_slot!=null and auto_slot.ext.travel.relit and auto_slot.ext.travel.hung,"both lights persisted")
 await step_to("ferry")
 await step_to("gate")
 if not check(trip.location()=="gate","walk west to Danfeng"): return
 type_key(KEY_4)
 await settle()
 await tap(route_map.SITES[0].get_center())
 type_key(KEY_ENTER)
 await settle()
 if not check(trip.location()=="cloud" and g.screen=="field","return to Yunqiao"): return
 type_key(KEY_4)
 await settle()
 await tap(route_map.SITES[4].get_center())
 check(route_map.selected==4 and trip.location()=="cloud","town preview does not move the party")
 await tap(route_map.CONFIRM.get_center())
 if not check(trip.location()=="egret" and g.screen=="field","express after discovery"): return
 type_key(KEY_C)
 await settle()
 check(g.current=="gate_shop" and g.modules.gate_shop.venue=="egret","C opens local shop")
 type_key(KEY_ESCAPE)
 await settle()
 check(not digest.is_empty() and FileAccess.get_sha256(records.path(2))==digest,"legacy file untouched")

func next_journey():
 # 把走完的真实支线合入通关示例，只用于跨周目存档验证。
 var completed=x.travel.duplicate(true)
 late()
 if not check(s.step==35 and not x.travel.egret_seen and not x.travel.lamp,"old archive starts without the new journey"): return
 var cleared=s.duplicate(true)
 cleared.ext.travel=completed
 if not check(records.native(cleared)!=null,"completed travel fixture"): return
 records.activate(cleared)
 g.prepare()
 var previous=x.tides.cycle
 g.open_mode("tides")
 g.modules.tides.choose(0)
 g.modules.tides.new_cycle()
 if not check(x.tides.cycle==previous+1 and s.phase==0,"new cycle"): return
 check(x.travel.lamp and not x.travel.visited and not trip.active(),"keep lamp but reset route")
 for k in RIVERSIDE: check(not x.travel[k],"reset "+k)
 var past=records.native(g.read_data(records.path("past")))
 check(past!=null and past.ext.travel==g.normalize(completed),"preserve completed journey in past volume")
