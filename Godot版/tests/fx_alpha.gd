extends SceneTree
## Verify the textures actually decoded by Godot, not only the tool's source images.
## Opaque cinematic thumbnails and intentionally additive textures are not in this list.
const CEL=256
const ATLAS={"motif8":5,"motif8b":11,"motif8c":11,"solo_feather":3}
var checks=0
var failed=0

func _initialize():
 run.call_deferred()

func check_pass(ok,label_text):
 checks+=1
 if not ok:
  failed+=1
  printerr("FAIL ",label_text)
 return ok

func validate_grid(name:String,rows:int,cols=8):
 var path="res://assets/%s.webp"%name
 var texture=load(path) as Texture2D
 if not check_pass(texture!=null,path+" imports as Texture2D"): return
 var img=texture.get_image()
 if not check_pass(img!=null and img.get_width()==cols*CEL and img.get_height()==rows*CEL,path+" keeps its cell geometry"): return
 if img.is_compressed():
  if not check_pass(img.decompress()==OK,path+" can be inspected after import"): return
 for row in range(rows):
  for col in range(cols):
   var left=col*CEL
   var top=row*CEL
   var label_text="%s row %d cel %d"%[name,row,col]
   var high=0.0
   for i in range(CEL):
    high=maxf(high,img.get_pixel(left+i,top).a)
    high=maxf(high,img.get_pixel(left+i,top+CEL-1).a)
    high=maxf(high,img.get_pixel(left,top+i).a)
    high=maxf(high,img.get_pixel(left+CEL-1,top+i).a)
   check_pass(roundi(high*255.0)<=1, label_text+" must not expose its rectangular crop (alpha %.4f)"%high)
   var core=0.0
   var air=0
   for y in range(10,CEL-10,12):
    for x in range(10,CEL-10,12):
     var a=img.get_pixel(left+x,top+y).a
     core=maxf(core,a)
     if a<0.05: air+=1
   check_pass(core>0.16 and air>=8,label_text+" retains visible paint and transparent space")

func validate_water():
 validate_grid("pure_rain",2,4)
 var tex=load("res://assets/combo/5/fx.png") as Texture2D
 if not check_pass(tex!=null,"isolated pool sheet present"): return
 var img=tex.get_image()
 if img.is_compressed(): img.decompress()
 var r=Rect2i(4,146,512,294)
 var edge=0.0
 var light=0.0
 for x in range(r.position.x,r.end.x):
  edge=maxf(edge,img.get_pixel(x,r.position.y).a)
  edge=maxf(edge,img.get_pixel(x,r.end.y-1).a)
 for y in range(r.position.y,r.end.y):
  edge=maxf(edge,img.get_pixel(r.position.x,y).a)
  edge=maxf(edge,img.get_pixel(r.end.x-1,y).a)
 for y in range(r.position.y,r.end.y,8):
  for x in range(r.position.x,r.end.x,8):
   light=maxf(light,img.get_pixel(x,y).a)
 check_pass(roundi(edge*255.0)<=1 and light>0.3,"pool ripples have transparent edges and a visible center")

func run():
 for name in ATLAS: validate_grid(name,ATLAS[name])
 validate_water()
 print("RESULT ",failed==0," • ",checks," checks")
 quit(1 if failed else 0)
