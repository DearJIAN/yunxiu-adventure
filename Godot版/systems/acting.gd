extends "res://systems/page.gd"
## Time comes from the combat clock or travelled street distance. No gameplay timers.
var frames={}
const WALKERS={1:0,5:1,3:2,2:3}
var film

func _init(game):
 super(game)
 film=preload("res://systems/combo_film.gd").new(game)

func painted_combo() -> bool:
 return film.available()

func cinema_alpha() -> float:
 return film.cinema_alpha()

func pose(sheet,row,n,feet,h,shade=Color.WHITE):
 if not frames: frames=g.read_data("res://data/acting37.json")
 var box=frames[sheet][row][n]
 var src=Rect2(box[0],box[1],box[2],box[3])
 var scale=h/float(box[4])
 var pivot=Vector2(src.size.x*0.5,src.size.y-2)
 crop(sheet+"371",src,Rect2(feet-pivot*scale,src.size*scale),shade)

func reaction(v):
 var dt=g.clock-v.hurt
 if not v.hp: return clampi(int(dt*15),0,7)
 var rise=g.clock-v.get("rose_at",-10.0)
 if rise<0.48 and rise<dt: return clampi(7-int(rise*16.67),0,7)
 if dt<0.31: return [0,1,2,1,0][clampi(int(dt*16),0,4)]
 return -1

func partner(v):
 var f=g.fx
 return not v.foe and v.hp>0 and not f.is_empty() and not f.skip and f.skill.has("duo") and v.id in f.skill.party

func position(v,p):
 if not v.foe and not g.prefs[3] and painted_combo(): return film.position(v,p)
 if not partner(v) or g.prefs[3]: return p
 var t=g.fx.time-g.fx.hit
 var k=g.modules.arena.window(t,-0.58,0.53,0.32)
 var dest=[Vector2(440,420),Vector2(239,360),Vector2(241,520)][v.i]
 return p.lerp(dest,k)-Vector2(0,sin(PI*k)*29)

func together(v,p,h):
 if painted_combo():
  film.person(v,p,h)
  return
 var f=g.fx
 var t=f.time-f.hit
 var rank=f.skill.party.find(v.id)
 var phase=clampi(int((t+0.52-rank*0.024)*8.6),0,7)
 var strength=g.modules.arena.window(t,-0.58,0.53,0.32)
 pose("pair",v.id,phase,p,h)
 if strength<0.02 or g.prefs[3]: return
 var hand=p+Vector2(h*0.31,-h*0.53)
 var knot=Vector2(556,302)
 var tone=g.modules.arena.tint(v.el)
 var last=hand
 for i in range(1,22):
  var k=i/21.0
  var q=hand.lerp(knot,k)+Vector2(0,sin(k*PI)*(37 if rank%2 else -37))
  g.draw_line(last,q,Color(tone,strength*0.66),3,true)
  last=q
  if (i+int(t*40))%7==0: g.draw_circle(q,3,Color(WHITE,strength))

func beast_frame(v):
 var dt=g.clock-v.hurt
 if dt<0.3: return 6 if dt<0.14 else 7
 var f=g.fx
 if f and not f.skip and g.actor.id==v.id:
  var t=f.time-f.hit
  if t< -0.3: return 1
  if t< -0.16: return 2
  if t< -0.05: return 3
  if t<0.14: return 4
  if t<0.34: return 5
  return 0
 return 0 if g.prefs[3] else int(g.clock*1.65+v.i)%2

func walker(id,at,h,phase,flip):
 var frame=int(phase*8)%8
 g.draw_set_transform(at,0,Vector2(-1 if flip else 1,1))
 pose("folk",WALKERS[id],frame,Vector2.ZERO,h*0.96)
 g.draw_set_transform(Vector2.ZERO)
