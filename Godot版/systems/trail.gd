extends "res://systems/page.gd"
## 山路按底图的 456 × 304 缩略坐标描线，重复节点连接岔路。
const SCALE=1536.0/456
const ROADS=[
 [[226,282,226,215,214,193,229,159,228,121,205,100,229,74,232,40],[229,159,178,166,141,175,119,196,72,191,35,180,45,149,94,145],[229,159,281,151,310,126,308,101,342,79,389,76,415,50]],
 [[49,261,147,254,230,245,343,259,413,243],[147,254,102,216,62,210],[230,245,232,207],[343,259,373,213]],
 [[225,284,228,256,250,235,295,215,310,183,295,154,267,136,235,147,225,111,234,86,227,45],[228,256,187,235,140,237,111,218,121,188,159,176,207,154,235,147],[295,154,322,136,366,149,407,130,431,105]]]
const NAMES=["听风竹径","栖雨荒祠","流萤水洞"]
var glow_until:
 get: return float(s.done.get("light30",0.0))
 set(value): s.done.light30=value
var town:
 get: return g.modules.town
var land:
 get: return g.modules.land
var index:int:
 get: return x.story.room-14

func install():
 for i in range(3):
  d.places8.append(NAMES[i])
  d.parent8.append(13+i)
  var rects=[]
  for row in ROADS[i]:
   for j in range(2,row.size(),2):
    var a=pt(row[j-2],row[j-1])
    var b=pt(row[j],row[j+1])
    var r=Rect2(a,b-a).abs().grow(50 if i==1 else 29)
    rects.append([r.position.x,r.position.y,r.end.x,r.end.y])
  d.walkAreas8.append(rects)

func pt(u,v):
 return Vector2(u,v)*SCALE

func go(room,reverse=false):
 if room==9: return town.enter(9,Vector2(1230,515))
 if room==13: return town.enter(13)
 var row=ROADS[room-14][0]
 var j=row.size()-2 if reverse else 0
 town.enter(room,pt(row[j],row[j+1]))

func landmark(id,u,v,title):
 town.add(id,pt(u,v),title)
 town.sites[id].h={"leaf30":58,"box30":53,"guard30":68,"chief30":104}.get(id,32)

func places():
 match index:
  0:
   landmark("down30",226,282,"下山 · 水神庙")
   landmark("up30",232,40,"山门 · 荒祠")
   if not s.done.has("leaf30"): landmark("leaf30",141,175,d.bagItems[12].name)
   landmark("pool30",45,149,"听瀑")
   landmark("view30",415,50,"望江亭")
   if s.quay.search==0 or s.quay.search==6:
    landmark("man30",310,126,"方青" if s.quay.search>=4 else "采药人")
    town.sites.man30.merge({"face":9,"h":77},true)
  1:
   landmark("down30",49,261,"竹径")
   landmark("up30",413,243,"入洞")
   landmark("wall30",62,210,"残碑")
   landmark("roof30",232,207,"檐下歇雨")
   landmark("guard30",373,213,"偏殿 · 守影" if not s.done.has("guard30") else "旧灯座")
  2:
   landmark("down30",225,284,"荒祠")
   landmark("spring30",121,188,"甘泉")
   if not s.done.has("box30"): landmark("box30",431,105,"石匣")
   landmark("fire30",310,183,"歇脚石")
   if not s.done.has("chief30"): landmark("chief30",234,86,"潭主")
   landmark("out30",227,45,"天光 · 东埠")

func act(id):
 match id:
  "mount30": go(14)
  "return30": go(16,true)
  "down30": go(town.room-1,true)
  "up30": go(town.room+1)
  "out30":
   if not s.done.has(id):
    s.done[id]=true
    g.modules.river.mark("从水洞望见渡船，东埠多了一条上山路。")
   go(9)
   say("旧栈道接回了东埠。往后从渡口也能直达水洞。")
  _: open("neighbors",id)

