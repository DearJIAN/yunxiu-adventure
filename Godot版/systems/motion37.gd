extends "res://systems/page.gd"
# Baseline of each sprite in its source sheet, measured at the opaque edge.
const SOLES=[
 [287,291,292,290,590,604,599,602,913,910,913,910,1225,1228,1227,1227],
 [281,289,289,287,600,600,599,593,914,911,912,911,1227,1226,1230,1228],
 [280,281,280,273,598,595,595,586,921,915,914,914,1229,1232,1229,1233],
 [284,288,288,286,600,601,601,578,912,912,912,910,1223,1224,1230,1232]]

func attack(t):
 # The strike holds across zero, independent of combat speed.
 if t< -0.28: return 8
 if t< -0.16: return 9
 if t< -0.045: return 10
 if t<0.092: return 11
 if t<0.19: return 12
 if t<0.28: return 13
 if t<0.39: return 14
 return 15

func sprite(h,n,feet,height,tint):
 var scale=height/253.0
 var cell=1254.0/4
 var row=n/4
 var source=Rect2(n%4*cell+1,row*cell+1,cell-2,cell-2)
 var anchor=Vector2(source.size.x*(0.58 if n<8 else 0.53),SOLES[h][n]-source.position.y)
 crop("motion37_"+str(h),source,Rect2(feet-anchor*scale,source.size*scale),tint)

var bounds=[]

func stride(h,row,phase,side,tint):
 if not bounds: bounds=g.read_data("res://data/anchors37.json")
 var index=(row if row<2 else row-1)*6+int(phase*1.5)%6
 var r=bounds[h][index]
 var src=Rect2(r[0],r[1],r[2],r[3]).grow(3)
 var scale=side*0.925/230.0
 var foot=Vector2(src.size.x*(0.60 if row in [1,3] else 0.53),src.size.y-3)
 crop("stride37_"+str(h),src,Rect2(-foot*scale,src.size*scale),tint)
