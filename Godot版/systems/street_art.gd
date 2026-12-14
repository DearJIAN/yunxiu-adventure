extends "res://systems/page.gd"
## 人物与河灯共用一套尺幅。只负责绘制，不在这里改动剧情或时辰。
const BRIDGE_LIGHTS=[
 [116,143],[288,141],[424,140],[209,235],[337,235],[691,174],[863,174],[662,281],[897,281],[1125,215],[1219,178],[1335,206],
 [690,459],[860,459],[648,658],[904,658],[154,760],[335,741],[520,790],[588,781],[1045,755],[1471,755],[649,911],[914,911]]
const EAST_LIGHTS=[
 [87,213],[376,213],[472,83],[780,83],[559,251],[716,251],[796,242],[1274,335],[1503,335],[1386,263],[1182,735],[1244,760],[1397,753]]
var land:
 get: return g.modules.land
var river:
 get: return g.modules.river
var t: float:
 get: return 0.0 if g.prefs[3] else elapsed

func street(east,period,wet):
 if period==3: return "quaynight29" if east else "bridgenight29"
 if wet: return "quayrain29" if east else "bridgerain29"
 return "quay29" if east else "bridge"

func prop(id,at,side,tint=Color.WHITE):
 var key="quayprops29" if id<12 else "household29"
 var cell=g.picture(key).get_size()/Vector2(4,3)
 var index=id%12
 var src=Rect2(cell*Vector2(index%4,index/4),cell).grow(-3)
 if id>=20:
  src.position.y+=10
  src.size.y-=10
 crop(key,src,Rect2(at-Vector2.ONE*side/2,Vector2.ONE*side),tint)

func face(id,rect):
 if id==7 and x.story.room==8: return prop(16,rect.get_center(),rect.size.x)
 if id==9 and x.story.room==8: return prop(17,rect.get_center(),rect.size.x)
 if id==6 and river.period!=0: return prop(18,rect.get_center(),rect.size.x)
 if id==10 and x.story.room==1: return prop(19,rect.get_center(),rect.size.x)
 var cell=g.picture("villagers29").get_size()/Vector2(4,4)
 var src=Rect2(cell*Vector2(id%4,id/4),cell).grow(-2)
 crop("villagers29",src,rect)

func shadow(at,h):
 g.draw_set_transform(at,0,Vector2(1,0.25))
 g.draw_circle(Vector2.ZERO,h*0.34,Color("27131236"),true,-1,true)
 g.draw_circle(Vector2.ZERO,h*0.23,Color("2713124b"),true,-1,true)
 g.draw_set_transform(Vector2.ZERO)

func person(id,at,h,walking=false,flip=false):
 shadow(at,h)
 var special=(id in [7,9] and x.story.room==8) or (id==10 and x.story.room==1) or (id==6 and river.period!=0)
 if not special and id in g.modules.direction.PEOPLE:
  g.modules.direction.resident(id,at,h,walking,flip)
  return
 var breath=sin(t*2.3+id)*1.35
 var bob=abs(sin(t*7+id)) if walking else 0.0
 g.draw_set_transform(at-Vector2(0,bob*h*0.04),sin(t*7+id)*0.044 if walking else 0.0,Vector2(-1 if flip else 1,1))
 face(id,Rect2(-h/2,-h+breath,h,h-breath))
 g.draw_set_transform(Vector2.ZERO)

func umbrella(at,h,id,left=false):
 # 步态图向西时会镜像，伞柄也要落在身前。伞面略向来路倾斜。
 var side=-1.0 if left else 1.0
 var top=at+Vector2(side*h*0.17,-h*1.04+sin(t*2+id))
 var hand=at+Vector2(side*h*0.14,-h*0.34)
 g.draw_line(top,hand,Color("573622"),maxf(h/40,1.7),true)
 g.draw_line(top,hand,Color("c38b55"),maxf(h/112,0.7),true)
 g.draw_circle(hand,h*0.018,Color("855124"),true,-1,true)
 g.draw_set_transform(top,side*0.11,Vector2(1.0,0.49))
 prop(id%2,Vector2.ZERO,h*1.13,Color(1,1,1,0.96))
 g.draw_set_transform(Vector2.ZERO)

func lamp(at,rx,ry):
 var r=Vector2(rx,ry)
 g.modules.cloud.gradient("lantern29",Rect2(at-r,r*2),[Color("fff9bfe8"),Color("ffb23b87"),Color("ff9a1400")],2,[0,0.24,1])

func wish_point(east):
 var drift=(0.55+0.45*sin(t*0.22))*104 if s.quay.lantern else 0
 return river.LANTERN_SPOTS[int(east)]+Vector2(-drift,3*sin(t))

func light_water(east):
 var shade=Color("ffd08ea2")
 for i in range(12 if east else 10):
  var bank=i%2
  var pos_x=85+bank*798+(i*151)%548
  if east: pos_x=141+i*60
  var pos_y=(808+i*27%125) if east else (577+i*19%53)
  var point=land.view(Vector2(pos_x+sin(i+t*0.44)*16,pos_y+sin(i*3+t*1.32)*2))
  for j in range(6):
   var d1=point+Vector2(4*cos(j*2+t*2.5),j*4+7)
   var half=Vector2((1-j*0.12)*(10+4*sin(t*3+j*12)),0)
   g.draw_line(d1-half,d1+half,Color(shade,(6-j)*0.092),1.7,true)
  lamp(point,44+4*cos(i+t*2),27)
  prop(2,point-Vector2(0,3),27+i%4*3)
 # 写愿前留在堤边，写愿后顺水漂开，回访时仍能认出这一盏。
 var at=land.view(wish_point(east))
 lamp(at,64,46)
 prop(2,at,44)
 if s.quay.lantern:
  g.draw_circle(at-Vector2(0,4),3,[WHITE,GOLD,Color("afffd4"),Color("ffb8bd")][s.quay.lantern])

