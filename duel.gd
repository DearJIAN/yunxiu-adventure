extends "res://journey.gd"

var mobs=[]
var turn=[]
var buffs=[]
var focus=0
var ally=0
var fight_key=""
var last_hit=""
var act=0
var effect=0.0
var auto=false
var pace=1
var combat_tab=0
var offset=0
var guard_id=-1
var snapshot={}
var hit_pos=Vector2.ZERO

func trial(owner,params):
 if not temporary.is_empty() or screen=="fight": return
 temporary={"owner":owner,"record":params.duplicate(true),"before":s.duplicate(true),"origin":origin,"trail":trail.duplicate(),"current":current,"screen":screen}
 begin(params.type,params.n,params.size,"trial")

func finish_trial(won):
 var prev=temporary
 temporary={}
 s=prev.before
 origin=prev.origin
 trail=prev.trail
 current=prev.current
 screen=prev.screen
 auto=false
 modules[prev.owner].result(won,prev.record)

func begin(kind,n,count,key):
 snapshot=s.duplicate(true)
 screen="fight"
 auto=false
 act=0
 offset=0
 combat_tab=0
 effect=0
 guard_id=-1
 mobs=[]
 buffs=[]
 turn=[]
 fight_key=key
 focus=0
 ally=s.party[0]
 last_hit="凝神迎敌"
 for h in range(4):
  var ids=s.wear[h]
  var v=stats(h)
  var ward=0
  if 151 in ids: ward=0.15
  if 159 in ids and raining(): ward=0.18
  buffs.append({"shield":ceil(v[2]*ward),"atk":0,"speed":0,"poison":0,"guard":false})
  if 150 in ids: s.mp[h]=min(v[3],s.mp[h]+12)
  if h in s.party:
   var interval=10000.0/(db.swift[h]+v[4]-100+s.level+4*s.veins[h][4])
   turn.append({"id":h,"next":interval*(0.75 if 149 in ids else 1),"period":interval})
 for i in range(clampi(int(count),1,5)):
  var k=int(kind) if i==0 else 4+(i+int(n))%3
  var lv=max(1,n-int(i>0))
  var hp=(440+113*lv) if k==7 else (65+41*lv)
  var interval=10000.0/([99,79,94,106][k-4]+lv*2)
  mobs.append({"type":k,"hp":hp,"max":hp,"def":lv,"atk":(27 if k==7 else 11)+lv*5,"el":[2,4,3,0][k-4],"skip":0,"poison":0,"burn":0,"pierce":0})
  turn.append({"id":4+i,"next":interval,"period":interval})
 next_actor()

func raining():
 return modules.land.weather()==1

func next_actor():
 turn=turn.filter(func(t): return s.hp[t.id]>0 if t.id<4 else mobs[t.id-4].hp>0)
 turn.sort_custom(func(a,b): return a.next<b.next)
 if not s.party.any(func(h):return s.hp[h]>0):
  retreat()
  return
 if not mobs.any(func(m):return m.hp>0):
  victory()
  return
 act=turn[0].id
 if mobs[focus].hp<=0: focus=mobs.find_custom(func(m):return m.hp>0)
 if act<4:
  if guard_id==act: guard_id=-1
  ally=act
  buffs[act].guard=false
  combat_tab=0
  offset=0

func retreat():
 if fight_key=="trial": return finish_trial(false)
 if fight_key=="guide": return modules.guide.end()
 s=snapshot.duplicate(true)
 s.incense=max(5,s.incense)
 screen="field"
 auto=false
 message("退回交战前，整备后再来")

func victory():
 if fight_key=="trial": return finish_trial(true)
 if fight_key=="guide": return modules.guide.end(true)
 s.fights+=1
 for h in range(4): s.cult[h]+=20*mobs.size()
 s.cash+=25*mobs.size()
 s.xp+=30*mobs.size()
 s.dust+=12*mobs.size()
 s.items[0]+=1
 for h in s.party: s.hp[h]=max(1,s.hp[h])
 level_up()
 if fight_key=="plot":
  modules.drama.won()
 else:
  screen="field"
  s.done[fight_key]=true
  if fight_key.begins_with(str(s.area)+":"):
   s.ext.world[s.area].respawn[fight_key.get_slice(":",1)]=s.time+75
  store_slot()
  message("胜战　经验 +%d　铜钱 +%d　凝露丹 +1"%[30*mobs.size(),25*mobs.size()])

func tick_fight(dt):
 effect=maxf(0,effect-dt*pace)
 if effect>0: return
 if act>=4:
  var m=mobs[act-4]
  for tag in ["poison","burn"]:
   if m[tag]>0:
    m.hp=max(0,m.hp-ceil(m.max*0.08))
    m[tag]-=1
  if m.skip>0 or m.hp<=0:
   m.skip-=1
   last_hit=db.titles[m.type]+" 暂停一回"
  else:
   var h=s.party.filter(func(i):return s.hp[i]>0).pick_random()
   if guard_id>=0 and s.hp[guard_id]>0: h=guard_id
   var b=buffs[h]
   var v=stats(h)
   var amount=round(max(3,m.atk-v[1])*(0.15 if b.guard else 1))
   if randf()*100<v[7]: amount=0
   var taken=max(0,amount-b.shield)
   b.shield=max(0,b.shield-amount)
   if m.type==5 and randf()<0.25: b.poison=2
   s.hp[h]=max(0,s.hp[h]-taken)
   last_hit=db.titles[m.type]+" → "+db.people[h]+"　−%d"%taken
   hit_pos=Vector2(210,205+s.party.find(h)*112)
  finish_turn()
 elif auto:
  var v=stats(act)
  if s.hp[act]<v[2]*0.38 and s.items[0]>0: perform(db.battleItems[0])
  else: perform(db.books[act][0] if s.mp[act]>=db.books[act][0].cost else basic())

