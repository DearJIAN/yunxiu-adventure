extends "res://systems/page.gd"
## Rebuild the 1280 x 720 HTML stage using the same sprite origins. Additive
## drawing uses canvas items so the original black-backed FX stay transparent.
const FRIENDS=[[0.31,0.76],[0.126,0.57],[0.15,0.98]]
const GROUPS=[[],[[0.75,0.76]],[[0.69,0.6],[0.84,0.90]],[[0.63,0.77],[0.844,0.55],[0.83,0.975]],[[0.63,0.55],[0.86,0.55],[0.58,0.97],[0.81,0.97]],[[0.724,0.96],[0.62,0.53],[0.85,0.53],[0.538,0.96],[0.91,0.96]]]
const UNIT=141.264
const CENTER=Vector2(1165,607)
const ITEMS=["all","heal","buff","throw","food","odd"]
const CATEGORIES=["全部","回复","辅助","投掷","吃食","奇门"]
const ACTIONS=["普攻","特技","仙术","合击","物品","防御","撤离"]
# The old painted impact sheets were not packed on 512 px boundaries.
# Sample their actual black gutters. Black stays neutral on the additive
# canvas, which would not be true if we moved these RGB tiles to alpha blend.
const IMPACT_COLUMNS=[[0,469,1055,1536],[0,488,1038,1536]]
const SKILL_BOX=Rect2(22,330,358,232)
const BAMBOO_ROWS=3
const BAMBOO_PICK=Color("ffe6a2")
var guide=false
var joint=false
var pending=null
var menu=-1
var el=-1
var cat=0
var offset=0
var skill_row=0
var ordinary_keyboard=false
var aim_target={}
var aim_source={}
var hover=""
var background
var shared_terrain=""
var ground
var lights
var solo
var paused: bool:
 get: return guide or joint
var q:
 get: return g.modules.clash
var f: Dictionary:
 get: return g.fx
var u: Dictionary:
 get: return g.actor
var b: Dictionary:
 get: return g.battle
var target: Dictionary:
 get: return g.mobs[g.focus]
var on_duty: bool:
 get: return not u.foe and not g.auto and not f and g.pause_left<=0
var cloud:
 get: return g.modules.cloud

func _init(game):
 super(game)
 solo=preload("res://systems/solo_film.gd").new(game)

func bamboo_slice():
 return g.fight_key=="plot" and not b.trial and not b.demo and not g.mobs.is_empty() and g.mobs[0].trait=="逆生竹王"

func layer(id,add,under):
 var item=Node2D.new()
 item.name=id
 if add:
  var material=CanvasItemMaterial.new()
  material.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
  item.material=material
 item.show_behind_parent=under
 g.add_child(item)
 return item

# Selection is visual only. Resolve once per battle, including story retries.
func terrain_key() -> String:
 if b.get("stage")!=null or g.modules.strokes.bamboo(): return ""
 if g.laboratory or g.practicing or not g.temporary.is_empty(): return ""
 if b.get("trial",false) or b.get("demo",false) or b.get("rehearse",false): return ""
 # Only land.prepare() object IDs and the plot route share these paintings.
 if g.fight_key!="plot":
  var prefix=str(s.area)+":"
  if not g.fight_key.begins_with(prefix): return ""
  var id=g.fight_key.trim_prefix(prefix)
  if not id.is_valid_int() or int(id)<0 or str(int(id))!=id: return ""
 var key=""
 match s.area:
  0,1,2,3: key="arena_wild"
  4,6: key="arena_cave"
  5: key="arena_snow"
  _: return ""
 if not ResourceLoader.exists("res://assets/"+key+".webp"): return ""
 var sheet=g.picture(key)
 return key if sheet is Texture2D and sheet.get_size()==VIEW.size else ""

func enter(_arg):
 shared_terrain=terrain_key()
 if not background:
  background=layer("BattleBackdrop",false,true)
  ground=layer("GroundAura",true,true)
  lights=layer("Impact",true,false)
 cat=0
 el=-1
 guide=false
 reset()

func clear_layers():
 if not background: return
 for item in [background,ground,lights]:
  RenderingServer.canvas_item_clear(item.get_canvas_item())

func reset():
 joint=false
 pending=null
 menu=-1
 offset=0
 skill_row=0
 ordinary_keyboard=false
 aim_target={}
 aim_source={}
 hover=""

func command(i):
 if not on_duty or guide: return
 if bamboo_slice() and pending!=null: return
 if i==3:
  if not b.demo:
   joint=not joint
   menu=-1
  return
 if joint: return
 if i in [1,2,4]:
  menu=i if menu!=i else -1
  if i==2 and el<0: el=d.affinity[u.id]
  offset=0
  skill_row=0
  ordinary_keyboard=false
  return
 if i==6: return g.retreat()
 use(d.normal if i==0 else d.guard)

func use(move,from_keyboard=false):
 if not on_duty or move==null: return
 if q.blocked(move): return say(q.blocked(move))
 if bamboo_slice():
  if pending!=null: return
  if move.target in ["friend","dead","other"] or (from_keyboard and move.target=="foe"):
   return bamboo_aim(move)
 if move==pending: return reset()
 menu=-1
 joint=false
 q.cast(move)

func choose(v):
 if paused or g.pause_left>0: return
 if bamboo_slice() and pending!=null:
  if on_duty and v in q.targets(pending) and q.cast(pending,v) and v.foe: g.focus=v.i
  return
 if v.foe and v.hp and not f:
  g.focus=v.i
  pending=null
 elif not v.foe and pending!=null and on_duty:
  q.cast(pending,v)

func bamboo_aim(move):
 var pool=q.targets(move)
 if pool.is_empty(): return
 aim_source={"menu":menu,"el":el,"cat":cat,"offset":offset,"row":skill_row,"joint":joint}
 aim_target=target if target in pool else pool[0]
 pending=move
 menu=-1
 joint=false

func bamboo_cancel():
 if pending==null or aim_source.is_empty(): return reset()
 pending=null
 aim_target={}
 menu=aim_source.menu
 el=aim_source.el
 cat=aim_source.cat
 offset=aim_source.offset
 skill_row=aim_source.row
 joint=aim_source.joint
 aim_source={}

func bamboo_step_target(by):
 var pool=q.targets(pending)
 if pool.is_empty(): return
 var index=pool.find(aim_target)
 aim_target=pool[cycle(index+by,pool.size())] if index>=0 else pool[0]

func bamboo_step_row(by):
 var count=skill_entries().size()
 if count==0: return
 skill_row=clampi(skill_row+by,0,count-1)
 offset=clampi(offset,0,maxi(0,count-BAMBOO_ROWS))
 if skill_row<offset: offset=skill_row
 elif skill_row>=offset+BAMBOO_ROWS: offset=skill_row-BAMBOO_ROWS+1

func bamboo_keys(k):
 if k==KEY_ESCAPE: return bamboo_cancel()
 if k==KEY_A: return g.toggle_auto()
 if k==KEY_X: return g.change_speed()
 if pending!=null:
  if k in [KEY_LEFT,KEY_UP]: bamboo_step_target(-1)
  elif k in [KEY_RIGHT,KEY_DOWN,KEY_TAB]: bamboo_step_target(1)
  elif k in [KEY_ENTER,KEY_KP_ENTER] and not aim_target.is_empty(): choose(aim_target)
  return
 if k in [KEY_2,KEY_3,KEY_5]: return command(k-KEY_1)
 if k==KEY_R: return command(4)
 if k in [KEY_V,KEY_4] and g.gate("frost"): return command(3)
 if k==KEY_TAB: return bamboo_lock_next()
 if k in [KEY_UP,KEY_DOWN]: return bamboo_step_row(1 if k==KEY_DOWN else -1)
 if k in [KEY_LEFT,KEY_RIGHT] and menu in [2,4]:
  return select_filter(cycle((el if menu==2 else cat)+(1 if k==KEY_RIGHT else -1),5 if menu==2 else CATEGORIES.size()))
 if k in [KEY_ENTER,KEY_KP_ENTER]:
  var moves=skill_entries()
  if skill_row<moves.size(): use(moves[skill_row],true)

