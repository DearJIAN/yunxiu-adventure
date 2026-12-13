extends Node2D

const LAND = preload("res://assets/valley.webp")
const WALK = preload("res://assets/steps.webp")
const GOODS = preload("res://assets/market28.webp")
const SAVE = "user://valley-v1.json"
const START = Vector2(635, 600)
const HERB = Vector2(652, 452)
const GATE = Vector2(693, 153)
const PATHS = [
 [Vector2(635,720), START, Vector2(640,510), Vector2(678,420), Vector2(629,327), Vector2(645,238), GATE],
 [Vector2(640,510), Vector2(817,468), Vector2(925,377), Vector2(1045,282), Vector2(1144,238)],
 [Vector2(640,510), Vector2(438,511), Vector2(256,397), Vector2(193,320), Vector2(397,237), Vector2(630,264)]
]
var feet := START
var heading := 0
var elapsed := 0.0
var walking := false
var journal := false
var stage := 0
var notice := ""
var timeout := 0.0
var font := SystemFont.new()

func _ready():
 font.font_names = PackedStringArray(["KaiTi","Microsoft YaHei","SimSun"])
 if FileAccess.file_exists(SAVE):
  var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
  if data is Dictionary and data.has_all(["x","y","stage"]):
   var candidate := Vector2(float(data.x), float(data.y))
   if passable(candidate):
    feet = candidate
    stage = clampi(int(data.stage),0,2)

func passable(p: Vector2) -> bool:
 if not Rect2(40,102,1200,601).has_point(p):
  return false
 for path in PATHS:
  for i in range(1,path.size()):
   if Geometry2D.get_closest_point_to_segment(p,path[i-1],path[i]).distance_to(p)<54:
    return true
 return false

func record():
 var file = FileAccess.open(SAVE,FileAccess.WRITE)
 if not file:
  notify("记录失败")
  return
 file.store_string(JSON.stringify({"x":feet.x,"y":feet.y,"stage":stage}))
 file.close()
 notify("行迹已记下")

func notify(words: String):
 notice=words
 timeout=2.0

func interact():
 if stage==0 and feet.distance_to(HERB)<82:
  stage=1
  record()
  notify("采得白蕊草　按 B 查看行囊")
 elif stage==1 and feet.distance_to(GATE)<94:
  stage=2
  record()
  notify("守门人收下草药，把一块桂花糕放进了你的行囊。")
 else:
  notify(["沿石径向北，寻找白蕊草","沿石径向北，将药草带到山门","山门已送药，按 B 查看回礼"][stage])

func _unhandled_key_input(e):
 if not e.pressed or e.echo:
  return
 match e.keycode:
  KEY_B, KEY_ESCAPE: journal=not journal
  KEY_F5: record()
  KEY_SPACE:
   if not journal:
    interact()

func _process(dt):
 elapsed+=dt
 timeout-=dt
 var dir := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
 dir+=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
 walking=not journal and dir.length_squared()>0.01
 if walking:
  heading=posmod(roundi(atan2(dir.x,dir.y)*4/PI),8)
  var delta=dir.normalized()*dt*(285 if Input.is_key_pressed(KEY_SHIFT) else 172)
  for part in [Vector2(delta.x,0),Vector2(0,delta.y)]:
   if passable(feet+part):
    feet+=part
 queue_redraw()

func plaque(rect: Rect2):
 draw_rect(rect,Color("0d343be8"))
 draw_rect(rect.grow(-4),Color("dcc692"),false,1.2)

func label_at(text: String,at: Vector2,size=23):
 draw_string(font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("fff1c7"))

func item(n: int, pos: Vector2, side: float):
 var cell=GOODS.get_size()/4
 draw_texture_rect_region(GOODS,Rect2(pos-Vector2.ONE*side/2,Vector2.ONE*side),Rect2(Vector2(n%4,floori(n/4.0))*cell,cell))

func _draw():
 draw_texture_rect(LAND,Rect2(0,0,1280,720),false)
 if stage<2:
  var target=HERB if stage==0 else GATE
  draw_arc(target,29+sin(elapsed*3)*4,0,TAU,48,Color("ffdf86"),2,true)
  if stage==0:
   item(8,target+Vector2(0,sin(elapsed*3)*4),52)
  else:
   plaque(Rect2(634,83,120,42))
   label_at("送药",Vector2(670,112),21)
 draw_set_transform(feet,0,Vector2(1,0.27))
 draw_circle(Vector2.ZERO,33,Color("142f3566"))
 var cell=WALK.get_size()/Vector2(3,5)
 var frame=[1,0,2,0][int(elapsed*10)%4] if walking else 0
 var row=mini(heading,8-heading)
 var height=108+sin(elapsed*3)
 var width=height*cell.x/cell.y
 draw_set_transform(feet,0,Vector2(-1 if heading>4 else 1,1))
 draw_texture_rect_region(WALK,Rect2(-width/2,-height,width,height),Rect2(Vector2(frame,row)*cell,cell))
 draw_set_transform(Vector2.ZERO)
 plaque(Rect2(22,20,310,94))
 label_at("听 泉 谷",Vector2(44,60),31)
 label_at(["沿溪采一株白蕊草","将白蕊草送往北面山门","山门赠糕　此行已毕"][stage],Vector2(44,94),21)
 plaque(Rect2(735,648,523,51))
 label_at("WASD 行走　Shift 疾行　空格 交互　B 行囊　F5 存档",Vector2(751,681),19)
 if journal:
  draw_rect(Rect2(0,0,1280,720),Color("081e2d77"))
  plaque(Rect2(365,164,550,371))
  label_at("行 囊　·　沈听澜",Vector2(413,225),30)
  if stage:
   item(8 if stage==1 else 12,Vector2(640,340),164)
  label_at(["行囊尚空","白蕊草　溪边新采，须趁露水未干送去。","桂花方糕　门前老树落的花，蒸进了糕里。"][stage],Vector2(410,465),22)
  label_at("B / Esc  收起",Vector2(733,508),18)
 if timeout>0:
  plaque(Rect2(324,552,632,56))
  label_at(notice,Vector2(348,589),21)
