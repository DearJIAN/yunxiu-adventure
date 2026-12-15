extends "res://systems/page.gd"
## 灯影拾年。复用原作的剪纸路径，布景、目标底影、纸偶与交互文字分别绘制。
const POSTERS=[[0,"993831","492226"],[2,"28606b","152e3f"],[4,"994360","482237"],[3,"845130","462322"]]
var view="foyer"
var drama=0
var pick=0
var n=0
var replay=false
var poses=[]
var ending=0
var play: Dictionary:
 get: return x.theatre.plays[drama]
var tale: Array:
 get: return d.scripts25[drama]
var count: int:
 get: return x.theatre.plays.reduce(func(sum,p):return sum+p.scene,0)
var tails: int:
 get: return x.theatre.plays.reduce(func(sum,p):return sum+(p.ends&1)+(p.ends>>1),0)

func enter(_arg):
 home()

func home():
 view="foyer"

func back():
 if view!="foyer": return home()
 super.back()

func click(_point,b,pressed):
 if b==MOUSE_BUTTON_RIGHT and pressed:back()

func key(k):
 if k==KEY_ESCAPE:return back()
 if view=="foyer" and k in range(KEY_1,KEY_4+1):return begin(k-KEY_1)
 if view=="fork" and k in [KEY_1,KEY_2]:return tail(k-KEY_1)
 if view!="show":return
 match k:
  KEY_1,KEY_2,KEY_3:select(k-KEY_1)
  KEY_LEFT:adjust("left")
  KEY_RIGHT:adjust("right")
  KEY_F:adjust("flip")
  KEY_H:adjust("hint")
  KEY_ENTER,KEY_SPACE:advance()

func target(id,j):
 return ((id*3+j*2+(id>>1))%4)+(4 if id>0 and (id+j)%3==0 else 0)

func initial(j):
 return [1,3,2][j] if not n else (target(n,j)+[1,5,3][(n+j)%3])%8

func begin(i,again=false):
 drama=i
 replay=again
 if not replay and play.scene==3:
  return fork()
 start(0 if replay else play.scene)

func start(index):
 n=drama*3+index
 poses=range(3).map(func(j):return initial(j) if replay or play.poses[j]<0 else play.poses[j])
 pick=maxi(0,first_mismatch())
 view="show"

func first_mismatch():
 for j in range(3):
  if poses[j]!=target(n,j):return j
 return -1

func synced():
 return first_mismatch()<0

func select(j):
 if not synced(): pick=j

func adjust(cmd):
 if view!="show" or synced():return
 var value=poses[pick]
 match cmd:
  "reset":
   poses=range(3).map(initial)
   pick=0
  "flip": poses[pick]=value^4
  "hint","assist":
   if value==target(n,pick):pick=first_mismatch()
   poses[pick]=target(n,pick)
   if not replay: play.hints=mini(9,play.hints+1)
  _:poses[pick]=(value&4)+((value+(3 if cmd=="left" else 1))%4)
 if cmd=="assist" and not synced():
  while not synced():
   var j=first_mismatch()
   poses[j]=target(n,j)
   if not replay: play.hints=mini(9,play.hints+1)
 if not replay:
  play.poses=poses.duplicate()
  save()
 if poses[pick]==target(n,pick) and not synced():pick=first_mismatch()
 g.modules.music.chime("confirm" if synced() else "turn",1.0 if synced() else 0.79)

func advance():
 if view!="show" or not synced():return
 var j=n%3
 if not replay and play.scene==j:
  play.scene+=1
  play.poses=[-1,-1,-1]
  s.dust+=8
  save()
  say("点灯 · 星砂 +8")
 if j==2: return fork()
 start(j+1)

func fork():
 if play.scene==3:view="fork"

func tail(i):
 if play.scene!=3 or view!="fork" or i not in [0,1]:return
 if not play.ends&(1<<i):
  play.ends|=1<<i
  s.dust+=15
  save()
  g.modules.music.chime("confirm")
 ending=i
 view="tail"

func curtain():
 if tails==8: view="curtain"

func wear():
 if tails!=8:return
 g.modules.hub.recount()
 g.modules.hub.wear(10)
 home()
 say("已佩戴 · 掌灯人")

