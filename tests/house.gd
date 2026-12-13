extends "res://tests/suite.gd"

func run():
 late()
 g.visit(0)
 g.prepare()
 s.flags.peace=true
 var a=g.modules.house
 var h=x.house
 var land=g.modules.land
 h.focus=2
 h.slots.fill(-1)
 h.visitors=[]
 h.letters={}
 h.pots.fill(0)
 h.follows=-1
 for p in h.pets:
  p.caught=false
  p.form=0
  p.xp=0
 await process_frame
 await RenderingServer.frame_post_draw
 press(KEY_F)
 check(g.current=="house","F enters")
 await shot("house")
 s.cash=1600
 for i in range(3):
  a.pick_seat(i)
  a.decorate(i)
  a.plant(i)
 a.water()
 a.water()
 var n=s.leaf
 for i in range(3): a.plant(i)
 check(s.leaf==n+12 and h.focus==0,"grown with pine")
 a.pick_seat(0)
 a.decorate(3)
 a.brew(0)
 check(s.leaf==n+11,"furniture discount")
 a.pick_seat(2)
 a.decorate(1)
 check(h.slots==[3,-1,1],"prop moves, no copies")
 h.focus=6
 var start=s.cult[2]
 a.rest(2)
 check(s.cult[2]==start+50,"quiet meditation")
 a.decorate(0)
 a.set_page(4)
 await shot("furniture")
 s.step=35
 var dust=s.dust
 for i in range(4):
  h.focus=5
  a.invite(i)
  a.tea(i)
  check(a.page==7,"visitor")
  for j in range(4):
   a.read(j)
   var xp=s.cult[i]
   a.write(j%2)
   a.write(1-j%2)
   check(h.letters[str(i*4+j)]==j%2 and s.cult[i]==xp+25,"tea %d.%d"%[i,j])
   if i==1 and j==3: await shot("tea")
   a.back()
  a.invite(i)
 check(s.dust==dust+200,"all letters")
 s.dust=1500
 s.items[0]=120
 s.ore=90
 for area in range(7):
  for o in d.maps[area].things:
   if o.type in [9,13,15]: s.done["%d:%d"%[area,o.id]]=true
 for i in range(6):
  a.see_pet(i)
  a.track()
  for frame in range(2000):
   if not land.path: break
   land.move(0.025,Vector2.ZERO)
  if not check(g.current=="house" and a.page==10,"lair "+str(i)): return
  var pill=s.items[0]
  a.tame(1-d.familiars[i][7])
  check(s.items[0]==pill,"retry")
  if i==0: await shot("meeting")
  a.tame(d.familiars[i][7])
  check(h.follows==i and h.pets[i].caught,"befriend "+str(i))
  for j in range(12): a.feed()
  a.evolve()
  a.evolve()
  check(h.pets[i].form==2,"final form")
 await shot("pets")
 var found=h.finds
 a.walk(700)
 check(h.finds==found+1,"treasure")
 a.invite(1)
 a.invite(2)
 a.set_page(0)
 await shot("cottage")
 g.resume_field()
 await shot("pet_tail")
 check(g.store_slot(3) and g.restore_slot(3) and x.house.letters.size()==16 and x.house.follows==5,"reopen cottage")
