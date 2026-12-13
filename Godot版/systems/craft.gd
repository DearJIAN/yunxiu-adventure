extends "res://systems/page.gd"
## 装备数据独立于显示界面，行囊、琢玉阁、商铺与战斗共用。
const LIMITS=[4,4,26,13,0,4,2,2,8,8,8,8,8]
var preview=[]
var preview_for=-1
var h: Dictionary:
 get: return x.house

func lore(id):
 if id in s.owned and d.gifts28.has(str(id)): return d.gifts28[str(id)]
 if id>=144: return d.looseGear[id-144][5]
 if d.itemStory[id]: return d.itemStory[id]
 var relic=d.relic[id]
 return d.suits[relic.s].name+"一脉，蕴有"+d.disciplines[relic.el]+"灵。"

func get_piece(id):
 return h.items.get(str(id),{"roll":[],"lock":false,"gem":-1,"star":0})

func piece(id):
 var key=str(id)
 if not key in h.items: h.items[key]=get_piece(id)
 return h.items[key]

func roll(id):
 var pool=d.fits11.duplicate()
 var result=[]
 var grade=d.relic[id].q
 for j in range(2 if grade>=3 else 1):
  var stat=pool.pop_at(randi()%pool.size())
  var amount=max(1,ceili(LIMITS[stat]*(0.12+0.04*grade+randf()*0.68)))
  result.append([stat,amount])
 return result

func receive(id):
 if id<0 or id>=d.gear.size() or id in s.owned: return false
 s.owned.append(id)
 piece(id).roll=roll(id)
 if not id in s.collection: s.collection.append(id)
 return true

func bonuses(id):
 var p=get_piece(id)
 var res=p.roll.duplicate()
 if p.gem>=0: res.append(d.gems11[p.gem].slice(1,3))
 if p.star:
  var weapon=d.gear[id][1]==0
  res.append([0 if weapon else 2,p.star*(5 if weapon else 16)])
  res.append([8+d.relic[id].el,p.star*4])
 return res

func apply(ids,stats):
 var pairs={}
 for i in ids:
  for f in bonuses(i): stats[f[0]]+=f[1]
  var slot=get_piece(i).gem
  var group=d.relic[i].s
  if slot<0 or group<0: continue
  var key=group*5+slot
  if key in pairs:
   var gem=d.gems11[slot]
   stats[gem[1]]+=gem[2]
   pairs.erase(key)
  else: pairs[key]=true

func snapshot():
 var result=[]
 for i in range(4):
  var stat=g.stats(i)
  result.append(Vector2i(stat[2]-s.hp[i],stat[3]-s.mp[i]))
 return result

func refresh(loss):
 for i in range(4):
  var v=g.stats(i)
  s.hp[i]=clampi(v[2]-loss[i].x,1,v[2])
  s.mp[i]=clampi(v[3]-loss[i].y,0,v[3])
 save()

func spend(amount):
 if g.laboratory: return true
 if s.dust<amount:
  say("星砂不足 · 可挑战镜像")
  return false
 s.dust-=amount
 return true

func temper(id):
 if not id in s.owned: return
 var n=s.up.get(str(id),0)
 if n>=15: return say("已强化至上限")
 if not spend(2+n+d.relic[id].q): return
 var before=snapshot()
 s.up[str(id)]=n+1
 refresh(before)
 g.modules.music.chime("confirm")
 say(d.gear[id][0]+" +"+str(n+1)+(" · "+["凝光","流萤","星辉"][n/5] if n%5==4 else ""))

func saleable(id):
 if id not in s.owned or id in d.baseWear or id in d.suits[6].ids or id in d.suits[7].ids or id in d.extraDrops: return false
 if s.wear.any(func(ids):return id in ids): return false
 var p=get_piece(id)
 if p.lock or p.star: return false
 return id<144 or d.looseGear[id-144].size()<=7 or not d.looseGear[id-144][7]

func fee(id):
 return g.price(id)*3+s.up.get(str(id),0)*4

func discard(id):
 if not saleable(id): return false
 var p=get_piece(id)
 if p.gem>=0: h.gems[p.gem]+=1
 h.items.erase(str(id))
 s.up.erase(str(id))
 s.owned.erase(id)
 if preview_for==id: preview_for=-1
 return true

func sell(id):
 if not saleable(id): return say("这件装备不能出售")
 var amount=fee(id)
 if discard(id):
  x.life.sold+=1
  s.cash+=amount
  save()
  say("已出售 · 铜钱 +%d"%amount)

func spare():
 return s.owned.filter(func(i):return saleable(i) and not s.up.get(str(i),0) and d.relic[i].q<=2 and get_piece(i).gem<0)

func returns(ids):
 var amount=0
 for i in ids: amount+=max(2,floori(g.price(i)*0.55+s.up.get(str(i),0)*2))
 return amount

func recycle(ids):
 if not ids or not ids.all(saleable): return
 var received=0
 for i in ids:
  var value=returns([i])
  if discard(i): received+=value
 s.dust+=received
 save()
 say("分解 %d 件 · 星砂 +%d"%[ids.size(),received])

func can_awaken(id):
 return d.relic[id].q>=4 or id==d.suits[10].ids[0]

func work(id,command,which=-1):
 if id not in s.owned: return false
 var p=piece(id)
 var before=snapshot()
 var msg=""
 match command:
  "lock": p.lock=not p.lock
  "quarry":
   if s.ore<1:
    say("青晶矿不足")
    return false
   s.ore-=1
   var index=randi()%5
   h.gems[index]+=1
   msg="获得 "+d.gems11[index][0]
  "inlay":
   if which<0 or which>=h.gems.size() or (not h.gems[which] and p.gem!=which): return false
   if p.gem>=0: h.gems[p.gem]+=1
   p.gem=-1 if p.gem==which else which
   if p.gem>=0: h.gems[p.gem]-=1
   msg="镶嵌完成" if p.gem>=0 else "宝石已取下"
  "awaken":
   if not can_awaken(id) or p.star>=3 or s.up.get(str(id),0)<5 or x.union.scale<1 or (p.star==2 and x.union.horn<1):
    say("需强化至 +5，消耗蛟鳞一枚。第三重另需蛟角")
    return false
   x.union.scale-=1
   if p.star==2: x.union.horn-=1
   p.star+=1
   p.lock=true
   msg="神器觉醒 · %d 重，已收藏"%p.star
  "wash":
   if p.roll:
    if not spend(12+3*d.relic[id].q): return false
    preview_for=id
    preview=roll(id)
   else:
    p.roll=roll(id)
    preview_for=-1
    msg="天工开光"
  "replace":
   if preview_for!=id or not preview: return false
   p.roll=preview.duplicate(true)
   preview_for=-1
   preview=[]
   msg="洗练完成"
  _: return false
 refresh(before)
 g.modules.music.chime("confirm")
 if msg: say(msg)
 return true

func equip_suit(h_id,suit):
 if suit<0 or not d.suits[suit].ids.all(func(i):return i in s.owned): return
 var before=snapshot()
 for id in d.suits[suit].ids: s.wear[h_id][d.gear[id][1]]=id
 refresh(before)
 say(d.people[h_id]+"换上了"+d.suits[suit].name+"六件")
