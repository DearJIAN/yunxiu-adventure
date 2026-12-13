extends "res://tests/support/street.gd"
## 不靠等候页跨越日界与打烊时刻，在任务交叠时走向店主。
func run():
 start_street()
 town.enter(7)
 town.find("parcel")
 var before=land.pos()
 land.move(0.0,Vector2.ZERO)
 check(land.goal=="parcel" and not land.path.is_empty(),"zero delta keeps the trip")
 land.move(0.0002,Vector2.ZERO)
 check(land.goal=="parcel" and land.pos()!=before,"short frame advances below 0.05 units")
 walk()
 check(g.current=="neighbors" and chat.speaker==4,"reach apothecary despite short frames")
 press(KEY_ESCAPE)
 town.enter(0)
 for place in river.OPEN:
  var a=river.OPEN[place][0]
  var b=river.OPEN[place][1]
  for m in [a-1,a,b-1,b]:
   s.clock=m
   check(river.trading(place)==(m>=a and m<b),"door "+str(place)+" at "+str(m))
 for time in [[299,3],[300,0],[539,0],[540,1],[989,1],[990,2],[1139,2],[1140,3],[1439,3]]:
  check(river.period_at(time[0])==time[1],"meal time "+str(time))
 s.clock=539.99
 town.populate()
 town.find("food")
 land.tick(0.05)
 check(not land.path and g.screen=="field" and not town.sites.has("food"),"morning vendor has gone")
 check(s.items[36]==0 and s.cash==180,"no charge in transit")
 s.clock=1079.99
 town.enter(9)
 town.find("door10")
 land.tick(0.05)
 walk()
 check(town.room==9 and g.current=="neighbors" and chat.closed_id==10,"closing while walking to pawn")
 press(KEY_ESCAPE)
 s.clock=1079
 town.enter(10)
 s.clock=1080
 talk("pawn")
 check(chat.closed_id==10 and q.bell==0,"inside during closing time")
 press(KEY_ESCAPE)
 approach("back")
 check(town.room==9,"still allowed out")
 s.clock=1439.99
 land.tick(0.05)
 check(river.day==1 and s.clock<1 and river.period==3,"natural midnight")
 load_back(2)
 check(town.sites.has("float") and town.sites.has("boat"),"night survives reload")
 var rain=land.next_rain()
 press(KEY_TAB)
 press(KEY_5)
 check(g.screen=="field" and river.wet and s.clock==rain%1440,"keyboard forecast")
 # 每个时段的关键地点都能从街入口走到，关门也能找到等候点。
 for day in range(2):
  x.story.day=day
  for minute in [390,540,720,1050,1230]:
   s.clock=minute
   for room in [0,9]:
    town.enter(room)
    var broken=[]
    for place in town.sites.values():
     var p=town.project(place.at)
     if p.distance_to(place.at)>79 or town.route(land.pos(),p).is_empty(): broken.append(place.id)
    check(not broken,"reachability day "+str(day)+" "+str(minute)+" street "+str(room)+" "+str(broken))
 # 药香识字与五色同灯优先于支线。交付物仍能从铺内独立入口探看。
 s.clock=720
 s.phase=7
 q.search=2
 q.bell=2
 q.pledge=2
 for row in [[6,7,6,"parcel",4],[25,5,4,"oldbell",2]]:
  s.step=row[0]
  town.enter(row[1])
  approach("npc"+str(row[2]))
  check(g.screen=="dialogue" and g.modules.drama.who==row[2],"story first "+str(row[0]))
  check(q.search==2 and q.bell==2,"story does not take side items")
  g.resume_field()
  talk(row[3],row[4])
  press(KEY_ESCAPE)
  s.step+=1
  talk("npc"+str(row[2]),row[4])
  press(KEY_ESCAPE)
 check(q.search==2 and q.bell==2,"leave conversations without turning in a keepsake")
