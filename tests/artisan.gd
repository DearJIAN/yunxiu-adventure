extends "res://tests/suite.gd"
func run():
 var forge=g.modules.forge
 var craft=g.modules.craft
 s.flags.intro=true
 g.start_trip()
 await RenderingServer.frame_post_draw
 s.phase=7
 s.step=30
 s.party=[0,1,2]
 g.open_mode("forge")
 await shot("forge")
 s.dust=50000
 s.cash=50000
 s.picked=20
 s.fights=20
 s.made=20
 s.brew=20
 for i in range(d.gear.size()):
  if not i in s.owned: g.obtain(i)
  check(i in s.owned,"obtain "+str(i))
  forge.enter(i)
  var predicted=g.stats(0,forge.next_ids())
  g.equipped(i)
  check(s.wear[0][d.gear[i][1]]==i and predicted==g.stats(0),"stats "+str(i))
  check(not craft.saleable(i),"protected "+str(i))
  forge.set_pane("detail")
  if i in [0,4,14,56,79,134,152,154,159]: await process_frame
 craft.equip_suit(0,10)
 var id=d.suits[10].ids[0]
 forge.enter(id)
 await shot("artisan")
 forge.set_pane("detail")
 await shot("gear_detail")
 var before=g.stats(0)[0]
 x.house.gems[0]=2
 for i in range(2):
  check(craft.work(d.suits[10].ids[i],"inlay",0),"inlay")
 check(g.stats(0)[0]==before+12,"gem resonance")
 s.hp[0]-=11
 for j in range(16): craft.temper(id)
 check(s.up[str(id)]==15 and s.hp[0]==g.stats(0)[2]-11,"tempering loss")
 x.union.horn=1
 x.union.scale=3
 for j in range(3): check(craft.work(id,"awaken"),"awaken")
 check(not craft.work(id,"awaken") and x.union.horn==0 and x.union.scale==0,"awakening cost")
 forge.set_pane("gem")
 await shot("gem")
 var previous=craft.piece(id).roll.duplicate(true)
 forge.work("wash")
 check(forge.pane=="wash" and craft.piece(id).roll==previous,"wash choice")
 forge.work("replace")
 check(forge.pane=="gem" and craft.preview_for<0,"replace")
 check(not craft.saleable(154) and not craft.saleable(0),"story gift and starter locked")
 check(craft.saleable(3),"spare")
 x.house.gems[2]=1
 craft.work(3,"inlay",2)
 craft.sell(3)
 check(3 not in s.owned and 3 in s.collection and x.house.gems[2]==1,"sale refund")
 var batch=craft.spare()
 var dust=craft.returns(batch)
 var prior=s.dust
 craft.recycle(batch)
 check(s.dust==prior+dust and craft.spare().is_empty(),"dismantle")
 var stats=g.stats(0)
 check(g.store_slot(2) and g.restore_slot(2) and stats==g.stats(0),"craft persistence")
