extends Node2D

const SIZE = Vector2(1280,720)
const SCALE_MAP = Vector2(1280.0/1536,720.0/1024)
const CAST = ["沈听澜","林月棠","沈婆婆","顾伯","石九","阿锦","苏禾","阿满","谢寒川","陆昭宁"]
var template: Dictionary
var db: Dictionary
var s: Dictionary
var screen = "field"
var page = 0
var cat = 0
var row = 0
var hero = 0
var toast = ""
var timer = 0.0
var save_root = "user://journey-"
var target = Vector2.INF

func normalize(v):
 if v is float and v==floor(v): return int(v)
 if v is Array:
  for i in range(v.size()): v[i]=normalize(v[i])
 if v is Dictionary:
  for k in v: v[k]=normalize(v[k])
 return v

func read_data(path):
 if not FileAccess.file_exists(path): return null
 return normalize(JSON.parse_string(FileAccess.get_file_as_string(path)))

func init_game():
 db = read_data("res://data/catalog.json")
 var items=[3,2,1,0,1,1,0,1,1,0,0,0]
 while items.size()<36: items.append(0)
 s={"version":1,"area":0,"pos":db.maps[0].start.duplicate(),"level":1,"xp":0,"cash":180,"dust":160,
 "phase":0,"step":0,"choices":{},"done":{},"time":0.0,"items":items,"owned":db.baseWear.duplicate(),
 "wear":db.starting.duplicate(true),"party":[0],"lead":0,"known":[[],[],[],[]],"rank":[0,0,0,0],
 "hp":[120,120,120,120],"mp":[42,42,42,42],"brew":0,"fights":0,"picked":0,"made":0,"leaf":0,"ore":0,
 "quests":[0,0,0,0,0,0,0],"points":[3,3,3,3],"veins":[],"schools":[[],[],[],[]],"heart":[],"cult":[15,15,15,15],"incense":0,"up":{},"music":true}
 for h in range(4): s.veins.append([0,0,0,0,0,0])
 template=s.duplicate(true)
 if restore_slot(0): return
 var old=read_data("user://valley-v1.json")
 if old is Dictionary and old.get("stage",0)>0:
  s.items[28 if old.stage==1 else 32]+=1
  message("已带回试行版行囊中的信物")

func message(t):
 toast=t
 timer=2.3

func store_slot(id=0):
 var path=save_root+str(id)+".json"
 var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
 if not f:
  message("未能写入行旅记录")
  return false
 f.store_string(JSON.stringify(s))
 f.close()
 if DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))!=OK:
  message("存档替换失败")
  return false
 return true

func restore_slot(id):
 var v=read_data(save_root+str(id)+".json")
 if not v is Dictionary or not v.has_all(s.keys()) or v.version!=1 or v.items.size()!=36 or v.area<0 or v.area>=7:
  return false
 s=v
 hero=int(s.lead)
 target=Vector2.INF
 screen="field"
 return true

func pos():
 return Vector2(s.pos[0],s.pos[1])

func xy(o):
 return Vector2(o.x,o.y)

func visit(i):
 s.area=i
 s.pos=db.maps[i].start.duplicate()
 target=Vector2.INF
 screen="field"
 store_slot()

func stats(h,ids=null):
 if ids==null: ids=s.wear[h]
 var n=s.level-1
 var t=s.rank[h]
 var v=[21+n*5+t*2,4+n*2+t,120+n*24+t*9,42+n*6+t*2,100,3,0,0,0,0,0,0,0]
 var mer=s.veins[h]
 v[0]+=3*mer[1]
 v[1]+=3*mer[3]
 v[2]+=18*mer[0]
 v[3]+=6*mer[2]
 v[5]+=2*mer[1]
 v[7]+=mer[4]
 for k in range(8,13): v[k]+=3*mer[2]
 for j in s.schools[h]:
  var skill=db.scrolls9[h][j]
  if skill.has("passive"): v[skill.passive[0]]+=skill.passive[1]
 var sets={}
 for i in ids:
  var g=db.gear[i]
  var r=db.relic[i]
  var k=int(g[1])
  v[1 if k==5 else k]+=g[2]+round(s.up.get(str(int(i)),0)*([1,1,3,1.6,1,1][k]+g[2]*0.025))
  for fx in r.fx: v[fx[0]]+=fx[1]
  if r.s>=0: sets[r.s]=sets.get(r.s,0)+1
 for j in sets:
  for bonus in db.suits[j].perks:
   if sets[j]>=bonus[0]: v[bonus[1]]+=bonus[2]
 v[7]=min(45,v[7])
 return v

