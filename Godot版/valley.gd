extends "res://album.gd"

var heading=3
var walking=false
var near={}
var roads=[]
var objects=[]
var map_id=-1

func _ready():
 font.base_font=SystemFont.new()
 font.base_font.font_names=PackedStringArray(["KaiTi","Microsoft YaHei","SimSun"])
 font.variation_embolden=0.32
 init_game()
 get_window().files_dropped.connect(import_html)
 add_child(audio)
 audio.stream=load("res://music/00.mp3")
 audio.finished.connect(audio.play)
 modules.music.setup()
 if audio_output: audio.play()
 audio.stream_paused=not s.music
 screen="title"
 get_window().title="云岫寻踪 · 风过青篁 37.3"

func _exit_tree():
 if modules.has("music"): modules.music.shutdown()

func start_trip():
 modules.drama.start()

func prepare():
 map_id=s.area
 modules.land.prepare()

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
 modules.drama.guide()

func talk():
 modules.drama.perform()

func interact(direct=false):
 modules.land.stop()
 if modules.travel.active(): return modules.travel.interact()
 if s.ext.story.room>=0: return modules.town.interact()
 if not direct and pos().distance_to(plot_point())<110:
  talk()
  return
 if near.is_empty(): return message("走近草药、宝箱或敌人后按空格")
 var o=near
 near={}
 if o.type==10 or o.type==12: return modules.land.gate_pass(o.type)
 if o.type==24: return open_mode("neighbors","wild")
 if o.type==17: return open_mode("realm")
 if o.type==18: return message("分别启动两座机关，解除密道封印")
 if o.type==22: return open_mode("house",o.index)
 if o.type==23: return open_mode("album",o.index)
 if o.has("lab"): return modules.lab.encounter(o)
 if o.type==14:
  for other in objects:
   if other.type==14 and other.key!=o.key:
    s.pos=[other.x,other.y]
    target=Vector2.INF
    modules.land.clear_view()
    message("阵法共鸣")
    store_slot()
    return
 if o.type==15 and count_done(s.area,13)<2: return message("点亮此地两座灵台后再来")
 if o.type in [4,5,6,7]:
  encounter(o)
  return
 s.done[o.key]=true
 match int(o.type):
  19,20:
   s.picked+=1
   if o.type==19:
    var amount=3 if raining() else 2
    s.leaf+=amount
    var id=[12,13,14,15,28,29][(s.area*2+int(o.index%4/2)+int(s.picked/3))%6]
    note_item(id)
    s.items[id]+=2 if 148 in s.wear[s.lead] else 1
    if s.phase==2: s.phase=3
    message("月露草 +%d　"%amount+db.bagItems[id].name)
   else:
    s.ore+=2
    message("青晶矿 +2")
   s.done[o.key]=s.time+60
   s.ext.life.timers[o.index]=ceil(s.time+60)
  8,16,15:
   var id=o.get("n",0)
   if o.type!=8:
    var set_id=([9,13,16,18] if o.type==15 else [8,10,14,17])[s.area-3]
    id=db.suits[set_id].ids[0 if o.type==15 else o.id-4]
   modules.craft.receive(id)
   if o.type==8:
    s.cash+=35
    s.items[0]+=1
    if id<db.extraDrops.size() and db.extraDrops[id]!=null and not db.extraDrops[id] in s.owned: modules.craft.receive(db.extraDrops[id])
   var dust=35 if o.type==8 else (80 if o.type==15 else 55)
   s.dust+=dust
   var addition="凝露丹 × 1　" if o.type==8 else ("获得"+db.sealNames[s.area-3]+"印　" if o.type==15 else "")
   addition+="星砂 +%d"%dust
   if o.type==8 and id<db.extraDrops.size() and db.extraDrops[id]!=null: addition+="　"+db.gear[db.extraDrops[id]][0]
   store_slot()
   open_mode("shop",[id,addition])
  13:
   rest()
   if count_done(s.area,13)==2:
    prepare()
    message("双印共鸣 · 密道开启，按 G 前往印匣")
   else: message("机关启动，精与神恢复")
  9:
   rest()
   message("灵台亮起　精与神恢复")
  11:
   s.items[0]+=2
   message("采集灵莲　凝露丹 +2")
  _:
   s.dust+=20
   message("星砂 +20")
 store_slot()

