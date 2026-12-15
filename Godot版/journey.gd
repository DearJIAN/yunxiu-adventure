extends Node2D

const SIZE = Vector2(1280,720)
const SCALE_MAP = Vector2(1280.0/1536,720.0/1024)
const CAST = ["沈听澜","林月棠","沈婆婆","顾伯","石九","阿锦","苏禾","阿满","谢寒川","陆昭宁"]
var template: Dictionary
var db: Dictionary
var s: Dictionary
var screen = "field"
var trans_key=""
var trans_at=-9.0
var page = 0
var cat = 0
var row = 0
var hero = 0
var toast = ""
var timer = 0.0
var save_root = "user://journey-"
var target = Vector2.INF
var modules={}
var current=""
var trail=[]
var laboratory=false
var practicing=false
var original_root=""
var temporary={}
var prefs=[1,2,0,0,58,67,52,1]
var return_book=""
var elapsed=0.0
var cursor=Vector2.ZERO
var origin="field"
var blur=null
var intro=false
var previous_area=-1

func register(id,script):
 modules[id]=script.new(self)

func gate(id):
 if id=="tides" and s.ext.tides.cycle>1: return true
 if not db.gateTable.has(id) or laboratory or practicing or s.ext.progress.legacy: return true
 var rule=db.gateTable[id]
 return s.phase>=rule.get("phase",0) and s.step>=rule.get("step",0)

func open_mode(id,arg=null):
 if not gate(id): return message(db.gateTable[id].hint)
 if not modules.has(id): return message("此地尚未开启")
 if screen=="field":
  cache_scene()
  modules.land.stop()
 if screen=="mode" and current!=id: trail.append(current)
 elif screen!="mode":
  origin=screen
  trail.clear()
 current=id
 screen="mode"
 target=Vector2.INF
 modules[id].enter(arg)

func cache_scene():
 if DisplayServer.get_name()=="headless": return
 var image=get_viewport().get_texture().get_image()
 if image==null or image.is_empty(): return
 image.resize(240,135,Image.INTERPOLATE_BILINEAR)
 modules.cloud.captured=image.save_webp_to_buffer(true,0.76)
 modules.cloud.captured_meta=modules.cloud.location(s)
 image.resize(126,71,Image.INTERPOLATE_LANCZOS)
 blur=ImageTexture.create_from_image(image)

func leave_mode():
 if trail.size():
  current=trail.pop_back()
  screen="mode"
  return
 screen=origin if origin in ["field","album","title"] else "field"
 current=""
 target=Vector2.INF

func resume_field():
 screen="field"
 current=""
 trail.clear()
 return_book=""
 target=Vector2.INF

func announce_gates():
 if laboratory or practicing or s.ext.progress.legacy: return
 var opened=[]
 for id in db.gateTable:
  if gate(id) and not id in s.ext.progress.seen:
   s.ext.progress.seen.append(id)
   opened.append(db.gateTable[id].name)
 if opened: message("新开启　"+" · ".join(opened)+"　按 O 查阅")

func normalize(v):
 if v is float and v==floor(v): return int(v)
 if v is Array:
  for i in range(v.size()): v[i]=normalize(v[i])
 if v is Dictionary:
  for k in v: v[k]=normalize(v[k])
 return v

func read_data(path):
 if not FileAccess.file_exists(path): return null
 var parser=JSON.new()
 if parser.parse(FileAccess.get_file_as_string(path))!=OK: return null
 return normalize(parser.data)

