extends "res://systems/page.gd"
## 留影实景不包含取景框。存档只写入动物姿态和镜头参数，用同一画布重现缩略图和 PNG。
const FRAME=Rect2(299,129,682,426.25)
const FULL=Rect2(0,0,960,600)
const MID=Vector2(480,300)
const FLOOR=[461,442,464,474,439,438,471]
const HEIGHT=[204,201,191,233,260,216]
var view="book"
var spread=0
var animal=0
var f={}
var improved=false
var dragging=false
var prints=[]
var last_file=""
var album: Dictionary:
 get: return x.wildbook
var land:
 get: return g.modules.land
var known: int:
 get: return 14-album.best.count(null)
var golden: int:
 get: return album.best.filter(func(p):return p!=null and p.score>=90).size()

func enter(arg):
 if arg is int: lens(arg)
 else: book(s.area)

func back():
 if view in ["book","lens"]:
  dragging=false
  land.safe_time=2
  return super.back()
 book(spread)

func click(_at,b,pressed):
 if b==MOUSE_BUTTON_RIGHT and pressed: return back()
 if b==MOUSE_BUTTON_LEFT and not pressed: dragging=false
 if view=="lens" and pressed and b in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]: zoom()

func key(k):
 if k==KEY_ESCAPE: return back()
 if view=="book" and k in [KEY_LEFT,KEY_RIGHT]: return book(cycle(spread+(1 if k==KEY_RIGHT else -1),7))
 if view!="lens": return
 match k:
  KEY_SPACE: shoot()
  KEY_A: assist()
  KEY_S: slow()
  KEY_Z: zoom()
  KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN:
   f.assist=false
   f.x=clampf(f.x+16*(int(k==KEY_RIGHT)-int(k==KEY_LEFT)),40,920)
   f.y=clampf(f.y+16*(int(k==KEY_DOWN)-int(k==KEY_UP)),36,564)
   refresh(0,f)

func hour():
 return 3 if s.clock<300 or s.clock>=1140 else 0 if s.clock<540 else 2 if s.clock>=990 else 1

func pose(photo):
 var i=photo.i
 var j=d.species21[i][1]
 var phase=photo.clock*(0.91+(i%4)*0.11)+i
 var flight=j in [1,2]
 var beat=sin(phase*2.1)
 var lift=maxf(0,beat)
 var h=HEIGHT[j]
 var left=480+(202 if flight else 145)*sin(phase)+28*sin(phase*2.4)
 var y=FLOOR[i/2]-h*0.5-(72+48*beat if flight else lift*lift*[58,0,0,13,24,42][j])
 return {"pt":Vector2(left,y),"h":h,"j":j,"phase":phase,"lift":lift,"flight":flight}

func grade(photo):
 var q=pose(photo)
 var dist=q.pt.distance_to(g.xy(photo))*photo.zoom
 var aim=roundi(45*clampf(1-maxf(0,dist-24)/250,0,1))
 var size=roundi(20*clampf(1-absf(q.h*photo.zoom-292)/200,0.12,1))
 var stance=roundi(25*q.lift)
 var light=10 if photo.hour==d.species21[photo.i][2] else 4
 return {"aim":aim,"scale":size,"stance":stance,"light":light,"score":mini(100,aim+size+stance+light)}

func center_point(photo):
 var lo=MID/photo.zoom
 return g.xy(photo).clamp(lo,FULL.size-lo)

func refresh(slot,photo):
 while prints.size()<=slot:
  var vp=SubViewport.new()
  vp.size=Vector2i(960,600)
  vp.disable_3d=true
  vp.render_target_update_mode=SubViewport.UPDATE_DISABLED
  vp.gui_disable_input=true
  var canvas=Node2D.new()
  vp.add_child(canvas)
  g.add_child(vp)
  canvas.draw.connect(render.bind(prints.size()))
  prints.append({"view":vp,"canvas":canvas,"photo":null})
 prints[slot].photo=photo
 prints[slot].view.render_target_update_mode=SubViewport.UPDATE_ONCE
 prints[slot].canvas.queue_redraw()

