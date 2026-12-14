extends "res://systems/page.gd"
## Presentation only. Use combat time, no random draws or timers in the turn queue.
var ui:
 get: return g.modules.arena

func bamboo():
 return not g.mobs.is_empty() and g.mobs[0].trait=="逆生竹王"

func grove():
 var boss=g.mobs[0]
 var late=boss.hp*2<=boss.max
 var t=g.clock if not g.prefs[3] else 0.0
 if late: g.draw_rect(VIEW,Color("37204645"))
 var c=Color("ffd083" if late else "c5ffc8")
 for i in range(27):
  var k=fposmod(i*0.47+t*(0.12 if late else 0.06),1)
  var pt=Vector2(fposmod(i*311+sin(t+i)*44+k*172,1280),110+438*(1-k if late else k))
  var dir=Vector2.from_angle(i+t*1.5)
  var r=4+i%5
  g.draw_colored_polygon(PackedVector2Array([pt-dir*r,pt+dir.orthogonal()*2,pt+dir*r,pt-dir.orthogonal()*1.5]),Color(c,sin(PI*k)*0.84))
 if not late or not boss.hp: return
 var base=ui.point(boss)
 for j in range(7):
  var v=Vector2.from_angle(PI*(1.08+0.84*j/6))
  var root=base+v*53
  for i in range(4):
   var tip=root+v*(49+8*cos(t*2+j))
   g.draw_line(root,tip,Color("203032ba"),10-i,true)
   g.draw_line(root,tip,Color(c,0.67),2,true)
   g.draw_line(tip-v.orthogonal()*6,tip+v.orthogonal()*6,c,2,true)
   root=tip+v*3

func swing(p,size,id,when):
 if g.prefs[3]: return
 var strength=ui.window(when,-0.14,0.25,0.11)
 if strength<=0: return
 var pivot=p-Vector2(0,size*0.47)
 var angle=lerpf(-1.4,1.2,smoothstep(-0.15,0.19,when))
 var hue=Color(["afffea","ffbbde","b5dcff","ffc488"][id])
 for i in range(15):
  var dir=Vector2.from_angle(angle-i*0.088)
  var a=pivot+dir*size*0.84
  var b=pivot+dir.rotated(0.096)*size*0.84
  var k=1-i/15.0
  g.draw_line(a,b,Color(hue,strength*k*0.58),16*k,true)
  g.draw_line(a,b,Color(WHITE,strength*k),3*k,true)

func cast(f,u):
 if not u.foe and g.modules.action.lookup(f.skill): return
 if g.prefs[3] or f.skill.name=="普攻" or f.skill.get("guard",false): return
 var t=f.time-f.hit-maxi(0,f.hits-1)*0.16
 var a=ui.window(t,-0.42,0.49,0.17)
 if a<0.01: return
 for v in f.targets:
  var p=ui.point(v)-Vector2(0,ui.height(v)*0.47)
  if u.trait=="逆生竹王":
   for j in range(-2,3):
    var foot=p+Vector2(j*38,74)
    var tip=foot+Vector2(-j*16,-(204-abs(j)*33)*smoothstep(-0.19,0.08,t))
    g.draw_line(foot,tip,Color("3a693f",a),10,true)
    g.draw_line(foot,tip,Color("e7ff9f",a),3,true)
    for n in range(3):
     var knot=foot.lerp(tip,n/3.0)
     g.draw_line(knot-Vector2(7,0),knot+Vector2(7,0),Color(GOLD,a),2,true)
   continue
  if not f.skill.power and f.skill.el!=2: continue
  element(f.skill.el,p,t,a)

func element(el,p,t,a):
 var k=smoothstep(-0.31,0.34,t)
 match el:
  0:
   for branch in [-1,1]:
    var prev=p
    for j in range(1,14):
     var pt=p+Vector2(branch*j*5+19*sin(j*13.5+floor(t*24)*3+branch),-j*22)
     g.draw_line(prev,pt,Color("997aff",0.55*a),11,true)
     g.draw_line(prev,pt,Color(WHITE,a),2.6,true)
     prev=pt
  1:
   for n in range(3):
    var prev=p
    for j in range(25):
     var theta=t*9+j*0.14+n*TAU/3
     var pt=p+Vector2(cos(theta)*(66+k*41),sin(theta)*27+52-k*108+j*1.6)
     if j: g.draw_line(prev,pt,Color("a3ffda",a*j/24.0),j*0.21,true)
     prev=pt
  2:
   for j in range(3):
    g.draw_set_transform(p+Vector2(0,60-j*k*49),0,Vector2(1,0.31))
    g.draw_arc(Vector2.ZERO,23+k*99-j*7,0,TAU,52,Color("87efff",a*(1-j*0.23)),3,true)
   g.draw_set_transform(Vector2.ZERO)
   for j in range(17):
    var drop=p+Vector2(sin(j*5)*96*k,58-(88+j%6*18)*4*k*(1-k))
    g.draw_line(drop,drop+Vector2(2,8),Color("c2faff",a),3,true)
  3:
   for j in range(27):
    var u=fposmod(k+j*0.39,1)
    var pt=p+Vector2(sin(j*3+u*4)*82*(1-u*0.5),66-u*(145+j%9*12))
    g.draw_circle(pt,9*(1-u),Color("ff6433",a*(1-u)))
    g.draw_line(pt,pt+Vector2(4,-14),Color("ffe8a5",a*(1-u)),3,true)
  4:
   for j in range(9):
    var pt=p+Vector2((j-4)*24,63+sin(j*4)*16)
    var rise=Vector2(9,-(40+j%3*24)*4*k*(1-k))
    var w=Vector2(12,0)
    g.draw_colored_polygon(PackedVector2Array([pt-w,pt+rise-w*0.65,pt+rise+Vector2(0,-15),pt+rise+w*0.7,pt+w]),Color("b88242",a))
    g.draw_line(pt+rise-w*0.65,pt+rise+Vector2(0,-15),Color(GOLD,a),3,true)