func ripple(at,r,alpha):
 g.draw_set_transform(at,0,Vector2(1,0.36))
 g.draw_arc(Vector2.ZERO,r,0,TAU,17,Color(0.86,0.98,1.0,alpha),1.3,true)
 g.draw_set_transform(Vector2.ZERO)

func light_street(east):
 if river.period==3:
  for n in EAST_LIGHTS if east else BRIDGE_LIGHTS:
   var at=land.view(Vector2(n[0],n[1]))
   var v=2*sin(t*3+n[0])
   lamp(at,21+v,25+v)
  light_water(east)
 if river.wet and not g.prefs[3]:
  var row0=410 if east else 336
  for i in range(41):
   var f=fposmod(t*1.4+i*0.381,1.0)
   var h=782+i*61%214 if east else 545+i*61%95
   if i%2==0: h=row0+i*19%122
   var pt=land.view(Vector2((i*193)%1490+30,h))
   ripple(pt,1+12*f,0.52*(1.0-f))

func water(east):
 if g.prefs[3]: return
 var key=street(east,river.period,river.wet)
 var spans=[[97,763,760,133],[470,921,890,101],[1106,864,298,58]] if east else [[0,546,678,87],[898,546,638,87]]
 for band in spans:
  for n in range(0,band[3],3):
   var shift=1.64*sin(n*0.43+t*3.2)+0.93*sin(n*0.27-t*2.2)
   var h=band[1]+n
   crop(key,Rect2(band[0]+shift,h,band[2],3),Rect2(land.view(Vector2(band[0],h)),Vector2(band[2],3.4)*land.zoom))
 for i in range(44):
  var px=fmod(i*173+t*16,1536)
  if (not east and px>660 and px<900) or (east and px>871): continue
  var p=land.view(Vector2(px,(781 if east else 551)+i*67%(157 if east else 79)))
  g.draw_line(p,p+Vector2(4+sin(t*4+i)*3,0),Color("fff9cd97"),1.4)

func steam(at):
 if g.prefs[3]: return
 for i in range(10):
  var a=fposmod(t*0.53+i*0.33,1)
  g.draw_circle(at+Vector2(8*sin(t*1.8+a*6+i),-36*a),2+7*a,Color(1,0.98,0.9,0.21*(1.0-a)),true,-1,true)

func inside(room):
 if river.period==3:
  g.draw_rect(VIEW,Color("2d24383b"))
  for at in [Vector2(135,116),Vector2(1124,135)]: lamp(at,152,137)
 if room==11: steam(land.view(Vector2(384,96)))
 if room==13:
  steam(land.view(Vector2(383,129)))
  for i in [128,638]:
   lamp(land.view(Vector2(i,100)),52+sin(t*4)*3,63)

func occupants(sites):
 var ppl=sites.values().filter(func(o):return o.has("face") or o.has("who") or o.has("prop") or o.has("companion"))
 ppl.append({"at":land.pos(),"lead":true,"h":89 if river.outdoors else 103})
 ppl.sort_custom(func(a,b):return a.at.y<b.at.y)
 for o in ppl:
  var at=land.view(o.at)
  var h=o.h*land.zoom
  if not VIEW.grow(h*1.3).has_point(at): continue
  if o.has("lead"):
   land.walker(s.lead,at,h,g.heading,g.walking,true)
   if river.wet and river.outdoors: umbrella(at,h,1,g.heading>4)
  elif o.has("prop"):
   if o.id=="float": continue
   shadow(at,h)
   prop(o.prop,at-Vector2(0,h*(0.35 if o.prop==11 else 0.47)),h)
   if o.prop==11: steam(at-Vector2(0,h*0.67))
  elif o.has("companion"):
   land.walker(o.companion,at,91*land.zoom,3,false)
  else:
   var who=o.get("face",o.get("who",0)-2)
   if who==-1: land.walker(1,at,h,o.dir,o.moving)
   elif o.get("moving",false) and who in g.modules.acting.WALKERS:
    shadow(at,h)
    g.modules.acting.walker(who,at,h,o.stride,o.dir==6)
   else: person(who,at,h,o.get("moving",false),o.get("dir",2)==6)
   if o.id=="lights":
    var candle=at+Vector2(-h*0.21,-h*0.32+sin(t*2))
    lamp(candle,25,17)
    prop(2,candle,20)
   if o.id=="food":
    var bowl=at+Vector2(-h*0.61,-h*0.28)
    shadow(at-Vector2(h*0.61,0),h*0.82)
    prop(3 if not river.period else 12+river.period,bowl,h*0.68)
    steam(bowl-Vector2(0,h*0.17))
   if o.get("umbrella",false) or (o.has("who") and o.moving and river.wet and river.outdoors):
    umbrella(at,h,1 if who==1 else 0,o.get("dir",2)>4)