func render(slot):
 var data=prints[slot]
 var c=data.canvas
 var photo=data.photo
 if photo==null:return
 var q=pose(photo)
 var area=photo.i/2
 var origin=MID-center_point(photo)*photo.zoom
 var z=Vector2.ONE*photo.zoom
 var target=origin+q.pt*z
 var clip=d.crops21[q.j]
 var size=Vector2(float(q.h)*clip[2]/clip[3],q.h)
 c.draw_set_transform(origin,0,z)
 c.draw_texture_rect_region(g.picture("forest21" if area<4 else "ruin21"),FULL,Rect2(area%2*768+3,area/2%2*512+6,762,498))
 c.draw_set_transform(origin+Vector2(q.pt.x,FLOOR[area]-9)*z,0,z*Vector2(1,0.16))
 c.draw_circle(Vector2.ZERO,size.x*0.38,Color("11293130" if q.flight else "25170d55"),true,-1,true)
 c.draw_set_transform(target,cos(q.phase*2.1)*(0.18 if q.flight else 0.049),z*Vector2(-1 if cos(q.phase)>0 else 1,1))
 c.draw_texture_rect_region(g.picture("wild21"),Rect2(-size/2,size),Rect2(clip[0],clip[1],clip[2],clip[3]))
 c.draw_set_transform(Vector2.ZERO)
 if area not in [2,4,6]: c.draw_rect(FULL,Color(["ffe7aa15","ededa108","ff815225","22266466"][photo.hour]))
 if area in [4,6]:return
 var rain=photo.sky in [1,3]
 var snow=photo.sky==2
 if rain: c.draw_rect(FULL,Color("23557424"))
 if photo.sky==4:
  c.draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(960,0),Vector2(960,600),Vector2(0,600)]),PackedColorArray([Color("ddeeff46"),Color("ddeeff46"),Color("ffffff09"),Color("ffffff09")]))
 for i in range(99 if rain else 68 if snow else 32):
  var left=fposmod(i*327.2+photo.clock*(155 if rain else 25),960)
  var y=fposmod(i*137.2+photo.clock*(720 if rain else 65 if snow else 20),600)
  var tint=Color("effbffb3" if snow or rain else "ffdf88a0" if i%3 else "fffbdab8")
  c.draw_set_transform(Vector2(left,y),-0.2,Vector2(0.8,10) if rain else Vector2(1+i%3,2+i%2))
  c.draw_circle(Vector2.ZERO,1,tint,true,-1,true)
 c.draw_set_transform(Vector2.ZERO)

func frame(dt):
 if view!="lens":return
 f.clock+=dt*(0.36 if f.slow else 1.0)
 if f.assist:follow()
 refresh(0,f)

func follow():
 var pt=pose(f).pt
 f.x=pt.x
 f.y=pt.y

func drag():
 dragging=true
 motion(mouse)

func motion(at):
 if dragging and view=="lens":
  var pt=center_point(f)+((at-FRAME.position)*FULL.size/FRAME.size-MID)/f.zoom
  f.x=clampf(pt.x,40,920)
  f.y=clampf(pt.y,36,564)
  f.assist=false

func assist():
 f.assist=not f.assist
 if f.assist:follow()

func slow():
 f.slow=not f.slow

func zoom():
 f.zoom=1.3 if f.zoom==1.0 else 1.6 if is_equal_approx(f.zoom,1.3) else 1.0

func lens(i):
 animal=i
 spread=i/2
 view="lens"
 dragging=false
 f={"i":i,"clock":0.0,"hour":hour(),"sky":land.weather(),"x":480.0,"y":300.0,"zoom":1.0,"assist":false,"slow":false}
 refresh(0,f)