func talk(id,c):
 var leave=["起身",c.back]
 var title=town.sites[id].title
 match id:
  "leaf30","box30":
   if s.done.has(id): return c.back()
   s.done[id]=true
   var herb=id=="leaf30"
   var item=12 if herb else 2
   s.items[item]+=2
   g.note_item(item)
   if herb: s.picked+=1
   else: s.dust+=45
   g.modules.river.mark("山路拾得"+d.bagItems[item].name+"两份。")
   c.speak(-1,("只摘带露的两茎，留下根来，明年还有。" if herb else "石匣里叠着一张渡票，纸背写着「末班也等」。另得星砂四十五。")+"　获得"+d.bagItems[item].name+" × 2。",[leave],title)
  "man30": c.speak(9,("这回篓子轻，娘还塞了两个馍给我。等我回去，给娘瞧瞧这满篓的新茶。" if s.quay.search>=4 else "溪水在下头响，路却在竹梢后头。顺着青瓦走，过祠门就能听见洞里的水。"),[leave],title)
  "pool30": c.speak(-1,"水从两块青石间跌下来，隔一会儿，又有一阵更低的回声。原来脚下的山是空的。",[leave],title)
  "view30": c.speak(-1,"从这里望下去，长街和东埠竟挨得那么近。渡船划了半天，还没划出一片竹叶。",[leave],title)
  "wall30": c.speak(-1,"「水涨三尺，移灯于祠。夜归者，见灯便是渡。」落款被苔遮尽，只余两尾小鱼。",[leave],title)
  "roof30":
   var h=s.lead
   for member in s.party:
    if member!=s.lead:
     h=member
     break
   c.speak(-1,"当年有人在这里替夜船守灯。"+("我想，最怕黑的那个人，没准儿就是提灯的那个。" if h!=s.lead else "檐下那块石板，已被守夜人坐得发亮。"),[leave],d.people[h],-1,h)
  "fire30","spring30":
   g.rest()
   save()
   c.speak(-1,("坐一会儿。北面水声最响的地方住着潭主，沿石阶走也能避开它。" if id=="fire30" else "泉水从石缝里渗出来，喝下去，连指尖都暖了。")+"　全队精、神已恢复。",[leave],title)
  "chief30","guard30":
   if s.done.has(id): return c.speak(-1,"影子散去，灯座底下露出两尾并游的鱼。铜锈里还有一点灯油的香气。",[leave],title)
   c.speak(-1,"水面立起一道黑影。若只想赶路，悄悄绕过就好。",[["上前应战",fight.bind(id)],["绕开",c.back]],title)

func fight(id):
 g.resume_field()
 var boss=id=="chief30"
 var kind=7 if boss else 5
 g.begin(kind,1,1,id,{"title":NAMES[index],"stage":"grotto" if boss else "bamboo","lineup":[{"type":kind,"stats":[205,14,2,85] if boss else [98,10,1,74]}]})
 g.mobs[0].name="寒潭守灵" if boss else "残灯影"

func scenery():
 var r=Rect2(land.view(Vector2.ZERO),Vector2(1536,1024)*land.zoom)
 if index==1:
  var cell=g.picture("ruin21").get_size()/2
  crop("ruin21",Rect2(Vector2(0,cell.y),cell),r)
 else: g.draw_texture_rect(g.picture("bamboo" if index==0 else "grotto"),r,false)
 if index==0: land.climate()
 if index==2:
  g.modules.street_art.lamp(land.view(pt(227,35)),116,156)
  if not g.prefs[3]:
   for j in range(18):
    var src=Rect2(220+sin(elapsed*3+j)*2,393+j*3,115,3)
    crop("grotto",src,Rect2(land.view(Vector2(220,393+j*3)),Vector2(115,3.4)*land.zoom))
 for id in ["guard30","chief30","box30","leaf30"]:
  if not town.sites.has(id) or id in s.done: continue
  var o=town.sites[id]
  var p=land.view(o.at)
  if id=="leaf30":
   part("gather",int(elapsed*4)%4,4,2,Rect2(p.x-26,p.y-46,52,52))
  else:
   var k={"guard30":5,"chief30":7,"box30":8}[id]
   var b=d.boxes[k]
   var h=o.h*land.zoom
   var w=h*b[2]/b[3]
   crop("sprites",Rect2(b[0],b[1],b[2],b[3]),Rect2(p.x-w/2,p.y-h,w,h))
  if s.time<glow_until:
   g.modules.street_art.lamp(p,60,36)
   g.draw_arc(p,34,0,TAU,38,GOLD,2,true)
 if g.prefs[3]: return
 if index==0:
  for i in range(5):
   var p=land.view(Vector2(80+fmod(elapsed*89,1620)-i*24,425-absf(sin(elapsed*0.15))*254+abs(i-2)*15))
   var wing=sin(elapsed*9+i)*6
   for side in [-1,1]:
    g.draw_line(p,p+Vector2(side*8,wing),Color("193743"),2,true)
 for j in range(46):
  var t=elapsed+j*9.71
  if index==2:
   var at=land.view(pt(36+j*73%390+sin(t)*5,60+j*47%194+cos(t)*6))
   g.modules.street_art.lamp(at,10,8)
   g.draw_circle(at,1.5,Color("edffae"))
   if j<13: g.modules.street_art.ripple(land.view(pt(76+j*3,124+j%5)),fmod(t*11,24),0.36)
  else:
   var at=land.view(Vector2(fmod(j*137+elapsed*38,1536)+sin(t)*19,fmod(j*47+t*25,1024)))
   g.draw_line(at,at+Vector2(7*sin(t),4),Color("a7c95aac" if index==0 else "ed973db0"),2,true)