func _process(dt):
 elapsed+=dt
 timer-=dt
 preview=max(0,preview-dt)
 sync_music(dt)
 if map_id!=s.area: prepare()
 if screen=="field" and not intro:
  modules.land.tick(dt)
  if practicing: modules.guide.tick()
 elif screen=="dialogue": modules.drama.tick(dt)
 elif screen=="fight": tick_fight(dt)
 elif screen=="mode": modules[current].frame(dt)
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
 return modules.land.available(o)

func _input(e):
 if intro or (screen=="mode" and current=="lab" and modules.lab.input(e)): return
 if e is InputEventKey and not e.pressed and screen=="mode":
  modules[current].release(e.keycode)
  return
 if e is InputEventMouseMotion:
  cursor=e.position
  if screen=="mode": modules[current].motion(cursor)
 if e is InputEventMouseButton:
  cursor=e.position
  if not e.pressed and screen=="mode": modules[current].click(cursor,e.button_index,false)
 if e is InputEventMouseButton and e.pressed:
  if e.button_index==MOUSE_BUTTON_LEFT:
   for j in range(zones.size()-1,-1,-1):
    if zones[j][0].has_point(e.position):
     modules.music.chime()
     zones[j][1].call()
     zones.clear()
     return
   if screen=="field" and practicing: modules.guide.tap(e.position)
   elif screen=="field": modules.land.tap(e.position)
   elif screen=="mode": modules[current].click(cursor,e.button_index,true)
   elif screen=="dialogue" and not modules.drama.complete: modules.drama.forward()
   return
  if screen=="fight": modules.arena.click(cursor,e.button_index,true)
  elif screen=="mode": modules[current].click(cursor,e.button_index,true)
  elif screen=="album" and e.button_index in [4,5]:
   var delta=1 if e.button_index==5 else -1
   if page==5: modules.cloud.scroll_folio(delta)
   else: shift(delta)
  elif e.button_index==MOUSE_BUTTON_RIGHT and screen=="album": back_page()
  return
 if not e is InputEventKey or not e.pressed or e.echo: return
 var k=e.keycode
 if screen=="mode":
  modules[current].key(k)
  return
 if screen=="title":
  if k in [KEY_ENTER,KEY_SPACE]: start_trip()
  if k in [KEY_F1,KEY_H]: open_mode("manual")
  if k==KEY_I: open_mode("music")
  if k==KEY_P: open_page(6)
  if k==KEY_N: open_mode("chapters","log")
  return
 if screen=="dialogue":
  modules.drama.dialogue_key(k)
  return
 if practicing and (k==KEY_ESCAPE or screen=="field"):
  modules.guide.input(k)
  return
 if screen=="fight":
  modules.arena.key(k)
  return
 if screen=="field" and modules.travel.active() and modules.travel.input_key(k): return
 if screen=="field" and s.ext.story.room>=0 and (k==KEY_F3 or k==KEY_ESCAPE and modules.town.scenic):
  return modules.town.toggle_scenic()
 if k==KEY_ESCAPE:
  if screen=="field": open_page(0)
  else: back_page()
  return
 if k==KEY_F5:
  if store_slot(): message("行迹已记下")
  return
 var tabs={KEY_T:0,KEY_B:2,KEY_P:6}
 if k in tabs:
  if screen=="album" and page==tabs[k]: back_page()
  else: open_page(tabs[k],screen=="field")
  return
 if screen=="album":
  modules.cloud.key(k)
  return
 if screen!="field": return
 var shortcuts={KEY_4:"worldmap",KEY_N:"chapters",KEY_O:"hub",KEY_F1:"manual",KEY_H:"manual",KEY_L:"journal",KEY_I:"music",KEY_E:"seasons",KEY_F:"house",KEY_K:"tides",KEY_R:"frost",KEY_U:"practice",KEY_V:"sail",KEY_X:"case",KEY_Z:"fish",KEY_5:"theatre",KEY_6:"manuals",KEY_7:"album",KEY_8:"feast",KEY_9:"spire",KEY_0:"hub",KEY_F2:"lab"}
 if k in shortcuts:
  if k==KEY_U and not gate("grow"): return message(db.gateTable.grow.hint)
  return open_mode(shortcuts[k],{KEY_0:"atlas",KEY_N:"log"}.get(k))
 match k:
  KEY_SPACE,KEY_ENTER: interact()
  KEY_Q:
   if party_size()<2: return message("尚无同行伙伴")
   change_lead((s.lead+1)%party_size())
  KEY_C:
   if s.ext.story.room<0: open_page(7)
   else: open_mode("shop")
  KEY_TAB:
   if s.ext.story.room>=0: open_mode("village","wait")
  KEY_M: open_page(8)
  KEY_J:
   if s.ext.story.room<0: open_mode("realm")
   else: open_mode("village","map")
  KEY_Y: open_mode("chapters")
  KEY_G: modules.land.follow()
  KEY_PLUS,KEY_EQUAL,KEY_MINUS: modules.land.adjust_lens(-1 if k==KEY_MINUS else 1)