func shoot():
 if view!="lens": return
 var result=grade(f)
 if result.aim<13: return say("焦点离得太远，点灵兽或试试自动跟焦")
 f.score=result.score
 var best=album.best[f.i]
 improved=best==null or best.score<f.score
 if improved:album.best[f.i]=f.duplicate()
 album.count+=1
 save()
 g.modules.music.chime("confirm")
 page(f,true)

func page(photo,recent=false):
 if photo==null:return
 view="taken" if recent else "page"
 f=photo.duplicate()
 animal=f.i
 spread=f.i/2
 dragging=false
 refresh(0,f)

func export_picture(directory="user://留影/"):
 if view not in ["taken","page"]: return false
 var photo=f.duplicate()
 await RenderingServer.frame_post_draw
 if photo!=f or view not in ["taken","page"]:return false
 var dir=ProjectSettings.globalize_path(directory)
 var base="云岫寻踪-%s-%s-%d"%[d.names[spread],d.species21[animal][0],f.score]
 var file=dir.path_join(base+".png")
 var serial=1
 while FileAccess.file_exists(file):
  serial+=1
  file=dir.path_join("%s-%d.png"%[base,serial])
 if DirAccess.make_dir_recursive_absolute(dir)!=OK or prints[0].view.get_texture().get_image().save_png(file)!=OK:
  say("未能写入留影，请检查保存目录")
  return false
 last_file=file
 say("留影已保存　"+file.get_file())
 return true

func folder():
 if not last_file.is_empty(): OS.shell_show_in_file_manager(last_file)

func book(i):
 view="book"
 dragging=false
 spread=i
 for j in range(2):
  var photo=album.best[i*2+j]
  if photo!=null: refresh(j,photo)

func depart(i):
 animal=i
 spread=i/2
 view="depart"

func route(wait=false):
 if spread>=4 and not g.modules.realm.known(spread):
  open("realm")
  return say("先取得前一处秘境的灵印")
 if wait: land.take_break(d.species21[animal][2])
 g.modules.house.track_wild(spread,d.homes21[spread][animal%2],d.species21[animal][0])

func honors():
 view="honors"

func ready(i):
 return i not in album.awards and (golden if i==3 else known)>=d.mile21[i][1]

func award_photo(i):
 if view!="honors" or not ready(i):return
 album.awards.append(i)
 s.dust+=d.mile21[i][2]
 save()
 g.modules.music.chime("confirm")

func rate(n):
 return "传神" if n>=90 else "生动" if n>=70 else "初见" if n else "待寻"

func window(title,w,h):
 cover("ruin21",Rect2(-1280,-720,2560,1440))
 g.draw_rect(VIEW,Color("05191ccd"))
 var r=Rect2((1280-w)/2.0,(720-h)/2.0,w,h)
 g.draw_rect(r.grow(3),Color("0a191bbb"))
 shade_rect(r,Color("102e2ffa"),Color("1a403dfa"),true)
 g.draw_rect(r,Color("c49d6a99"),false)
 g.draw_rect(r.grow(-5),Color("8fb4ac42"),false)
 center("—  "+title+"  —",r.position.x,r.position.y+47,w,26,GOLD)
 center("×",r.end.x-43,r.position.y+35,36,24,GOLD)
 g.hit(Rect2(r.end.x-49,r.position.y+4,44,42),back)

func draw():
 match view:
  "book": journal()
  "page","taken": still()
  "lens": camera()
  "honors": milestones()
  "depart": directions()

func icon(i,pt,h):
 var r=d.crops21[d.species21[i][1]]
 var w=h*r[2]/float(r[3])
 crop("wild21",Rect2(r[0],r[1],r[2],r[3]),Rect2(pt.x-w/2,pt.y-h/2,w,h))

