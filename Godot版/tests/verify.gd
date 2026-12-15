extends "res://tests/suite.gd"
## Resolve every dialogue, choose the first answer, and let the party win
## every required battle through actual turns. Navigation has its own suites.
func run():
 check(d.gear.size()==160 and d.bagItems.size()==40 and d.scenes9.size()==35,"29.0 tables")
 var drama=g.modules.drama
 var land=g.modules.land
 g.resume_field()
 for area in range(7):
  g.visit(area)
  g.prepare()
  check(g.walkable(g.pos()),"entry "+str(area))
  for q in d.scenes9:
   if q.area==area:
    var dest=g.xy(q.pos)
    check(land.route(g.pos(),dest).size()>0 and dest.distance_to(land.confine(dest))<110,q.title)
 g.visit(0)
 s.phase=7
 g.recruit()
 for area in range(3,7):
  for o in d.maps[area].things:
   if o.type in [13,15]: s.done["%d:%d"%[area,o.id]]=true
 for i in range(35):
  g.rest()
  var q=d.scenes9[i]
  s.level=max(s.level,q.foe.n if q.foe else 1)
  g.track()
  if q.area>=0:
   for frame in range(1500):
    if not land.path: break
    land.move(0.05,Vector2.ZERO)
  if not check(g.screen=="dialogue","到达 "+q.title): return
  press(KEY_X)
  if drama.complete: press(KEY_ENTER)
  # 第一幕约好暗号，竹王战后还要听完搭救的回声。沿用正常对白输入，不直接写进度。
  if i==0:
   if not check(g.modules.echoes.active,"promise after the first scene"): return
   press(KEY_X)
   if drama.complete: press(KEY_ENTER)
   check(s.done.has("whistle32"),"kept the first promise")
  if g.screen=="mode" and drama.other=="pattern":
   for bit in q.puzzle: drama.seal(bit)
  if g.screen=="fight":
   g.auto=true
   for turn in range(1500):
    if g.screen!="fight": break
    g.tick_fight(0.25)
   if g.screen=="mode" and g.current=="outcome": g.modules.outcome.back()
  if i==3:
   if not check(g.modules.echoes.active,"rescue after the bamboo battle"): return
   press(KEY_X)
   if drama.complete: press(KEY_ENTER)
   check(s.done.has("crossed32"),"rescue completed by dialogue")
  if not check(s.step==i+1,"剧情 "+str(i)+" "+q.title): return
  if g.screen=="mode" and g.current=="drama" and drama.other=="join": drama.joined()
 check(g.party_size()==4 and x.tides.ends.has(0),"four heroes & first ending")
 x.story.friend=true
 x.story.child=true
 x.story.night=true
 check(drama.secret(),"three side quests and bond")
 for ending in [1,2,3]:
  s.step=34
  if ending==3:
   x.tides.cycle=2
   x.tides.birds=range(7)
   x.tides.marks.fill(1)
  drama.perform()
  press(KEY_X)
  if not check(drama.complete and drama.options.size()>ending,"available ending "+str(ending)): return
  drama.answer(ending)
  if ending==3: press(KEY_X)
  check(x.chronicle.ending==ending,"ending "+str(ending))
 check(x.tides.ends.size()==4,"four endings")
 check(g.store_slot(2) and g.restore_slot(2) and x.tides.ends.size()==4,"reopened endings")
 for n in range(3):
  g.open_mode("journal",n)
  await shot(["bestiary","catalog","awards"][n])
 s.fights=max(1,s.fights)
 var funds=s.dust
 g.modules.journal.claim(0)
 g.modules.journal.claim(0)
 check(s.dust==funds+20,"achievement claimed once")