func window(title,w=924,h=600):
 cover("stage18",VIEW)
 shade_rect(VIEW,Color("1d1019ac"),Color("100c17ee"))
 var box=Rect2((1280-w)/2.0,(720-h)/2.0,w,h)
 shade_rect(box,Color("371e25fc"),Color("191922fc"),true)
 g.draw_rect(box,Color("e1ad67"),false,1)
 g.draw_rect(box.grow(-6),Color("cba76570"),false,1)
 center("—   "+title+"   —",box.position.x,box.position.y+49,w,27,Color("ffe8ad"))
 center("×",box.end.x-45,box.position.y+36,36,24,Color("ffe8ad"))
 g.hit(Rect2(box.end.x-49,box.position.y+5,44,42),back)

func draw():
 if view=="foyer": foyer()
 elif view=="show": perform()
 else: coda()

func figure(i,value,pt,scale,fill,trim,alpha=1.0,swing=0.0):
 var id="paper%d%s%s"%[i,fill,trim]
 var paths=d.shapes25[i]
 var xml='<svg xmlns="http://www.w3.org/2000/svg" width="170" height="170" viewBox="-85 -85 170 170"><path d="%s" fill="%s" stroke="%s" stroke-width="2"/><path d="%s" fill="none" stroke="%s" stroke-width="4" stroke-linecap="round"/></svg>'%[paths[1],fill,trim,paths[2],trim]
 g.draw_set_transform(pt,(value%4)*PI/2+swing,Vector2(-scale if value>=4 else scale,scale))
 svg(id,xml,Rect2(-85,-85,170,170),Color(1,1,1,alpha))
 g.draw_set_transform(Vector2.ZERO)

func backdrop_art(frame):
 var shade=d.colors25[frame/3]
 var xml='<svg xmlns="http://www.w3.org/2000/svg" width="840" height="304" viewBox="0 0 840 304"><defs><radialGradient id="light"><stop offset="0" stop-color="%s"/><stop offset="1" stop-color="%s"/></radialGradient></defs><rect width="840" height="304" fill="url(#light)"/><circle cx="420" cy="140" r="114" fill="%s" opacity=".55"/>'%[shade[0],shade[1],shade[0]]
 for j in range(3):
  var line="M0 304 "
  for k in range(0,841,12):
   var y=225+j*28+17*sin(k*0.017+frame+j)+12*sin(k*0.046+j)+7*cos(k*0.063)
   line+="L%d %.2f "%[k,y]
  xml+='<path d="%s L840 304Z" fill="%s" opacity="%.2f"/>'%[line,shade[2],[0.13,0.23,0.5][j]]
 for j in range(2):
  xml+='<g fill="%s" transform="translate(%d 0) scale(%d 1)"><path d="M0 0H308Q160 40 39 46Q57 110 25 167L47 304H0Z"/><path d="M61 25v49m-11 5q11 -18 22 0v22q-11 15 -22 0zM60 106v29" stroke="%s" stroke-width="3"/></g>'%[shade[2],840*j,1-2*j,shade[2]]
 return xml+'<rect x="9" y="9" width="822" height="286" fill="none" stroke="'+shade[0]+'" stroke-width="2"/></svg>'

func stage(frame,done,y):
 var shade=d.colors25[frame/3]
 var shapes=d.scenes25[frame]
 var id="stage25-"+str(frame)
 var origin=Vector2(220,y)
 svg(id,"" if g.textures.has("svg:"+id) else backdrop_art(frame),Rect2(origin,Vector2(840,304)))
 for j in range(28):
  var tint=Color(shade[0])
  tint.a=0.57+sin(elapsed*2-j*0.68)*0.4
  g.draw_circle(origin+Vector2(38+j*149%773,33+j*53%229),1+j%3,tint,true,-1,true)
 for j in range(3):
  var pt=origin+Vector2(188+j*232,132 if j==1 else 157)
  var value=target(frame,j) if done else poses[j]
  var right=value==target(frame,j)
  var sway=sin(elapsed*2.26+j*2.2)
  if not done:
   g.draw_circle(pt,93,Color(Color(shade[0]),0.35),true,-1,true)
   if pick==j:g.draw_arc(pt,93,0,TAU,76,Color(shade[2]),4,true)
   else:
    for k in range(44):g.draw_arc(pt,93,k*PI/22,(k+0.5)*PI/22,3,Color(shade[2]),1.2,true)
   figure(shapes[j],target(frame,j),pt,1,shade[2],shade[2],0.48)
   center(("✓ " if right else "")+str(j+1)+" · "+d.shapes25[shapes[j]][0],pt.x-99,pt.y+118,198,20,Color(shade[2]))
   g.hit(Rect2(pt-Vector2(101,104),Vector2(202,233)),select.bind(j))
  else: pt.y+=sway*4
  figure(shapes[j],value,pt,1,shade[2] if right else "#bb3929",shade[0],1.0 if right else 0.74,sway*0.067 if done else 0.0)

