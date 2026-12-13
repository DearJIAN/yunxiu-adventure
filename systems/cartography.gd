extends "res://systems/page.gd"
## 从地图标记直接走到野外目标，只有见过的宝物和采集点会显露。
const AREA=Rect2(291,94,698,465.333)
const GLYPHS=["","","","","妖","妖","妖","王","宝","灵","门","莲","回","机","阵","印","宝","境","锁","草","矿","缘","伴","影"]
var world:
 get: return g.modules.land
var destination=Vector2.INF
var tag=""
var path=[]
var fog=null
var visible=[]
var region=false

func enter(_arg):
 region=g.current=="realm"
 if region: return
 var samples=d.maps[s.area].samples
 var seen=x.world[s.area].seen
 var data=Image.create(384,256,false,Image.FORMAT_RGBA8)
 data.fill(Color("031b24f4"))
 var points=[]
 for j in seen:
  if not j is int or j<0 or j>=samples.size(): continue
  var p=g.xy(samples[j])
  points.append(p)
  var mid=Vector2i(p*0.25)
  for dy in range(-35,36):
   var top=mid.y+dy
   if top<0 or top>=256: continue
   for dx in range(-35,36):
    var left=mid.x+dx
    if left<0 or left>=384: continue
    var w=dx*dx+dy*dy
    if w>=1225: continue
    var alpha=clamp((w-720)/520.0,0.0,0.95)
    if data.get_pixel(left,top).a>alpha: data.set_pixel(left,top,Color(0.013,0.101,0.139,alpha))
 fog=ImageTexture.create_from_image(data)
 visible=[]
 destination=g.plot_point()
 tag="plot" if destination.is_finite() else ""
 var kind=(9 if s.area<2 else 7) if s.area<3 else (13 if g.count_done(s.area,13)<2 else (15 if not g.count_done(s.area,15) else 7))
 if world.can_pass(): kind=10
 var best=INF
 for o in g.objects:
  if not g.available(o): continue
  var pos=g.xy(o)
  if tag!="plot" and o.type==kind and pos.distance_to(g.pos())<best:
   destination=pos
   best=pos.distance_to(g.pos())
   tag=o.key
  if o.type in [9,10,12,13,15,17,18] or points.any(func(p):return pos.distance_to(p)<130):
   visible.append(o)
 if tag=="plot": visible.append({"type":21,"key":"plot","x":destination.x,"y":destination.y})
 path=world.route(g.pos(),destination) if tag else []

func key(k):
 match k:
  KEY_M,KEY_J,KEY_ESCAPE: back()
  KEY_G,KEY_ENTER: guide()

func known(id):
 return g.laboratory or id==3 or g.count_done(id-1,15)>0

func go(id):
 if id==s.area: return g.resume_field()
 if not known(id): return say("前层取印解锁")
 g.visit(id)
 g.rest()
 save()

func guide():
 g.resume_field()
 world.follow()

func unseen():
 var samples=d.maps[s.area].samples
 var point=null
 var best=INF
 for j in range(samples.size()):
  if j in x.world[s.area].seen or (samples[j].hidden and g.count_done(s.area,13)<2): continue
  var p=g.xy(samples[j])
  var dist=p.distance_to(g.pos())
  if dist<best:
   point=p
   best=dist
 if point==null: return say("本境道路已全部探索" if g.exploration(s.area)==100 else "启动机关，开启剩余密道")
 g.resume_field()
 world.pursue(point)
 say("引路 · 未探索区域")

func aim(p,id):
 g.resume_field()
 world.pursue(p,id)

func click(at,b,pressed):
 if not region and b==1 and pressed and AREA.has_point(at):
  var p=(at-AREA.position)*1536/AREA.size.x
  g.resume_field()
  world.pursue(world.confine(p))

func project(p):
 return AREA.position+p*AREA.size.x/1536

