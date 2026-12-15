extends "res://systems/page.gd"
## Skill resolution is shared by manual commands, allied decisions and enemies.
const NEGATIVE=["ice","stun","seal","poison","burn","mud"]
const LENGTH={"poison":3,"ice":1,"stun":1,"seal":2,"burn":3,"mud":2}
var b: Dictionary:
 get: return g.battle
var score: Dictionary:
 get: return g.score
var u: Dictionary:
 get: return g.actor
var a: Array:
 get: return g.allies
var foes: Array:
 get: return g.mobs
var target: Dictionary:
 get: return g.mobs[g.focus]

func intent(v,preview=false):
 var turn=v.turns+int(preview)
 if v.get("broken",false):
  var weak=d.normal.duplicate()
  weak.name="失势"
  weak.power=0.45
  return weak
 var sealed=v.status.get("seal",0)>0
 if not sealed or v.get("dragon",false):
  var special=g.rule("intent",[v,turn])
  if special!=null: return special
  if v.trait!="":
   if v.trait=="逆生竹王" and not b.trial:
    var bamboo=g.modules.cadence.bamboo(v,turn)
    if bamboo!=null: return bamboo
   var skill=d.bossCards10[v.trait][1]
   if v.trait=="天痕之主" and v.hp*2<=v.max:
    skill=skill.duplicate()
    skill.el=v.el
    skill.heavy=true
    return skill
   if turn%2==0: return skill
 var q=d.normal.duplicate()
 q.name="扑击"
 q.power=0.78
 if sealed: return q
 q.el=v.el
 if turn%3==0:
  q.name="玄霄震怒" if v.king else "蓄力重击"
  q.power=1.14 if v.king else 1.85
  q.target="all" if v.king else "foe"
  q.hits=2
  q.heavy=true
 elif turn%2:
  q.name=["霜爪","藤击","飞扑","震雷"][v.type-4]
  q.power=1
 else:
  var j=v.type-4
  q.name=["寒息","毒藤","封羽","落雷劫"][j]
  q.el=[2,1,3,0][j]
  q.power=[0.84,0.7,0.94,1.17][j]
  q.bad=["ice","poison","seal","stun"][j]
  if j==0: q.chance=0.6
 return q

func unique():
 if u.foe or b.demo or x.seasons[u.id].step!=7: return null
 return d.skills14[u.id][x.seasons[u.id].path]

func exclusives():
 if u.foe: return []
 if b.demo: return d.books[u.id]
 var pool=g.exclusive(u.id)
 if b.has("lesson") and b.lesson/3==u.id:
  var art=d.heart22[b.lesson]
  pool.erase(art)
  pool.push_front(art)
 return pool

func arts():
 if u.foe or b.demo: return []
 return s.known[u.id].map(func(i):return d.artsList4[i])

func can_receive(v,q):
 if not v.hp: return false
 if not q.get("item",false) or q.get("buff",false): return true
 if q.itemId<12: return v.hp<v.max or v.mp<v.cap
 return (q.get("healAmt",0) and v.hp<v.max) or (q.get("manaAmt",0) and v.mp<v.cap) or (q.get("clean",false) and afflicted(v))

func afflicted(v):
 for k in NEGATIVE:
  if v.status.get(k,0): return true
 return false

func targets(q):
 var own=foes if u.foe else a
 match q.target:
  "dead": return own.filter(func(v):return not v.hp)
  "team": return g.live(own)
  "revive": return own
  "friend": return own.filter(func(v):return can_receive(v,q))
  "other": return own.filter(func(v):return v.id!=u.id and v.hp)
  "self": return [u]
  _: return g.live(a if u.foe else foes)

func unlimited():
 return g.laboratory and x.workshop.allSkills

func joint(id):
 var v=d.joint10[id].duplicate()
 if id==6: v.party=a.map(func(t):return t.id)
 return v

func bond(party):
 var value=99
 for i in range(6):
  var pair=d.pairs10[i]
  if pair[0] in party and pair[1] in party: value=mini(value,x.union.bond[i])
 return value

