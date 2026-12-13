extends "res://tests/suite.gd"

func run():
 var old=g.template.duplicate(true)
 old.erase("ext")
 old.erase("flags")
 old.erase("weather")
 check(records.native(old)!=null,"native v1")
 check(records.native({"version":1})==null,"malformed")
 var file=g.read_data("res://examples/灯影拾年-散场后.json")
 var broken=file.duplicate(true)
 broken.data.builds=[]
 check(records.read_pack(broken).is_empty(),"bad gear")
 broken=file.duplicate(true)
 broken.lab=true
 check(records.read_pack(broken).is_empty(),"test isolation")
 late()
 await process_frame
 await RenderingServer.frame_post_draw
 g.cache_scene()
 check(s.flags.get("anchor")==2 and abs(s.flags.origin[0]-200.27168)<0.005,"secret realm entrance")
 check(x.workshop.lineup.size()==2,"legacy test lineup defaults")
 check(s.step==35 and s.phase==7 and g.party_size()==4,"old completed")
 check(x.theatre.plays[3].ends==3 and x.chronicle.ending==3,"endings")
 check(x.wildbook.best[0].score==93 and x.tides.birds.size()==7,"photo & letters")
 check(s.items[0]==148 and s.items.size()==40 and s.items.slice(36)==[0,0,0,0],"legacy medicine")
 check(g.store_slot(1),"slot")
 var last=s.cash
 for i in range(6):
  s.cash+=1
  check(g.store_slot(1),"overwrite")
 check(records.history().size()==4 and records.history()[0].data.cash==last+5,"rollback limit")
 g.store_slot(2)
 var export_path=records.export_pack(true)
 var bundle=g.read_data(export_path)
 check(records.read_pack(bundle).size()==3,"bundle round trip")
 bundle.records.append(bundle.records[0])
 check(records.read_pack(bundle).is_empty(),"duplicate slot")
 records.import_files([export_path])
 g.open_mode("records")
 records.enter(3)
 await shot("settings")
 click(568,164)
 check(records.tab==2,"open comfort page")
 records.set_pref(0,3)
 await shot("comfort")
 click(505,617)
 check(g.prefs[0]==1,"reset reading preferences")
 records.enter(0)
 await shot("rollback")
 records.load_copy(0)
 await shot("confirm")
 records.load_copy(0)
 check(s.cash==last+5 and g.restore_slot(0) and s.cash==last+5,"persistent undo")
 check(not records.write_json(root_path+"absent/target.json",{}),"write failure")
 var cases=[
  ["workshop","gear",{"888":{"name":"错误"}}],["workshop","placed",[{"type":5}]],
  ["workshop","lineup",[{"stats":[1,1,1,-1]}]],["house","items",{"0":{"roll":[[77,7]]}}],
  ["house","follows",6],["fishing","port",11],["starlit","run",{}],["wildbook","best",[{}]],
  ["tides","ends",[34]],["rainCase","cases",[{}]],["story","history",[null]],["album23","pin",34]]
 for c in cases:
  var v=s.duplicate(true)
  v.ext[c[0]][c[1]]=c[2]
  check(records.native(v)==null,"reject "+c[0]+"."+c[1])
 var f=FileAccess.open(records.path(0),FileAccess.WRITE)
 f.store_string("{")
 f.close()
 check(not g.restore_slot(0) and not g.store_slot() and records.failed_auto,"do not overwrite corrupt auto")
 g.open_mode("lab")
 g.modules.lab.finish_lab()
 check(records.failed_auto and FileAccess.get_file_as_string(records.path(0))=="{","preserve failed auto across F2")
 check(g.store_slot(3),"manual backup still works")
 g.open_page(6)
 g.slot_action(3,false)
 press(KEY_ENTER)
 check(not records.failed_auto and g.restore_slot(0),"manual restore repairs automatic progress")
 var backups=Array(DirAccess.get_files_at(root_path)).filter(func(name):return name.contains(".unreadable-"))
 check(backups.size()==1 and FileAccess.get_file_as_string(root_path+backups[0])=="{","raw damaged copy retained")