func init_game():
 db = read_data("res://data/catalog.json")
 db.merge(read_data("res://data/heritage.json"))
 original_root=save_root
 register("records",preload("res://systems/records.gd"))
 register("cloud",preload("res://systems/cloud.gd"))
 register("land",preload("res://systems/land.gd"))
 register("shop",preload("res://systems/shop.gd"))
 register("lab",preload("res://systems/lab.gd"))
 register("theatre",preload("res://systems/theatre.gd"))
 register("album",preload("res://systems/album.gd"))
 register("feast",preload("res://systems/feast.gd"))
 register("spire",preload("res://systems/spire.gd"))
 register("case",preload("res://systems/case.gd"))
 register("seasons",preload("res://systems/seasons.gd"))
 register("tides",preload("res://systems/tides.gd"))
 register("sail",preload("res://systems/sail.gd"))
 register("fish",preload("res://systems/fish.gd"))
 register("house",preload("res://systems/house.gd"))
 register("manuals",preload("res://systems/manuals.gd"))
 register("frost",preload("res://systems/frost.gd"))
 register("arena",preload("res://systems/arena.gd"))
 register("clash",preload("res://systems/clash.gd"))
 register("outcome",preload("res://systems/outcome.gd"))
 register("practice",preload("res://systems/practice.gd"))
 register("forge",preload("res://systems/forge.gd"))
 register("craft",preload("res://systems/craft.gd"))
 register("journal",preload("res://systems/journal.gd"))
 register("manual",preload("res://systems/manual.gd"))
 register("guide",preload("res://systems/guide.gd"))
 register("hub",preload("res://systems/hub.gd"))
 register("map",preload("res://systems/cartography.gd"))
 register("realm",preload("res://systems/cartography.gd"))
 register("music",preload("res://systems/music.gd"))
 register("chapters",preload("res://systems/chapters.gd"))
 register("drama",preload("res://systems/drama.gd"))
 register("town",preload("res://systems/town.gd"))
 register("village",preload("res://systems/village.gd"))
 register("river",preload("res://systems/riverside.gd"))
 register("neighbors",preload("res://systems/neighbors.gd"))
 register("street_art",preload("res://systems/street_art.gd"))
 register("trail30",preload("res://systems/trail.gd"))
 register("cadence",preload("res://systems/cadence.gd"))
 register("action",preload("res://systems/action.gd"))
 register("direction",preload("res://systems/direction.gd"))
 register("acting",preload("res://systems/acting.gd"))
 register("motion37",preload("res://systems/motion37.gd"))
 register("strokes",preload("res://systems/strokes.gd"))
 register("echoes",preload("res://systems/echoes.gd"))
 register("travel",preload("res://systems/travel.gd"))
 register("worldmap",preload("res://systems/worldmap.gd"))
 register("gate_shop",preload("res://systems/gate_shop.gd"))
 modules.travel.install()
 modules.cadence.install()
 modules.river.install()
 modules.trail30.install()
 register("playhouse",preload("res://systems/playhouse.gd"))
 modules.playhouse.install()
 var items=[3,2,1,0,1,1,0,1,1,0,0,0]
 while items.size()<db.bagItems.size(): items.append(0)
 s={"version":1,"area":0,"pos":db.maps[0].start.duplicate(),"level":1,"xp":0,"cash":180,"dust":160,
 "phase":0,"step":0,"choices":{},"done":{},"time":0.0,"items":items,"owned":db.baseWear.duplicate(),
 "wear":db.starting.duplicate(true),"party":[0],"lead":0,"known":[[],[],[],[]],"rank":[0,0,0,0],
 "hp":[120,120,120,120],"mp":[42,42,42,42],"brew":0,"fights":0,"picked":0,"made":0,"leaf":0,"ore":0,
 "quests":[0,0,0,0,0,0,0],"points":[3,3,3,3],"veins":[],"schools":[[],[],[],[]],"heart":[],"cult":[15,15,15,15],"incense":0,"up":{},"music":true}
 for h in range(4): s.veins.append([0,0,0,0,0,0])
 s.quay=modules.river.DEFAULTS.duplicate(true)
 s.ext=db.initial.duplicate(true)
 s.ext.progress.legacy=false
 s.clock=390.0
 s.weather=0
 s.owned=db.initial.life.collection.duplicate()
 s.collection=s.owned.duplicate()
 s.recent=[]
 s.checkpoints={}
 s.flags={}
 s.deaths=0
 s.auto_battle=false
 s.speed=1
 s.pace=100
 s.nameplate=""
 s.heading=0
 s.lens=1
 template=s.duplicate(true)
 modules.records.preferences()
 if restore_slot(0): return
 var old=read_data(save_root.get_base_dir().path_join("valley-v1.json"))
 if old is Dictionary and old.get("stage",0)>0:
  s.items[28 if old.stage==1 else 32]+=1
  message("已带回试行版行囊中的信物")

