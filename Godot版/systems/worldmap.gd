extends "res://systems/page.gd"
## 天下图只管选址与预览；通行、抵达与存档统一交给 travel。
# 依照实走顺序排列，前三个位置与双城版保持一致。
const IDS=["cloud","road","gate","ferry","egret"]
const NAMES=["云桥镇","旧驿道","丹枫关","芦湾渡路","白鹭汀"]
const VISTAS=["bridge","travel_postroad","travel_danfeng","travel_ferry","travel_egret"]
const SIGNS=["城","野","关","渡","汀"]
const KINDS=["水乡  ·  市镇","山途  ·  驿路","山城  ·  关隘","芦湾  ·  水路","水乡  ·  沙汀"]
const VERSE=["一桥烟柳，两岸人家。","出亭往东，枫色渐浓。","城门临涧，炉火映枫。","雁过芦花，船听潮声。","一汀白鹭，半岸灯明。"]
const RETURN_NOTES=["可直达长街","沿驿路步行入关","已到访 · 可直达关内","已到访 · 可直达渡路","已到访 · 可直达汀上"]
# 牌额、实景、到访标章均可点选；两段山路与一段水路按画上坐标描点。
const SIGNS_AT=[Vector2(240,361),Vector2(530,250),Vector2(836,74),Vector2(709,294),Vector2(666,441)]
const SITES=[Rect2(130,391,235,155),Rect2(455,278,157,109),Rect2(747,105,186,104),Rect2(724,327,196,84),Rect2(610,468,356,148)]
const STOPS=[
 Vector2(354,486),Vector2(399,466),Vector2(396,452),Vector2(408,443),Vector2(472,434),Vector2(501,414),Vector2(477,394),Vector2(499,375),Vector2(543,361),
 Vector2(595,345),Vector2(632,333),Vector2(623,320),Vector2(638,308),Vector2(710,294),Vector2(682,276),Vector2(704,259),Vector2(793,253),Vector2(822,236),Vector2(796,230),Vector2(836,209),
 Vector2(855,223),Vector2(901,231),Vector2(908,248),Vector2(935,261),Vector2(941,268),Vector2(915,281),Vector2(859,294),Vector2(853,301),Vector2(876,315),Vector2(833,330),Vector2(824,347),Vector2(797,375),
 Vector2(824,398),Vector2(882,406),Vector2(853,422),Vector2(794,434),Vector2(784,449),Vector2(841,473),Vector2(830,496),Vector2(792,510),Vector2(770,535)]
const WAYPOINTS=[0,8,19,31,40]
const CONFIRM=Rect2(1005,536,220,50)
const CINNABAR=Color("9c3827")
const PINE=Color("184641")
const LINEN=Color("fff4d6")
const BRASS=Color("c49d54")
var selected=0
var lettering=SystemFont.new()
var previews={}
var background=""
var lit_at=0.0
var lengths=PackedFloat32Array([0.0])
var travel:
 get: return g.modules.travel

func _init(game):
 super(game)
 lettering.font_names=PackedStringArray(["KaiTi","STKaiti","Noto Serif CJK SC","SimSun"])
 lettering.font_weight=700
 # 按实际路程匀速行进，避免弯道密集处的萤光骤快骤慢。
 for i in range(1,STOPS.size()):
  lengths.append(lengths[i-1]+STOPS[i-1].distance_to(STOPS[i]))

func enter(_arg):
 preview(maxi(0,IDS.find(travel.location())))
 if not background:
  background="sky26"
  for key_name in ["travel_atlas_east","travel_atlas"]:
   if ResourceLoader.exists("res://assets/"+key_name+".webp"):
    background=key_name
    break

func preview(i):
 selected=i
 lit_at=elapsed

func first_visit(id):
 if id=="gate" or not travel.can_go("gate"): return "先从旧驿道东行入关"
 if id=="ferry" or not travel.can_go("ferry"): return "从丹枫关东口走上渡路"
 return "从芦湾渡路去白鹭汀"

func depart():
 if g.screen!="mode" or g.current!="worldmap": return
 var id=IDS[selected]
 if not travel.can_go(id):
  say(first_visit(id))
  return
 travel.go(id)

