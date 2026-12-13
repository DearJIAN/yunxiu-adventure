extends RefCounted
## Shared drawing and input contract for full-screen scenes. The root owns game state.
const INK=Color("153c48")
const GOLD=Color("ffe8ad")
const WHITE=Color("ebfff8")
const JADE=Color("287e78")
const PAPER=Color("e6f5ea")
const VIEW=Rect2(0,0,1280,720)
var g
var s: Dictionary:
 get: return g.s
var x: Dictionary:
 get: return g.s.ext
var d: Dictionary:
 get: return g.db
var elapsed: float:
 get: return g.elapsed
var mouse: Vector2:
 get: return g.cursor

func _init(game):
 g=game

func enter(_arg):
 pass

func frame(_dt):
 pass

func key(k):
 if k==KEY_ESCAPE: back()

func release(_k):
 pass

func motion(_at):
 pass

func click(_at,_button,_pressed):
 pass

func draw():
 pass

func back():
 g.leave_mode()

func save():
 return g.store_slot()

func say(t):
 g.message(t)

func open(id,arg=null):
 g.open_mode(id,arg)

func label(t,left,y,size=22,c=INK,w=-1,align=HORIZONTAL_ALIGNMENT_LEFT):
 g.txt(t,left,y,size,c,w,align)

func center(t,left,y,w,size=22,c=INK):
 label(t,left,y,size,c,w,HORIZONTAL_ALIGNMENT_CENTER)

func text(t,left,y,w,size=21,c=INK):
 g.para(t,left,y,w,size,c)

func panel(left,y,w,h,dark=false):
 g.box(left,y,w,h,dark)

func btn(t,left,y,w,fn,active=false,h=40):
 g.button(t,left,y,w,fn,active,h)

func pic(name,left,y,w,h,tint=Color.WHITE):
 g.draw_texture_rect(g.picture(name),Rect2(left,y,w,h),false,tint)

func crop(name,source,dest,tint=Color.WHITE):
 g.draw_texture_rect_region(g.picture(name),dest,source,tint)

func part(name,id,cols,rows,dest,tint=Color.WHITE):
 var cell=g.picture(name).get_size()/Vector2(cols,rows)
 crop(name,Rect2(cell*Vector2(id%cols,int(id/cols)),cell),dest,tint)

func backdrop(name="sky26",shade=0.28):
 pic(name,0,0,1280,720)
 g.draw_rect(VIEW,Color(0.02,0.12,0.17,shade))

func ribbon(title,hint="",close=true):
 panel(28,18,1224,64,true)
 label(title,52,60,28,GOLD)
 label(hint,352,59,19,WHITE,748)
 if close: btn("返回",1121,30,110,back)

func meter(left,y,w,h,val,total,col=JADE):
 g.draw_rect(Rect2(left,y,w,h),Color("78999566"))
 g.draw_rect(Rect2(left,y,w*clampf(float(val)/maxf(total,1),0,1),h),col)

func spot(pos,t,fn,active=false,r=22):
 var bright=mouse.distance_to(pos)<r+6
 if active: g.draw_circle(pos,r+6+2*sin(elapsed*3),Color("f9d67c50"))
 g.draw_circle(pos,r+2,GOLD if active or bright else PAPER,true,-1,true)
 g.draw_circle(pos,r,Color("884334") if active else Color("164450"),true,-1,true)
 center(t,pos.x-r,pos.y+7,r*2,19,GOLD if active else WHITE)
 g.hit(Rect2(pos-Vector2.ONE*(r+4),Vector2.ONE*(2*r+8)),fn)

func cycle(n,total):
 return posmod(n,total)

func award(cash=0,dust=0):
 s.cash+=cash
 s.dust+=dust
 save()
 say("铜钱 +%d　星砂 +%d"%[cash,dust])

