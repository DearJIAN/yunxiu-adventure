extends "res://tests/joint_cinema.gd"
## Use the live player menu, pause, real target resolution and skip hit box.
## Compare every cast with its own result at 2x/4x, reduced motion and skip.
var moves=[]
var ui
var solo

func redraw_solo():
 g.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw

func run():
 g.set_process(false)
 g.prepare()
 q=g.modules.clash
 ui=g.modules.arena
 solo=ui.solo
 check(solo.phase_at(0.0)==0.0 and solo.phase_at(1.08)==24.0,"first and last cells")
 for tick in range(7,24):
  check(is_equal_approx(solo.phase_at(tick/30.0),tick-3.0),"authored timing at "+str(tick))
 for step in range(1,109):
  check(solo.phase_at(step/100.0)>solo.phase_at((step-1)/100.0),"continuous progression "+str(step))
 for catalog in [d.books,d.scrolls9]:
  for hero in range(4):
   for m in catalog[hero]:
    if m.get("ult",false): moves.append([hero,m])
    else: check(solo.identify(m)==-1,"ordinary skills never open a solo reel")
 for m in d.joint10: check(solo.identify(m)==-1,"joint moves keep their own art")
 check(solo.identify({"name":"天河落","ult":true,"duo":1})==-1,"joint takes priority")
 check(solo.identify({"name":"未知招式","ult":true})==-1,"unknown skills retain their usual presentation")
 if not check(moves.size()==20 and solo.NAMES.size()==20,"all twenty personal ultimates"): return
 for index in moves.size():
  var m=moves[index][1]
  check(solo.identify(m)==index and solo.NAMES[index]==m.name,m.name+" art order")
  var baseline=await from_menu(index)
  if baseline.is_empty(): continue
  for pace in [2,4]:
   check(await variant(index,pace,"speed")==baseline,m.name+" same result at %dx"%pace)
  for mode in ["reduced","mouse","missing"]:
   check(await variant(index,1,mode)==baseline,m.name+" same result: "+mode)
  if m.hits>1: check(await variant(index,1,"late")==baseline,m.name+" skip after contact")
 g.prefs[3]=0

func start_solo(index,pace=1,reduce=false):
 var h=moves[index][0]
 var m=moves[index][1]
 g.prefs[3]=int(reduce)
 s.schools[h]=range(d.scrolls9[h].size())
 arrange(0,[h,(h+1)%4,(h+2)%4],5 if index==0 else 3)
 if not m.power:
  g.allies[1].hp=0 if m.target=="revive" else 18
  g.allies[2].hp=21
  g.allies[0].status.poison=2
 if pace>1: press(KEY_X)
 if pace==4: press(KEY_X)
 check(g.pace==pace and not q.blocked(m),m.name+" available at "+str(pace)+"x")
 return m

func complete(f):
 var hand=g.score.round
 for tick in 240:
  if not is_same(g.fx,f): break
  g.tick_fight(0.02)
 check(not is_same(g.fx,f) and f.hits==f.skill.hits,f.skill.name+" all contacts exactly once")
 check(g.score.moves==1 and g.score.joints==0 and g.score.round==hand+1,f.skill.name+" one handoff")
 check(solo.current()==-1 and solo.cinema_alpha()==0,f.skill.name+" no lingering opener")
 return [snapshot(),g.score.duplicate(true),g.actor.id,g.now,g.focus,f.hits]