func _draw():
 zones.clear()
 modules.arena.clear_layers()
 match screen:
  "title": modules.drama.title()
  "field": field()
  "dialogue": modules.drama.dialogue()
  "mode": modules[current].draw()
  "album": book()
  "fight": modules.arena.draw()
 var scenic=screen=="field" and (modules.travel.scenic if modules.travel.active() else (s.ext.story.room>=0 and modules.town.scenic))
 if (screen=="field" and not modules.travel.active() and not scenic) or (screen=="mode" and current=="town"):
  var ob=Rect2(481,148,318,40)
  var ost=StyleBoxFlat.new()
  ost.bg_color=Color("e8f4f6e6"); ost.border_color=Color("c9a45c"); ost.set_border_width_all(1); ost.set_corner_radius_all(20)
  ost.shadow_color=Color("1d4a5533"); ost.shadow_size=5; ost.shadow_offset=Vector2(0,2)
  draw_style_box(ost,ob)
  txt("主线",497,174,15,Color("b07d2a"))
  txt(objective(),537,174,15,Color("17414e"),248)
  hit(ob,open_mode.bind("chapters","log"))
 if screen in ["field","album","mode"] and current not in ["manual","worldmap","gate_shop","travel"] and not practicing and not scenic and not (screen=="field" and modules.travel.visiting):
  var c=Vector2(1246,34)
  draw_circle(c,19,Color("fdf6e0f2"))
  draw_arc(c,19,0,TAU,40,Color("c9a45c"),2)
  txt("?",c.x-19,c.y+8,24,Color("8a5a1e"),38,HORIZONTAL_ALIGNMENT_CENTER)
  hit(Rect2(c.x-22,c.y-22,44,44),open_mode.bind("manual"))
  var hc=Vector2(1198,34)
  draw_circle(hc,19,Color("fdf6e0f2"))
  draw_arc(hc,19,0,TAU,40,Color("c9a45c"),2)
  txt("枢",hc.x-19,hc.y+7,19,Color("8a5a1e"),38,HORIZONTAL_ALIGNMENT_CENTER)
  hit(Rect2(hc.x-22,hc.y-22,44,44),open_mode.bind("hub"))
 if practicing and screen in ["field","fight"]:
  if screen=="field": zones.clear()
  modules.guide.overlay()
 if timer>0:
  box(248,13,784,52,true)
  txt(toast,258,47,21,GOLD,764,HORIZONTAL_ALIGNMENT_CENTER)
 var tkey=screen+"/"+str(current)
 if tkey!=trans_key:
  trans_key=tkey
  trans_at=elapsed
 if not prefs[3]:
  var ta=1.0-clampf((elapsed-trans_at)/0.28,0.0,1.0)
  if ta>0: draw_rect(Rect2(0,0,1280,720),Color(0.93,0.97,0.96,0.85*ta*ta))

func field():
 modules.land.draw()