func joint_block(q):
 if not u.id in q.party: return "等待同伴回合"
 var team=a.filter(func(v):return v.id in q.party)
 if team.size()!=q.party.size() or (q.duo==6 and team.size()<3): return "同伴未出战"
 if not b.rehearse and not unlimited() and bond(q.party)<q.need: return "好感不足"
 if team.any(func(v):return not v.hp): return "同伴倒下"
 for v in team:
  if v.status.get("seal",0) or v.status.get("stun",0) or v.status.get("ice",0): return "同伴受制"
 if q.duo in score.used and not (g.laboratory and x.workshop.instant): return "本场已用"
 if not b.rehearse and not g.free_magic() and team.any(func(v):return v.mp<q.cost): return "神不足"
 return ""

func blocked(q):
 if q==null: return "尚未领悟"
 if q.has("art22") and u.rest>=u.turns and not unlimited(): return "调息"
 if q.has("season14") and (u.id!=q.season14 or u.id in score.seasons): return "已施展"
 if q.has("duo"): return joint_block(q)
 if q.has("itemId") and s.items[q.itemId]<=0: return "已用完"
 if q.get("ult",false) and not b.demo and not unlimited() and s.level<3: return "三级领悟"
 if q.cost and u.status.get("seal",0): return "被封印"
 if q.cost and not b.demo and not g.free_magic() and u.mp<q.cost: return "神不足"
 if not targets(q): return "已满" if q.has("itemId") else "无目标"
 return ""

func cast(q,chosen=null):
 if g.screen!="fight" or g.fx or not u.hp or blocked(q): return false
 var options=targets(q)
 var multi=q.target in ["team","all","revive"]
 if chosen==null and q.target in ["friend","dead","other"]:
  g.modules.arena.pending=q
  g.last_hit=q.name+" · 点选队友施放，再点技能取消"
  return true
 if chosen==null: chosen=u if q.target=="self" else target
 if not multi and not chosen in options: return false
 if q.has("itemId"):
  s.items[q.itemId]-=1
  score.items+=1
 if q.has("art22"): u.rest=u.turns+1
 if q.has("season14"): score.seasons.append(u.id)
 if q.has("duo"):
  for v in a:
   if v.id in q.party:
    if not b.rehearse and not g.free_magic(): v.mp-=q.cost
    if u.id!=v.id: v.next+=g.period(v)*0.25
  score.used.append(q.duo)
  score.joints+=1
 elif not u.foe and not b.demo and not g.free_magic(): u.mp-=q.cost
 var hit=1.38 if q.get("ult",false) else (0.62 if q.cost else 0.78 if q.get("heavy",false) else 0.39)
 g.modules.action.prune_mirrors()
 g.fx={"skill":q,"targets":options if multi else [chosen],"time":0.0,"len":hit+(q.hits-1)*0.16+0.58,"hit":hit,"hits":0,"skip":false,"rush":false}
 g.modules.cadence.cast(g.fx,u)
 g.combo=0
 g.last_hit=u.name+"　·　"+q.name
 if not u.foe:
  score.moves+=1
  if q.el>=0 and not q.el in score.kinds: score.kinds.append(q.el)
 g.modules.arena.reset()
 g.modules.music.opening(q)
 return true

func shield(v,fraction):
 v.shield=mini(v.max,v.shield+ceili(v.max*fraction*(1 if v.foe else 1+s.veins[v.id][5]*0.05)))

func heal(v,hp=0,mp=0):
 var prev=v.hp
 var old_mp=v.mp
 v.hp=mini(v.max,v.hp+roundi(hp*(1 if v.foe else 1+s.veins[v.id][0]*0.05)))
 v.mp=mini(v.cap,v.mp+roundi(mp))
 if v.hp>prev:
  if not prev: v.rose_at=g.clock
  if not v.foe: score.healed+=v.hp-prev
  g.pop(v,"+"+str(v.hp-prev),"91ffd0")
 if v.mp>old_mp: g.pop(v,"神 +"+str(v.mp-old_mp),"9feeff")

func clean(v):
 for k in NEGATIVE: v.status.erase(k)

func hurt(v,n):
 if not v.hp or n<=0: return 0
 n=mini(v.hp,g.rule("hurt",[v,n],n))
 v.hp-=n
 if n>0: v.hurt=g.clock
 if v.foe:
  score.damage+=n
  score.peak=maxi(score.peak,n)
 if not v.hp:
  if not v.foe: score.outs+=1
  v.status={}
  v.erase("ward")
  if not v.foe:
   for member in a:
    if member.get("ward",-1)==v.id: member.erase("ward")
  v.shield=0
  g.rule("down",[v])
 return n

