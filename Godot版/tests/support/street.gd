extends "res://tests/suite.gd"
## 每次走完整条实际路径，候时和对话期间不靠渲染帧数推进游戏时钟。
var town:
 get: return g.modules.town
var river:
 get: return g.modules.river
var land:
 get: return g.modules.land
var chat:
 get: return g.modules.neighbors
var q: Dictionary:
 get: return s.quay

func start_street():
 g.set_process(false)
 g.resume_field()
 s.flags.intro=true
 g.prepare()
 town.enter(0)
 g.cursor=Vector2.ZERO

func shot(name):
 town.fade=0
 await super.shot(name)

func walk():
 for i in range(650):
  if not land.path or g.screen!="field": break
  land.move(0.05,Vector2.ZERO)
  if g.screen!="field": break
  if town.room>=0: town.tick(0.05)
 land.camera_follow(1)
 town.fade=0
 check(not land.path,"finished path "+land.goal+" "+str(land.pos()))

func approach(id):
 check(town.sites.has(id),"site exists "+id+" in "+str(town.room))
 town.find(id)
 walk()

func talk(id,who=-1):
 approach(id)
 check(g.current=="neighbors" and (who<0 or chat.speaker==who),"conversation "+id+" speaker "+str(chat.speaker))

func load_back(n):
 var snap=q.duplicate(true)
 var pos=land.pos()
 var room=town.room
 check(g.store_slot(n),"save street "+str(room))
 g.s.quay=river.DEFAULTS.duplicate(true)
 check(g.restore_slot(n),"load street "+str(room))
 g.prepare()
 check(q==snap and room==town.room and pos.distance_to(land.pos())<0.01,"street state and position "+str(room))
