extends "res://tests/suite.gd"

var q
func begin(h=0,party=[0,1,2]):
 s.party=party
 s.auto_battle=false
 s.speed=1
 g.rest()
 g.resume_field()
 g.begin(7,6,5,"spar",{"ambush":true})
 for v in g.allies:
  v.next=1 if v.id==h else 99
  v.turns=0
  v.hp=70
  v.cap=150
  v.mp=80
  v.status={"poison":1}
 g.next_actor()
 check(g.actor.id==h,"select actor "+str(h))

func exercise(m,h=0,party=[0,1,2]):
 begin(h,party)
 var partner=g.allies[1] if g.actor.i==0 else g.allies[0]
 if m.target=="dead": partner.hp=0
 if m.has("itemId"): s.items[m.itemId]=2
 var aim=g.mobs[0]
 if m.target in ["other","friend","dead","revive","team"]: aim=partner
 if m.target=="self": aim=g.actor
 if not check(q.cast(m,aim),"use "+m.name+" "+q.blocked(m)): return
 var mp=g.actor.mp
 for i in range(m.hits): q.impact(g.fx)
 q.after_art(g.actor,g.fx)
 if m.power: check(g.score.damage>0,m.name+" hits")
 if m.target=="dead": check(partner.hp>0,m.name+" revives")
 if m.has("art22"): check(g.actor.rest==2,m.name+" rest")
 if m.has("itemId"): check(s.items[m.itemId]==1,m.name+" charge")
 if m.has("duo"): check(m.duo in g.score.used and q.blocked(m)!="",m.name+" link")
 if m.has("season14"): check(q.blocked(m)=="已施展",m.name+" unique")
 if m.cost>0: check(mp==80-m.cost,m.name+" uses MP")

func run():
 late()
 s.level=10
 x.union.bond.fill(20)
 q=g.modules.clash
 for h in range(4):
  var party=[h,(h+1)%4,(h+2)%4]
  for m in d.books[h]+d.scrolls9[h]+d.skills14[h]+d.heart22.slice(h*3,h*3+3):
   if not m.has("passive"): exercise(m,h,party)
 for m in d.artsList4+d.battleItems:
  if m!=null: exercise(m)
 for i in range(7):
  var party=d.joint10[i].party.duplicate()
  if party.size()<3:
   for h in range(4):
    if h not in party:
     party.append(h)
     break
  exercise(d.joint10[i],party[0],party)
 for i in range(6):
  begin()
  var v=g.mobs[0]
  for k in range(2):
   var m=d.normal.duplicate()
   m.el=d.chains10[i][k]
   if m.el==5:
    m.el=2
    m.bad="ice"
   q.chain(v,m)
  check(g.score.links==1 and g.score.chains[0]==i and v.mark<0,"chain "+str(i))
 begin()
 var result=g.forecast().map(func(v):return v.id)
 for i in range(500): g.tick_fight(0.1)
 check(result==g.forecast().map(func(v):return v.id) and g.score.moves==0,"idle clocks")
 var body=g.allies[0]
 body.status.seal=2
 check(q.blocked(d.books[0][0])=="被封印","seal")
 q.cast(d.guard)
 g.tick_fight(0.9)
 check(body.block and body.mp==98,"guard")
 begin()
 s.wear[0][0]=156
 q.cast(d.battleItems[22],g.actor)
 g.tick_fight(0.7)
 check(g.actor.status.get("spdUp",0)==2,"wine accelerates")
 for i in range(6):
  begin()
  x.house.follows=i
  g.score.pet=2
  q.assist(g.actor)
  check(g.pet_time==g.clock,"pet "+str(i))
 begin()
 var before=s.items.duplicate()
 g.retreat(true)
 check(g.current=="outcome" and s.items==before and s.hp[0]==g.stats(0)[2],"defeat")
 await shot("retreat")
 g.resume_field()
 g.open_mode("forge")
 var dust=s.dust
 g.modules.forge.mirror()
 g.victory()
 check(g.current=="forge" and s.items==before and s.dust>dust,"mirror rewards")