func journal():
 window("山 野 灵 迹",766,594)
 label("收录　%d /14　传神　%d"%[known,golden],289,152,15,WHITE)
 label(land.time_label(),755,152,15,GOLD,230,HORIZONTAL_ALIGNMENT_RIGHT)
 for i in range(7):
  var left=289+i*101
  var active=spread==i
  var count=2-album.best.slice(i*2,i*2+2).count(null)
  var r=Rect2(left,170,96,31)
  if active: g.draw_rect(r,Color("a7f2de"))
  center("%s %d/2"%[d.names[i],count],left,191,96,12,INK if active else GOLD if r.has_point(mouse) else WHITE)
  g.hit(r,book.bind(i))
 for j in range(2):
  var i=spread*2+j
  var name=d.species21[i]
  var f0=album.best[i]
  var left=288+j*358
  var box=Rect2(left,215,344,353)
  g.draw_rect(box,Color("163a38bc"))
  g.draw_rect(box,Color("a5d0b866"),false)
  var image_box=Rect2(left+9,225,326,204)
  g.draw_rect(image_box,Color("0d292abb"))
  if f0==null: icon(i,image_box.get_center(),155)
  else: g.draw_texture_rect(prints[j].view.get_texture(),image_box,false)
  g.hit(image_box,depart.bind(i) if f0==null else page.bind(f0))
  center(name[0]+"　"+(rate(f0.score)+" %d 分"%f0.score if f0!=null else "宜在"+land.HOURS[name[2]]+"拍摄"),left,451,344,16,GOLD)
  text(name[3],left+22,480,300,15,WHITE)
  if f0!=null: choice("赏图",left+73,522,93,page.bind(f0),false,37,16)
  choice("循迹",left+(178 if f0!=null else 124),522,96,depart.bind(i),true,37,16)
 var available=range(4).filter(ready).size()
 choice("如何拍照",453,589,123,open.bind("manual",18))
 choice("游赏奖励"+(" · %d"%available if available else ""),587,589,141,honors,available>0)
 choice("返回旅途",740,589,127,back)

func directions():
 var q=d.species21[animal]
 var access=spread<4 or g.modules.realm.known(spread)
 window(q[0]+" · "+d.names[spread],700,458)
 icon(animal,Vector2(444,321),167)
 text(q[3],561,284,365,20,GOLD)
 text("现在是"+land.HOURS[hour()]+"。"+("正适合拍摄。" if q[2]==hour() else "任何时辰均可拍照，"+land.HOURS[q[2]]+"更容易得到高分。")+"沿途可能遇敌，战斗后可以回来继续循迹。" if access else "需要先在前一处秘境取得灵印。",334,440,612,18,WHITE)
 choice("图册",391,518,105,back)
 if access and q[2]!=hour(): choice("等到"+land.HOURS[q[2]]+"出发",509,518,196,route.bind(true))
 choice("现在出发" if access else "查看秘境",718,518,162,route,true)

func milestones():
 window("游赏奖励",720,503)
 for i in range(4):
  var q=d.mile21[i]
  var y=199+i*76
  var got=i in album.awards
  label(q[0],332,y+24,19,GOLD)
  label(("传神 " if i==3 else "收录 ")+"%d / %d"%[golden if i==3 else known,q[1]],332,y+51,16,WHITE)
  label("星砂 %d"%q[2],595,y+34,19,WHITE)
  choice("已领取" if got else "领取" if ready(i) else "未达成",781,y+9,152,award_photo.bind(i),ready(i),41,17,ready(i))
 choice("返回图册",555,533,170,back,true)