func extra(v,n,t):
 var amount=maxi(1,roundi(n))
 var absorb=mini(amount,v.shield)
 v.shield-=absorb
 var taken=hurt(v,amount-absorb)
 g.combo+=1
 g.pop(v,t+" −"+str(taken),"ffd987")
 v.hurt=g.clock

func element(q):
 return 5 if q.get("bad","")=="ice" and q.el==2 else q.el

func link_id(v,q):
 if not q.power or not v.foe or q.el<0: return -1
 for i in range(6):
  var c=d.chains10[i]
  if (v.mark==c[0] and element(q)==c[1]) or (v.mark==c[1] and element(q)==c[0]): return i
 return -1

func chain(v,q):
 if not v.foe or q.el<0 or not q.power or v.crystal: return
 var i=link_id(v,q)
 v.mark=element(q) if i<0 else -1
 if i<0: return
 score.chains.append(i)
 score.links+=1
 g.pop(v,d.chains10[i][2],"9cfff0",true)
 match i:
  1: v.status.ice=1
  3: v.status.burn=3
  4:
   if not v.status.get("mud",0): v.next=g.now+(v.next-g.now)/0.7
   v.status.mud=2
  5:
   for j in range(3):
    if v.hp: extra(v,u.atk*0.33,"雷")
  0,2:
   for other in g.live(foes):
    if other.id==v.id: continue
    extra(other,u.atk*(0.68 if i==0 else 0.42),"电" if i==0 else "炎")
    if i==2 and other.hp: other.status.burn=maxi(1,other.status.get("burn",0))

func assist_target(v,q):
 if not v.hp:
  v.next=g.now+g.period(v)
  v.status={}
 if q.get("clean",false): clean(v)
 heal(v,q.get("healAmt",0),q.get("manaAmt",0))
 if q.get("atkUp",0):
  v.status.atkUp=q.atkUp
  g.pop(v,"攻 +35%","ff9a76")
 var wine=q.get("itemId",-1) in [22,33] and not v.foe and s.wear[v.id][0]==156
 if wine or q.get("spdUp",0):
  v.status.spdUp=maxi(2,v.status.get("spdUp",0)) if wine else q.spdUp
  g.pop(v,"速 +30%","8fffe0")
 heal(v,q.get("heal",0)*v.max,q.get("mana",0))
 if q.get("shield",0):
  shield(v,q.shield)
  if q.name=="水月镜": g.modules.action.remember_mirror_ward(v)
  g.pop(v,"盾 "+str(v.shield),"ffe295")
 if q.get("haste",false) and v.id!=u.id:
  v.next=maxf(g.now+0.01,v.next-0.45*g.period(v))
  v.status.focus=2
  g.pop(v,"乘风","7fffe0")

func factor(el,defense):
 if el<0 or defense<0: return 1.0
 return 1.4 if d.beats[el]==defense else (0.75 if d.beats[defense]==el else 1.0)

func weather_factor(el):
 var w=g.modules.land.weather()
 if w==3 and el==0: return 1.35
 if w==1 and el==2: return 1.15
 if w==2 and el==2: return 1.1
 return 0.9 if w==2 and el==3 else 1.0