func bamboo_lock_next():
 var pool=g.live(g.mobs)
 if pool: choose(pool[(pool.find(target)+1)%pool.size()])

func shorten():
 if f and not f.skip and not paused and g.pause_left<=0:
  # 仍由 tick_fight 逐段结算伤害与状态。
  g.modules.music.combo.cancel()
  g.modules.music.solo.cancel()
  f.time=f.len

func key(k):
 if k==KEY_S: return shorten()
 if g.pause_left>0:
  if k in [KEY_ENTER,KEY_ESCAPE,KEY_SPACE]: g.pause_left=0
  return
 if bamboo_slice():
  if guide:
   if k==KEY_ESCAPE: guide=false
   return
  if on_duty and not joint and (pending!=null or menu>=0): return bamboo_keys(k)
 if k==KEY_V or (joint and k==KEY_ESCAPE): return command(3)
 if joint:
  if k>=KEY_1 and k<=KEY_7: use(q.joint(k-KEY_1))
  return
 if k==KEY_ESCAPE:
  if menu>=0 or pending!=null: reset()
  else: guide=not guide
  return
 if guide: return
 if menu>=0 and on_duty and k in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_ENTER,KEY_KP_ENTER]:
  ordinary_select(k)
  return
 if k==KEY_Z: return use(q.unique())
 if k==KEY_A: return g.toggle_auto()
 if k==KEY_X: return g.change_speed()
 if k==KEY_TAB:
  var pool=g.live(g.mobs)
  if pool: choose(pool[(pool.find(target)+1)%pool.size()])
 if k>=KEY_1 and k<=KEY_6: command(k-KEY_1)
 if k in [KEY_SPACE,KEY_D,KEY_R]: command({KEY_SPACE:0,KEY_D:5,KEY_R:4}[k])
 if k in [KEY_UP,KEY_DOWN]: scroll(1 if k==KEY_DOWN else -1)
 g.rule("key",[k])

func scroll(by):
 if menu>=0:
  var count=skill_entries().size()
  if count==0: return
  offset=clampi(offset+by,0,maxi(0,count-BAMBOO_ROWS))
  skill_row=clampi(skill_row,offset,mini(count-1,offset+BAMBOO_ROWS-1))
  return
 offset=maxi(0,offset+by)

func click(_at,button,_down):
 if button==2: key(KEY_ESCAPE)
 if button in [4,5] and menu>=0: scroll(1 if button==5 else -1)

func point(v):
 if b.get("dragon",false) and v.foe:
  if v.get("dragon",false): return Vector2(934,462)
  return Vector2(698 if v.i==1 else 1139,525)
 var coords=GROUPS[g.mobs.size()][v.i] if v.foe else FRIENDS[v.i]
 var p=Vector2(coords[0]*1280,136.8+392.4*coords[1])
 if not f and g.actor==v and v.hp: p+=Vector2(-34 if v.foe else 34,6)
 if f and f.has("protected") and v.id==f.targets[0].id:
  p=p.lerp(point(f.protected)+Vector2(74,10),window(f.time-f.hit,-0.38,0.54,0.26))
 return g.modules.acting.position(v,p)

func height(v):
 if v.trait=="逆生竹王": return UNIT*1.54
 if b.get("dragon",false) and v.foe: return 286.5 if v.get("dragon",false) else 94
 if not v.foe: return UNIT*1.04
 var n=g.mobs.size()
 return UNIT*(1.25 if n==1 else (0.77 if n==5 else 0.86))*(1.16 if v.king else 1.0)

func tint(i):
 return Color(d.spiritColors[i]) if i in range(5) else Color("ffe8ad")

func window(t,l,r,slope):
 return smoothstep(l,l+slope,t)*(1.0-smoothstep(r-slope,r,t))

func tile_fx(id,pt,size,alpha,angle=0.0,under=false,magic=false):
 if alpha<=0.003 or id<0: return
 var key="spells" if magic else ("fxAura" if under else ("fxA" if id<3 else "fxB"))
 var dest=(ground if under else lights).get_canvas_item()
 var src:Rect2
 if magic or under:
  var box=d.spellRects[id] if magic else d.auraRects4[id]+[512,512]
  src=Rect2(box[0],box[1],box[2],box[3])
 else:
  var col=id%3
  var edges=IMPACT_COLUMNS[0 if id<3 else 1]
  src=Rect2(edges[col],0,edges[col+1]-edges[col],512)
  size.x*=src.size.x/512.0
 var transform=Transform2D(angle,pt)
 if under and size.y<size.x*0.5:
  transform=Transform2D(0,pt).scaled_local(Vector2(1,size.y/size.x)).rotated_local(angle)
  size.y=size.x
 RenderingServer.canvas_item_add_set_transform(dest,transform)
 RenderingServer.canvas_item_add_texture_rect_region(dest,Rect2(-size*0.5,size),g.picture(key).get_rid(),src,Color(1,1,1,alpha),false,true)

func scenery(key,src,dest,tone=Color.WHITE):
 RenderingServer.canvas_item_add_texture_rect_region(background.get_canvas_item(),dest,g.picture(key).get_rid(),src,tone)

func stage(fade,ult):
 var room=b.get("stage",null)
 var canvas=background.get_canvas_item()
 var z=1.0 if g.prefs[3] else 1.018+fade*(0.09 if ult else 0.035)
 var t=g.clock-g.shake
 var kick=0.0 if g.prefs[3] else UNIT*(0.055 if ult else 0.03)*exp(-14*t)
 var bias=Vector2(sin(t*144),cos(t*125))*kick
 RenderingServer.canvas_item_add_set_transform(canvas,Transform2D(0,Vector2(640,360)*(1-z)+bias).scaled_local(Vector2.ONE*z))
 if g.modules.strokes.bamboo():
  scenery("bamboo36",Rect2(Vector2.ZERO,g.picture("bamboo36").get_size()),VIEW)
  if bamboo_slice(): g.modules.land.bamboo_air(canvas)
 elif room is Array:
  scenery(room[0],Rect2(room[1],room[2],room[3],room[4]),VIEW)
 elif room!=null:
  scenery(room,Rect2(Vector2.ZERO,g.picture(room).get_size()),VIEW)
 elif not shared_terrain.is_empty():
  # Full-frame painting, below all actors, auras and effects. Only the palace
  # takes a slightly warmer stone tone; do not tint the combat or HUD layers.
  scenery(shared_terrain,VIEW,VIEW,Color("fff0da") if s.area==6 else Color.WHITE)
 else:
  scenery("stage",Rect2(0,0,1672,580),Rect2(0,0,1280,295))
  scenery("stage",Rect2(0,580,1672,361),Rect2(0,294,1280,426))
 RenderingServer.canvas_item_add_rect(canvas,VIEW,Color(0.016,0.071,0.134,0.065+fade*(0.81 if ult else 0.32 if f and f.skill.power else 0.22)))
 g.rule("weather")
 if g.modules.strokes.bamboo(): g.modules.strokes.grove()
 if ult:
  tile_fx(2,Vector2(665,504),Vector2(1210,432),fade*0.55,0,false,true)
  for i in range(68):
   var pt=Vector2(fposmod(i*0.38197,1)*1280,720*(1-fposmod(i*0.17+f.time*0.58,1)))
   g.draw_line(pt,pt+Vector2(0,3+i%7),tint(f.skill.el),1+i%3,true)