func map_view():
 shell(d.names[s.area]+"　·　探索 %d%%"%g.exploration(s.area),796,702)
 pic(d.scenes[s.area],AREA.position.x,AREA.position.y,AREA.size.x,AREA.size.y)
 for layer in range(2):
  for edge in g.roads:
   g.draw_line(project(edge[0]),project(edge[1]),Color("071924") if layer==0 else GOLD,7 if layer==0 else 3,true)
 if fog: g.draw_texture_rect(fog,AREA,false)
 g.draw_rect(AREA,GOLD,false,1)
 var last=project(g.pos())
 for pt in path:
  var q=project(pt)
  g.draw_line(last,q,Color("07252bcc"),7,true)
  g.draw_dashed_line(last,q,Color("4dffdc"),4,6,true)
  last=q
 for o in visible:
  var p=project(g.xy(o))
  var color=Color("ff9884") if o.type in [4,5,6,7] else (Color("8efcd7") if o.type in [13,14,19,23] else GOLD)
  if o.key==tag:
   g.draw_set_transform(p,PI/4)
   g.draw_rect(Rect2(-13,-13,26,26),Color("ffd677"))
   g.draw_set_transform(Vector2.ZERO)
  g.draw_circle(p,11,Color("09262d"),true,-1,true)
  g.draw_circle(p,11,color,false,1.5,true)
  center(GLYPHS[o.type],p.x-11,p.y+5,22,14,color)
  g.hit(Rect2(p-Vector2.ONE*13,Vector2.ONE*26),aim.bind(g.xy(o),o.key))
  if mouse.distance_to(p)<14: center("寻访" if o.type==21 else world.name_of(o),p.x-70,p.y-17,140,16,WHITE)
 var pt=project(g.pos())
 g.draw_circle(pt,9,WHITE,true,-1,true)
 g.draw_circle(pt,6,Color("12b7be"),true,-1,true)
 center("◆ 追踪目标　　机 机关　 阵 传送　 宝 藏宝　 草 / 矿 采集　 妖 / 王 敌人",274,586,728,16,GOLD)
 center("点击道路或标记前往　·　"+world.aim(),274,617,728,16,WHITE)
 choice("四象秘境",416,642,139,open.bind("realm"))
 choice("探索迷雾",572,642,139,unseen)
 choice("追踪目标",728,642,139,guide,true)

func realm_view():
 shell("四 象 秘 境",981,646)
 var seals=0
 for j in range(4):
  var area=j+3
  var has_it=g.count_done(area,15)>0
  if has_it: seals+=1
  var unlocked=known(area)
  var r=Rect2(187+231*j,166,217,348)
  var left=r.position.x
  crop(d.scenes[area],Rect2(459,0,638,1024),r,Color.WHITE if unlocked else Color("979590"))
  g.modules.cloud.gradient("realm",r,[Color("03182591"),Color("05202900"),Color("05151fec")],1,[0,0.44,0.89])
  g.draw_rect(r,GOLD if unlocked else Color("907657"),false,1.5)
  g.draw_rect(r.grow(-6),Color("d8c37c81"),false,1)
  center("第"+"一二三四"[j]+"层",left,205,217,19,WHITE)
  center(d.names[area],left,241,217,30,GOLD if unlocked else WHITE)
  g.draw_rect(Rect2(left+76,259,67,29),Color("742f27da"))
  center(d.sealNames[j]+"印",left,279,217,15,WHITE)
  center("当前所在" if s.area==area else (("灵印已得" if has_it else "进入探索") if unlocked else "前层取印解锁"),left,466,217,20,GOLD if unlocked else WHITE)
  center("探索 %d%%　·　%s"%[g.exploration(area),["竹林","山洞","雪山","遗迹"][j]],left,493,217,14,WHITE)
  g.hit(r,go.bind(area))
 center("寻得四印，唤醒双龙祭坛　·　灵印 %d / 4"%seals,210,141,860,18,WHITE)
 center("每层启动两座机关，穿过密道取印。留意草木间的金光，走近可以发现隐藏宝箱。",184,553,911,17,WHITE)
 center("按 G 自动前往当前目标。绕到巡逻怪物背后接敌，可让队伍先出手。",184,584,911,17,WHITE)
 if s.area>=3: choice("返回"+d.names[s.flags.get("anchor",0)],442,611,191,g.return_realm)
 choice("继续探索",655 if s.area>=3 else 568,611,144,back,true)

func draw():
 if region: realm_view()
 else: map_view()