func rest():
 for h in range(4):
  var v=stats(h)
  s.hp[h]=v[2]
  s.mp[h]=v[3]

func party_size():
 return 1+int(s.phase>=5)+int(s.step>=15)+int(s.step>=20)

func recruit():
 var h=party_size()-1
 for id in db.starting[h]:
  if not id in s.owned: s.owned.append(id)
 if not h in s.party and s.party.size()<3: s.party.append(h)
 rest()

func equipped(id):
 var before=stats(hero)
 var slot=db.gear[id][1]
 s.wear[hero][slot]=id
 var after=stats(hero)
 s.hp[hero]=max(1,s.hp[hero]+after[2]-before[2])
 s.mp[hero]=max(0,s.mp[hero]+after[3]-before[3])
 message(db.people[hero]+"换上了"+db.gear[id][0])
 store_slot()

func price(id):
 return [6,10,16,24,36,50][db.relic[id].q]

func obtain(id):
 if id in s.owned:
  equipped(id)
  return
 if id<144:
  if s.dust<price(id): return message("星砂不足")
  s.dust-=price(id)
  s.made+=1
 else:
  var info=db.looseGear[id-144]
  if info[6]>s.cash: return message("铜钱不足")
  if not info[6]:
   var key="brew" if info[7]=="brewed" else info[7]
   if s[key]<info[8]: return message(info[9]+"尚差 "+str(int(info[8]-s[key]))+" 次")
  s.cash-=info[6]
 s.owned.append(id)
 message("收入行囊 · "+db.gear[id][0])
 store_slot()

func consume(i):
 if s.items[i]<=0: return
 var recipe=db.recipes28.get(str(i))
 if recipe!=null:
  s.items[recipe]+=1
  s.brew+=1
  message("制得 "+db.bagItems[recipe].name)
 elif i==24:
  visit(s.area)
 elif i==25:
  for key in s.done.keys():
   if key.begins_with("grass%d:"%s.area) and int(key.get_slice(":",1))%3!=2: s.done.erase(key)
 elif i==26:
  s.incense=45
 elif i==34:
  s.done["lit"+str(int(s.area))]=true
 elif db.bagItems[i].cat in ["heal","food"]:
  var b=db.battleItems[i]
  var changed=false
  for h in range(party_size()):
   if h!=hero and i!=3: continue
   var v=stats(h)
   var hp=min(v[2],s.hp[h]+b.get("healAmt",0))
   var mp=min(v[3],s.mp[h]+b.get("manaAmt",0))
   changed=changed or hp!=s.hp[h] or mp!=s.mp[h]
   s.hp[h]=hp
   s.mp[h]=mp
  if not changed: return message("精气充盈，无需服用")
 else: return message("此物在战斗中使用")
 s.items[i]-=1
 if recipe==null: message("已使用 "+db.bagItems[i].name)
 store_slot()

func learn(id):
 var tier=id%4
 if id in s.known[hero]: return message("已习得")
 if tier>0 and not id-1 in s.known[hero]: return message("请先领悟上一阶")
 if s.level<db.artsLv4[tier]: return message("%d 级可学"%db.artsLv4[tier])
 if s.dust<db.artsCost4[tier]: return message("星砂不足")
 s.dust-=db.artsCost4[tier]
 s.known[hero].append(id)
 message("领悟 "+db.artsList4[id].name)
 store_slot()

func objective():
 if s.phase<7: return db.aims8[s.phase]
 if s.step>=db.scenes9.size(): return "山川有期，故人可归"
 var q=db.scenes9[s.step]
 return q.title+" · "+("云桥镇" if q.area<0 else db.names[q.area])

func advance():
 var prev=party_size()
 if s.phase<7: s.phase+=1
 elif s.step<db.scenes9.size(): s.step+=1
 else: return
 s.cash+=35
 s.xp+=25
 for h in range(4): s.cult[h]+=35
 s.dust+=15
 level_up()
 if party_size()>prev:
  recruit()
  message(db.people[party_size()-1]+" 加入队伍")
 else: message(objective())
 screen="field"
 store_slot()

