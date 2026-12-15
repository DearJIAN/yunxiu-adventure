extends "res://tests/cadence.gd"
## Compare the same live action via the player's joint menu, never by calling impact directly.
const CASTS=[[2,3,1],[0,2,3],[0,3,1],[1,2,0],[0,1,3],[1,3,2],[3,2,1]]
const ENEMIES=[3,5,3,2,3,4,3]
const BEATS=[4,8,5,5,1,5,5]
# These names are also painted into the matching title.png.
const LETTERING=["冰火九重天","万剑归宗","九霄神雷","星河落九天","青莲渡世","风雷天动","五灵镇魔阵"]

func arrange(id,party=[],count=0):
 seed(317+id)
 s.area=3
 s.phase=7
 s.step=20
 s.party=(CASTS[id] if party.is_empty() else party).duplicate()
 s.lead=s.party[0]
 s.level=4
 s.wear=d.starting.duplicate(true)
 s.clock=390
 x.story.day=0
 s.auto_battle=false
 s.speed=1
 x.union.bond.fill(10)
 g.rest()
 g.resume_field()
 g.begin(5,8,ENEMIES[id] if count==0 else count,"spar")
 g.actor=g.allies[0]
 g.hitstop=0.0
 g.clock=3.0
 if id==1:
  for opponent in g.mobs: opponent.shield=55
 if id==2 and g.mobs.size()>1: press(KEY_TAB)
 if id==4:
  g.allies[0].hp=9
  g.allies[0].status.poison=2
  g.allies[1].hp=25
  g.allies[1].status.burn=1
  g.allies[2].hp=0
  g.allies[2].hurt=1.0

func snapshot():
 return (g.allies+g.mobs).map(func(v):
  return [v.id,v.hp,v.mp,v.shield,v.status.duplicate(),v.pierce,v.mark,v.turns,v.next])

func play(id,speed=1,skip=-1,reduce=false,party=[],count=0):
 g.prefs[3]=int(reduce)
 arrange(id,party,count)
 var move=q.joint(id)
 var cast=move.name
 var team=g.allies.filter(func(v):return v.id in move.party)
 var chosen=g.mobs[g.focus]
 var before=snapshot()
 var hand=g.score.round
 if speed>1: press(KEY_X)
 if speed==4: press(KEY_X)
 press(KEY_V)
 check(g.modules.arena.joint and g.pace==speed,cast+" menu and speed")
 press(KEY_1+id)
 if not check(g.fx and g.fx.skill.duo==id and g.fx.hits==0,cast+" cast"): return []
 var f=g.fx
 var expected=g.allies if id==4 else [chosen] if id==2 else g.mobs
 check(f.targets==expected and f.skill.hits==BEATS[id],cast+" targeting and hit count")
 check(f.skill.party==(s.party if id==6 else d.joint10[id].party),cast+" active party")
 check(g.score.used==[id] and g.score.joints==1 and g.score.moves==1 and q.blocked(move)=="本场已用",cast+" single charge")
 for v in g.allies:
  check(v.mp==before[v.i][2]-(move.cost if v in team else 0),cast+" cost "+str(v.id))
  var delay=g.period(v)*0.25 if v in team and v!=g.actor else 0.0
  check(is_equal_approx(v.next,before[v.i][8]+delay),cast+" partner delay "+str(v.id))
 var charged=snapshot()
 var shortened=false
 var hits=[]
 for tick in range(500):
  if not is_same(g.fx,f): break
  if not shortened and skip>=0 and f.hits==skip:
   press(KEY_S)
   shortened=true
  var previous=f.hits
  g.tick_fight(0.02)
  if f.hits>previous:
   if not shortened:
    check(f.hits==previous+1,cast+" atomic contact")
    if f.hits==1: check(f.time>=f.hit and f.time<f.hit+speed*0.02+0.0001,cast+" contact timing")
   hits.append(f.hits)
  elif not f.hits and tick==10:
   check(snapshot()==charged,cast+" no early effect")
 check(shortened==(skip>=0) and f.hits==BEATS[id] and (shortened or hits.size()==BEATS[id]),cast+" all contacts exactly once")
 check(not is_same(g.fx,f) and g.score.round==hand+1 and g.score.moves==1 and g.score.joints==1,cast+" one handoff")
 check(not g.modules.arena.paused and not g.modules.acting.partner(team[0]),cast+" no lingering cast")
 match id:
  1: check(g.mobs.all(func(v):return v.shield==0),cast+" shields cleared")
  2:
   for v in g.mobs:
    if v==chosen: check(v.hp<before[3+v.i][1] and v.status.get("stun",0)==1,cast+" focused stun")
    else: check(v.hp==before[3+v.i][1] and not v.status,cast+" bystander")
  3: check(g.mobs.all(func(v):return v.pierce>0),cast+" armor break")
  4:
   check(g.allies.all(func(v):return v.hp>0 and not q.afflicted(v) and v.shield>0),cast+" revived, cleansed and protected")
   check(g.battle.get("raised",false) and g.score.healed>0 and g.score.damage==0,cast+" no damage")
  5:
   for v in g.mobs: check(is_equal_approx(v.next,before[3+v.i][8]+g.period(v)*0.5),cast+" delay")
  6:
   check(g.allies.all(func(v):return v.shield>0),cast+" protected the current trio")
   check(g.mobs.all(func(v):return v.status.get("seal",0)==2),cast+" two seal turns")
 return [snapshot(),g.score.duplicate(true),g.actor.id,g.now,g.focus,f.hits]

