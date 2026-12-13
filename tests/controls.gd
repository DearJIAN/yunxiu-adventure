extends "res://tests/suite.gd"
## Field shortcuts, hierarchical navigation, party targeting and original 28.0 tools.
func run():
 s.flags.intro=true
 s.phase=5
 g.recruit()
 g.start_trip()
 await process_frame
 await RenderingServer.frame_post_draw
 var cloud=g.modules.cloud
 var land=g.modules.land
 press(KEY_B)
 check(g.screen=="album" and g.page==2 and g.direct_book,"field B")
 g.modules.craft.receive(6)
 g.equipped(6)
 press(KEY_ESCAPE)
 check(g.screen=="field","direct return")
 press(KEY_ESCAPE)
 press(KEY_Q)
 check(g.page==0 and s.lead==1 and s.party==[1,0],"team Q changes lead")
 g.turn_page(2)
 press(KEY_Q)
 check(g.hero==0 and s.lead==1 and g.options()[g.row]==6,"inspect teammate, equipped row")
 press(KEY_RIGHT)
 check(g.options()[g.row]==s.wear[0][1],"equipped armour")
 press(KEY_LEFT)
 g.toggle_catalog()
 check(g.options()[g.row]==6,"catalogue preserves worn item")
 cloud.details(6)
 check(g.screen=="album" and g.toast.contains("领队"),"forge targets leader")
 press(KEY_ESCAPE)
 check(g.page==0 and g.screen=="album","nested return to team")
 g.turn_page(1)
 press(KEY_DOWN)
 g.turn_page(3)
 press(KEY_Q)
 g.turn_page(1)
 check(g.row==1 and g.hero==0,"remember selected medicine across pages")
 var hp=s.hp.duplicate()
 s.hp[1]-=20
 s.hp[0]-=20
 press(KEY_ENTER)
 check(s.hp[1]==hp[1] and s.hp[0]==hp[0]-20,"medicine targets real leader")
 press(KEY_ESCAPE)
 press(KEY_ESCAPE)
 check(g.screen=="field","return to world")
 for id in [24,25,26,34]: s.items[id]=2
 var at=g.pos()
 g.consume(24)
 check(s.items[24]==2 and g.toast=="已在入口","crane at entrance")
 s.pos=[at.x,at.y+49]
 s.hp[1]-=12
 g.consume(24)
 check(s.items[24]==1 and g.pos()==at and s.hp[1]==hp[1]-12,"return without free healing")
 g.consume(25)
 check(s.items[25]==2,"nothing to regrow")
 var herb=g.objects.filter(func(o):return o.type==19)[0]
 var ore=g.objects.filter(func(o):return o.type==20)[0]
 for o in [herb,ore]:
  x.life.timers[o.index]=s.time+60
  s.done[o.key]=s.time+60
 g.consume(25)
 check(s.items[25]==1 and land.available(herb) and not land.available(ore),"basket only regrows herbs")
 g.consume(26)
 g.consume(26)
 check(s.incense==45 and s.items[26]==1,"incense cannot be wasted")
 x.world[0].seen=[]
 x.story.room=0
 g.consume(34)
 check(s.items[34]==2 and g.toast=="野外使用","lamp disabled indoors")
 x.story.room=-1
 g.consume(34)
 var count=x.world[0].seen.size()
 check(count>0 and s.items[34]==1,"lamp reveals road")
 g.consume(34)
 check(g.toast=="附近已探明" and s.items[34]==1 and x.world[0].seen.size()==count,"no duplicate reveal")
 for id in range(16): g.note_item(id)
 check(s.recent.size()==12 and s.recent[0]==15,"recent length")
 g.open_page(4)
 cloud.catalogue()
 check(g.page==2 and g.browse,"crafting opens catalogue")
 g.cat=0
 g.select_equipment(152)
 check(g.current=="shop" and g.modules.shop.index==5 and 152 not in s.owned,"seek loose gear")
 press(KEY_ESCAPE)
 press(KEY_ESCAPE)
 press(KEY_ESCAPE)
 press(KEY_F2)
 if not check(g.laboratory,"laboratory"): return
 var cash=s.dust
 g.hero=1
 s.level=20
 g.learn(0)
 check(0 in s.known[1] and s.dust==cash,"lab spell learning")
 g.modules.lab.finish_lab()
 check(not 0 in s.known[1],"no leakage")
