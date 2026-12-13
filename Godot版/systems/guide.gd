extends "res://systems/page.gd"
const STEPS=[
 ["循路而行","按住 WASD、方向键，或点脚下石路走几步。","示范行走"],
 ["树下藏珍","点亮光处的宝箱，或按 G 让队伍循路过去。","追踪宝箱"],
 ["换上佩剑","比较新旧佩剑，试着把溪光剑装备给听澜。","试穿"],
 ["试一式仙术","绿灵拦路。下一场练习可以放心试招，精、神和物品都会还原。","进入演练"],
 ["身法与五行","先点敌人，再按数字 1–6 施法。按 A 交给队友，X 可加速。","切换自动"]]
var step=0
var saved={}
var chest={}
var last=Vector2.ZERO
var distance=0.0
var to_title=false
var alone=false
var land:
 get: return g.modules.land

func enter(arg):
 if arg=="finish": return
 if g.laboratory or g.practicing:
  say("请先返回普通档体验教学")
  return g.leave_mode()
 to_title=g.origin=="title" or g.return_book=="title"
 alone=false
 saved=s
 g.practicing=true
 g.s=g.template.duplicate(true)
 g.s.music=saved.music
 g.hero=0
 g.resume_field()
 g.prepare()
 g.rest()
 g.objects=g.objects.filter(func(o):return not o.type in [4,5,6,7,22,23])
 land.safe_time=3600
 step=0
 distance=0
 last=g.pos()
 chest=g.objects.filter(func(o):return o.type==8)[0]

func demo():
 if g.practicing: return
 to_title=g.origin=="title"
 alone=true
 saved=s
 g.practicing=true
 g.s=g.template.duplicate(true)
 s.music=saved.music
 s.level=4
 s.party=[0,1,2]
 g.rest()
 step=4
 g.begin(7,3,5,"guide")

func end(ok=false):
 if not g.practicing: return
 g.practicing=false
 g.modules.records.activate(saved)
 g.prepare()
 # Rebuilding the field also reveals the entry cell. A rehearsal must not
 # grant exploration credit before the player actually resumes the field.
 g.s=saved
 land.last_seen=Vector2.INF
 saved={}
 g.auto=s.auto_battle
 g.pace=s.speed
 if ok and not alone:
  step=5
  g.open_mode("guide","finish")
 elif to_title: g.screen="title"
 else: say("练习已结束，原进度未变")

func next_step():
 match step:
  0: land.pursue(Vector2(663,747))
  1:
   if g.pos().distance_to(g.xy(chest))<64: treasure()
   else: land.pursue(g.xy(chest))
  2:
   g.equipped(chest.n)
   g.resume_field()
   step=3
  3:
   step=4
   g.begin(5,1,2,"guide")
  4: g.toggle_auto()
  5: g.track()

func tick():
 if step==0:
  distance+=g.pos().distance_to(last)
  last=g.pos()
  if distance>=39:
   step=1
   g.modules.music.chime("confirm")
 if step==1 and g.pos().distance_to(g.xy(chest))<56: treasure()

func treasure():
 if step!=1: return
 land.stop()
 step=2
 s.done[chest.key]=true
 if not chest.n in s.owned: s.owned.append(chest.n)
 g.cache_scene()
 g.screen="mode"
 g.current="guide"

func input(k):
 if k==KEY_ESCAPE: return end()
 if step==4 and g.screen=="fight": return false
 if k in [KEY_SPACE,KEY_G,KEY_ENTER]: next_step()
 return true

func tap(at):
 if step>1: return
 var pos=land.camera+at/land.zoom
 if step==1 and pos.distance_to(g.xy(chest))<87: return next_step()
 land.stop()
 land.pursue(land.confine(pos))

func overlay():
 if alone or step==2 or step>4: return
 var y=44 if step==4 else 527
 if step==1:
  var pos=land.view(g.xy(chest)-Vector2(0,45))
  choice("开启",pos.x-45,pos.y-24,90,next_step,true)
 dark(223,y,834,112)
 g.modules.cloud.face(1,Rect2(239,y+16,80,80))
 label("月棠　／　实景教学 %d · 5"%(step+1),337,y+28,15,Color("9cd9cf"))
 label(STEPS[step][0],337,y+57,22,GOLD)
 text(STEPS[step][1],337,y+81,521,15,WHITE)
 choice(STEPS[step][2],882,y+14,154,next_step,true)
 choice("退出教学",882,y+61,154,end)

func back():
 if g.practicing: end()
 else: g.resume_field()

func key(k):
 if k==KEY_ESCAPE: back()
 elif k in [KEY_SPACE,KEY_ENTER]: next_step()

func draw():
 if step==5:
  shell("月棠 · 江湖再会",668,360)
  g.modules.cloud.face(1,Rect2(592,255,96,96))
  text("练习结束，已回到你的旅程。记不清操作时按 H，找不到路就打开行记。",364,399,555,18,WHITE)
  choice("自由探索",452,465,155,back)
  choice("去客栈开启序章" if not s.phase else "继续旧梦",630,465,182,next_step,true)
  return
 shell("月棠 · 宝箱里的剑",758,554)
 var items=[s.wear[0][0],chest.n]
 for j in range(2):
  var id=items[j]
  g.gear_icon(id,Vector2(472+j*335,261),193)
  center(d.gear[id][0],350+j*335,401,242,23,GOLD)
  center("攻击 +%d"%g.gear_value(id),350+j*335,442,242,18,WHITE)
 center("›",590,286,100,56,GOLD)
 center("换上溪光剑，看看攻击能提高多少。以后按 B 打开装备，点一件就能比较属性。",267,508,747,17,WHITE)
 choice("换上溪光剑",444,552,181,next_step,true)
 choice("退出教学",653,552,181,end)
