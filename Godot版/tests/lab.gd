extends "res://tests/suite.gd"

func run():
 g.resume_field()
 s.flags.intro=true
 g.prepare()
 await process_frame
 await RenderingServer.frame_post_draw
 var lab=g.modules.lab
 var code=0
 var name_text=d.gear[code][0]
 var normal=g.save_root
 var cash=s.cash
 var gear=s.wear.duplicate(true)
 g.store_slot(1)
 press(KEY_F2)
 check(g.laboratory and g.current=="lab" and g.save_root!=normal,"F2 isolated")
 var normal_data=FileAccess.get_file_as_bytes(normal+"0.json")
 await shot("lab")
 click(187,293)
 check(is_instance_valid(lab.editor),"number editor")
 if is_instance_valid(lab.editor):
  lab.editor.text="31"
  press(KEY_ENTER)
 lab.fields.xp=1300
 lab.fields.cash=37088
 lab.fields.rank=6
 lab.apply_people()
 check(s.level==31 and s.xp==794 and s.cash==37088 and s.rank[0]==18,"apply character and cap XP")
 check(records.slot(1)==null,"normal manual hidden")
 press(KEY_2)
 await shot("lab_gear")
 click(186,285)
 if is_instance_valid(lab.editor):
  lab.editor.text="烟雨归来"
  press(KEY_ENTER)
 lab.draft.up=11
 lab.draft.value=281
 lab.draft.fx=[[0,31],[5,3],[7,4]]
 lab.store_gear(true)
 check(d.gear[code][0]=="烟雨归来" and g.stats(0)[0]>500 and s.up["0"]==11,"rename equip")
 lab.select(2)
 lab.add_foe()
 lab.add_foe()
 lab.add_foe()
 x.workshop.lineup[3].stats=[123,7,19,110]
 lab.place_foe()
 check(g.objects.any(func(o):return o.has("lab")),"placed")
 await shot("lab_arena")
 var before=s.items.duplicate()
 lab.encounter()
 check(g.mobs.size()==5 and g.mobs[3].max==123 and g.mobs[3].def==19,"trial lineup")
 s.items[0]=0
 g.auto=true
 for i in range(6000):
  if g.screen!="fight": break
  g.tick_fight(0.25)
 check(g.current=="lab" and g.screen=="mode" and s.items==before,"end trial")
 if g.screen=="fight": g.finish_trial(false)
 lab.select(4)
 x.workshop.nav=true
 x.workshop.triggers=true
 x.workshop.monitor=true
 x.workshop.collide=true
 lab.fields.sky=3
 lab.set_time()
 await shot("lab_view")
 lab.back()
 check(g.screen=="field" and g.modules.land.weather()==3,"weather")
 await shot("diagnostic")
 var o=g.objects.filter(func(obj):return obj.has("lab"))
 if o:
  g.near=o[0]
  g.interact(true)
  check(g.screen=="fight" and g.mobs.size()==1,"test field monster")
  g.finish_trial(false)
 press(KEY_F2)
 lab.clear_foes()
 lab.select(5)
 await shot("library")
 lab.all_gear()
 lab.best()
 check(s.owned.size()==160 and s.wear[s.lead]==d.suits[17].ids,"library")
 g.close_book()
 press(KEY_F2)
 lab.select(3)
 await shot("lab_tasks")
 lab.fields.area=2
 lab.jump_area(true)
 check(g.count_done(1,9)==2 and s.area==2,"chapter teleport")
 press(KEY_F2)
 lab.fields.story=3
 lab.jump_story()
 check(s.phase==3 and s.leaf>=2 and x.story.room==1,"cloud bridge story")
 g.modules.town.enter(-1)
 g.resume_field()
 g.prepare()
 for i in range(11):
  g.resume_field()
  g.open_mode("lab")
  lab.select(3)
  lab.feature(i)
  await process_frame
  await RenderingServer.frame_post_draw
  check(g.laboratory and g.current==["fish","case","spire","feast","manuals","tides","tides","seasons","","sail","sail"][i],"feature "+str(i))
 g.resume_field()
 g.open_mode("lab")
 g.store_slot(1)
 check(records.slot(1)!=null,"test hand scroll")
 var pack=g.read_data(records.export_pack(true))
 lab.finish_lab()
 check(not g.laboratory and g.save_root==normal and s.cash==cash and s.wear==gear,"restored normal")
 check(d.gear[code][0]==name_text and s.level==1 and s.up=={},"template restored")
 check(FileAccess.get_file_as_bytes(normal+"0.json")==normal_data,"normal disk unchanged")
 check(records.read_pack(pack).is_empty(),"test pack rejected in normal")
 press(KEY_F2)
 check(g.laboratory and d.gear[code][0]=="烟雨归来" and s.cash==37088,"reloaded independent test")
 lab.factory()
 check(d.gear[0][0]==name_text,"factory")
 lab.finish_lab()