func level_up():
 while s.xp>=45+25*(s.level-1):
  s.xp-=45+25*(s.level-1)
  s.level+=1
  for h in range(4): s.points[h]+=2
  rest()


func number28(n,limit=99999999):
 return clampi(int(n),0,limit) if typeof(n) in [TYPE_FLOAT,TYPE_INT] else 0

func decode_html(d):
 if not d is Dictionary or not d.has_all(["items","owned","builds","lv","life","story","chronicle"]): return null
 for key in ["items","owned","builds"]:
  if not d[key] is Array: return null
 for key in ["life","story","chronicle"]:
  if not d[key] is Dictionary: return null
 if d.builds.size()!=4 or d.items.size()<28: return null
 var v=template.duplicate(true)
 v.level=max(1,number28(d.lv,999))
 v.phase=number28(d.story.get("phase"),7)
 v.step=number28(d.chronicle.get("step"),35)
 v.area=number28(d.get("area"),6)
 v.pos=db.maps[v.area].start.duplicate()
 v.time=number28(d.get("elapsed"))
 for key in ["dust","xp"]: v[key]=number28(d.get(key))
 for key in ["cash","leaf","ore","fights","picked","made"]: v[key]=number28(d.life.get(key))
 if d.life.get("quests") is Array and d.life.quests.size()==7:
  for i in range(7): v.quests[i]=number28(d.life.quests[i],2)
 v.brew=number28(d.life.get("brewed"))
 for i in range(min(d.items.size(),36)): v.items[i]=number28(d.items[i])
 v.items[0]=number28(d.get("herb",v.items[0]))
 for i in d.owned:
  if i is int and i>=0 and i<160 and not i in v.owned: v.owned.append(i)
 for i in v.owned:
  var forge=d.get("forge")
  if forge is Dictionary: v.up[str(i)]=number28(forge.get(str(i)),15)
  if forge is Array and forge.size()>i: v.up[str(i)]=number28(forge[i],15)
 var count=1+int(v.phase>=5)+int(v.step>=15)+int(v.step>=20)
 v.lead=number28(d.get("hero"),count-1)
 v.party=[v.lead]
 var members=d.get("party",[])
 if not members is Array: return null
 for h in members+range(count):
  if h is int and h>=0 and h<count and not h in v.party and v.party.size()<3: v.party.append(h)
 var arts=d.get("arts4",{})
 var known=arts.get("known",[]) if arts is Dictionary else []
 var training=d.get("training",[])
 for h in range(4):
  if not d.builds[h] is Array or d.builds[h].size()!=6: return null
  for j in range(6):
   var id=d.builds[h][j]
   if id is int and id in v.owned and db.gear[id][1]==j: v.wear[h][j]=id
  if known is Array and h<known.size() and known[h] is Array:
   for i in known[h]:
    if i is int and i>=0 and i<20 and not i in v.known[h]: v.known[h].append(i)
  if training is Array and h<training.size() and training[h] is Dictionary:
   var a=training[h]
   v.rank[h]=number28(a.get("stage"),29)
   v.points[h]=number28(a.get("points"))
   v.cult[h]=number28(a.get("xp"))
   if a.get("veins") is Array and a.veins.size()==6:
    for i in range(6): v.veins[h][i]=number28(a.veins[i],5)
   if a.get("known") is Array:
    for i in a.known:
     if i is int and i>=0 and i<16 and not i in v.schools[h]: v.schools[h].append(i)
 var heart=d.get("heart")
 if heart is Dictionary and heart.get("open") is Array:
  for i in heart.open:
   if i is int and i>=0 and i<12 and not i in v.heart: v.heart.append(i)
 var done=d.get("done",[])
 if done is Array:
  for i in range(min(done.size(),7)):
   if done[i] is Array:
    for j in done[i]:
     if j is int and j>=0 and j<db.maps[i].things.size(): v.done["%d:%d"%[i,j]]=true
 var choices=d.chronicle.get("decisions",{})
 if choices is Dictionary:
  for j in range(v.step):
   var options=db.scenes9[j].choice
   var index=choices.get(str(j))
   if options is Array and index is int and index>=0 and index<options.size(): v.choices[str(j)]=options[index]
 var previous=s
 s=v
 rest()
 s=previous
 return v