func from_menu(index):
 var m=start_solo(index)
 var cast=m.name
 var before=g.actor.mp
 press(KEY_2)
 var row=ui.skill_entries().find(m)
 if not check(ui.menu==1 and row>=0,cast+" in the real skill menu"): return []
 for i in row: press(KEY_DOWN)
 await redraw_solo()
 check(ui.skill_row==row and row-ui.offset in [0,1,2],cast+" menu focus and scroll")
 click(ui.SKILL_BOX.get_center().x,ui.SKILL_BOX.position.y+52+(row-ui.offset)*40)
 if not check(g.fx and g.fx.skill==m and solo.current()==index,cast+" click to cast"): return []
 var f=g.fx
 check(g.actor.mp==before-m.cost and g.score.moves==1,cast+" charged exactly once")
 check(is_equal_approx(f.hit,1.38) and is_equal_approx(f.len,1.38+0.16*(m.hits-1)+0.58),cast+" original schedule")
 var expected=g.mobs if m.target=="all" else [g.mobs[g.focus]] if m.target=="foe" else g.allies
 check(f.targets==expected,cast+" selected targets")
 var charged=snapshot()
 var previous=solo.cinema_alpha()
 check(previous==0,cast+" starts in battle")
 var path="res://assets/solo_cinema/"+("a/" if index<10 else "b/")+"%d.webp"%index
 check(solo.sheet and solo.sheet.resource_path==path and solo.sheet.get_size()==Vector2(3600,1620),cast+" matching 5x5 reel")
 for t in [0.045,0.115,0.44,0.72,0.91,1.03,1.08,1.35]:
  g.tick_fight(t-f.time)
  var a=solo.cinema_alpha()
  check(f.hits==0 and snapshot()==charged,cast+" no early effect at "+str(t))
  if t<0.15: check(previous<a and a<1,cast+" fade in")
  elif t<0.85: check(is_equal_approx(a,1.0),cast+" title visible")
  elif t<1.08: check(a>0 and a<previous,cast+" fade out")
  else: check(a==0,cast+" battlefield before first contact")
  previous=a
  if t==0.44:
   await redraw_solo()
   check(g.zones.size()==1 and g.zones[0][0].has_point(Vector2(957,28)),cast+" only skip enabled")
   press(KEY_ESCAPE)
   press(KEY_S)
   g.tick_fight(0.80)
   check(ui.paused and is_equal_approx(f.time,t) and a==solo.cinema_alpha(),cast+" guide freezes action and skip")
   press(KEY_ESCAPE)
   if index==0:
    g.pause_banner("逆竹折腰　·　穿云单攻与群毒交替，流风诀可破势",1.35)
    await redraw_solo()
    press(KEY_S)
    g.tick_fight(0.2)
    check(g.pause_left>0 and is_equal_approx(f.time,t) and g.zones.size()==1 and g.zones[0][0].has_point(Vector2(580,327)),"phase message takes priority")
    click(580,327)
    check(g.pause_left<=0 and is_equal_approx(f.time,t),"dismiss phase without skipping")
 await redraw_solo()
 g.tick_fight(0.04)
 check(f.hits==1 and is_equal_approx(f.time,1.39),cast+" one real contact")
 if m.get("teamShield",0) or m.get("shield",0):
  check(g.allies.all(func(v):return v.shield>0),cast+" wards all living recipients")
 if m.target=="revive":
  check(g.allies[1].hp>0 and g.allies[1].rose_at==g.clock,cast+" revival on contact")
 if m.get("clean",false): check(not g.actor.status.get("poison",0),cast+" cleansed on contact")
 await redraw_solo()
 return complete(f)

func variant(index,pace,mode):
 var m=start_solo(index,pace,mode=="reduced")
 ui.use(m)
 if not check(g.fx and g.fx.skill==m,m.name+" cast "+mode): return []
 var f=g.fx
 g.tick_fight(0.42/pace)
 if mode in ["missing","reduced"]:
  solo.select_move(-1)
  if mode=="missing":
   solo.select_move(index)
   solo.sheet=null
  check(solo.cinema_alpha()==0 and not solo.sheet,m.name+" field fallback "+mode)
  await redraw_solo()
  var skips=g.zones.filter(func(z):return z[0]==Rect2(931,16,86,29))
  check(skips.size()==1 and g.zones.size()>1,m.name+" normal battle controls remain available "+mode)
 else:
  check(is_equal_approx(solo.cinema_alpha(),1.0),m.name+" visible at "+str(pace)+"x")
  if mode=="mouse":
   await redraw_solo()
   click(957,28)
   check(f.time>=f.len and f.hits==0 and solo.cinema_alpha()==0,m.name+" click skips only the animation")
  elif mode=="late":
   g.tick_fight(0.97)
   check(f.hits==1,m.name+" first hit before skip")
   press(KEY_S)
   check(f.time>=f.len and f.hits==1,m.name+" keyboard skip after contact")
 if mode=="missing": solo.select_move(-1)
 return complete(f)
