extends "res://album.gd"

const PROLOGUE=[
 ["伞骨上的蓝线，又多了一个结。梦里那座桥，怎么也望不到尽头。","楼下传来沈婆婆的声音。"],
 ["听澜，替我去听泉谷采两株月露草。露水还没干，脚下当心。"],
 [],["叶尖还挂着水。把草药分成两包，另一包给听竹涧的采药人。"],
 ["别过来！竹叶背后还有一只青芽灵。","靠着我，先把血止住。","那把伞……你是沈家的人？"],
 ["看，洞口有一道新裂纹。你手里的伞柄，正好能抵进去。","石缝里竟然有块玉，背面刻着……沈听澜。"],
 ["让我看清楚……玉背这行小字，是你母亲教我刻的。","可那块石碑已经立了七百年。"]
]
var dialogue=[]
var line=0
var heading=0
var walking=false
var elapsed=0.0
var near={}
var roads=[]
var objects=[]
var map_id=-1

func _ready():
 font.font_names=PackedStringArray(["KaiTi","Microsoft YaHei","SimSun"])
 init_game()
 get_window().files_dropped.connect(import_html)
 add_child(audio)
 audio.stream=load("res://music/00.mp3")
 audio.finished.connect(audio.play)
 audio.volume_db=-16
 audio.play()
 audio.stream_paused=not s.music
 screen="title"
 get_window().title="云岫寻踪 · 万物有灵"

func prepare():
 map_id=s.area
 var area=db.maps[s.area]
 roads=[]
 objects=[]
 for e in area.lines: roads.append([xy(e.a),xy(e.b),e.r])
 for o in area.things:
  var obj=o.duplicate()
  obj.key="%d:%d"%[s.area,o.id]
  objects.append(obj)
  if o.type==15:
   var end=xy(o)
   var start=xy(area.things[0])
   for edge in roads:
    var point=Geometry2D.get_closest_point_to_segment(end,edge[0],edge[1])
    if point.distance_to(end)<start.distance_to(end): start=point
   roads.append([start,end,37])
 for j in range(6):
  var e=roads[j*7%roads.size()]
  var at=e[0].lerp(e[1],0.62)
  objects.append({"type":19 if j%3!=2 else 20,"key":"grass%d:%d"%[s.area,j],"x":at.x,"y":at.y,"n":j})
 objects.append({"type":10,"key":"exit","x":area.end[0],"y":area.end[1]})

func walkable(p):
 if not Rect2(0,0,1536,1024).has_point(p): return false
 for e in roads:
  if Geometry2D.get_closest_point_to_segment(p,e[0],e[1]).distance_to(p)<=e[2]: return true
 return false

func plot_point():
 if s.phase==4 and s.area==3: return Vector2(764,604)
 if s.phase==5 and s.area==4: return Vector2(774,666)
 if s.phase==7 and s.step<35:
  var q=db.scenes9[s.step]
  if q.area==s.area: return xy(q.pos)
 return Vector2.INF

func town_plot():
 if s.phase==2 and s.leaf>=2: s.phase=3
 if s.phase in [0,1,3,6] or (s.phase==7 and s.step<35 and db.scenes9[s.step].area<0):
  talk()
 elif s.phase==2: visit(0)
 else: track()

func talk():
 dialogue=PROLOGUE[s.phase] if s.phase<7 else db.scenes9[s.step].lines
 line=0
 screen="dialogue"

func forward(choice=-1):
 if line+1<dialogue.size():
  line+=1
  return
 if s.phase==4:
  begin(5,1,1,"plot")
  return
 if s.phase==3: s.leaf-=2
 if s.phase==7:
  var q=db.scenes9[s.step]
  if q.choice!=null and choice<0: return
  if choice>=0 and q.choice!=null: s.choices[str(int(s.step))]=q.choice[choice]
  if q.foe!=null:
   begin(q.foe.type,q.foe.n,q.foe.get("size",1),"plot")
   if q.foe.has("el"): mobs[0].el=q.foe.el
   return
 advance()

func interact():
 if pos().distance_to(plot_point())<110:
  talk()
  return
 if near.is_empty(): return message("走近草药、宝箱或敌人后按空格")
 var o=near
 near={}
 if o.type==10: return open_page(8)
 if o.type==17: return visit(3)
 if o.type==14:
  for other in objects:
   if other.type==14 and other.key!=o.key:
    s.pos=[other.x,other.y]
    target=Vector2.INF
    message("阵法共鸣")
    store_slot()
    return
 if o.type==15 and count_done(s.area,13)<2: return message("点亮此地两座灵台后再来")
 if o.type in [4,5,6,7]:
  begin(o.type,o.n,1 if o.type!=7 else 3,o.key)
  return
 s.done[o.key]=true
 match int(o.type):
  19,20:
   s.picked+=1
   if o.type==19:
    s.leaf+=2
    var id=[12,13,14,15,28,29][(int(s.picked)+int(s.area)*2)%6]
    s.items[id]+=2 if 148 in s.wear[s.lead] else 1
    if s.phase==2: s.phase=3
    message("月露草 +2　"+db.bagItems[id].name)
   else:
    s.ore+=2
    message("青晶矿 +2")
   s.done[o.key]=s.time+60
  8,16:
   var id=o.get("n",18+int(s.area)*6+int(o.id))
   if id not in s.owned: s.owned.append(id)
   s.cash+=45
   message("获得 "+db.gear[id][0]+"　铜钱 +45")
  13:
   message("灵台亮起，寻找本境秘匣")
  15:
   s.dust+=80
   message("收下灵印　星砂 +80")
  9,11:
   rest()
   s.items[0]+=1
   message("灵泉洗尘　精与神恢复")
  _:
   s.dust+=20
   message("星砂 +20")
 store_slot()

