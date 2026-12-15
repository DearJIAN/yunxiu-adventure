extends "res://tests/suite.gd"
## Exercise the real battle entry routes. No image comparison, network or personal save required.
const TERRAIN=["arena_wild","arena_wild","arena_wild","arena_wild","arena_cave","arena_snow","arena_cave"]
var arena

func prepare_field(area):
 g.resume_field()
 s.area=area
 s.phase=7
 s.step=0
 s.level=12
 s.party=[0,1]
 s.lead=0
 s.pos=d.maps[area].start.duplicate()
 s.auto_battle=false
 s.speed=1
 s.clock=550
 x.story.room=-1
 g.prepare()
 g.rest()

func verify(expected,label):
 check(g.screen=="fight",label+" enters battle")
 check(arena.terrain_key()==expected,label+" eligible map")
 check(arena.shared_terrain==expected,label+" cached rendering key")
 if expected!="":
  check(g.picture(expected).get_size()==Vector2(1280,720),label+" imported size")

func special(key,params={},expected=""):
 prepare_field(5)
 g.begin(5,3,3,key,params)
 verify(expected,key+" "+str(params))

func run():
 g.set_process(false)
 arena=g.modules.arena
 var actual_maps={}
 for area in range(TERRAIN.size()):
  prepare_field(area)
  var foes=g.objects.filter(func(o):return o.type in [4,5,6,7])
  if not check(not foes.is_empty(),d.names[area]+" has encounters"): continue
  for foe in foes:
   g.resume_field()
   s.speed=1
   g.encounter(foe)
   verify(TERRAIN[area],d.names[area]+" "+foe.key)
   actual_maps[area]=arena.shared_terrain
   var before=g.forecast().map(func(u):return u.id)
   press(KEY_X)
   press(KEY_X)
   check(g.pace==4 and arena.shared_terrain==TERRAIN[area],"fast mode: "+foe.key)
   g.prefs[3]=1
   check(arena.terrain_key()==TERRAIN[area],"reduced motion: "+foe.key)
   g.prefs[3]=0
   check(before==g.forecast().map(func(u):return u.id),"order retained: "+foe.key)
 var stories=0
 for index in range(d.scenes9.size()):
  var scene=d.scenes9[index]
  if not scene.foe: continue
  stories+=1
  prepare_field(scene.area)
  s.step=index
  g.modules.drama.battle(0,scene.foe)
  var bamboo=scene.title=="逆生竹王"
  verify("" if bamboo else TERRAIN[scene.area],"story: "+scene.title)
  check(g.modules.strokes.bamboo()==bamboo,"dedicated bamboo: "+scene.title)
  if not bamboo:
   check(actual_maps.get(scene.area)==arena.shared_terrain,"shared across story and field: "+scene.title)
 check(stories>0 and actual_maps.size()==TERRAIN.size(),"story and field routes covered")
 prepare_field(3)
 s.phase=4
 g.modules.drama.battle(0,{"type":5,"n":1,"size":2})
 verify("arena_wild","prologue rescue")
 for key in ["mirror","trial","guide","spar","unrecognised"]:
  special(key)
 for overrides in [{"stage":"stage18"},{"stage":["stage",0,0,1280,720]},{"demo":true},{"rehearse":true},{"trial":true}]:
  special("plot",overrides)
 special("plot",{"stage":null},"arena_snow")
 g.laboratory=true
 special("plot")
 g.laboratory=false
 g.practicing=true
 special("plot")
 g.practicing=false
 special("plot",{},"arena_snow")
 print("TERRAIN maps=",actual_maps.size()," stories=",stories)
