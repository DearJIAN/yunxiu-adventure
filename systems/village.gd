extends "res://systems/page.gd"
var pane="map"

func enter(arg):
 pane=arg if arg else "map"

func arrive(i):
 g.modules.town.enter(0)
 g.modules.town.find("door"+str(i))

func draw():
 if pane=="wait":
  shell("客栈 · 候时",610,315)
  center(g.modules.land.time_label(),350,308,580,23,WHITE)
  for j in range(4):
   choice(["清晨","正午","黄昏","夜晚"][j],386+j*130,348,117,g.modules.land.take_break.bind(j))
  choice("返回",579,446,122,back)
  return
 shell("云桥 · 街巷图",862,682)
 pic("bridge",250,91,780,520)
 for q in d.doors8:
  choice(d.places8[q[2]].get_slice(" · ",0),190+780*q[0]/1536,71+520*q[1]/1024,120,arrive.bind(q[2]))
 label("点选地名，从桥上自动走到门内。方向键可随时中止。",258,652,17,WHITE)
 choice("返回",905,629,115,back)