func person(h,pose,p,size,alpha):
 var r=[d.heroRects,d.ladyRects,d.mageRects12,d.emberRects12][h][pose]
 var scale=size/366.0
 var src=Rect2(r[0],r[1],r[2],r[3])
 crop(["hero","linhero","hanfight","zhaofight"][h],src,Rect2(p+Vector2((r[0]-r[4])*scale,-r[3]*scale),src.size*scale),Color(1,1,1,alpha))

func beast(v,p,size,pose,alpha):
 if v.trait=="逆生竹王":
  var shade=Color("fff0d2") if v.hp*2<=v.max else Color.WHITE
  if pose==2: shade=Color("ffa997")
  if pose==1 and not g.prefs[3]: p.x-=29
  g.modules.action.boss(v,p,size,Color(shade,alpha))
  return
 if g.rule("sprite",[v,p,size,pose,alpha],false): return
 if v.type in range(4,8):
  var n=g.modules.acting.beast_frame(v)
  var leap=sin(PI*clampf((f.time-f.hit+0.19)/0.36,0,1)) if f and n in [3,4] and not g.prefs[3] else 0.0
  g.modules.acting.pose("beast",v.type-4,n,p-Vector2(0,size*leap*0.14),size,Color(1,1,1,alpha))
  return
 var box=d.boxes[v.type] if pose<0 else d.monsterRects[4*pose+v.type-4]
 if pose>=0: size*=[0.79,1,1.02][pose]
 var width=size*box[2]/box[3]
 crop("sprites" if pose<0 else "beasts",Rect2(box[0],box[1],box[2],box[3]),Rect2(p.x-width*0.5,p.y-size,width,size),Color(1,1,1,alpha))

func fighter(v,fade,painted=false):
 var p=point(v)
 var size=height(v)
 var hurt=g.clock-v.hurt
 if not v.hp and v.foe and hurt>0.38: return
 var art=g.modules.acting
 if not v.foe and art.reaction(v)>=0:
  var frame=art.reaction(v)
  var drop=clampf(hurt/0.46,0.0,1.0)
  var push=sin(PI*clampf(hurt/0.31,0,1)) if v.hp else sin(drop*PI*0.5)
  if not g.prefs[3]: p.x-=size*0.12*push
  cloud.gradient("shadowArena",Rect2(p-Vector2(size*0.52,size*0.11),Vector2(size*1.04,size*0.22)),[Color("061e24ba"),Color("061e2400")],2)
  art.pose("react",v.id,frame,p,size*0.93,Color(1,1,1,1.0 if v.hp else 1-0.36*drop))
  if not v.hp and drop>=1: center("倒下",p.x-56,p.y-size*0.52,112,15,Color("ebfff8"))
  if hurt<0.18 and not g.modules.action.mirror_visible(v): tile_fx(1,p-Vector2(0,size*0.46),Vector2.ONE*size*0.87,0.38*(1-hurt/0.18),0,false,true)
  return
 if v.hp and hurt>0.4 and not g.prefs[3]:
  var bob=sin(g.clock*2.3+v.id*1.7+v.i*0.9)
  p.y+=bob*3.2
  size*=1.0+0.013*bob
 var alpha=1.0 if v.hp else 1.0-smoothstep(0.08,0.37,hurt)
 var swing=window(hurt,0,0.32,0.09)
 var side=-1 if v.foe else 1
 var acting=f and not f.skip and v.id==u.id
 var body=0
 var pose=-1
 var active=v.id==u.id
 var t=g.clock
 var shadow_base=p
 var picked=bamboo_display_target() if bamboo_slice() else target
 if active or v.id==picked.id:
  var w=size*(1.46 if active else 1.22)
  tile_fx(v.el,p,Vector2(w,w*0.32),0.95 if active else 0.68,t*(0.35 if active else -0.3),true)
 if v.shield or v.block: tile_fx(v.el,p-Vector2(0,size*0.48),Vector2.ONE*size*1.15,0.62,t*0.45,true)
 if v.trait=="逆生竹王" and v.hp:
  g.modules.strokes.crown(v,p,size)
 if art.partner(v):
  cloud.gradient("shadowArena",Rect2(p-Vector2(size*0.52,size*0.11),Vector2(size*1.04,size*0.22)),[Color("061e24ba"),Color("061e2400")],2)
  art.together(v,p,size)
  return
 if acting:
  var when=f.time-f.hit
  var skill=f.skill
  if skill.name=="普攻" or (v.foe and not v.king and not skill.has("bad")):
   var goal=point(f.targets[0])-Vector2(side*size*0.66,0)
   var v0=window(when,-0.36,0.56,0.29)
   shadow_base=p.lerp(goal,v0)
   p=shadow_base-Vector2(0,size*0.24*sin(PI*v0))
   if not v.foe and not g.prefs[3]:
    p+=g.modules.motion37.step_style(v,when,v0,size)
    shadow_base.x=p.x
   body=1 if when< -0.26 else (2 if when< -0.13 else 3 if when< -0.04 else 4 if when<0.15 else 5 if when<0.34 else 7)
   if not v.foe: g.modules.strokes.swing(p,size,v.id,when)
  else:
   body=7 if skill.get("guard",false) else (4 if when>= -0.15 and when<0.34 and skill.power else 6)
   p.y-=size*(0.035 if v.trait=="逆生竹王" else 0.17)*fade
   if not v.foe and not g.prefs[3] and not skill.get("guard",false):
    var beat=window(when,-0.41,0.44,0.26)
    match v.id:
     0:
      p.x+=73*beat
      if skill.power and when< -0.13: body=3
     1: p+=Vector2(-17,-22)*beat
     2: p+=Vector2(12,-39)*beat
     3:
      p+=Vector2(46,19)*beat
      if not skill.power: body=7
   tile_fx(skill.el if skill.el>=0 else v.el,p-Vector2(0,size*0.53),Vector2.ONE*size*1.55,fade*0.92,f.time*1.56,true)
  pose=1 if when>= -0.14 and when<0.25 else 0
 p-=Vector2(side*size*0.16,size*0.14)*swing
 shadow_base.x=p.x
 cloud.gradient("shadowArena",Rect2(shadow_base-Vector2(size*0.52,size*0.11),Vector2(size*1.04,size*0.22)),[Color("061e24ba"),Color("061e2400")],2)
 if hurt<0.25:
  body=8
  pose=2
 if v.foe: beast(v,p-Vector2(0,sin(t*3+v.i)*2),size,pose,alpha)
 elif acting and hurt>=0.25 and g.modules.direction.technique(v,p,size,alpha): pass
 elif acting and hurt>=0.25 and (f.skill.name=="普攻" or (f.skill.power and not f.skill.get("ult",false) and not f.skill.has("itemId") and f.time>=f.hit-0.39)):
  var return_cut=f.skill.name=="流风诀" and f.time>=f.hit+0.105
  var frame=g.modules.motion37.combat_frame(f.time-f.hit-(0.16 if return_cut else 0.0),v.id,return_cut)
  g.modules.motion37.sprite(v.id,frame,p,size*0.93,Color(1,1,1,alpha))
 else: person(v.id,body,p+Vector2(0,sin(t*2.7+v.i)*1.9),size,alpha)
 if v.status.get("ice",0): tile_fx(7,p-Vector2(0,size*0.45),Vector2(size*1.22,size*1.36),0.8,0,false,true)
 if v.status.get("stun",0): g.draw_arc(p-Vector2(0,size),size*0.25,0,TAU,28,Color("ffe8ad"),3,true)
 if v.status.get("poison",0): cloud.gradient("poisonCloud",Rect2(p-Vector2(size*0.64,size*1.16),Vector2.ONE*size*1.28),[Color("a3fa4773"),Color("a3fa4700")],2)
 if hurt<0.27 and not (painted and v in f.targets) and not g.modules.action.mirror_visible(v):
  var flash=0.52
  if f and not f.skip and not u.foe and v in f.targets:
   if f.skill.name=="回风舞" and g.modules.action.wind_ready(): flash=0.13
   elif f.skill.name=="霜河引" or f.skill.has("season14") or solo.current()>=0: flash=0.16
  tile_fx(1,p-Vector2(0,size*0.46),Vector2.ONE*minf(size,148)*1.06,flash*(1-hurt/0.27),0,false,true)