func run():
 g.set_process(false)
 g.prepare()
 q=g.modules.clash
 check_atlases()
 check_controls()
 for id in range(7): check_opener(id)
 for id in range(7):
  var original=play(id)
  print("PARITY ",id," ",JSON.stringify(original))
  if original.is_empty(): continue
  for pace in [2,4]: check(play(id,pace)==original,"same result at %dx %s"%[pace,id])
  check(play(id,1,0)==original,"same result skipping opener "+str(id))
  if BEATS[id]>1: check(play(id,1,2)==original,"same result skipping after two "+str(id))
  check(play(id,1,-1,true)==original,"same result with less motion "+str(id))
 for trio in [[0,1,2],[2,0,3],[1,3,0]]:
  var normal=play(6,1,-1,false,trio,1)
  check(not normal.is_empty() and play(6,1,0,false,trio,1)==normal,"alternate active trio "+str(trio))

func check_opener(id):
 var art=g.modules.acting
 g.prefs[3]=0
 arrange(id)
 press(KEY_V)
 press(KEY_1+id)
 if not check(g.fx and art.painted_combo(),"live painted combo "+str(id)): return
 var f=g.fx
 var cast=f.skill.name
 var film=art.film
 var path="res://assets/combo_cinema/%d/"%id
 check(cast==LETTERING[id],cast+" lettering matches the move")
 if not check(film.montages.size()==3 and film.lettering and film.shots.is_empty(),cast+" uses motion art instead of still fallback"): return
 for index in range(3):
  var reel=film.montages[index]
  check(reel.resource_path==path+"m%d.webp"%index and reel.get_size()==Vector2(2160,972),cast+" 3 by 3 animated shot "+str(index))
 check(film.lettering.resource_path==path+"title.png" and film.lettering.get_size()==Vector2(600,130),cast+" calligraphic title")
 var charged=snapshot()
 check(is_equal_approx(f.hit,1.38) and is_equal_approx(f.len,f.hit+(BEATS[id]-1)*0.16+0.58),cast+" original action timing")
 var previous=art.cinema_alpha()
 check(previous==0,cast+" starts on the field")
 for t in [0.04,0.11,0.4,0.7,0.9,1.02]:
  g.tick_fight(t-f.time)
  var alpha=art.cinema_alpha()
  check(alpha>0 and f.hits==0 and snapshot()==charged,cast+" opener "+str(t))
  if t<0.2: check(alpha>previous and alpha<1,cast+" fades in")
  elif t<0.8: check(is_equal_approx(alpha,1.0),cast+" steady title window")
  else: check(alpha<previous,cast+" fades out")
  previous=alpha
  if t==0.4:
   press(KEY_ESCAPE)
   g.tick_fight(0.8)
   check(g.modules.arena.paused and is_equal_approx(f.time,t) and art.cinema_alpha()==alpha and f.hits==0,cast+" clock frozen under guide")
   press(KEY_ESCAPE)
  g.prefs[3]=1
  check(art.cinema_alpha()==0,cast+" reduced motion")
  g.prefs[3]=0
 g.tick_fight(1.08-f.time)
 check(art.cinema_alpha()==0 and f.hits==0 and snapshot()==charged,cast+" opener clears before release")
 g.tick_fight(f.hit-0.05-f.time)
 check(art.cinema_alpha()==0 and art.painted_combo() and f.hits==0,cast+" field visible before first impact")
 press(KEY_S)
 g.tick_fight(0.02)
 check(art.cinema_alpha()==0 and not art.painted_combo() and f.hits==BEATS[id],cast+" overlay cleared on skip")

func check_controls():
 var art=g.modules.acting
 arrange(6,[1,3])
 press(KEY_V)
 press(KEY_7)
 check(not g.fx and g.modules.arena.joint and not art.painted_combo() and art.cinema_alpha()==0,"two active members cannot fake a third")
 press(KEY_ESCAPE)
 press(KEY_SPACE)
 check(g.fx and not art.painted_combo() and art.cinema_alpha()==0,"normal attack has no opening")
 press(KEY_S)
 g.tick_fight(0.02)
 arrange(4)
 g.allies[1].hp=0
 press(KEY_V)
 press(KEY_5)
 check(not g.fx and g.modules.arena.joint and not g.score.used,"both casters must be alive for revival")
 press(KEY_ESCAPE)

func check_boxes(sheet,boxes,actor):
 var page=Rect2(Vector2.ZERO,sheet.get_size())
 for b in boxes:
  if b.size()!=(7 if actor else 6) or b[2]<=0 or b[3]<=0: return false
  if not page.encloses(Rect2(b[0],b[1],b[2],b[3])): return false
  if b[4]<0 or b[4]>1 or b[5]<0 or b[5]>1: return false
  if actor and b[6]<=0: return false
 return not boxes.is_empty()

func check_atlases():
 var tracks=g.read_data("res://data/combo.json")
 if not check(tracks.size()==7,"seven combo tracks"): return
 for id in range(7):
  var path="res://assets/combo/%d/"%id
  var track=tracks[id]
  var actors=load(path+"actors.png")
  var effects=load(path+"fx.png")
  check(effects and check_boxes(effects,track.fx,false),"valid effects "+str(id))
  for member in (range(4) if id==6 else d.joint10[id].party):
   var key=str(member)
   if not check(actors and check_boxes(actors,track.actors.get(key,[]),true),"valid actor %d/%s"%[id,key]): continue
   var poses=track.poses.get(key,[])
   check(poses.size()>0 and poses.all(func(p):return p[1]>=0 and p[1]<track.actors[key].size()),"valid poses %d/%s"%[id,key])
  for shot_id in range(3):
   check(ResourceLoader.exists(path+"c%d.webp"%shot_id),"opening %d/%d"%[id,shot_id])
