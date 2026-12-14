extends "res://systems/page.gd"
## Visual timing only. Navigation and damage always use the original clocks.
var frames={}
var facing=-1
var next_step=0.0
const PEOPLE=[0,4,6,7,8,9,10,11,12,13,14,15]
const TRAVEL=[
 [Vector2(25,-5),Vector2(52,0),Vector2(-6,0),Vector2(33,-18),Vector2(14,-31),Vector2(29,-40)],
 [Vector2(10,-5),Vector2(-6,-9),Vector2(0,-22),Vector2(13,0),Vector2(17,-12),Vector2(8,-32)],
 [Vector2(18,0),Vector2(26,-7),Vector2(0,-18),Vector2(-6,-26),Vector2(12,4),Vector2(6,-39)],
 [Vector2(43,-6),Vector2(-10,0),Vector2(12,-22),Vector2(23,0),Vector2(-7,-8),Vector2(35,-34)]]

func pose(key,row,n,feet,height,tint=Color.WHITE):
 if not frames: frames=g.read_data("res://data/direction372.json")
 var r=frames[key][row][n]
 var src=Rect2(r[0],r[1],r[2],r[3])
 var size=src.size*(float(height)/r[4])
 crop(key+"372",src,Rect2(feet-Vector2(size.x*0.5,size.y),size),tint)

func turn(goal):
 if facing<0 or g.prefs[3]: facing=goal
 if facing!=goal and elapsed>=next_step:
  facing=posmod(facing+(1 if posmod(goal-facing,8)<=4 else -1),8)
  next_step=elapsed+0.037
 return facing

func idle(h,row,side,tint):
 var blink=not g.prefs[3] and fposmod(elapsed+h*0.83,3.75)<0.125
 var frame=(1 if blink else 0) if row==0 else row+1
 var sway=0 if g.prefs[3] else sin(elapsed*2.3+h)*side*0.009
 pose("rest",h,frame,Vector2(sway,0),side*0.89,tint)

func resident(id,at,h,walking,flip):
 var i=PEOPLE.find(id)
 var beat=fposmod(elapsed+id*0.79,4.8)
 var n=0
 if not g.prefs[3]:
  if walking: n=int(elapsed*8)%4
  elif beat<0.2: n=1
  elif beat<0.68: n=2
  elif beat<0.88: n=1
  elif beat>3.8: n=3
 g.draw_set_transform(at,0,Vector2(-1 if flip else 1,1))
 pose("life"+str(i>>2),i%4,n,Vector2.ZERO,h*0.91)
 g.draw_set_transform(Vector2.ZERO)

func technique(v,p,size,alpha):
 return g.modules.action.actor(v.id,g.fx.skill,g.fx.time-g.fx.hit,p,size*0.93,alpha)