func ink(t,p,size,color=Color("ffe8ad")):
 center(t,p.x-230+1,p.y+1,460,size,Color(0.02,0.08,0.11,color.a*0.92))
 center(t,p.x-230,p.y,460,size,color)

func invocation(ult):
 var skill=f.skill
 var since=f.time-f.hit
 var v=point(u)-Vector2(0,height(u)*0.6)
 var slice=bamboo_slice()
 if slice and not ult and skill.name!="普攻" and f.hits==0 and f.time<minf(1.05,f.len):
  var alpha=window(f.time,0,minf(1.05,f.len),0.16)
  var title=skill.name+" · 攻势减弱" if skill.name=="失势" else u.name+" · "+skill.name
  jade_box(Rect2(464,132,352,42),Color("fdf6e0",0.94*alpha),Color("c9a45c",alpha),18,2)
  center(title,464,159,352,20,Color(JADE_INK,alpha))
 elif not slice and not ult and skill.power and f.time<0.9:
  var ba=window(f.time,0,0.9,0.25)
  jade_box(Rect2(490,138,300,44),Color("fdf6e0",0.92*ba),Color("c9a45c",ba),22,2)
  center(skill.name,490,168,300,24,Color("17414e",ba))
 if ult and f.time<1:
  var alpha=window(f.time,0,1,0.23)
  g.draw_rect(Rect2(0,0,1280,64),Color(0,0,0,0.85*alpha))
  g.draw_rect(Rect2(0,656,1280,64),Color(0,0,0,0.85*alpha))
  g.draw_rect(Rect2(0,177,1280,317),Color(0.02,0.055,0.10,0.73*alpha))
  var actors=skill.get("party",[u.id])
  var dx=(1-alpha)*195
  for id in actors:
   if id<4: g.portrait(id,Rect2(107+actors.find(id)*143-dx,158,207,342))
  ink("　".join(skill.name.split("")),Vector2(839+dx,344),48,Color(Color("ffe8ad"),alpha))
  ink(" · ".join(actors.filter(func(h):return h<4).map(func(h):return d.people[h])),Vector2(839+dx,407),24,Color(Color("ebfff8"),alpha))
 for actor in f.targets:
  var p=point(actor)-Vector2(0,height(actor)*0.44)
  if not actor.foe: g.modules.action.mirror_contact(actor,p)
  var t=since-maxi(0,f.hits-1)*0.16
  var alpha=window(t,-0.24,0.5,0.2)
  var side=UNIT*(1.65 if ult else 1.24)
  if skill.has("duo") and not skill.power:
   tile_fx(5,p+Vector2(0,46),Vector2(side*0.65,side*0.52),alpha*0.48)
   continue
  var el=skill.el if skill.power else 5
  if skill.name=="普攻": continue
  if u.trait=="逆生竹王" and g.modules.strokes.bamboo_art(skill.name): continue
  if not u.foe and g.modules.action.lookup(skill):
   g.modules.action.effect(skill,v,p,since,actor)
   continue
  if el<0: tile_fx(0,p,Vector2.ONE*side*0.71,alpha*0.5,0.25,false,true)
  elif el==1 or el==3:
   var at=v.lerp(p,smoothstep(-0.4,0,t))
   tile_fx(el,at,Vector2.ONE*side*1.23,window(t,-0.4,0.4,0.17),0.2*sin(8*t))
  elif el==0:
   # The additive layer sits above the HUD. Keep the flash below the nameplates.
   tile_fx(el,p,Vector2(side*0.9,minf(side,height(actor)*0.8)),alpha*0.65)
  else: tile_fx(el,p,Vector2.ONE*side*(1.17+t*0.16),alpha)
  if skill.get("bad","")=="ice": tile_fx(7,p,Vector2.ONE*side*1.1,alpha*0.85,0,false,true)
  if skill.has("art22"): part("arts22",skill.art22,4,3,Rect2(v-Vector2.ONE*38,Vector2.ONE*76),Color(1,1,1,0.85*alpha))
 # Normal player casts already have their name at the command bar. Do
 # not put another opaque slab over healing, wards, or allied status.
 if skill.name!="普攻" and not ult and not slice and u.foe:
  var alpha=window(f.time,0,minf(1.05,f.len),0.16)
  var mid=640+(1-smoothstep(0,0.22,f.time))*48
  g.draw_rect(Rect2(mid-155,194,310,55),Color(0.03,0.11,0.13,0.59*alpha))
  ink(u.name+" · "+skill.name,Vector2(mid,229),20,Color(Color("ffb3a0") if u.foe else Color("ffe8ad"),alpha))

func scene(painted=false,personal=-1):
 var fade=window(f.time,0,f.len,0.23) if f and not f.skip else 0.0
 var ult=f and f.skill.get("ult",false) and not painted and personal<0
 stage(fade,ult)
 if painted and f.skill.duo==6: g.modules.acting.film.draw_binding_field()
 var list=g.allies+g.mobs
 list.sort_custom(func(v,w):return point(v).y<point(w).y)
 if f:
  list.erase(u)
  list.append(u)
 for v in list: fighter(v,fade,painted)
 if x.house.follows>=0 and not b.trial and not b.demo:
  var dx=window(g.clock-g.pet_time,0,0.8,0.35)
  part("pets",x.house.follows,3,2,Rect2(275+dx*108,443,72,72))
 if f and not f.skip:
  if painted:
   g.modules.acting.film.draw_effects()
  elif personal>=0:
   solo.field(personal)
  else:
   g.modules.strokes.cast(f,u)
   invocation(ult)
   g.modules.cadence.flourish(f,u)
 if ult and f.time<1: return
 if painted or personal>=0: opponents() # Keep nameplates behind the damage digits.
 draw_pops(painted,personal)
 if g.combo>=2 and f: ink(str(g.combo)+" 连击",Vector2(563,270),31)
 if not painted and personal<0 and b.type==7 and g.clock<2.4 and not b.get("quiet",false):
  var alpha=window(g.clock,0,2.4,0.5)
  g.draw_rect(Rect2(0,266,1280,122),Color(0.02,0.06,0.08,0.53*alpha))
  ink(" ".join(g.mobs[0].name.split("")),Vector2(640,327),44,Color(Color("ffe8ad"),alpha))
  ink("镇 守 现 身",Vector2(640,369),22,Color(Color("ffe8ad"),alpha))

# An enemy's latest value is drawn large, with its history in a tight
# stack above it. No previous beat is discarded when the total exceeds four.
func strike_anchor(v):
 var p=point(v)
 var h=height(v)
 if not v.foe: return p+Vector2(105 if v.i==0 else -98,-h*0.42)
 if b.get("dragon",false):
  return Vector2([1158,584,1213][v.i],258 if v.get("dragon",false) else 486)
 var right=p.x>940 and not (g.mobs.size()==5 and v.i==4)
 var dx=clampf(h*0.86,109,170)*(1 if right else -1)
 if g.mobs.size()==5 and v.i in [0,3,4]: dx=-91
 return Vector2(clampf(p.x+dx,64,1216),p.y-h*0.32)

