extends "res://journey.gd"
## The battle clock only advances on a completed action. Selecting a target,
## consulting a move or changing the presentation speed never advances it.
var allies=[]
var mobs=[]
var actor={}
var focus=0
var ally=0
var fight_key=""
var battle={}
var score={}
var last_hit=""
var auto=false
var pace=1
var fx={}
var clock=0.0
var wait_timer=0.0
var now=0.0
var combo=0
var pops=[]
var shake=-1.0
var hitstop=0.0
var snapshot={}
var pause_text=""
var pause_left=0.0
var expired=false
var pet_time=-5.0

func trial(owner,params):
 if not temporary.is_empty() or screen=="fight": return
 temporary={"owner":owner,"record":params.duplicate(true),"before":s.duplicate(true),"origin":origin,"trail":trail.duplicate(),"current":current,"screen":screen,"hero":hero}
 begin(params.type,params.n,params.size,"trial",temporary.record)

func rule(method,args=[],fallback=null):
 if not temporary.is_empty():
  var handler=modules[temporary.owner]
  if handler.has_method("trial_"+method): return handler.callv("trial_"+method,args)
 return fallback

func finish_trial(won,lost=false):
 var prev=temporary
 var data=prev.record
 data.score=score.duplicate(true)
 data.score.grade=grade()
 data.lost=lost
 data.items=s.items.duplicate()
 data.remaining=allies.map(func(u):return [u.id,u.hp,u.mp])
 temporary={}
 s=prev.before
 origin=prev.origin
 trail=prev.trail
 current=prev.current
 screen=prev.screen
 hero=prev.hero
 auto=s.auto_battle
 pace=s.speed
 fx={}
 modules[prev.owner].result(won,data)

func raining():
 return modules.land.weather()==1

func encounter(o):
 var king=o.type==7
 var size=5 if king else (1+(o.id+s.area*2)%[3,4,5,3,4,5,5][s.area])
 var dir=xy(o).direction_to(pos())
 var sneak=not king and not o.get("chasing",false) and dir.dot(o.get("facing",Vector2.ZERO))< -0.42
 begin(o.type,o.n,size,o.key,{"ambush":sneak,"fog":modules.land.weather()==4 and not king})

func unit(id,idx,name_text,el,hp,mp,spd,atk,defense):
 return {"id":id,"i":idx,"foe":id>=4,"name":name_text,"el":el,"hp":hp,"max":hp,"mp":mp,"cap":mp,"spd":spd,
 "atk":atk,"def":defense,"turns":0,"shield":0,"status":{},"block":false,"king":false,"next":10000.0/spd,
 "hurt":-2.0,"pierce":0,"counter":false,"crystal":false,"mark":-1,"trait":"","rest":0,"lotus":0}

