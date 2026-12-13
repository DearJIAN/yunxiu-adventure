extends "res://tests/support/street.gd"

func run():
 start_street()
 town.enter(13)
 approach("mount30")
 if not check(town.room==14,"from shrine"): return
 s.items[34]=1
 g.consume(34)
 check(s.items[34]==0 and g.item_block(34)=="已照亮","lantern")
 await shot("30_bamboo")
 talk("leaf30")
 press(KEY_ESCAPE)
 check(not town.sites.has("leaf30"),"picked")
 talk("pool30")
 press(KEY_ESCAPE)
 talk("man30")
 press(KEY_ESCAPE)
 talk("view30")
 press(KEY_ESCAPE)
 load_back(1)
 check(g.item_block(34)=="已照亮","light persists")
 approach("up30")
 if not check(town.room==15,"shrine"): return
 talk("wall30")
 press(KEY_ESCAPE)
 talk("roof30")
 await shot("30_roof")
 press(KEY_ESCAPE)
 await shot("30_shrine")
 talk("guard30")
 press(KEY_2)
 approach("up30")
 if not check(town.room==16,"cave"): return
 s.hp[0]=1
 talk("spring30")
 press(KEY_ESCAPE)
 check(s.hp[0]>1,"spring")
 talk("box30")
 press(KEY_ESCAPE)
 load_back(2)
 check(not town.sites.has("box30"),"empty chest")
 talk("fire30")
 press(KEY_ESCAPE)
 await shot("30_cave")
 talk("chief30")
 press(KEY_2)
 approach("out30")
 if not check(town.room==9 and town.sites.has("return30"),"shortcut unlocked"): return
 load_back(3)
 approach("return30")
 talk("chief30")
 press(KEY_1)
 if not check(g.screen=="fight","optional boss"): return
 await shot("30_boss")
 if not g.auto: press(KEY_A)
 for tick in range(7500):
  if g.screen!="fight": break
  g.tick_fight(0.10)
 print("battle ",g.screen," ",g.current," ",s.hp)
 if not check(g.screen!="fight" and s.done.has("chief30"),"beat boss in battle"): return
 check(s.done.has("chief30") and not s.done.has("guard30"),"independent encounters")
 g.resume_field()
 town.populate()
 check(not town.sites.has("chief30"),"boss stays gone")
 approach("down30")
 talk("guard30")
 press(KEY_1)
 if not g.auto: press(KEY_A)
 for tick in range(7500):
  if g.screen!="fight": break
  g.tick_fight(0.1)
 if not check(s.done.has("guard30"),"shrine battle"): return
 g.resume_field()
 town.populate()
 talk("guard30")
 check(chat.line.contains("灯座"),"old lamp")
 press(KEY_ESCAPE)
 approach("down30")
 approach("down30")
 check(town.room==13,"walk home")
 approach("mount30")
 s.items[24]=1
 g.consume(24)
 check(town.room==9 and s.items[24]==0,"escape")
 print(d.bagItems[24].name," / ",d.bagItems[34].name," / ",d.bagItems[12].name)