func dark(left,y,w,h,alpha=0.94):
 var r=Rect2(left,y,w,h)
 g.draw_rect(r.grow(3),Color("081921b0"))
 g.draw_rect(r,Color(0.038,0.125,0.153,alpha))
 g.draw_rect(r,Color("c6a968"),false,1)
 g.draw_rect(r.grow(-6),Color("a48d576e"),false,1)

func shell(title,w=930,h=630,bg="",close=true):
 if bg!="": backdrop(bg,0.52)
 elif g.blur!=null:
  g.draw_texture_rect(g.blur,VIEW,false)
  g.draw_rect(VIEW,Color("03161c91"))
 else: backdrop(d.scenes[s.area],0.65)
 var left=(1280-w)/2.0
 var y=(720-h)/2.0
 dark(left,y,w,h)
 center("—   "+title+"   —",left,y+48,w,27,GOLD)
 if close:
  center("×",left+w-43,y+32,36,25,GOLD)
  g.hit(Rect2(left+w-49,y+4,44,39),back)

func choice(t,left,y,w,fn,active=false,h=39,size=17,enabled=true):
 var r=Rect2(left,y,w,h)
 var hot=enabled and r.has_point(mouse)
 var tint=GOLD if active or hot else Color("f0e3bc")
 if not enabled: tint.a=0.44
 var bg=Color("2e3c3280") if active else Color("051a2099")
 if hot: bg=Color("345050aa")
 g.draw_rect(r,bg)
 g.draw_rect(r,Color("dbbd7b") if active else Color("b6986377"),false,1)
 center(t,left,y+h*0.5+size*0.36,w,size,tint)
 if enabled: g.hit(r,fn)

func primary(t,left,y,w,fn,h=39,size=17):
 var r=Rect2(left,y,w,h)
 var tint="fff3cf" if r.has_point(mouse) else "f9e1a4"
 g.modules.cloud.gradient("primary"+tint,r,[Color(tint),Color("c59858")],1)
 g.draw_rect(r,Color("e3c887"),false,1)
 g.draw_rect(r.grow(-2),Color("f7e5b7"),false,1)
 center(t,left,y+(h+size*0.68)/2,w,size,Color("322618"))
 g.hit(r,fn)

func row(t,desc,left,y,w,fn,active=false,h=62):
 var r=Rect2(left,y,w,h)
 g.draw_rect(r,Color("345353bd") if active or r.has_point(mouse) else Color("143036aa"))
 g.draw_rect(r,Color("eac580") if active else Color("d7b17544"),false,1)
 label(t,left+14,y+24,18,GOLD,w-24)
 label(desc,left+14,y+47,15,WHITE,w-24)
 g.hit(r,fn)

func cover(key,r,tint=Color.WHITE,focus=Vector2(0.5,0.5)):
 var img=g.picture(key)
 var scale_factor=maxf(r.size.x/img.get_width(),r.size.y/img.get_height())
 var selection=r.size/scale_factor
 crop(key,Rect2((img.get_size()-selection)*focus,selection),r,tint)

func svg(id,xml,r,tint=Color.WHITE):
 var key="svg:"+str(id)
 if not g.textures.has(key):
  var image=Image.new()
  if image.load_svg_from_string(xml,2.0)!=OK: return
  g.textures[key]=ImageTexture.create_from_image(image)
 g.draw_texture_rect(g.textures[key],r,false,tint)

func plaque(t,detail,key,r,fn,active=false):
 cover(key,r)
 g.draw_rect(r,Color("07192355") if r.has_point(mouse) or active else Color("07172599"))
 g.draw_rect(r,GOLD if active else Color("c0a16f8c"),false,1.5)
 center(t,r.position.x,r.get_center().y+(6 if not detail else -3),r.size.x,20,GOLD)
 if detail: center(detail,r.position.x,r.get_center().y+21,r.size.x,15,WHITE)
 g.hit(r,fn)

func shade_rect(rect,top:Color,bottom:Color,horizontal=false):
 var points=PackedVector2Array([rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)])
 var colors=PackedColorArray([top,bottom if horizontal else top,bottom,top if horizontal else bottom])
 g.draw_polygon(points,colors)
