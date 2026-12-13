extends "res://tests/suite.gd"
func arrive(v):
 for frame in range(900):
  if not v.route: break
  v.move(0.08,Vector2.ZERO)

func run():
 late()
 x.seaway=d.initial.seaway.duplicate(true)
 s.level=7
 s.party=[0,1,2]
 g.rest()
 g.resume_field()
 press(KEY_V)
 check(g.current=="sail","V")
 await shot("sea")
 var v=g.modules.sail
 for a in d.bays16:
  for b in d.bays16+d.bottles16:
   var last=g.xy(a.p)
   var end=g.xy(b.get("p",b))
   var path=v.lane(last,end)
   check(not path.is_empty(),"route %s to %s"%[a.name,str(end)])
   for p in path:
    check(v.passage(last,p),"island collision")
    last=p
 press(KEY_M)
 await shot("chart")
 press(KEY_ESCAPE)
 press(KEY_B)
 await shot("yard")
 v.back()
 for i in range(19):
  v.follow()
  arrive(v)
  if not check(v.view=="port","dock "+str(i)): return
  if i==0: await shot("harbor")
  v.beat()
  if g.screen=="fight":
   if i==15: await shot("whale")
   g.auto=true
   for turn in range(2300):
    if g.screen!="fight": break
    g.tick_fight(0.29)
   check(g.screen=="mode","sea trial")
  elif v.view=="lock":
   if i==2: await shot("wheel")
   var old=v.mask
   v.hint_one()
   check(v.hint>=0,"one hint")
   v.tap(v.hint)
   v.undo()
   check(v.mask==old,"undo")
   v.assist()
  else:
   if i==1: await shot("sail_story")
   v.advance(true)
   if v.asking(): v.answer(i%2)
   v.advance()
  if not check(v.sea.phase==i+1,"episode %d"%i): return
 await shot("whale_end")
 check(v.sea.best==3 and v.sea.fans.size()==3 and v.sea.decisions==[1,0,0],"whale decisions")
 var coins=v.sea.coins
 v.beat(3)
 v.advance(true)
 v.answer(0)
 v.advance()
 check(v.sea.decisions==[1,0,0] and v.sea.coins==coins,"replay")
 await shot("sail_log")
 for i in range(6):
  v.to_port(i)
  arrive(v)
  v.go("market")
  if i: v.trade(false,i-1)
  v.trade(true,2)
  if i==3: await shot("port_market")
  v.go("mail")
  if i==4: await shot("letters")
  v.send()
  v.send()
  check(v.sea.cargo[i]==1,"mail once")
 check(v.sea.profit>0 and v.sea.marks.size()==6,"profit and post")
 for i in range(12):
  v.locate()
  arrive(v)
  check(v.view=="find","find bottle")
  if i==5: await shot("bottle")
 check(v.sea.found.size()==12,"all bottles")
 v.go("yard")
 v.hull(2)
 check(v.sea.level==0,"skip")
 v.hull(1)
 v.hull(2)
 check(v.sea.level==2 and v.sea.ship==2,"ship")
 v.back()
 v.back()
 check(g.screen=="field","leave ocean")