func camera():
 var q=d.species21[animal]
 window("留影 · "+q[0],754,686)
 label(d.names[spread]+" · "+land.HOURS[f.hour]+" · "+d.skies8[f.sky],299,112,17,WHITE)
 label("宜在"+land.HOURS[q[2]],812,112,17,GOLD,166,HORIZONTAL_ALIGNMENT_RIGHT)
 g.draw_texture_rect(prints[0].view.get_texture(),FRAME,false)
 g.hit(FRAME,drag)
 var grade_now=grade(f)
 var at=FRAME.position+FRAME.size/2+(g.xy(f)-center_point(f))*f.zoom*FRAME.size/FULL.size
 for i in range(1,3):
  var left=FRAME.position.x+FRAME.size.x/3*i
  var y=FRAME.position.y+FRAME.size.y/3*i
  g.draw_line(Vector2(left,FRAME.position.y),Vector2(left,FRAME.end.y),Color("fff4ce66"),1.0,true)
  g.draw_line(Vector2(FRAME.position.x,y),Vector2(FRAME.end.x,y),Color("fff4ce66"),1.0,true)
 var ink=Color("80ffcb" if grade_now.aim>=40 else "fff9cd")
 for i in [-1,1]:
  for j in [-1,1]:
   var p=at+Vector2(i,j)*68
   if FRAME.has_point(p):
    var pts=PackedVector2Array([p-Vector2(i*21,0),p,p-Vector2(0,j*21)])
    g.draw_polyline(pts,Color("11222c83"),4.3,true)
    g.draw_polyline(pts,ink,2.2,true)
 g.draw_arc(at,7.5,0,TAU,28,ink,2.2,true)
 g.draw_rect(Rect2(315,145,213,35),Color("051e26ba"))
 center("跟焦中　·　等它起身" if f.assist else "此刻传神　·　快拍" if grade_now.score>=90 else "点灵兽　·　移动焦框" if grade_now.aim<39 else "已对焦　·　留意姿态",315,169,213,17,GOLD)
 g.draw_rect(Rect2(818,145,147,35),Color("051e26ba"))
 label("姿态",828,169,17,GOLD)
 var pose_value=pose(f).lift
 meter(876,159,78,8,pose_value,1,Color("ffdc76" if pose_value>0.8 else "aedcc8"))
 center("点灵兽移动焦框，等姿态条变金时拍下。也可用方向键、空格或跟焦。",288,589,700,16,WHITE)
 choice("%.1f× 焦距"%f.zoom,312,621,128,zoom,f.zoom>1)
 choice("慢镜中" if f.slow else "慢镜",451,621,100,slow,f.slow)
 choice("跟焦中" if f.assist else "自动跟焦",562,621,124,assist,f.assist)
 choice("拍下 · 空格",698,621,151,shoot,true)
 choice("图册",861,621,101,book.bind(spread))

func still():
 var q=d.species21[animal]
 var stats=grade(f)
 window("%s · %s %d 分"%[q[0],rate(f.score),f.score],743,682)
 g.draw_texture_rect(prints[0].view.get_texture(),Rect2(313,92,654,408.75),false)
 center("对焦 %d/45　　　大小 %d/20　　　姿态 %d/25　　　时辰 %d/10"%[stats.aim,stats.scale,stats.stance,stats.light],306,533,669,17,GOLD)
 center(q[4] if stats.stance>=19 else "试着对准灵兽身体中央。" if stats.aim<40 else "切换焦距，让它占画面高度的一半。" if stats.scale<16 else "等右上角姿态条变金。",304,565,672,17,WHITE)
 center("已更新最佳留影" if view=="taken" and improved else "最佳留影　%d 分"%album.best[animal].score,316,595,646,16,GOLD)
 choice("返回图册",360,623,127,back)
 choice("再拍一张" if view=="taken" else "循迹",499,623,125,lens.bind(animal) if view=="taken" else depart.bind(animal))
 choice("保存图片",637,623,134,export_picture,true)
 choice("打开目录",783,623,130,folder,false,39,17,not last_file.is_empty())

func wildlife(i,p):
 var species=d.species21[i][1]
 var at=elapsed*1.3+i
 var flight=species in [1,2]
 var lift=23+9*sin(at*2) if flight else maxf(0,sin(at*2.4))**3*8
 g.draw_set_transform(p+Vector2(sin(at)*13,-lift-32),0.06*sin(at*2),Vector2(-1 if cos(at)>0.05 else 1,1))
 icon(i,Vector2.ZERO,59 if flight else 55)
 g.draw_set_transform(Vector2.ZERO)