func foyer():
 window("灯 影 拾 年",924,594)
 label("云桥镇　／　梨园小戏",210,153,16,Color("ebfff8"))
 label("点灯 %d / 12　后记 %d / 8"%[count,tails],804,153,16,Color("ffe8ad"),265,HORIZONTAL_ALIGNMENT_RIGHT)
 for i in range(4):
  var left=210+i%2*436
  var y=179+i/2*202
  var box=Rect2(left,y,418,184)
  var a=d.scripts25[i]
  var p=x.theatre.plays[i]
  var paper=d.colors25[i]
  shade_rect(box,Color(POSTERS[i][1]),Color(POSTERS[i][2]),true)
  g.draw_rect(box,Color("ffe8ad") if box.has_point(mouse) else Color("bca38377"),false,1)
  g.draw_rect(box.grow(-5),Color("ead18b44"),false,1)
  figure(POSTERS[i][0],0,Vector2(left+79,y+91),0.79,paper[0],paper[2])
  label("第 "+"一二三四"[i]+" 折　·　"+a[1],left+158,y+30,14,Color("ffe8ad"))
  label(a[0],left+158,y+65,22,Color(paper[0]))
  text(a[2],left+158,y+98,240,15,Color("ebfff8"))
  label("灯幕 %d/3　后记 %d/2　›"%[p.scene,(p.ends&1)+(p.ends>>1)],left+158,y+161,15,Color("ffe8ad"))
  g.hit(box,begin.bind(i))
 choice("如何摆影",436 if tails==8 else 514,590,122,open.bind("manual",22),false,36,16)
 if tails==8:choice("散场后",575,590,124,curtain,true,36,16)
 choice("返回旅途",713 if tails==8 else 650,590,122,back,false,36,16)

func perform():
 var done=synced()
 window(tale[0]+"　·　第"+"一二三"[n%3]+"幕",924,667)
 stage(n,done,102)
 if done:
  text(tale[1]+"　"+tale[3][n%3],251,469,779,21,Color("ffe8ad"))
  choice("暂歇",461,571,130,home)
  choice("走到幕前　›" if n%3==2 else "点亮下一幕　›",609,571,210,advance,true)
  return
 center("点选纸影，旋转或翻面，让朱红纸影盖住深色底影。",220,447,840,18,Color("ebfff8"))
 for j in range(3):
  var label_text=("✓ " if poses[j]==target(n,j) else "")+str(j+1)+" "+d.shapes25[d.scenes25[n][j]][0]
  choice(label_text,402+j*162,469,151,select.bind(j),pick==j)
 var buttons=["左转","右转","翻面 F","帮摆一枚","请同伴相助"]
 for j in range(5):
  choice(buttons[j],291+141*j,523,131,adjust.bind(["left","right","flip","hint","assist"][j]))
 choice("返回戏台",493,581,139,home)
 choice("重摆本幕",648,581,139,adjust.bind("reset"))
 center("1 / 2 / 3 选影　·　← → 旋转　·　F 翻面　·　摆好按回车",208,658,864,15,Color("ffe8ad"))

func coda():
 var secret=view=="curtain"
 var forked=view=="fork"
 var title="散场后 · 第五折" if secret else tale[0]+" · 留白" if forked else tale[5][ending][0]
 window(title,924,652)
 stage(2 if secret else drama*3+2,true,108)
 if secret:
  text("天蒙蒙亮了。拆下灯幕，才看见墙上贴着一行小字。\n「今日演戏的几个人，请把自己的名字写在背面。」\n你翻过这张纸，背面密密麻麻，全是云桥镇几代人的名字。最后一行，刚好容得下你。",253,465,776,19,Color("ebfff8"))
  choice("佩戴「掌灯人」",455,604,200,wear,true)
  choice("回到戏台",671,604,152,home)
 elif forked:
  center(tale[1]+"　"+tale[4],211,466,858,21,Color("ffe8ad"))
  for i in range(2):choice(("已读 · " if play.ends&(1<<i) else "")+tale[5][i][0],335+i*312,508,297,tail.bind(i),not play.ends)
  choice("重演本折",482,599,152,begin.bind(drama,true))
  choice("回到戏台",648,599,152,home)
 else:
  text(tale[5][ending][1],269,476,747,21,Color("ebfff8"))
  choice("再选一次",417,590,137,fork)
  choice("回到戏台",567,590,147,home,true)
  if tails==8:choice("听散场曲",726,590,147,curtain,true)