func key(k):
 match k:
  KEY_ESCAPE,KEY_4: back()
  KEY_RIGHT,KEY_UP,KEY_LEFT,KEY_DOWN:
   preview(cycle(selected+(1 if k in [KEY_RIGHT,KEY_UP] else -1),IDS.size()))
   g.modules.music.chime()
  KEY_ENTER,KEY_KP_ENTER,KEY_SPACE: depart()

func click(_at,button,pressed):
 if pressed and button==MOUSE_BUTTON_RIGHT: back()

func inscription(t,center_x,baseline,w,size,c):
 g.draw_string(lettering,Vector2(center_x-w/2.0,baseline),t,HORIZONTAL_ALIGNMENT_CENTER,w,size,c)

func signature():
 inscription("天 下 图",151,87,248,48,PINE)
 jade_box(Rect2(258,40,27,54),CINNABAR,Color("edc499"),3)
 center("云",258,62,27,17,LINEN)
 center("岫",258,84,27,17,LINEN)
 var here=IDS.find(travel.location())
 var place=NAMES[here] if here>=0 else g.modules.cloud.location(s)
 label("所在  ·  "+place,56,127,19,INK)

func pin(i,here):
 var pos=SIGNS_AT[i]
 var half=82 if IDS[i]=="ferry" else 71
 var r=Rect2(pos-Vector2(half,23),Vector2(2*half,46))
 var region=SITES[i].merge(r.grow(5))
 var active=selected==i
 var locked=not travel.can_go(IDS[i])
 var badge=Rect2(r.end.x+5,pos.y-15,52 if here else 66,30)
 var hot=region.has_point(mouse) or ((here or locked) and badge.has_point(mouse))
 var fill=PINE if active else (Color("eff0e2") if locked else LINEN)
 var ink=LINEN if active else (JADE_SOFT if locked else PINE)
 if active or hot:
  var wave=0.0 if g.prefs[3] else 2.0*sin(elapsed*3.0)
  jade_box(r.grow(4+wave),Color("fff7bd3c"),Color("fff2b4"),10,2)
 jade_box(r,fill,BRASS if active or hot else Color("927442"),6,2)
 jade_box(Rect2(r.position.x+11,pos.y-14,28,28),JADE_SOFT if locked else CINNABAR,LINEN,4)
 center(SIGNS[i],r.position.x+11,pos.y+6,28,17,LINEN)
 inscription(NAMES[i],pos.x+16,pos.y+8,2*half-49,23,ink)
 if here or locked:
  jade_box(badge,CINNABAR if here else Color("425250"),LINEN,4)
  center("在此" if here else "未到访",badge.position.x,pos.y+5,badge.size.x,15,LINEN)
  g.hit(badge,preview.bind(i))
 g.hit(region,preview.bind(i))

func path_light():
 if g.prefs[3]: return
 var here=IDS.find(travel.location())
 if here<0: here=0
 if here==selected: return
 var a=lengths[WAYPOINTS[here]]
 var b=lengths[WAYPOINTS[selected]]
 var span=absf(b-a)
 var distance=fposmod((elapsed-lit_at)*204.0,span+130.0)
 if distance>=span: return
 var at=move_toward(a,b,distance)
 var i=clampi(lengths.bsearch(at),1,STOPS.size()-1)
 var p=STOPS[i-1].lerp(STOPS[i],inverse_lerp(lengths[i-1],lengths[i],at))
 g.modules.cloud.glow(p,Vector2(13,13))

