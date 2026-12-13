extends "res://tests/support/street.gd"
## 28.0 旧表扩展、交付物和云桥进度往返。任何无效交接都不能污染当前记录。
func run():
 start_street()
 var old=g.s.duplicate(true)
 old.erase("quay")
 old.items=range(36)
 old.recent=[33,32,21]
 old.ext.story.room=8
 old.ext.story.pos={"x":182,"y":239}
 old.ext.story.day=12
 check(records.write_json(records.path(1),old),"simulated native 28 save")
 var before=FileAccess.get_sha256(records.path(1))
 check(g.restore_slot(1),"open 28 save by loader")
 g.prepare()
 check(s.items==range(36)+[0,0,0,0] and s.recent==old.recent,"all 36 ids and recent retained")
 check(q==river.DEFAULTS and river.day==12 and town.room==8 and land.pos()==Vector2(182,239),"old place")
 check(not before.is_empty() and FileAccess.get_sha256(records.path(1))==before,"loading slot does not modify source")
 check(g.store_slot(1) and records.history()[0].data.items==s.items,"old state in undo")
 check(not g.store_slot(5),"ignore invalid manual slot")
 for pair in [["search",7],["search",4],["pouch",true],["supper_day",10],["heard",[16]],["taste",[4]],["inspected",[1.1]],["story",-1],["tale_part",3],["taste",[0,0]],["bell",2],["pledge",1],["rescue",2],["talked",[4]],["lantern",4],["rain_chat",0]]:
  var bad=s.duplicate(true)
  bad.quay[pair[0]]=pair[1]
  check(records.native(bad)==null,"invalid new field "+str(pair))
 for size in [0,35,36,37,39,41]:
  var bad=s.duplicate(true)
  bad.items.resize(size)
  check(records.native(bad)==null,"truncated or oversized table "+str(size))
 for count in [1.5,-1,"两份",true]:
  var bad=s.duplicate(true)
  bad.items[38]=count
  check(records.native(bad)==null,"invalid food quantity "+str(count))
 var altered=s.duplicate(true)
 altered.erase("quay")
 check(records.native(altered)==null,"modern save missing town data")
 altered=s.duplicate(true)
 altered.ext.story.room=d.places8.size()
 check(records.native(altered)==null,"no nonexistent street")
 altered=s.duplicate(true)
 altered.clock=1440
 check(records.native(altered)==null,"invalid clock")
 late()
 check(s.quay==river.DEFAULTS and s.items.slice(36)==[0,0,0,0],"pre-29 import")
 s.clock=720
 x.story.day=0
 town.enter(9)
 q.search=3
 q.pouch=true
 q.bell=2
 q.pledge=2
 s.items[38]=17
 g.note_item(38)
 load_back(2)
 check(river.keepsakes().size()==2,"both physical mementos")
 g.open_page(1,true)
 g.choose_cat(6)
 check(g.options()==[40,41,42,43,44],"materials do not alias new dishes")
 g.pick(3)
 await shot("29_pouch")
 press(KEY_DOWN)
 await shot("29_bell")
 press(KEY_ENTER)
 walk()
 check(g.current=="neighbors" and chat.speaker==2,"use bell from satchel")
 press(KEY_ESCAPE)
 var fresh=records.read_pack(g.read_data(records.export_pack(false)))
 check(fresh.size()==1 and fresh[0].data.quay==s.quay and fresh[0].data.items[38]==17,"export round trip")