func finish_turn():
 var speed=1.0
 if act<4:
  var b=buffs[act]
  if b.poison>0:
   s.hp[act]=max(0,s.hp[act]-ceil(stats(act)[2]*0.06))
   b.poison-=1
  if b.speed>0:
   speed=1.3
   b.speed-=1
  b.atk=max(0,b.atk-1)
 turn[0].next+=turn[0].period/speed
 effect=0.65
 next_actor()

func basic():
 return {"name":"普攻","el":-1,"power":1,"cost":0,"target":"foe"}

func perform(skill):
 if act>=4 or effect>0 or screen!="fight": return
 var h=act
 if s.mp[h]<skill.cost: return message("神不足")
 var id=skill.get("itemId",-1)
 if id>=0 and s.items[id]<=0: return
 var targets=[h]
 if skill.target in ["team","revive"]: targets=s.party.duplicate()
 elif skill.target in ["friend","other","dead"]: targets=[ally]
 if skill.target=="other" and ally==h: return message("请先点选另一名队友")
 if skill.target=="dead" and s.hp[ally]>0: return message("请选择倒下的同伴")
 if skill.target in ["friend","other"] and s.hp[ally]<=0: return message("请先复苏同伴")
 if id>=0: s.items[id]-=1
 s.mp[h]-=skill.cost
 var v=stats(h)
 var b=buffs[h]
 if skill.name=="普攻": s.mp[h]=min(v[3],s.mp[h]+8)
 if skill.name=="防御":
  b.guard=true
  s.mp[h]=min(v[3],s.mp[h]+18)
 if skill.has("taunt"): guard_id=h
 if skill.has("selfShield"): b.shield+=ceil(v[2]*skill.selfShield)
 if skill.has("teamShield"):
  for j in s.party: buffs[j].shield+=ceil(stats(j)[2]*skill.teamShield)
 var damage=0
 if skill.power>0:
  for m in (mobs if skill.target=="all" else [mobs[focus]]):
   if m.hp<=0: continue
   var e=skill.el
   var factor=1.0
   if e>=0:
    factor=(1.4 if db.beats[e]==m.el else (0.75 if db.beats[m.el]==e else 1.0))*(1+v[8+e]/100.0)
   if b.atk>0: factor*=1.35
   if randf()*100<v[5]+skill.get("crit",0): factor*=1.6
   if skill.has("execute") and m.hp*2<=m.max: factor*=2
   if 157 in s.wear[h] and s.hp[h]*2<v[2]: factor*=1.25
   if 154 in s.wear[h] and fight_key=="mirror": factor*=1.35
   if skill.has("pierce"): m.pierce=2
   var d=round((max(3,v[0]-m.def*(0.45 if m.pierce>0 else 1))*skill.power+skill.get("flatDmg",0))*factor)
   m.pierce=max(0,m.pierce-1)
   damage+=min(m.hp,d)
   m.hp=max(0,m.hp-d)
   if skill.has("bad") and randf()<skill.get("chance",1)+s.veins[h][5]*0.05:
    if skill.bad in ["poison","burn"]: m[skill.bad]=3
    else: m.skip=1
   for t in turn:
    if t.id==mobs.find(m)+4: t.next+=skill.get("delay",0)*t.period
  s.hp[h]=min(v[2],s.hp[h]+round(damage*v[6]/100+skill.get("drain",0)*v[2]))
  hit_pos=Vector2(950,180+focus*78)
 else:
  for j in targets:
   if s.hp[j]<=0 and not skill.target in ["dead","revive"]: continue
   var a=stats(j)
   var f=buffs[j]
   if skill.get("clean",false): f.poison=0
   if s.hp[j]<=0: turn.append({"id":j,"next":turn[0].next+90,"period":90})
   s.hp[j]=min(a[2],s.hp[j]+round(skill.get("heal",0)*a[2])+skill.get("healAmt",0))
   s.mp[j]=min(a[3],s.mp[j]+skill.get("mana",0)+skill.get("manaAmt",0))
   f.shield=min(a[2],f.shield+ceil(skill.get("shield",0)*a[2]*(1+s.veins[j][5]*0.05)))
   if skill.has("atkUp"): f.atk=skill.atkUp+int(j==h)
   if skill.has("spdUp"): f.speed=skill.spdUp
   if id in [22,33] and 156 in s.wear[j]: f.speed=2
   if skill.has("haste"): f.speed=2
  hit_pos=Vector2(210,205+s.party.find(targets[0])*112)
 last_hit=db.people[h]+" · "+skill.name+("　伤害 %d"%damage if damage else "")
 finish_turn()