func _process(dt):
 elapsed+=dt
 timer-=dt
 preview=max(0,preview-dt)
 audio.stream_paused=not s.music
 sync_music()
 if map_id!=s.area: prepare()
 if screen=="field":
  s.time+=dt
  s.incense=max(0,s.incense-dt)
  var dir=Input.get_vector("ui_left","ui_right","ui_up","ui_down")
  dir+=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
  if dir.length()>0.01: target=Vector2.INF
  elif target.is_finite():
   if pos().distance_to(target)<7: target=Vector2.INF
   else: dir=target-pos()
  walking=dir.length()>0.01
  if walking:
   heading=posmod(roundi(atan2(dir.x,dir.y)*4/PI),8)
   var delta=dir.normalized()*min(dt,0.05)*(360 if Input.is_key_pressed(KEY_SHIFT) else 223)
   var p=pos()
   for v in [Vector2(delta.x,0),Vector2(0,delta.y)]:
    if walkable(p+v): p+=v
   if p==pos(): target=Vector2.INF
   s.pos=[p.x,p.y]
  locate()
  if s.incense<=0:
   for o in objects:
    if o.type not in [4,5,6] or not available(o): continue
    var dist=pos().distance_to(xy(o))
    if dist>135: continue
    if dist<33:
     target=Vector2.INF
     begin(o.type,o.n,1,o.key)
     break
    var dest=xy(o).move_toward(pos(),dt*65)
    if walkable(dest):
     o.x=dest.x
     o.y=dest.y
 elif screen=="fight": tick_fight(dt)
 queue_redraw()

func locate():
 near={}
 var d=90.0
 for o in objects:
  if not available(o): continue
  var dist=pos().distance_to(xy(o))
  if dist<d:
   near=o
   d=dist

func available(o):
 if o.type in [19,20]: return s.done.get(o.key,0)<=s.time
 return not s.done.has(o.key)

func _input(e):
 if e is InputEventMouseMotion: cursor=e.position
 if e is InputEventMouseButton and e.pressed:
  if e.button_index==MOUSE_BUTTON_LEFT:
   for j in range(zones.size()-1,-1,-1):
    if zones[j][0].has_point(e.position):
     zones[j][1].call()
     zones.clear()
     return
   if screen=="field": target=e.position/SCALE_MAP
   elif screen=="dialogue": forward()
  elif screen=="album" and e.button_index in [4,5]: shift(1 if e.button_index==5 else -1)
  return
 if not e is InputEventKey or not e.pressed or e.echo: return
 var k=e.keycode
 if screen=="title":
  if k in [KEY_ENTER,KEY_SPACE]: close_book()
  return
 if screen=="dialogue":
  if k in [KEY_SPACE,KEY_ENTER]: forward()
  return
 if screen=="fight":
  if k==KEY_A: toggle_auto()
  if k==KEY_SPACE: perform(basic())
  return
 if k==KEY_ESCAPE:
  if screen=="field": open_page(0)
  else: close_book()
  return
 if k==KEY_F5:
  if store_slot(): message("行迹已记下")
  return
 var keys=[KEY_T,KEY_I,KEY_B,KEY_Y,KEY_U,KEY_L,KEY_P,KEY_C,KEY_M]
 if k in keys:
  open_page(keys.find(k))
  return
 if screen=="field":
  if k in [KEY_SPACE,KEY_ENTER]: interact()
  if k==KEY_N: track()
 elif screen=="album":
  if k==KEY_Q: select_person((hero+1)%party_size())
  if k==KEY_UP: shift(-1)
  if k==KEY_DOWN: shift(1)
  if k in [KEY_LEFT,KEY_RIGHT] and page in [1,2,3,7]:
   choose_cat(posmod(cat+(1 if k==KEY_RIGHT else -1),6))
  if k==KEY_ENTER and options():
   var i=options()[row]
   match page:
    1: consume(i)
    2: obtain(i)
    3:
     if cat: learn(i)
     else: cast_preview()
    7: purchase(i)