func begin(kind,n,count,key,params={}):
 modules.land.stop()
 if screen=="field": cache_scene()
 if key not in ["trial","guide","mirror"]: store_slot()
 snapshot=s.duplicate(true)
 screen="fight"
 timer=0
 fight_key=key
 battle=params.duplicate(true)
 if key=="plot": battle.original31=params.duplicate(true)
 battle.merge({"type":kind,"n":n,"size":count,"title":db.names[s.area],"trial":key=="trial","demo":key=="guide","ambush":false,"fog":false,"rehearse":false})
 var demo=battle.demo
 var gentle=battle.trial or key=="mirror"
 auto=s.auto_battle and not demo
 pace=1 if demo else s.speed
 score={"round":0,"links":0,"joints":0,"breaks":0,"outs":0,"damage":0,"peak":0,"moves":0,"seasons":[],"arts":[],"used":[],"chains":[],"kinds":[],"pet":0,"healed":0,"items":0}
 clock=0.0
 now=0.0
 shake=-1.0
 pet_time=-5.0
 focus=0
 pops=[]
 combo=0
 fx={}
 pause_left=0
 expired=false
 allies=[]
 mobs=[]
 var team=battle.get("party",s.party)
 for h in team:
  var v=stats(h)
  if demo:
   v[0]=34
   v[1]=11
   v[2]=210
   v[3]=60
  var spd=db.swift[h]+v[4]-100+s.level+4*s.veins[h][4]
  var u=unit(h,allies.size(),db.people[h],db.affinity[h],v[2],v[3],spd,v[0],v[1])
  u.v=v
  if not demo:
   u.hp=min(s.hp[h],u.max)
   u.mp=min(s.mp[h],u.cap)
   var ids=s.wear[h]
   if 149 in ids: u.next*=0.75
   if 150 in ids: u.mp=mini(u.cap,u.mp+12)
   if 159 in ids and raining(): modules.clash.shield(u,0.18)
   if 151 in ids: u.shield=ceili(u.max*0.15)
  if battle.ambush: u.next*=0.38
  if battle.rehearse:
   u.max=max(220,u.max)
   u.hp=u.max
   u.cap=max(70,u.cap)
   u.mp=u.cap
   u.atk=max(46,u.atk)
   u.def=max(10,u.def)
  allies.append(u)
 var lineup=battle.get("lineup",[])
 for i in range(clampi(int(count if not lineup else lineup.size()),1,5)):
  var config=lineup[i] if lineup else {}
  var attrs=config.get("stats",[0,0,0,0])
  var k=config.get("type",kind if i==0 else 4+(kind+i+n)%3)
  var king=k==7
  var lv=config.get("level",maxi(1,n-int(i>0 and not battle.trial)))
  var hp=440+113*lv+(0 if gentle else 360) if king else roundi((65+41*lv+(16 if k==6 else 0))*(0.76 if i else 1.0)*(1.0 if gentle else 1.0+0.15*(lv-1)))
  var spd=[99,79,94,106][k-4]+lv*2-i+(0 if gentle else 3*(lv-1))
  var el=config.get("el",-1)
  if el<0: el=1 if i==3 and not king else [2,4,3,0][k-4]
  var atk=(27 if king else 11)+lv*5
  var u=unit(i+4,i,db.titles[k],el,attrs[0] if attrs[0] else hp,0,attrs[3] if attrs[3] else spd,attrs[1] if attrs[1] else atk,attrs[2] if attrs[2] else lv)
  u.type=k
  u.n=lv
  u.king=king
  mobs.append(u)
 var first=mobs[0]
 if battle.fog:
  first.name="雾灵 · "+first.name
  first.max=roundi(first.max*1.25)
  first.hp=first.max
  first.spd+=10
  first.next=period(first)
  first.el=1
 if battle.has("el") and battle.el>=0: first.el=battle.el
 if battle.has("ascend"):
  var rank=s.rank[battle.ascend]/3
  first.name=db.realms75[rank+1]+" · 心魔"
  first.el=rank%5
  first.max=roundi(first.max*0.72)
  first.hp=first.max
 if not demo and not gentle:
  var title=("双龙镇守" if s.area==6 else "玄霄麟") if kind==7 else ""
  if key=="plot" and s.phase==7: title=db.scenes9[s.step].title
  if title: first.name=title
  if db.bossCards10.has(title): first.trait=title
 modules.tides.scale_cycle()
 rule("start")
 modules.arena.enter(null)
 modules.music.chime("confirm",0.82)
 next_actor()

func period(u):
 return 10000.0/u.spd/(0.7 if u.status.get("mud",0) else 1.0)/(1.3 if u.status.get("spdUp",0) else 1.0)

func live(arr):
 return arr.filter(func(u): return u.hp>0)

func weakest(arr):
 var result=arr[0]
 for u in arr:
  if u.hp*result.max<result.hp*u.max: result=u
 return result

func forecast(count=8):
 var clocks=[]
 for u in live(allies+mobs):
  if not u.crystal: clocks.append({"u":u,"t":u.next})
 var list=[]
 if not clocks: return list
 for j in range(count):
  var head=clocks[0]
  for tick in clocks:
   if tick.t<head.t or tick.t==head.t and tick.u.id<head.u.id: head=tick
  list.append(head.u)
  head.t+=period(head.u)
 return list

func pop(u,text,color="fff5ce",big=false):
 var index=0
 for p in pops:
  if p.u.id==u.id and clock-p.at<0.75: index+=1
 pops.append({"u":u,"text":text,"tint":Color(color),"big":big,"at":clock,"index":index%4})