func message(t):
 toast=t
 timer=2.3

func store_slot(id=0):
 if practicing or not temporary.is_empty(): return false
 s.heading=self.get("heading")
 s.lens=modules.land.radar_size
 s.ext.workshop.hour=int(s.clock)%1440
 s.ext.story.phase=s.phase
 s.ext.chronicle.step=s.step
 s.ext.heart.open=s.heart.duplicate()
 for h in range(4):
  var a=s.ext.training[h]
  a.known=s.schools[h].duplicate()
  a.veins=s.veins[h].duplicate()
  a.stage=s.rank[h]
  a.xp=s.cult[h]
  a.points=s.points[h]
 for field in ["incense","cash","leaf","ore","picked","made","fights"]:
  s.ext.life[field]=s[field]
 s.ext.life.brewed=s.brew
 s.ext.life.quests=s.quests.duplicate()
 for i in s.owned:
  if i not in s.collection: s.collection.append(i)
 s.ext.life.collection=s.collection.duplicate()
 if id>0:
  var copy=s.duplicate(true)
  copy.saved_at=Time.get_datetime_string_from_system(false,true)
  var cloud=modules.cloud
  if cloud.captured!=null and cloud.captured_meta==cloud.location(s):
   copy.preview_webp=Marshalls.raw_to_base64(cloud.captured)
  return modules.records.write_slot(id,copy)
 return modules.records.write_slot(id,s)

func restore_slot(id):
 var v=modules.records.slot(id)
 if v==null: return false
 modules.records.activate(v)
 return true

func pos():
 return Vector2(s.pos[0],s.pos[1])

func xy(o):
 return Vector2(o.x,o.y)

func return_realm():
 var anchor=s.flags.get("anchor",0)
 var pt=s.flags.get("origin",db.maps[anchor].start).duplicate()
 visit(anchor)
 s.pos=pt
 self.call("prepare")
 store_slot()

func visit(i):
 modules.travel.detach()
 if s.area<3 and i>=3:
  s.flags.anchor=s.area
  s.flags.origin=s.pos.duplicate()
 s.ext.story.room=-1
 s.area=i
 self.set("map_id",-1)
 s.pos=db.maps[i].start.duplicate()
 rest()
 resume_field()
 store_slot()

func gear_value(i):
 var k=db.gear[i][1]
 return db.gear[i][2]+roundi(s.up.get(str(int(i)),0)*([1,1,3,1.6,1,1][k]+db.gear[i][2]*0.025))

func stats(h,ids=null):
 if ids==null: ids=s.wear[h]
 var n=s.level-1
 var t=s.rank[h]
 var v=[21+n*5+t*2,4+n*2+t,120+n*24+t*9,42+n*6+t*2,100,3,0,0,0,0,0,0,0]
 for j in range(4): v[j]+=s.ext.plus[j]
 v[0]+=mini(12,int(s.ext.sword4[h]/40))
 v[5]+=int(s.ext.affinity4[h]/25)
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
  v[1 if k==5 else k]+=gear_value(i)
  for fx in r.fx: v[fx[0]]+=fx[1]
  if r.s>=0: sets[r.s]=sets.get(r.s,0)+1
 for j in sets:
  for bonus in db.suits[j].perks:
   if sets[j]>=bonus[0]: v[bonus[1]]+=bonus[2]
 modules.craft.apply(ids,v)
 v[7]=min(45,v[7])
 return v

func rest():
 for h in range(4):
  var v=stats(h)
  s.hp[h]=v[2]
  s.mp[h]=v[3]

func party_size():
 if laboratory or practicing or s.ext.progress.legacy: return 4
 return 1+int(s.phase>=5)+int(s.step>=15)+int(s.step>=20)

func recruit():
 var h=party_size()-1
 for id in db.starting[h]:
  if not id in s.owned: s.owned.append(id)
 if not h in s.party and s.party.size()<3: s.party.append(h)
 rest()