func impact(f):
 var q=f.skill
 var first=f.hits==0
 f.hits+=1
 var last=f.hits==q.hits
 if first:
  if not u.foe and (q.name=="普攻" or q.get("guard",false)): u.mp=mini(u.cap,u.mp+(18 if q.get("guard",false) else 8))
  if q.get("guard",false): u.block=true
  if q.get("counter",false): u.counter=true
  if q.get("taunt",0): u.status.taunt=q.taunt+1
  if q.get("selfShield",0): shield(u,q.selfShield)
  if q.get("teamShield",0):
   for v in g.live(a): shield(v,q.teamShield)
  if q.get("drain",0): heal(u,q.drain*u.max)
 for v in f.targets:
  if first: g.modules.cadence.contact(f,u,v)
  if not q.power:
   assist_target(v,q)
   continue
  if not v.hp: continue
  if not v.foe and (g.invincible() or randf()*100<v.v[7]):
   g.pop(v,"无敌" if g.invincible() else "闪避","ffffff")
   continue
  if g.rule("immune",[v,first],false): continue
  if first and q.get("duo",-1)==0: v.status.ice=1
  if first and not u.foe: chain(v,q)
  if not v.hp: continue
  var shield_before=v.shield
  if first and q.get("breakShield",false): v.shield=0
  if first and q.get("pierce",0): v.pierce=2
  var mult=factor(q.el,v.el)
  var crit=randf()*100<((4 if u.foe else u.v[5])+q.get("crit",0)+(25 if u.status.get("focus",0) else 0))
  var bonus=1.0 if u.foe or q.el<0 else 1+u.v[8+q.el]/100.0
  var link=""
  if not u.foe and first:
   if q.el==0 and v.status.get("ice",0):
    link="破冰"
    v.status.ice=0
   elif q.el==3 and v.status.get("poison",0):
    link="燃毒"
    v.status.poison=0
  var weapon=-1 if u.foe else s.wear[u.id][0]-144
  var edge=1.0
  if weapon==10 and ((b.fog and v.i==0) or g.fight_key=="mirror"): edge=1.35
  elif weapon==13 and u.hp*2<u.max: edge=1.25
  var raw=maxf(3,u.atk-v.def*(0.45 if v.pierce else 1))*q.power+q.get("flatDmg",0)
  raw*=edge*weather_factor(q.el)*(1.65 if link else 1)*(1.35 if u.status.get("atkUp",0) else 1)*mult*bonus
  raw*=(1.6 if crit else 1)*(0.15 if v.block else 1)*(2 if q.get("execute",false) and v.hp*2<=v.max else 1)
  if f.has("shift"): raw*=1.25
  if f.has("protected"): raw*=0.45
  var damage=maxi(1,roundi(raw/q.hits))
  damage=roundi(g.rule("damage",[u,v,f,damage],damage))
  var absorb=mini(damage,v.shield)
  v.shield-=absorb
  if not v.foe: g.modules.action.mirror_shield_feedback(v,shield_before,v.shield)
  var taken=hurt(v,damage-absorb)
  if v.foe and not b.trial: g.modules.cadence.phase(v)
  if not u.foe:
   g.combo+=1
   u.hp=mini(u.max,u.hp+roundi(taken*u.v[6]/100.0))
  var prefix=link+" " if link else ("暴击 " if crit else "" if not first else "克制 " if mult>1 else "抵抗 " if mult<1 else "")
  var color="ffe27d" if crit else "ffd166" if link else "ffe9a8" if mult>1 else "fff9d9" if v.foe else "ffab93"
  g.pop(v,prefix+("−"+str(taken) if taken else "格挡"),color,crit or mult>1 or not link.is_empty())
  v.hurt=g.clock
  g.shake=g.clock
  if not g.prefs[3] and (crit or not v.hp or q.get("ult",false)): g.hitstop=maxf(g.hitstop,0.09 if crit else 0.13)
  if not v.foe and (v.counter or f.has("protected")) and v.hp and (taken or absorb) and last:
   var counter=hurt(u,ceili(v.atk*0.85))
   g.pop(u,"反击 −"+str(counter),"ffda7a")
  if not v.hp: continue
  if last:
   if q.get("delay",0): v.next+=q.delay*g.period(v)
   if q.get("bad",""):
    var chance=minf(1,q.get("chance",1)+(0.0 if u.foe else s.veins[u.id][5]*0.05))
    if randf()<chance*(0.45 if v.king and q.bad!="poison" else 1.0): v.status[q.bad]=LENGTH[q.bad]
 if last and u.foe and not u.has("star") and u.type==5 and u.turns%2==0: shield(u,0.18)
 g.modules.music.contact(f)

func after_art(v,f):
 var i=f.skill.get("art22",-1)
 if i<0 or v.foe: return 1.0
 if not i in score.arts: score.arts.append(i)
 var living=g.live(a)
 if i==3:
  for actor in living: actor.lotus=2
 if i==5 and living: heal(g.weakest(living),g.weakest(living).max*0.16)
 if i==7:
  for opponent in g.live(f.targets):
   opponent.status.burn=2
   g.pop(opponent,"灼烧","ffa56e")
 if i==8 and f.targets.size()>=3: heal(v,0,9)
 if i==9:
  for actor in living: actor.status.erase("seal")
 if i==11 and living: shield(g.weakest(living),0.14)
 if v.hp:
  if x.heart.merit[i]>=3: heal(v,0,3)
  if x.heart.merit[i]>=7: shield(v,0.12)
 return 0.75 if i==0 else 1.0