func pause_banner(t,seconds=1.7):
 pause_text=t
 pause_left=seconds

func next_actor():
 rule("phase")
 if not live(mobs): return victory()
 if not live(allies) or expired: return retreat(true)
 if focus>=mobs.size() or mobs[focus].hp<=0: focus=weakest(live(mobs)).i
 actor=forecast(1)[0]
 var u=actor
 now=u.next
 u.turns+=1
 u.pierce=maxi(0,u.pierce-1)
 u.block=false
 u.counter=false
 score.round+=1
 wait_timer=0.0
 fx={}
 modules.arena.reset()
 if not u.foe: ally=u.id
 if u.lotus:
  u.lotus-=1
  modules.clash.heal(u,u.max*0.08)
 if u.get("spring",false): modules.clash.heal(u,0,5)
 rule("before",[u])
 var a=u.status
 for key in ["atkUp","spdUp"]:
  if a.get(key,0)>0: a[key]-=1
 for bad in ["burn","poison"]:
  if a.get(bad,0):
   var factor=(0.025 if u.king else 0.08) if bad=="burn" else (0.04 if u.king else 0.09)
   var damage=mini(u.hp,ceili(u.max*factor))
   if not u.foe and invincible(): damage=0
   modules.clash.hurt(u,damage)
   a[bad]-=1
   pop(u,("灼" if bad=="burn" else "毒")+" −"+str(damage),"ffb066" if bad=="burn" else "a7ff69")
 if not u.hp or a.get("ice",0) or a.get("stun",0):
  last_hit=u.name+" · "+("倒下" if not u.hp else "冰冻 · 无法行动" if a.get("ice",0) else "眩晕 · 无法行动")
  a.ice=0
  a.stun=0
  fx={"skill":{"name":"停顿","power":0,"el":-1},"targets":[],"time":0.0,"len":0.7,"hit":2.0,"hits":0,"skip":true}
 else:
  last_hit=u.name+" · "+(modules.clash.intent(u).name if u.foe else ("自动出招" if auto else "封印中 · 可普攻、防御或服丹" if a.get("seal",0) else "请选择招式"))

func invincible():
 return laboratory and s.flags.get("god",false)

func free_magic():
 return laboratory and s.flags.get("mana",false)

func toggle_auto():
 auto=not auto
 modules.arena.reset()
 if not battle.demo: s.auto_battle=auto

func change_speed():
 pace=2 if pace==1 else (4 if pace==2 else 1)
 if not battle.demo: s.speed=pace

func tick_fight(dt):
 if modules.arena.paused: return
 if pause_left>0:
  pause_left-=dt
  return
 if hitstop>0:
  hitstop-=dt
  return
 var delta=dt*pace
 clock+=delta
 pops=pops.filter(func(p):return clock-p.at<0.83)
 if not fx:
  wait_timer+=delta
  if (actor.foe or auto) and wait_timer>0.37: modules.clash.ai()
  return
 fx.time+=delta
 if not fx.skip:
  if not fx.rush and fx.time>=fx.hit-0.2:
   fx.rush=true
   var element=fx.skill.el
   if element<0: modules.music.chime("strike")
   else: modules.music.chime(["clap29","turn","tile29","magic","bell29"][element%5],1.0+0.06*element)
  while fx.hits<fx.skill.hits and fx.time>=fx.hit+fx.hits*0.16: modules.clash.impact(fx)
 if fx.time<fx.len: return
 var u=actor
 if u.trait=="天痕之主" and u.hp<=u.max*0.5: u.el=(u.el+1)%5
 var delay=period(u)
 if not fx.skip:
  modules.clash.assist(u)
  delay*=modules.clash.after_art(u,fx)
 delay*=rule("after",[u,fx],1.0)
 if laboratory and not u.foe and s.ext.workshop.instant: delay=0.01
 for k in ["focus","seal","taunt"]:
  if u.status.get(k,0): u.status[k]-=1
 u.next=now+delay
 if u.status.get("mud",0): u.status.mud-=1
 next_actor()