func hint():
 match selected:
  0:
   if x.travel.letter and not x.travel.replied: return ["阿栎的家书还在身边。","去长街桥头捎个平安。"]
   return ["长街听书，药铺备药。","东埠渡口有小摊。"]
  1:
   if x.travel.boots: return ["穿好钉底靴上滴水阶，","抄近路直抵关内铁铺。"]
   if x.travel.ore: return ["西回云桥，东入丹枫关。","带青晶矿去关里问问。"]
   return ["西回云桥，东入丹枫关。","山路上留心青晶矿。"]
  2:
   if x.travel.visited and not travel.can_go("ferry"): return ["从铁铺旁的东口出关，","下山就能听见船声。"]
   return ["客栈有热汤，铁铺里","能置办上山的行装。"]
  3:
   if x.travel.get("rubbing",false) and not x.travel.get("relit",false): return ["木桩上的那行字，","说给汀上的青禾听吧。"]
   if x.travel.get("lamp",false) and not x.travel.get("rubbing",false): return ["提起萤纹纸灯，","照一照苇丛里的木桩。"]
   if x.travel.get("egret_seen",false) and not x.travel.get("stencil",false): return ["涨水冲走的旧灯版，","或许搁浅在莲花灯下。"]
   if x.travel.get("relit",false): return ["渡头新添了一盏灯，","留给晚归的船。"]
   return ["一头接着丹枫关，","另一头通往白鹭汀。"]
  _:
   if x.travel.get("stencil",false) and not x.travel.get("hung",false): return ["旧灯版上刻着青禾的名。","去纸灯坊旁找她。"]
   if x.travel.get("rubbing",false) and not x.travel.get("relit",false): return ["渡路上刻的那行字，","制灯人青禾或许认得。"]
   if x.travel.get("relit",false) and x.travel.get("hung",false): return ["一盏在汀上，一盏在渡头。","起了雾也认得归路。"]
   if x.travel.get("relit",false): return ["青禾在渡头留了盏灯，","还惦着爹刻的旧灯版。"]
   return ["汀上有家纸灯坊，","一盏纸灯能照见旧纹。"]

# 场景缩到小窗时细密的瓦纹会闪烁。每地只做一次等比缩略，不动原图。
func vista_image(key):
 if not previews.has(key):
  if not ResourceLoader.exists("res://assets/"+key+".webp"): return g.picture(background)
  var img=g.picture(key).get_image()
  if not img or img.is_empty() or (img.is_compressed() and img.decompress()!=OK): return g.picture(key)
  var ratio=222.0/126.0
  var w=mini(img.get_width(),roundi(img.get_height()*ratio))
  var h=mini(img.get_height(),roundi(w/ratio))
  var image=img.get_region(Rect2i((img.get_width()-w)/2,(img.get_height()-h)/2,w,h))
  image.resize(222,126,Image.INTERPOLATE_LANCZOS)
  previews[key]=ImageTexture.create_from_image(image)
 return previews[key]

func detail():
 var r=Rect2(979,100,272,520)
 jade_box(r,Color("fff9e8f3"),Color("9a7843"),8,2)
 jade_box(r.grow(-6),Color.TRANSPARENT,Color("cbaf78"),4)
 for sx in [1,-1]:
  g.draw_set_transform(Vector2(r.position.x if sx==1 else r.end.x,r.position.y),0,Vector2(sx,1))
  pic("corner",-5,-5,84,84)
 g.draw_set_transform(Vector2.ZERO)
 center(KINDS[selected],989,146,252,17,GOLD)
 inscription(NAMES[selected],1115,196,231,38,PINE)
 var vista=Rect2(1004,219,222,126)
 g.draw_texture_rect(vista_image(VISTAS[selected]),vista,false)
 g.draw_rect(vista,Color("977846"),false,2)
 center(VERSE[selected],987,386,256,19,INK)
 var lines=hint()
 for i in range(lines.size()): center(lines[i],994,422+27*i,242,17,JADE_SOFT)
 var id=IDS[selected]
 var locked=not travel.can_go(id)
 var here=travel.location()==id
 var note=first_visit(id) if locked else ("你正身在此处" if here else RETURN_NOTES[selected])
 center(note,990,513,250,17,CINNABAR if locked else GOLD)
 if locked:
  jade_box(CONFIRM,Color("e1e5dc"),Color("9eaa99"),6)
  center("尚不能直达",1005,568,220,20,JADE_SOFT)
 else:
  jade_primary("继续游历" if here else "前往"+NAMES[selected],1005,536,220,depart,50,20)

func draw():
 pic(background,0,0,1280,720)
 signature()
 path_light()
 for i in range(IDS.size()): pin(i,travel.location()==IDS[i])
 detail()
 var foot=Rect2(0,638,1280,82)
 g.modules.cloud.gradient("atlas-foot",foot,[Color("123c3a00"),Color("123c3ade")],1,[0,0.8])
 label("方向键或点击地名选址 　 回车前往 　 Esc 返回",42,696,18,Color("fff9e5"))
 choice("收起天下图",1042,658,146,back,false,40,17)