func assist(v):
 var i=x.house.follows
 if i<0 or v.foe or b.trial or b.demo or not g.live(foes) or not g.live(a): return
 score.pet+=1
 if score.pet%3: return
 var p=x.house.pets[i]
 var n=mini(10,1+p.xp/30)+p.form*4
 var team=g.live(a)
 var low=g.weakest(team)
 var aim=target if target.hp else g.weakest(g.live(foes))
 for opponent in g.live(foes):
  if opponent.crystal: aim=opponent
 g.pet_time=g.clock
 g.pop(v,d.familiars[i][2],"a7fff4",true)
 match i:
  0:
   for m in team:
    if m.mp*low.cap<low.mp*m.cap: low=m
   low.status.erase("seal")
   heal(low,0,6+n)
  1:
   for m in g.live(foes): extra(m,6+n*1.4,"焰")
  2:
   for m in team: shield(m,0.05+n*0.006)
  3: heal(low,20+n*4)
  4:
   extra(aim,10+3*n,"雷")
   aim.pierce=2
  5:
   for m in team:
    clean(m)
    heal(m,6+n*1.4)

func ai():
 if u.foe:
  var mark=g.live(a)
  var victim=mark.pick_random()
  for v in mark:
   if v.status.get("taunt",0): victim=v
  cast(intent(u),victim)
  return
 var pool=g.live(foes)
 var team=g.live(a)
 var low=g.weakest(team)
 var dead=a.filter(func(v):return not v.hp)
 var available=(exclusives()+arts()).filter(func(q):return not blocked(q))
 if g.rule("auto",[available,low],false): return
 for q in available:
  if q.has("art22"):
   if score.round==1 and b.get("lesson",-1)==q.art22 and cast(q,dead[0] if q.target=="dead" and dead else null): return
   if q.art22==10 and a.any(afflicted) and cast(q): return
   if q.art22==1 and low.id==u.id and u.hp<u.max*0.42 and not u.shield and cast(q): return
 var seasonal=unique()
 if seasonal!=null and not blocked(seasonal):
  if seasonal.get("heal",0) and ((dead and seasonal.target=="revive") or low.hp<low.max*0.48 or a.any(afflicted) and seasonal.get("clean",false)):
   if cast(seasonal): return
  elif seasonal.power or seasonal.get("haste",false):
   if cast(seasonal): return
 if dead:
  for q in available:
   if q.target in ["dead","revive"] and cast(q,dead[0]): return
 if low.hp<low.max*0.57:
  var remedies=available.filter(func(q):return q.get("heal",0)>0)
  remedies.sort_custom(func(v,w):return v.heal>w.heal)
  for q in remedies:
   if cast(q,low): return
 if not b.demo and (not b.trial or b.rehearse):
  var revive=joint(4)
  if (low.hp<low.max*0.42 or dead) and cast(revive): return
  if b.type==7 or pool.size()>=3:
   for i in range(7):
    var q=joint(i)
    if q.power and cast(q): return
 if low.hp<low.max*0.22 and cast(d.battleItems[0],low): return
 if low.hp<low.max*0.48 and not low.shield:
  for q in available:
   if q.get("shield",0) and q.target in ["team","friend"] and cast(q,low): return
 var best=d.normal
 var aim=g.weakest(pool)
 var high=-1
 for q in [d.normal]+available:
  if not q.power: continue
  for v in pool:
   var benefit=-q.cost*0.35
   for m in pool if q.target=="all" else [v]:
    var amount=q.power*u.atk*factor(q.el,m.el)*(2 if q.get("execute",false) and m.hp*2<=m.max else 1)
    benefit+=minf(m.hp,amount)+(10 if amount>=m.hp else 0)+(7 if q.has("bad") and not m.status.get(q.bad,0) else 0)
   if benefit>high:
    high=benefit
    best=q
    aim=v
 g.focus=aim.i
 if not cast(best,aim): cast(d.normal,aim)