func draw_pops(painted,personal):
 var groups={}
 var water_support=f and f.skill.name in ["水月镜","净泉雨"]
 for pop in g.pops:
  if pop.u.foe or water_support or personal in [1,8,9,16]:
   if not groups.has(pop.u.id): groups[pop.u.id]=[]
   groups[pop.u.id].append(pop)
   continue
  var time=g.clock-pop.at
  var h=height(pop.u)
  var pt=point(pop.u)-Vector2(sin(pop.index*4)*10,h*(0.54+smoothstep(0,0.77,time)*0.26)+pop.index*43)
  if painted and f.skill.duo==4:
   pt.x=clampf(pt.x+(-111 if pop.u.id==1 else 108),72,1164)
  draw_pop(pop,pt,time,false)
 for events in groups.values():
  var newest=events[-1]
  var age=g.clock-newest.at
  var pt=strike_anchor(newest.u)
  pt.y-=smoothstep(0,0.77,age)*15
  var gap=minf(21,76.0/maxi(1,events.size()-2))
  var size=clampi(int(gap)-1,10,17)
  for j in range(events.size()-1):
   var prev=events[j]
   var y=pt.y-55-gap*(events.size()-2-j)
   var a=(1.0-smoothstep(0.51,0.83,g.clock-prev.at))*0.84
   var origin=Vector2(pt.x-54,y+size*0.35)
   g.draw_string_outline(g.font,origin,prev.text,HORIZONTAL_ALIGNMENT_CENTER,108,size,4,Color("142025",a))
   center(prev.text,origin.x,origin.y,108,size,Color(prev.tint,a))
  draw_pop(newest,pt,age,true)

func draw_pop(pop,pt,time,compact):
 var alpha=1.0-smoothstep(0.51,0.83,time)
 var num=""
 var word=""
 for ch in pop.text:
  if ch in "0123456789": num+=ch
  elif ch not in "−- ": word+=ch
 if num:
  var dh=((43.0 if pop.big else 35.0) if compact else 44.0 if pop.big else 32.0)*(1+0.3*exp(-time*11))
  var dw=dh*0.72
  var x0=pt.x-num.length()*dw/2
  var wi=["暴击","克制","破冰","燃毒","反击"].find(word)
  if wi>=0: part("words",wi,5,1,Rect2(pt.x-75,pt.y-dh*0.72-40,150,75),Color(1.35,1.35,1.3,alpha))
  elif word: ink(word,Vector2(pt.x,pt.y-dh*0.72),15,Color(pop.tint,alpha))
  for i in range(num.length()):
   part("digits",int(num[i]),5,2,Rect2(x0+i*dw,pt.y-dh/2,dw*1.35,dh),Color(1.3,1.3,1.25,alpha))
 else:
  ink(pop.text,pt,24 if pop.big else 20,Color(pop.tint,alpha))

func tab(t,r,fn,active=false,enabled=true):
 var hot=r.has_point(mouse)
 g.draw_style_box(surface(active,hot and enabled),r)
 center(t,r.position.x,r.get_center().y+5,r.size.x,15,Color("ffe8ad") if active or hot else Color("ebfff8") if enabled else Color("95acaa"))
 if enabled: g.hit(r,fn)

var styles={}
func surface(active,hot):
 var index=int(active)*2+int(hot)
 if styles.has(index): return styles[index]
 var style=StyleBoxFlat.new()
 style.bg_color=Color("725831ed") if active else Color("224349dd") if hot else Color("061a20d9")
 style.set_corner_radius_all(21)
 style.set_border_width_all(1)
 style.border_color=Color("ffe8ad") if active else Color("ebc07f9e")
 style.shadow_color=Color("00101799")
 style.shadow_size=4
 styles[index]=style
 return style

func circle_face(v,p,r,hot=false):
 if hot: cloud.glow(p,Vector2.ONE*(r+12))
 g.draw_circle(p,r+1.5,Color("ffe8ad") if hot else Color("e19a7e") if v.foe else Color("c2a676"),true,-1,true)
 g.draw_circle(p,r,Color("442424" if v.foe else "122737"),true,-1,true)
 if v.foe and g.rule("portrait",[v,p,r],false): return
 var texture
 var src=Rect2(0,0,1,1)
 if v.foe:
  var rect=d.boxes[v.type]
  texture=g.picture("sprites")
  src=Rect2(Vector2(rect[0],rect[1])/texture.get_size(),Vector2(rect[2],rect[3])/texture.get_size())
 elif v.id==0: texture=g.picture("face")
 else:
  var id="face%d"%v.id
  if not g.textures.has(id): g.textures[id]=load("res://assets/skins/"+id+".png")
  texture=g.textures[id]
 var points=PackedVector2Array()
 var uv=PackedVector2Array()
 for i in range(36):
  var off=Vector2.from_angle(i*TAU/36)
  points.append(p+off*r)
  uv.append(src.get_center()+off*src.size*0.5)
 g.draw_polygon(points,PackedColorArray([Color.WHITE]),uv,texture)

# Ordinals distinguish identical identities without changing internal names.
func visible_name(v):
 if not v.foe: return v.name
 var twins=g.mobs.filter(func(w):return w.name==v.name and w.el==v.el)
 return v.name+("·"+"甲乙丙丁戊"[twins.find(v)] if twins.size()>1 and v in twins else "")

func banner():
 var title=b.title
 if b.ambush and g.score.round<=3: title="背袭 · 先手"
 elif b.demo: title="三打五 · 试玩"
 elif g.fight_key=="mirror": title="镜像挑战"
 var top=Rect2(28,14,clampi(title.length()*25+61,174,340),61)
 cloud.gradient("bout",top,[Color("0c282feb"),Color("0c282fec"),Color("0c282f00")],0,[0,0.71,1])
 label(title,47,44,23,Color("ffe8ad"))
 label("第 %d 手　·　敌方 %d / %d"%[g.score.round,g.live(g.mobs).size(),g.mobs.size()],47,64,13,Color("ebfff8"))
 var order=g.forecast()
 var slice=bamboo_slice()
 var picked=bamboo_display_target() if slice else target
 cloud.gradient("queue",Rect2(441,12,398,57),[Color("06141700"),Color("07191ed8"),Color("07191ed8"),Color("06141700")],0,[0,0.17,0.83,1])
 for i in range(order.size()):
  var p=Vector2(493+i*42.0-(3 if i>0 else 0),42)
  var v=order[i]
  var radius=22 if i==0 else 16
  circle_face(v,p,radius,i==0)
  if slice and v.id==picked.id: g.draw_arc(p,radius+3,0,TAU,24,BAMBOO_PICK,1.5,true)
  if p.distance_to(mouse)<17: hover=visible_name(v)+" · 身法 "+str(v.spd)
 var line="%s %s　%d / %d　身法 %d"%[d.disciplines[picked.el],visible_name(picked),picked.hp,picked.max,picked.spd]
 cloud.gradient("queue",Rect2(442,80,396,29),[])
 center(line,448,101,384,15,Color("ffe8ad"))
 if f and not f.skip: tab("略过 S",Rect2(931,16,86,29),shorten)
 tab("战诀",Rect2(1025,16,71,29),key.bind(KEY_ESCAPE) if guide else advice)
 tab("自动中" if g.auto else "自动",Rect2(1103,16,74,29),g.toggle_auto,g.auto)
 tab("%d ×"%g.pace,Rect2(1183,16,65,29),g.change_speed)

func badges(v,with_shield=true):
 var list=[]
 if v.mark>=0: list.append(["雷","风","水","火","土","冰"][v.mark]+"印")
 if v.has("ward"): list.append("灵护")
 if v.get("broken",false): list.append("失势")
 if v.block: list.append("守")
 if v.pierce: list.append("破甲")
 if v.counter: list.append("反击")
 if with_shield and v.shield: list.append("盾"+str(v.shield))
 for k in d.namesFx:
  if v.status.get(k,0): list.append(d.namesFx[k]+str(v.status[k]))
 return " ".join(list)

