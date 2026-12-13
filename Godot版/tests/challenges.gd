extends "res://tests/suite.gd"
## Fixed endgame build. Every combat resolves through the normal action clock.
## Boundary tests for losses, timing and reward thresholds live in each system's suite.
var battles=0

func fight_all():
 if not check(g.screen=="fight","encounter "+str(battles+1)): return false
 battles+=1
 g.auto=true
 for tick in range(6000):
  if g.screen!="fight": break
  g.tick_fight(0.25)
 return check(g.screen=="mode" and g.temporary.is_empty(),"return from battle "+str(battles))

func run():
 late()
 s.level=21
 s.party=[0,1,2]
 s.lead=0
 s.rank.fill(29)
 for h in range(4):
  s.schools[h]=range(16)
  s.veins[h].fill(5)
  s.known[h]=range(20)
  s.wear[h]=d.suits[17-h].ids.duplicate()
  for id in s.wear[h]:
   g.modules.craft.receive(id)
   s.up[str(id)]=15
   var piece=g.modules.craft.piece(id)
   piece.star=3
   piece.gem=0
   piece.roll=[[0,4],[2,24]]
 s.heart=range(12)
 x.union.bond.fill(100)
 g.rest()
 g.resume_field()
 press(KEY_R)
 var hall=g.modules.frost
 hall.start(false)
 if not fight_all(): return
 check(hall.heading=="冰河解封","dragon by actual turns")
 g.rest()
 g.resume_field()
 x.tides=d.initial.tides.duplicate(true)
 press(KEY_K)
 var hall13=g.modules.tides
 var bag=s.items.duplicate()
 for expert in [false,true]:
  for i in range(10):
   hall13.detail(i)
   hall13.begin(expert)
   if not fight_all(): return
   print("tides ",i," hard ",expert," ",hall13.result_text," turns ",hall13.count)
   check(hall13.won_last,"victory "+str(i))
   check(bag==s.items,"tides supplies "+str(i))
 check(not hall13.arc.marks.has(0) and not hall13.arc.expert.has(0),"twenty trials")
 g.resume_field()
 x.starlit=d.initial.starlit.duplicate(true)
 press(KEY_9)
 var v=g.modules.spire
 var saved_hp=s.hp.duplicate()
 for rank in range(3):
  v.start(rank,553)
  v.take(0)
  for i in range(9):
   var key=d.paths19[i][0]
   v.step(key)
   if g.screen=="fight":
    if not fight_all(): return
    check(saved_hp==s.hp and bag==s.items,"tower isolation")
   match v.view:
    "pick","dream": v.take(v.r.offered[0])
    "shop":
     v.buy("heal")
     v.advance()
   if i<8 and not check(v.r!=null and v.r.floor==i+1,"tower %d floor %d"%[rank,i]): return
  check(v.r==null and v.tower.wins[rank]==1,"tower rank "+str(rank))
  v.resume()
 print("battles resolved ",battles)