func _draw():
 zones.clear()
 match screen:
  "title":
   draw_texture_rect(picture("sky26"),Rect2(Vector2.ZERO,SIZE),false)
   portrait(0,Rect2(716,28,356,682))
   txt("云 岫 寻 踪",134,217,76)
   txt("听 泉 谷　 ·　 万 物 有 灵",164,281,26)
   button("启 程　 /　继续旅途",178,381,307,close_book,false,54)
   button("读取行卷",178,456,307,open_page.bind(6))
   txt("将 28.0 普通存档 JSON 拖到此处导入空卷",118,568,19)
  "field": field()
  "dialogue":
   field()
   zones.clear()
   box(82,446,1116,239,true)
   var who=[2,2,2,2,1,1,3][s.phase] if s.phase<7 else db.scenes9[s.step].who
   txt(CAST[who] if line%2==0 else CAST[0],122,492,29,GOLD)
   para(dialogue[line],122,541,1010,24,WHITE)
   var choice=db.scenes9[s.step].choice if s.phase==7 else null
   if line==dialogue.size()-1 and choice!=null:
    for j in range(choice.size()): button(choice[j],155+495*j,617,466,forward.bind(j))
   else: txt("空格　继续  ›",988,652,20,GOLD)
  "album": book()
  "fight": fight_view()
 if timer>0:
  box(248,13,784,52,true)
  txt(toast,258,47,21,GOLD,764,HORIZONTAL_ALIGNMENT_CENTER)

func field():
 draw_texture_rect(picture(db.scenes[s.area]),Rect2(Vector2.ZERO,SIZE),false)
 if raining():
  draw_rect(Rect2(Vector2.ZERO,SIZE),Color("1f425342"))
  for i in range(130):
   var pt=Vector2(fmod(113*i-elapsed*90+128000,1280),fmod(59*i+elapsed*540,720))
   draw_line(pt,pt+Vector2(-3,15),Color("cbecff8b"))
 if s.area>=3 and count_done(s.area,13)==2:
  draw_dashed_line(roads[-1][0]*SCALE_MAP,roads[-1][1]*SCALE_MAP,GOLD,3,9)
 if s.done.has("lit"+str(int(s.area))):
  for e in roads: draw_line(e[0]*SCALE_MAP,e[1]*SCALE_MAP,Color("ffe493a0"),3)
 for o in objects:
  if not available(o): continue
  var c=xy(o)*SCALE_MAP
  if o.type<12:
   var r=db.boxes[o.type]
   draw_texture_rect_region(picture("sprites"),Rect2(c-Vector2(28,52),Vector2(56,57)),Rect2(r[0],r[1],r[2],r[3]))
  elif o.type in [13,14,15,17]:
   draw_circle(c,20,INK)
   txt({13:"灯",14:"阵",15:"匣",17:"竹"}[o.type],c.x-11,c.y+8,22,GOLD)
  elif o.type==19: thing_icon([12,13,14,15,28,29][(int(s.picked)+1+int(s.area)*2)%6],c,44)
  else: tile("icons26",6 if o.type==20 else 7,4,6,c,35)
  if o==near: draw_arc(c,32,0,TAU,44,GOLD,2,true)
 if plot_point().is_finite():
  var c=plot_point()*SCALE_MAP
  draw_circle(c,25,Color("14545c"))
  txt("缘",c.x-12,c.y+9,26,GOLD)
 var feet=pos()*SCALE_MAP
 draw_set_transform(feet,0,Vector2(1,0.3))
 draw_circle(Vector2.ZERO,27,Color("142f3577"))
 draw_set_transform(feet,0,Vector2(-1 if heading>4 else 1,1))
 var frame=[1,0,2,0][int(elapsed*10)%4] if walking else 0
 tile(["steps","girlwalk","hanwalk","zhaowalk"][s.lead],mini(heading,8-heading)*3+frame,3,5,Vector2(0,-45),94)
 draw_set_transform(Vector2.ZERO)
 box(18,18,396,90,true)
 txt(db.names[s.area]+"　"+("雨" if raining() else "晴")+"　 等级 %d"%s.level,38,53,25,GOLD)
 txt("N　"+objective(),39,87,19,WHITE)
 button("仙册 Esc",1120,20,142,open_page.bind(0))
 button("云桥镇 C",1120,70,142,open_page.bind(7))
 button("山河 M",1120,120,142,open_page.bind(8))
 box(245,658,790,49,true)
 var hint="WASD 行走　Shift 疾行　空格 交互　I 行囊　B 装备　F5 存档"
 if pos().distance_to(plot_point())<110: hint="空格　"+objective()
 elif not near.is_empty():
  var t=near.type
  hint="空格　"+(db.titles[t] if t<12 else ("采药" if t==19 else ("采矿" if t==20 else {13:"点灯",14:"传送",15:"秘匣",17:"进入听竹涧"}.get(int(t),"调查"))))
 txt(hint,254,690,20,GOLD,770,HORIZONTAL_ALIGNMENT_CENTER)
