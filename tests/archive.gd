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
 check(s.step==35 and s.phase==7 and g.party_size()==4,"old completed")
 check(x.theatre.plays[3].ends==3 and x.chronicle.ending==3,"endings")
 check(x.wildbook.best[0].score==93 and x.tides.birds.size()==7,"photo & letters")
 check(s.items[0]==148 and s.items.size()==36,"legacy medicine")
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
 records.enter(2)
 await shot("settings")
 records.enter(0)
 await shot("rollback")
 records.load_copy(0)
 records.load_copy(0)
 check(s.cash==last+5 and g.restore_slot(0) and s.cash==last+5,"persistent undo")
 check(not records.write_json(root_path+"absent/target.json",{}),"write failure")