func opponents():
 var slice=bamboo_slice()
 var picked=bamboo_display_target() if slice else target
 for v in g.live(g.mobs):
  var p=point(v)
  var h=height(v)*(1.19 if v.get("tall",false) else 1.0)
  var top=p.y-h
  var t=d.disciplines[v.el]+" "+visible_name(v)+" "+str(v.n)
  var w=maxf(g.font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+18,82)
  var left=p.x-w*0.5
  var active=v.id==picked.id if slice else v.i==g.focus
  var acting=slice and f and v.id==u.id
  var intent=f.skill if acting else q.intent(v,v.id!=u.id or (not slice and not not f))
  var heavy=intent.get("heavy",false) and not acting
  var badge=("蓄力 · "+intent.name+" " if heavy else "")+badges(v)
  if slice and v.get("broken",false): badge=badge.replace("失势","失势 · 攻势减弱")
  var r=Rect2(p.x-maxf(w,h*0.94)/2,top-26,maxf(w,h*0.94),h+28)
  if r.has_point(mouse) and not f:
   if slice: hover=v.name+"　"+(badge if heavy or v.get("broken",false) else intent.name+(" · "+badge if badge else ""))
   else: hover=v.name+"　"+q.intent(v,v.id!=u.id).name+(" · "+badge if badge else "")
  g.draw_rect(Rect2(left,top-26,w,22),Color("142123da" if not active else "283532ee"))
  center(t,left,top-10,w,14,Color("ffe8ad") if active else Color("ebfff8"))
  if active:
   var accent=BAMBOO_PICK if slice else Color("ffe8ad")
   g.draw_line(Vector2(left,top-27),Vector2(left+w,top-27),accent,2 if slice and pending!=null else 1)
   g.draw_colored_polygon(PackedVector2Array([Vector2(p.x-9,top+2),Vector2(p.x+9,top+2),Vector2(p.x,top+11)]),accent)
  meter(left+1,top-5,w-2,4,v.hp,v.max,Color("ff664f"))
  if badge:
   var width=g.font.get_string_size(badge,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+18
   g.draw_rect(Rect2(p.x-width/2,top-51,width,23),Color("612715ed" if heavy else "102427cc"))
   center(badge,p.x-width/2,top-34,width,15,Color("ffe8ad") if heavy else Color("ebfff8"))
  g.hit(r,choose.bind(v))

func friends():
 var options=q.targets(pending) if pending!=null else []
 var slice=bamboo_slice()
 for v in g.allies:
  var left=18+v.i*180
  var rect=Rect2(left,636,172,70)
  var aiming=slice and pending!=null
  var selected=aiming and v==aim_target
  var active=selected or (not aiming and (v.id==u.id or v in options))
  var fill=Color("f3dfae") if active else (Color("e4f3e8") if aiming and v in options else Color("eef6f4e8") if v.hp else Color("d9d5cce8"))
  jade_box(rect,fill,Color("c9a45c") if active else Color("9db8b4"),12,3 if selected else (2 if active else 1))
  circle_face(v,Vector2(left+33,670),23,selected if aiming else v in options)
  label(v.name,left+66,659,15,JADE_INK if v.hp else JADE_SOFT)
  label(d.disciplines[v.el],left+113,659,14,tint(v.el))
  label(d.roles[v.id] if v.hp else "倒下",left+134,659,12,JADE_SOFT)
  meter(left+66,664,96,5,v.hp,v.max,Color("73e9ad"))
  meter(left+66,674,96,5,v.mp,v.cap,Color("75ccff"))
  label("%d/%d"%[v.hp,v.max],left+65,695,13,Color("8a5a1e"))
  label("%d/%d"%[v.mp,v.cap],left+116,695,13,Color("2a6b8a"),48,HORIZONTAL_ALIGNMENT_RIGHT)
  if v.shield>0:
   jade_box(Rect2(left+3,610,51,22),Color("092720ee"),Color("8e8864"),6,1)
   center("盾"+str(v.shield),left+3,626,51,13,Color("f8e5ab"))
  var text_v=badges(v,false)
  if text_v:
   jade_box(Rect2(left+(57 if v.shield>0 else 3),610,112 if v.shield>0 else 166,22),Color("092720e6"),Color("627978"),6,1)
   label(text_v,left+(62 if v.shield>0 else 8),626,13,Color("d8ead7"),104 if v.shield>0 else 157)
  g.hit(rect,choose.bind(v))

func wheel():
 var caster=u if not u.foe else g.live(g.allies)[0] if g.live(g.allies) else g.allies[0]
 var list=[0,1,2,4,5,6] if b.demo else range(7)
 var bw=66.0
 var x0=1262-list.size()*bw
 jade_box(Rect2(x0-58,632,list.size()*bw+52,76),Color("e8f4f6d9"),Color("9db8b4"),16,1)
 circle_face(caster,Vector2(x0-30,670),24)
 for i in range(list.size()):
  var id=list[i]
  var r=Rect2(x0+i*bw,640,bw-6,60)
  var hot=r.has_point(mouse)
  var enabled=on_duty and not (bamboo_slice() and pending!=null) and (id!=3 or g.gate("frost"))
  var active=menu==id
  jade_box(r,Color("f3dfae") if active or (hot and enabled) else Color("fdf8ea"),Color("c9a45c") if active else Color("d8c493"),12,2 if active else 1)
  center("攻技术合物防退"[id],r.position.x,r.position.y+30,r.size.x,24,JADE_INK if enabled else JADE_SOFT)
  center(ACTIONS[id],r.position.x,r.position.y+52,r.size.x,14,Color("8a5a1e") if enabled else JADE_SOFT)
  if enabled: g.hit(r,command.bind(id))
  if hot: hover=ACTIONS[id]+"　"+["恢复 8 神","专属招式","五行仙术","V　同伴合击","选用行囊物品","减伤 85%　恢复 18 神","回到本境入口"][id]
 if on_duty and not (bamboo_slice() and pending!=null) and q.unique()!=null:
  var special=q.unique()
  tab(special.name+"  Z · "+str(special.cost)+" 神",Rect2(569,646,177,42),use.bind(special),false,not q.blocked(special))

func select_filter(index):
 if menu==2: el=index
 else: cat=index
 offset=0
 skill_row=0

func skill_entries():
 var list=q.exclusives()
 if menu==2:
  list=q.arts().filter(func(m):return m.el==el)
 if menu==4:
  list=[]
  for i in range(d.battleItems.size()):
   if d.battleItems[i] and s.items[i]>0 and (not cat or d.bagItems[i].cat==ITEMS[cat]): list.append(d.battleItems[i])
 return list

func skill_menu():
 if bamboo_slice(): return bamboo_menu()
 compact_skills()

func ordinary_select(k):
 var list=skill_entries()
 if list.is_empty(): return
 if k in [KEY_DOWN,KEY_UP]:
  ordinary_keyboard=true
  skill_row=clampi(skill_row+(1 if k==KEY_DOWN else -1),0,list.size()-1)
  if skill_row<offset: offset=skill_row
  elif skill_row>=offset+3: offset=skill_row-2
 if ordinary_keyboard and k in [KEY_ENTER,KEY_KP_ENTER]: use(list[clampi(skill_row,0,list.size()-1)])
 if k in [KEY_LEFT,KEY_RIGHT]:
  var step=1 if k==KEY_RIGHT else -1
  if menu==2: select_filter(posmod(el+step,5))
  if menu==4: select_filter(posmod(cat+step,CATEGORIES.size()))
  ordinary_keyboard=true

func compact_skills():
 var list=skill_entries()
 var filters=[]
 var title=u.name+" · 专属招式"
 if menu==2:
  title="五行仙术"
  for e in 5: filters.append(d.disciplines[e])
 elif menu==4:
  title="行囊物品"
  filters=CATEGORIES
 var left=SKILL_BOX.position.x
 var top=SKILL_BOX.position.y
 var w=SKILL_BOX.size.x
 var drop=27 if filters else 0
 var count=mini(3,list.size())
 var card=Rect2(left,top,w,83+40*maxi(1,count)+drop)
 jade_box(card,Color("f7f3e6f5"),Color("a89467"),12,1)
 label(title,left+14,top+24,17,Color("735126"),w-128)
 if list.size()>3:
  label("%d / %d"%[skill_row+1,list.size()],left+w-103,top+23,13,JADE_SOFT,61)
  tab("‹",Rect2(left+53,card.end.y-36,28,24),scroll.bind(-3),false,offset>0)
  tab("›",Rect2(left+w-83,card.end.y-36,28,24),scroll.bind(3),false,offset+count<list.size())
 label("×",left+w-31,top+23,20,JADE_INK,19)
 g.hit(Rect2(left+w-39,top,39,35),reset)
 if filters:
  var fw=(w-20.0)/filters.size()
  for e in filters.size():
   var fbox=Rect2(left+10+e*fw,top+35,fw-4,23)
   tab(filters[e],fbox,select_filter.bind(e),e==(el if menu==2 else cat))
 if not count:
  label("此类尚无可用招式" if menu==2 else "此类尚无可用物品",left+14,top+77+drop,15,JADE_SOFT,w-28)
  return
 offset=clampi(offset,0,maxi(0,list.size()-count))
 skill_row=clampi(skill_row,offset,offset+count-1)
 for idx in count:
  var m=list[offset+idx]
  var row=Rect2(left+10,top+35+drop+idx*40,w-20,38)
  var name=m.name+(" · 绝技" if m.get("ult",false) else "")
  var reason=q.blocked(m)
  var detail=reason if reason else ("×"+str(s.items[m.itemId]) if m.has("itemId") else (("∞" if g.free_magic() else str(m.cost))+" 神" if m.cost else ""))
  var hot=row.has_point(mouse) or skill_row==offset+idx
  jade_box(row,Color("efe2bb") if hot else Color("fffaf0"),Color("b8975d") if hot else Color("dbcbb0"),7,1)
  var p=row.position+Vector2(21,19)
  if m.has("itemId"): g.thing_icon(m.itemId,p,26)
  else: cloud.glyph(m,p,26)
  label(name,left+53,row.position.y+24,15,JADE_SOFT if reason else Color("825921") if m.get("ult",false) else JADE_INK,202)
  label(detail,left+w-104,row.position.y+24,13,JADE_SOFT,79,HORIZONTAL_ALIGNMENT_RIGHT)
  if not reason: g.hit(row,use.bind(m))
  if row.has_point(mouse): hover=m.name+" · "+m.desc
 label(list[skill_row].desc,left+13,card.end.y-40,13,JADE_SOFT,w-26)
 label("↑↓ 选招后 Enter 确认   Esc 返回",left+87,card.end.y-18,12,JADE_INK,w-165)

func bamboo_display_target():
 return aim_target if pending!=null and not aim_target.is_empty() else target

func bamboo_scope(move):
 return {"foe":"单体敌人","friend":"单体队友","other":"其他队友","dead":"倒下队友","self":"自身","team":"我方全体","all":"敌方全体","revive":"我方全体"}.get(move.target,"")

func bamboo_break_hint(move,opponent):
 if move.name=="流风诀" and not opponent.is_empty() and opponent.foe:
  if q.intent(opponent,true).get("heavy",false): return "可打断蓄力"
 return ""

func bamboo_swallow():
 pass

func bamboo_menu():
 var moves=skill_entries()
 var count=mini(BAMBOO_ROWS,moves.size())
 var tabs=d.disciplines.slice(0,5) if menu==2 else CATEGORIES if menu==4 else []
 var h=77+maxi(1,count)*36+(29 if not tabs.is_empty() else 0)
 var r=Rect2(22,596-h,333,h)
 var top=r.position.y
 jade_box(r,Color("f7f4e6f5"),Color("a98f61"),13,1)
 g.hit(r,bamboo_swallow)
 g.draw_line(Vector2(34,top+28),Vector2(343,top+28),Color("cfc09e"),1)
 label(["特技","五行仙术","行囊物品"][[1,2,4].find(menu)],36,top+21,18,JADE_INK)
 if moves.size()>count:
  label("%d / %d"%[skill_row+1,moves.size()],204,top+20,13,JADE_SOFT)
  choice("‹",247,top+4,25,scroll.bind(-count),false,21,16,offset>0)
  choice("›",274,top+4,25,scroll.bind(count),false,21,16,offset+count<moves.size())
 choice("×",320,top+4,25,bamboo_cancel,false,21,16)
 var y=top+31
 if not tabs.is_empty():
  var width=314.0/tabs.size()
  for i in range(tabs.size()):
   choice(tabs[i],32+i*width,y,width-4,select_filter.bind(i),i==(el if menu==2 else cat),24,13)
  y+=29
 if count==0:
  label("尚未领悟此系仙术" if menu==2 else "此类物品已用完",45,y+24,17,JADE_SOFT)
 for i in range(count):
  var index=offset+i
  var move=moves[index]
  var box=Rect2(32,y+i*36,313,32)
  var selected=index==skill_row
  var reason=q.blocked(move)
  var tint_row=Color("edf4e8") if selected else Color("f9f7eb") if not box.has_point(mouse) else Color("f0f5eb")
  jade_box(box,tint_row,Color("94713c") if selected else Color("d8ceb0"),8,2 if selected else 1)
  if selected: g.draw_rect(Rect2(36,box.position.y+7,3,18),Color("a18247"))
  var icon=Vector2(55,box.get_center().y)
  if move.has("itemId"): g.thing_icon(move.itemId,icon,24)
  else: cloud.glyph(move,icon,24)
  var title=move.name+(" ×"+str(s.items[move.itemId]) if move.has("itemId") else "")
  label(title,75,box.position.y+22,16,JADE_SOFT if reason else JADE_INK,140)
  var detail=reason if reason else bamboo_scope(move)
  if not reason and move.cost: detail+="　"+("∞" if g.free_magic() else str(move.cost))+" 神"
  label(detail,208,box.position.y+21,14,JADE_SOFT,128,HORIZONTAL_ALIGNMENT_RIGHT)
  if not reason: g.hit(box,use.bind(move))
 if count>0:
  var move=moves[skill_row]
  var context=bamboo_break_hint(move,target) if not q.blocked(move) else ""
  var description=target.name+" · "+context if context else move.desc
  label(description,36,565,14,Color("785522") if context else JADE_SOFT,308)
 label("↑↓ 选招　←→ 分类　Enter 确认　Esc 返回" if not tabs.is_empty() else "↑↓ 选招　Enter 确认　Esc 返回",36,585,13,JADE_INK,309)

func bamboo_aim_note():
 var r=Rect2(22,533,333,63)
 jade_box(r,Color("f7f4e6f5"),Color("a98f61"),13,1)
 g.hit(r,bamboo_swallow)
 var picked=bamboo_display_target()
 var context=bamboo_break_hint(pending,picked)
 label(pending.name+" → "+picked.name+(" · "+context if context else ""),36,557,16,JADE_INK,279)
 label("←→ / Tab 切换　Enter 确认　Esc 返回",36,581,13,JADE_SOFT,309)
 choice("×",320,540,25,bamboo_cancel,false,21,16)

func advice():
 guide=not guide
 if not bamboo_slice(): offset=0

func overlay():
 g.draw_rect(VIEW,Color("04151b99"))
 g.zones.clear()
 dark(222,39,836,642)
 center("合　击" if joint else "战　诀",244,91,792,27,Color("8a5a1e"))
 if joint:
  for i in range(7):
   var m=q.joint(i)
   var reason=q.blocked(m)
   var info=" · ".join(m.party.map(func(h):return d.people[h]))
   var y=119+i*68
   row("%d　%s　　%s"%[i+1,m.name,info],m.desc+"　每人 %d 神　好感 %d / %d"%[m.cost,q.bond(m.party),m.need],257,y,598,use.bind(m))
   choice(reason if reason else "合击",864,y+10,157,use.bind(m),not reason,42,16,not reason)
 else:
  center("水　›　火　›　风　›　土　›　雷　›　水　　　顺克 +40%　逆克 −25%",250,130,780,18,Color("8a5a1e"))
  var controls="头像从左至右为行动顺序。点击敌人锁定，选招后立即施放。治疗、复苏和凝露丹需再点队友头像。冰冻或眩晕跳过行动，封印禁用仙术，护盾先抵消伤害。"
  if bamboo_slice(): controls="头像从左至右为行动顺序。鼠标点敌锁定，再点招可速施；对单体队友施招时点其头像。键盘用方向键选招和选目标，回车确认，Esc 逐层返回。冰冻或眩晕会跳过行动，封印会限制需消耗神的招式。"
  text(controls,261,170,752,18,JADE_INK)
  text("雷击冰冻目标可破冰，火击中毒目标可燃毒，首段伤害提高 65%。普通敌人每三次行动重击，防御可减伤 85% 并回神。",261,250,752,18,JADE_INK)
  for i in range(6):
   var c=d.chains10[i]
   var words=["雷","风","水","火","土","冰"]
   label(words[c[0]]+" + "+words[c[1]]+"　"+c[2]+" · "+c[3],262+i%2*380,331+i/2*33,15,Color("8a5a1e"))
  var desc=g.rule("hint",[],"")
  if not desc and target.trait: desc=d.bossCards10[target.trait][0]
  if target.trait=="逆生竹王": desc="半血后穿云与群毒交替。流风诀能打断蓄力，磐石心可反击，净泉雨能驱毒。"
  if not desc: desc="护盾挡伤，封印可净化。合击要求同伴同时在场，且好感和神足够。每场每式限用一次。"
  text(desc,261,445,756,17,Color("2e7d5b"))
  text("1 普攻　2 特技　3 仙术　4 合击　5 物品　6 防御　　空格普攻　D 防御　R 用药\nTab 切敌　A 自动　X 倍速　S 略过演出　Esc 关闭菜单或查看战诀　Z 同游招式",261,525,760,17,JADE_INK)
 choice("返回战斗",550,606,180,key.bind(KEY_ESCAPE),true,42,18)
 if not joint: choice("撤离",855,606,150,g.retreat)

func phase_note():
 # 场名下方的空隙，不挡行动列、蓄力名或后排同伴。像素坐标与 1280×720 战场对齐。
 var a=1.0 if g.prefs[3] else window(g.pause_left,0.0,g.modules.cadence.PHASE_DURATION,0.14)
 if a<=0.001: return
 var rows=g.pause_text.split("　·　",true,1)
 var heading=rows[0] if rows.size()>1 else "战势"
 var detail=rows[-1].split("，",true,1)
 var r=Rect2(28,86,371,74)
 var paper=StyleBoxFlat.new()
 paper.bg_color=Color("f5f4df",0.93*a)
 paper.border_color=Color("d1ae65",a)
 paper.set_border_width_all(1)
 paper.set_corner_radius_all(4)
 paper.corner_radius_bottom_right=8
 paper.corner_radius_bottom_left=18
 paper.shadow_color=Color("001f26",0.28*a)
 paper.shadow_size=5
 paper.shadow_offset=Vector2(0,3)
 g.draw_style_box(paper,r)
 g.draw_set_transform(r.position+Vector2(r.size.x+3,-3),0,Vector2(-1,1))
 pic("corner",0,0,75,68,Color(1,1,1,a))
 g.draw_set_transform(Vector2.ZERO)
 part("bamboo_motion",12,6,3,Rect2(31,87,69,69),Color(0.65,0.93,0.88,a))
 if heading=="逆竹折腰" and ResourceLoader.exists("res://assets/bamboo_note.webp"):
  pic("bamboo_note",100,92,117,30,Color(1,1,1,a))
 else:
  label(heading,102,116,21,Color("19534a",a))
 var first=detail[0]+("，" if detail.size()>1 else "")
 label(first,102,144,17,Color("154453",a))
 if detail.size()>1:
  var second_x=102+g.font.get_string_size(first,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
  label(detail[1],second_x,144,17,Color("a84715",a))

func draw():
 hover=""
 var painted=g.modules.acting.painted_combo()
 var personal=solo.current()
 scene(painted,personal)
 cloud.gradient("fightSky",Rect2(0,0,1280,147),[Color("05121bc4"),Color("16212b00")],1)
 cloud.gradient("fightFloor",Rect2(0,554,1280,166),[Color("02090d00"),Color("02090dd9")],1,[0,0.91])
 banner()
 if not painted and personal<0 and not (f and f.skill.get("ult",false) and f.time<1): opponents()
 friends()
 wheel()
 if menu>=0 and on_duty: skill_menu()
 var slice=bamboo_slice()
 if slice and pending!=null and on_duty: bamboo_aim_note()
 var line=g.last_hit
 if painted or personal>=0 or (slice and pending!=null): line=""
 elif pending!=null: line="请选择高亮队友 · "+pending.name
 elif slice and f and not f.skip and f.skill.name!="普攻": line=""
 elif on_duty:
  line=u.name+"　·　"+d.roles[u.id]+"　身法 "+str(u.spd)
  line+=["","　·　雨天水系 +15%","　·　雪天水系 +10% 火系 −10%","　·　雷暴雷系 +35%","　·　雾"][g.modules.land.weather()]
  if b.has("lesson") and not g.score.arts: line="先施展心诀 · "+d.tests22[b.lesson]
  if not b.demo and not b.trial and not b.has("lesson") and u.id in range(4) and (not slice or u.id!=0):
   line+="　"+["流风诀破势","净化回神","换系增伤","沧海珠代挡"][u.id]
  if slice and u.id==0 and not q.blocked(d.books[0][0]):
   var context=bamboo_break_hint(d.books[0][0],target)
   if context: line+="　流风诀"+context
  if slice and menu>=0: line=""
  elif hover: line=hover
 if not line.is_empty():
  # Leave the three portrait cards wholly free for independent shield/status.
  var w=clampf(g.font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+60,228,675)
  var r=Rect2(1258-w,596,w,30)
  cloud.gradient("castline",r,[Color("071a2200"),Color("071a22e6"),Color("071a22e6")],0,[0,0.12,1])
  label(line,r.position.x+40,r.position.y+21,16,Color("ffe8ad"),w-55,HORIZONTAL_ALIGNMENT_RIGHT)
 g.rule("overlay")
 if (painted or personal>=0) and g.pause_left<=0:
  var alpha=g.modules.acting.cinema_alpha() if painted else solo.cinema_alpha()
  if alpha>0.003:
   RenderingServer.canvas_item_clear(lights.get_canvas_item())
   g.zones.clear()
  if painted: g.modules.acting.film.opener()
  else: solo.opener(alpha)
  if alpha>0.003:
   var skip=Rect2(931,16,86,29)
   center("略过  S",skip.position.x,36,skip.size.x,16,Color("ffefcc" if skip.has_point(mouse) else "a5b0ac",alpha))
   g.hit(skip,shorten)
 if guide or joint: overlay()
 if g.pause_left>0:
  if g.rule("interlude",[],false): return
  if g.pause_text.begins_with("逆竹折腰　·　"): phase_note()
  else:
   g.draw_rect(Rect2(0,282,1280,135),Color("03121ee1"))
   center(g.pause_text,42,359,1196,26,Color("ffe8ad"))
  g.zones.clear()
  g.hit(VIEW,key.bind(KEY_ENTER))