func grade():
 var points=88+mini(12,score.links*4+score.joints*5+score.breaks*6)-score.outs*10-maxi(0,score.round-(44 if battle.get("dragon",false) else 20))
 return "S" if points>=95 else "A" if points>=80 else "B" if points>=60 else "C"

func mirror_end(win):
 var prize=24+mini(40,s.level*4) if win else 0
 s=snapshot
 s.dust+=prize
 fx={}
 resume_field()
 open_mode("forge")
 store_slot()
 message("镜像已破 · 星砂 +"+str(prize) if win else "已离开镜像，状态已还原")

func retreat(lost=false):
 if screen!="fight": return
 if fight_key=="trial": return finish_trial(false,lost)
 if fight_key=="guide": return modules.guide.end()
 if fight_key=="mirror": return mirror_end(false)
 fx={}
 s=snapshot
 s.auto_battle=auto
 s.speed=pace
 if lost: s.deaths+=1
 visit(s.area)
 self.call("prepare")
 modules.land.safe_time=2.5
 if lost: open_mode("outcome",null)
 else: message("已在本境入口恢复")

func record_team():
 var x=s.ext
 for i in range(6):
  var pair=db.pairs10[i]
  if pair[0] in s.party and pair[1] in s.party: x.union.bond[i]=mini(99,x.union.bond[i]+1)
 for id in score.used:
  if not id in x.union.uses: x.union.uses.append(id)
 for id in score.chains:
  if not id in x.union.chain: x.union.chain.append(id)
 for id in score.arts:
  if id in s.heart: x.heart.merit[id]=mini(7,x.heart.merit[id]+1)
 var house=x.house
 house.focus=mini(6,house.focus+(2 if 5 in house.slots else 1))
 for j in range(house.pots.size()):
  if house.pots[j]: house.pots[j]=mini(3,house.pots[j]+1)
 if house.follows>=0:
  var pet=house.pets[house.follows]
  pet.xp=mini(270,pet.xp+10)

func victory():
 if screen!="fight": return
 if fight_key=="trial": return finish_trial(true)
 if fight_key=="guide": return modules.guide.end(true)
 if fight_key=="mirror": return mirror_end(true)
 var king=battle.type==7
 var story=s.ext.story
 var blade=6 if king else 2
 var xp=200 if king else 32+battle.n*14
 var cash=180 if king else 18+battle.n*4
 var dust=120 if king else 30
 var prev=s.level
 var rows=[["经验","+"+str(xp)],["铜钱","+"+str(cash)],["星砂","+"+str(dust)]]
 record_team()
 for u in allies:
  s.hp[u.id]=u.hp if u.hp else ceili(u.max*0.2)
  s.mp[u.id]=mini(u.cap,u.mp+12)
  s.ext.affinity4[u.id]=mini(99,s.ext.affinity4[u.id]+1)
  s.ext.sword4[u.id]+=blade
 if fight_key!="plot":
  s.done[fight_key]=true
  if not king and fight_key.begins_with(str(s.area)+":"):
   s.ext.world[s.area].respawn[fight_key.get_slice(":",1)]=s.time+75
  if king and s.area==2 and fight_key!="chief30": s.flags.won=true
 if battle.fog:
  story.fog=true
  s.dust+=20
  rows.append(["雾灵星砂","+20"])
 if story.hunting and story.hunt<3:
  story.hunt+=1
  if story.hunt==3:
   s.cash+=125
   story.hunting=false
   story.paid=true
   rows.append(["悬赏达成","+125 钱"])
 s.cash+=cash
 s.dust+=dust
 s.fights+=1
 s.ext.life.kills[battle.type-4]+=1
 s.xp+=xp
 gain(xp)
 level_up()
 if battle.type in [4,6]:
  s.items[0]+=1
  note_item(0)
  rows.append(["凝露丹","× 1"])
 rows.append(["同行好感","+1"])
 rows.append(["剑意","+"+str(blade)])
 fx={}
 resume_field()
 modules.land.safe_time=1.5
 modules.music.chime("win")
 if fight_key=="plot": return modules.drama.won()
 store_slot()
 open_mode("outcome",{"rows":rows,"level":prev,"boss":king})