func equipped(id):
 if id not in s.owned: return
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
  if db.relic[id].q>self.call("quality_limit"): return message("随正传推进开放打造")
  if not modules.craft.spend(price(id)): return
 else:
  var info=db.looseGear[id-144]
  if info[6]>s.cash: return message("铜钱不足")
  if not info[6]:
   var key="brew" if info[7]=="brewed" else info[7]
   if s[key]<info[8]: return message(info[9]+"尚差 "+str(int(info[8]-s[key]))+" 次")
  s.cash-=info[6]
 modules.craft.receive(id)
 message("收入行囊 · "+db.gear[id][0])
 store_slot()

func note_item(i):
 s.recent.erase(i)
 s.recent.push_front(i)
 if s.recent.size()>12: s.recent.resize(12)

func count_done(area,kind):
 var n=0
 for o in db.maps[area].things:
  if o.type==kind and s.done.has("%d:%d"%[area,o.id]): n+=1
 return n

func item_block(i):
 if i not in [24,25,26,34]: return ""
 if modules.travel.active(): return "先回野外使用"
 if s.ext.story.room>=14 and i in [24,34]:
  if i==34 and modules.trail30.glow_until>s.time: return "已照亮"
  return ""
 var outside=s.ext.story.room<0
 match i:
  24:
   if not outside: return "室外使用"
   var start=db.maps[s.area].start
   if pos().distance_to(Vector2(start[0],start[1]))<=20: return "已在入口"
  25:
   for site in db.matSites[s.area]:
    if site.type==19 and s.ext.life.timers[site.index]>s.time: return ""
   return "暂无可催生"
  26:
   if s.incense>0: return "余 %d 秒"%ceili(s.incense)
  34:
   if not outside: return "野外使用"
   var allowed=count_done(s.area,13)==2
   var samples=db.maps[s.area].samples
   var seen=s.ext.world[s.area].seen
   for j in range(samples.size()):
    var q=samples[j]
    if (allowed or not q.hidden) and pos().distance_to(xy(q))<360 and not j in seen: return ""
   return "附近已探明"
 return ""

func consume(i):
 if i>=db.bagItems.size() or i<0 or s.items[i]<=0: return
 var blocked=item_block(i)
 if blocked: return message(blocked)
 var recipe=db.recipes28.get(str(i))
 if recipe!=null:
  s.items[recipe]+=1
  note_item(recipe)
  s.brew+=1
  message("制得 "+db.bagItems[recipe].name)
 elif s.ext.story.room>=14 and i==24:
  modules.trail30.go(9)
 elif s.ext.story.room>=14 and i==34:
  modules.trail30.glow_until=s.time+60
  resume_field()
 elif i==24:
  s.pos=db.maps[s.area].start.duplicate()
  modules.land.clear_view()
  modules.land.safe_time=2
  modules.land.reveal()
  resume_field()
 elif i==25:
  for o in db.matSites[s.area]:
   if o.type==19:
    s.ext.life.timers[o.index]=0
    s.done.erase("grass%d:%d"%[s.area,o.index%4])
 elif i==26:
  s.incense=45
  resume_field()
 elif i==34:
  modules.land.reveal(360)
 elif db.bagItems[i].cat in ["heal","food"]:
  var b=db.battleItems[i]
  var changed=false
  for h in range(party_size()):
   if h!=s.lead and i!=3: continue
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
 if not laboratory:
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

func gain(xp):
 for h in range(4):
  s.cult[h]+=xp if h in s.party else ceili(xp*0.5)
  if h in s.party: s.points[h]+=1

func level_up():
 while s.level<99 and s.xp>=45+25*(s.level-1):
  s.xp-=45+25*(s.level-1)
  s.level+=1
  rest()
 s.xp=mini(44+25*(s.level-1),s.xp)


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
 if not modules.records.from_html(v,d): return null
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
 var count=4 if v.ext.progress.legacy or laboratory else 1+int(v.phase>=5)+int(v.step>=15)+int(v.step>=20)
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
   if not id is int or id<0 or id>=db.gear.size() or db.gear[id][1]!=j: return null
   if id in v.owned: v.wear[h][j]=id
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
 if laboratory: modules.lab.bind_templates()
 rest()
 modules.records.losses(d)
 s=previous
 if laboratory: modules.lab.bind_templates()
 return v
