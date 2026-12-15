extends "res://systems/page.gd"
## The web archive and the Godot archive never share a writable location.
const NAMES=["当前进度","手卷一","手卷二","手卷三","前尘卷"]
var tab=0
var rows=[]
var pending=-1
var picker
var sample_start=0.0
var output=""
var failed_auto=false
var slot_id=0
var writing=false
var scroll=0
var eco=false

func preferences():
 eco=g.read_data(g.original_root+"eco.json")==true
 Engine.max_fps=30 if eco else 0
 var p=g.read_data(g.original_root+"prefs.json")
 if p is Array and p.size() in [7,8]:
  for j in range(p.size()):
   if p[j] is int: g.prefs[j]=clampi(p[j],0,[3,2,1,1,100,100,100,1][j])

func set_pref(j,n):
 g.prefs[j]=n
 sample_start=elapsed
 if not write_json(g.original_root+"prefs.json",g.prefs): say("个人偏好只在本次生效")

func path(id):
 return g.save_root+("past" if str(id)=="4" else str(id))+".json"

func write_json(file,data):
 var f=FileAccess.open(file+".tmp",FileAccess.WRITE)
 if not f: return false
 f.store_string(JSON.stringify(data,"",false,true))
 f.flush()
 var ok=f.get_error()==OK
 f.close()
 return ok and DirAccess.rename_absolute(ProjectSettings.globalize_path(file+".tmp"),ProjectSettings.globalize_path(file))==OK

func history():
 var a=g.read_data(path("history"))
 return a if a is Array else []

func remember(tag,data):
 var h=history()
 h.push_front({"tag":tag,"date":Time.get_datetime_string_from_system(false,true),"data":data.duplicate(true)})
 if not write_json(path("history"),h.slice(0,4)):
  say("未能保留回退记录，原卷未改动")
  return false
 return true

func write_slot(id,v):
 if id not in range(NAMES.size()): return false
 if id==0 and failed_auto:
  say("自动卷损坏，已暂停覆盖，请先手动另存")
  return false
 if id>0 and FileAccess.file_exists(path(id)):
  var old=slot(id)
  if old==null:
   say("原卷无法辨认，已保留")
   return false
  if not remember("覆盖"+NAMES[id]+"前",old): return false
 if not write_json(path(id),v):
  say("写入失败，请检查磁盘空间")
  return false
 return true

func activate(v):
 g.s=v.duplicate(true)
 g.modules.lab.bind_templates()
 s.erase("preview_webp")
 s.erase("saved_at")
 g.modules.cloud.captured=null
 g.modules.cloud.captured_meta=""
 g.modules.travel.reset_view()
 g.modules.land.clear_view()
 g.modules.town.populate()
 g.modules.town.nearest=""
 g.modules.town.scenic=false
 g.modules.hub.recount()
 g.hero=s.lead
 g.resume_field()
 g.previous_area=-1
 g.map_id=-1
 g.near={}
 g.heading=s.heading
 g.modules.land.radar_size=s.lens
 g.auto=s.auto_battle
 g.pace=s.speed

func thumbnails():
 var gallery=g.modules.cloud.snaps
 gallery.clear()
 for j in range(g.slots.size()):
  var v=g.slots[j]
  if not v or not v.get("preview_webp") is String: continue
  if v.preview_webp.length()>180000: continue
  var buf=Marshalls.base64_to_raw(v.preview_webp)
  if buf.size()<28 or buf.slice(8,12).get_string_from_ascii()!="WEBP": continue
  var image=Image.new()
  if image.load_webp_from_buffer(buf)==OK and image.get_size()==Vector2i(240,135):
   gallery[j+1]=ImageTexture.create_from_image(image)

func slot(id):
 var v=native(g.read_data(path(id)))
 if id==0: failed_auto=v==null and FileAccess.file_exists(path(id))
 return v

func numeric(value):
 return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value))

func indices(values,limit):
 if not values is Array: return false
 for i in values:
  if not i is int or i<0 or i>=limit: return false
 return true

# Merge optional fields from older saves while checking the lengths of fixed tables.
func fill(defaults,data):
 if defaults is Dictionary:
  if not data is Dictionary: return false
  for k in defaults:
   if not data.has(k): data[k]=defaults[k].duplicate(true) if typeof(defaults[k]) in [TYPE_ARRAY,TYPE_DICTIONARY] else defaults[k]
   elif not fill(defaults[k],data[k]): return false
 elif defaults is Array:
  if not data is Array: return false
  if defaults.size()>0:
   if data.size()<defaults.size(): return false
   for j in range(defaults.size()):
    if not fill(defaults[j],data[j]): return false
 elif defaults is bool: return data is bool
 elif defaults is String: return data is String
 elif numeric(defaults): return numeric(data)
 return true

func pair(a):
 return a is Array and a.size()==2 and numeric(a[0]) and numeric(a[1])

func effects(rows):
 if not rows is Array or rows.size()>3: return false
 for a in rows:
  if not pair(a) or not a[0] is int or a[0] not in range(13) or a[1]<0 or a[1]>999: return false
 return true

func valid_workshop(w):
 if not w.lineup: w.lineup=d.initial.workshop.lineup.duplicate(true)
 if w.lineup.size()>5 or w.placed.size()>24 or w.sky not in range(5): return false
 for v in w.lineup+w.placed:
  if not v is Dictionary or not fill(d.initial.workshop.lineup[0],v): return false
  if v.type not in range(4,8) or v.level not in range(1,100) or v.el not in range(-1,5) or not indices(v.stats,1000000): return false
 for v in w.placed:
  if v.get("area") not in range(7) or not numeric(v.get("x")) or not numeric(v.get("y")): return false
 for key in w.gear:
  if not key.is_valid_int() or int(key) not in range(160): return false
  var b=w.gear[key]
  if not b is Dictionary or not b.get("name") is String or b.name.length()>14 or b.name.is_empty(): return false
  if b.get("q") not in range(6) or b.get("s") not in range(d.suits.size()) or not effects(b.get("fx")): return false
  if not b.get("value") is int or b.value<0 or b.value>9999: return false
 return true

func valid_house(h):
 if h.follows not in range(-1,6) or h.visitors.size()>2 or not indices(h.visitors,4) or not indices(h.altar,160): return false
 if not indices(h.decor,6) or h.slots.size()!=3 or h.pets.size()!=6: return false
 for i in h.slots:
  if i not in range(-1,6): return false
 for key in h.items:
  if not key.is_valid_int() or int(key) not in range(160): return false
  var p=h.items[key]
  if not p is Dictionary or not fill(d.initial.house.items["0"],p): return false
  if p.gem not in range(-1,5) or p.star not in range(4) or not effects(p.roll): return false
 return true

func valid_spire(r):
 if r==null: return true
 if not r is Dictionary or not r.has_all(["team","rank","seed","floor","stars","health","path","pending"]): return false
 if not indices(r.team,4) or r.team.size()!=3 or not indices(r.stars,18) or r.floor not in range(9) or r.rank not in range(3): return false
 if not r.seed is int or r.seed<1 or r.seed>=2147483647: return false
 if not r.path is Array or r.path.size()>9 or not r.health is Array or r.health.size()!=3: return false
 for a in r.health:
  if not pair(a): return false
 for i in range(r.path.size()):
  if not r.path[i] in d.paths19[i]: return false
 if r.pending not in ["","pick","bonus","dream","shop","retry"]: return false
 if not fill({"gold":48,"score":0,"herb":3,"grace":true,"offered":[],"bought":[],"healed":false,"reroll":true},r): return false
 return indices(r.offered,18) and indices(r.bought,18)

func valid_extensions(ext):
 if not ext is Dictionary: return false
 # These containers have variable length. Element checks below precede all
 # stat calculations, preview rendering and writes, even for HTML imports.
 var shape=d.initial.duplicate(true)
 shape.life.collection=[]
 shape.workshop.lineup=[]
 shape.house.items={}
 if not fill(shape,ext) or not valid_workshop(ext.workshop) or not valid_house(ext.house) or not valid_spire(ext.starlit.run): return false
 if not g.modules.travel.valid(ext.travel): return false
 if ext.world.size()!=7 or ext.seasons.size()!=4 or ext.theatre.plays.size()!=4: return false
 if not ext.story.room is int or ext.story.room not in range(-1,d.places8.size()) or ext.chronicle.ending not in range(4): return false
 if ext.album23.region not in range(8) or ext.album23.pin not in range(-1,20) or ext.album23.title not in range(-1,11): return false
 for row in ext.story.history:
  if not row is String: return false
 for area in ext.world:
  if not indices(area.seen,10000) or not indices(area.found,999): return false
  for key in area.respawn:
   if not numeric(area.respawn[key]): return false
 for p in ext.theatre.plays:
  if p.scene not in range(4) or p.ends not in range(4): return false
 for a in ext.seasons:
  if a.step not in range(8) or a.path not in [0,1] or not indices(a.opened,2) or not indices(a.clues,3): return false
 for a in ext.rainCase.cases:
  if not indices(a.seen,6) or not indices(a.asks,2) or not indices(a.told,2): return false
 if not indices(ext.heart.open,12) or not indices(ext.tides.birds,7) or not indices(ext.tides.ends,4): return false
 if not indices(ext.seaway.visits,6) or not indices(ext.seaway.found,12): return false
 if ext.seaway.phase not in range(20) or ext.seaway.ship not in range(3) or ext.seaway.level not in range(3): return false
 if not indices(ext.fishing.pond,16) or ext.fishing.port not in range(6) or ext.fishing.biome not in range(4): return false
 if ext.wildbook.best.size()!=14: return false
 for i in range(14):
  var photo=ext.wildbook.best[i]
  if photo==null: continue
  if not photo is Dictionary or photo.get("i")!=i or not numeric(photo.get("score")) or not numeric(photo.get("clock")): return false
  if not numeric(photo.get("x")) or not numeric(photo.get("y")) or not numeric(photo.get("zoom")) or photo.zoom<1 or photo.zoom>2: return false
  if photo.get("hour") not in range(4) or photo.get("sky") not in range(5): return false
 return true

func native(v):
 if not v is Dictionary or v.get("version")!=1 or not v.has_all(["items","wear","level","phase","step","party","lead","pos","area","owned","hp","mp","done"]): return null
 if not indices(v.party,4) or v.party.is_empty() or v.party.size()>3 or not v.lead in v.party: return null
 if not indices(v.owned,160) or not indices(v.get("heart",[]),12): return null
 if not v.area is int or v.area not in range(7) or not v.step is int or v.step not in range(36) or not v.phase is int or v.phase not in range(8): return null
 # 28.0 原生档的药食栏到 35 为止。只有完整旧表才可扩容。
 if not v.items is Array: return null
 if not v.has("quay"):
  if v.items.size()!=36: return null
  v.items.append_array([0,0,0,0])
 if v.items.size()!=d.bagItems.size(): return null
 for count in v.items:
  if not count is int or count<0: return null
 var shape=g.template.duplicate(true)
 shape.erase("ext")
 shape.owned=[]
 shape.party=[]
 if not fill(shape,v): return null
 if v.level<1 or not indices(v.rank,30) or not indices(v.quests,3): return null
 for h in range(4):
  if not indices(v.wear[h],160) or v.wear[h].size()!=6: return null
  for j in range(6):
   if d.gear[v.wear[h][j]][1]!=j: return null
  if not indices(v.schools[h],16) or not indices(v.known[h],20): return null
 if not v.has("ext"):
  v.ext=d.initial.duplicate(true)
  v.ext.story.phase=v.phase
  v.ext.chronicle.step=v.step
  for k in v.choices:
   if k.is_valid_int() and int(k) in range(35) and d.scenes9[int(k)].choice!=null:
    v.ext.chronicle.decisions[k]=d.scenes9[int(k)].choice.find(v.choices[k])
  v.collection=v.owned.duplicate()
  v.flags.intro=true
 if not valid_extensions(v.ext) or not g.modules.river.valid(v): return null
 if v.heading not in range(8) or v.lens not in range(4) or v.speed not in [1,2,4]: return null
 if v.flags.get("anchor",0) not in range(3) or not pair(v.flags.get("origin",[0,0])): return null
 if not indices(v.collection,160) or not indices(v.recent,d.bagItems.size()) or not pair(v.pos): return null
 for key in v.up:
  if not key.is_valid_int() or int(key) not in range(160) or v.up[key] not in range(16): return null
 for key in v.done:
  if not (v.done[key] is bool or numeric(v.done[key])): return null
 return v

func from_html(v,source):
 for k in d.initial:
  if source.has(k): v.ext[k]=source[k].duplicate(true) if typeof(source[k]) in [TYPE_DICTIONARY,TYPE_ARRAY] else source[k]
 if not source.has("progress"): v.ext.progress.legacy=true
 if not valid_extensions(v.ext): return false
 v.flags.intro=true
 v.flags.cleared=source.get("cleared",false)==true
 v.flags.won=source.get("won",false)==true
 v.flags.imported=true
 v.collection=v.ext.life.collection.filter(func(i):return i is int and i>=0 and i<160)
 v.clock=v.ext.workshop.hour
 v.lens=g.number28(source.get("lens",1),3)
 v.heading=g.number28(source.get("heading",0),7)
 var anchor=source.get("anchor")
 if anchor is Dictionary and anchor.get("area") in [0,1,2] and numeric(anchor.get("x")) and numeric(anchor.get("y")):
  v.flags.anchor=int(anchor.area)
  v.flags.origin=[anchor.x,anchor.y]
 if g.laboratory:
  for k in ["god","mana","peace"]: v.flags[k]=source.get(k,false)==true
 v.pace=clampi(g.number28(source.get("pace",100)),50,300)
 v.speed=source.get("speed",1) if source.get("speed",1) in [1,2,4] else 1
 v.auto_battle=source.get("auto",false)==true
 v.incense=g.number28(v.ext.life.incense,45)
 if indices(source.get("recent26"),36): v.recent=source.recent26.slice(0,12)
 return true

func losses(source):
 var p=source.get("p")
 if p is Dictionary and numeric(p.get("x")) and numeric(p.get("y")):
  var at=Vector2(p.x,p.y)
  for e in d.maps[s.area].lines:
   if Geometry2D.get_closest_point_to_segment(at,g.xy(e.a),g.xy(e.b)).distance_to(at)<=e.r:
    s.pos=[p.x,p.y]
    break
 var loss=source.get("loss")
 if loss is Array and loss.size()==4:
  for i in range(4):
   if not loss[i] is Array or loss[i].size()!=2: continue
   s.hp[i]=max(1,s.hp[i]-g.number28(loss[i][0]))
   s.mp[i]=max(0,s.mp[i]-g.number28(loss[i][1]))
 for key in ["hp","mp"]:
  if numeric(source.get(key)): s[key][s.lead]=clampi(source[key],int(key=="hp"),g.stats(s.lead)[2 if key=="hp" else 3])
 for i in s.owned:
  if not i in s.collection: s.collection.append(i)

func decode(source):
 if not source is Dictionary: return null
 if source.get("version")==1: return native(source)
 if not source.has_all(["area","story","chronicle","builds","life","lv","owned"]): return null
 if not source.has("items") and source.has("herb"):
  source=source.duplicate()
  source.items=g.template.items.duplicate()
 var v=g.decode_html(source)
 return native(v) if v!=null else null

func read_pack(pack):
 if not pack is Dictionary or pack.get("game")!="yunxiu" or pack.get("lab")!=g.laboratory: return []
 var files=pack.get("records",[{"slot":0,"data":pack.get("data")}])
 if not files is Array or files.is_empty() or files.size()>5: return []
 var ids=[]
 var options=[]
 for row in files:
  if not row is Dictionary or not row.get("slot") is int or row.slot not in range(5) or row.slot in ids: return []
  ids.append(row.slot)
  var v=decode(row.get("data"))
  if v==null: return []
  var date=""
  if row.get("time") is int and row.time>0 and row.time<=253402300799999: date=Time.get_datetime_string_from_unix_time(row.time/1000,true)
  options.append({"tag":NAMES[row.slot],"data":v,"date":date})
 return options

func import_files(files):
 if not g.screen in ["title","album","mode"] or files.size()!=1 or files[0].get_extension().to_lower()!="json": return
 if g.screen=="mode" and g.current!="records": return
 var file=FileAccess.open(files[0],FileAccess.READ)
 if not file or file.get_length()>8388608: return say("无法读取或文件超过 8 MB")
 var parser=JSON.new()
 var error=parser.parse(file.get_as_text())
 file.close()
 if error!=OK: return say("无法解析存档　原卷未改动")
 var pack=g.normalize(parser.data)
 var candidates=read_pack(pack)
 if candidates.is_empty(): return say("存档格式异常或普通、测试模式不符　原卷未改动")
 if candidates.size()==1 and not pack.has("records"):
  for i in range(1,4):
   if FileAccess.file_exists(path(i)): continue
   if write_slot(i,candidates[0].data):
    g.open_page(6)
    say("已导入卷 %d　核对后选择读取"%i)
   return
 rows=candidates
 open("records",1)

func export_pack(all):
 if not failed_auto: save()
 var pack={"game":"yunxiu","lab":g.laboratory,"native":true}
 if all:
  pack.records=[{"slot":0,"data":s}]
  for i in range(1,5):
   var v=slot(i)
   if v!=null: pack.records.append({"slot":i,"data":v})
 else: pack.data=s
 var name="行旅-%s-%s-%d.json"%["测试" if g.laboratory else "普通","合卷" if all else "当前",Time.get_unix_time_from_system()*1000]
 var file=g.save_root.get_base_dir().path_join(name)
 if not write_json(file,pack): return say("导出失败")
 output=ProjectSettings.globalize_path(file)
 say("已导出　"+name)
 return file

func browse():
 if not is_instance_valid(picker):
  picker=FileDialog.new()
  g.add_child(picker)
  picker.file_mode=FileDialog.FILE_MODE_OPEN_FILE
  picker.access=FileDialog.ACCESS_FILESYSTEM
  picker.filters=PackedStringArray(["*.json ; 云岫寻踪存档"])
  picker.use_native_dialog=true
  picker.file_selected.connect(func(p):import_files([p]))
 picker.popup_centered_ratio(0.75)

func enter(arg):
 scroll=0
 tab=0 if arg==null else arg
 if tab==0:
  rows=[]
  for a in history().slice(0,4):
   if a is Dictionary and a.get("tag") is String and native(a.get("data"))!=null: rows.append(a)
 pending=-1
 sample_start=elapsed

func request_slot(id,write):
 slot_id=id
 writing=write
 open("records",4)

func slot_line(v):
 var cloud=g.modules.cloud
 return "%s　·　%s　·　等级 %d"%[cloud.location(v),cloud.progress(v),v.level]

func slot_card():
 var old=g.slots[slot_id-1]
 var overwrite=writing and old!=null
 shell(("保存" if writing else "读取")+"　·　"+NAMES[slot_id],610,286)
 if overwrite:
  center("即将覆盖　"+slot_line(old),355,314,570,17,WHITE)
  center("改存为　"+slot_line(s),355,350,570,17,GOLD)
  center("原记录将保留在回退记录中。确认覆盖？",355,393,570,17,WHITE)
 else:
  center(slot_line(s if writing else old),355,321,570,18,GOLD)
  center("将当前进度保存为独立记录。" if writing else "读取会替换当前自动进度，手卷保持原样。",355,374,570,17,WHITE)
 choice("取消",511,431,120,back)
 primary("确认",649,431,120,commit_slot)

# Never replace an unreadable autosave unless the player explicitly loads a
# different journey and the exact damaged file has been preserved first.
func replace_journey(tag,data):
 if not remember(tag,s): return false
 if failed_auto:
  var src=ProjectSettings.globalize_path(path(0))
  var backup=src+".unreadable-"+str(int(Time.get_unix_time_from_system()*1000))
  if FileAccess.file_exists(backup) or DirAccess.copy_absolute(src,backup)!=OK:
   say("损坏的自动卷无法备份，已取消载入")
   return false
 if not write_json(path(0),data):
  say("写入失败，当前旅程未改动")
  return false
 failed_auto=false
 activate(data)
 g.modules.land.safe_time=2
 return true

func commit_slot():
 if tab!=4 or g.current!="records": return
 if writing:
  if not g.store_slot(slot_id): return
  g.slots[slot_id-1]=slot(slot_id)
  thumbnails()
  back()
  say("已记录　·　"+NAMES[slot_id])
 else:
  var v=slot(slot_id)
  if v==null: return say("此卷无法读取，原进度未改动")
  if replace_journey("读取"+NAMES[slot_id]+"前",v): say("已读取　·　"+NAMES[slot_id])

func load_copy(i):
 if i<0 or i>=rows.size(): return
 if pending!=i:
  pending=i
  return
 if replace_journey("载入前",rows[i].data): say("已读取，原手卷未改动")

func open_folder():
 OS.shell_open(ProjectSettings.globalize_path(g.save_root.get_base_dir()))

func new_trip():
 if pending!=9:
  pending=9
  return say("再次确认重新启程　当前旅程将存入回退记录")
 if replace_journey("重新启程前",g.template): g.start_trip()

func back():
 if pending>=0:
  pending=-1
  return
 super.back()

func key(k):
 if k==KEY_ESCAPE: back()
 elif k in [KEY_ENTER,KEY_KP_ENTER] and tab==4: commit_slot()
 elif k in [KEY_ENTER,KEY_KP_ENTER] and tab in [0,1] and pending in range(rows.size()): load_copy(pending)
 elif tab==3 and k in [KEY_UP,KEY_DOWN,KEY_PAGEUP,KEY_PAGEDOWN]: scroll=clampi(scroll+(1 if k in [KEY_DOWN,KEY_PAGEDOWN] else -1),0,5)

func click(_at,b,pressed):
 if not pressed: return
 if b==MOUSE_BUTTON_RIGHT: back()
 if tab==3 and b in [4,5]: scroll=clampi(scroll+2*b-9,0,5)

func draw():
 match tab:
  2: comfort()
  3: settings()
  4: slot_card()
  _:
   if pending>=0 and pending<rows.size(): compare(rows[pending])
   else: archive()

func paper(title,height):
 shell("",794,height)
 var y=(720-height)/2.0
 g.modules.cloud.gradient("roll-paper",Rect2(249,y+6,782,height-12),[Color("0a343af8"),Color("071820fb")],1)
 center("—   "+title+"   —",325,y+50,630,27,GOLD)
 center("×",995,y+35,26,21,GOLD)
 return y

func frieze(y,title,line):
 var r=Rect2(274,y,732,94)
 cover("scroll23",r,Color.WHITE,Vector2(0.5,0.45))
 g.modules.cloud.gradient("roll-frieze",r,[Color("0f282fd9"),Color("0a19293d")])
 g.draw_rect(r,Color("c9a459a1"),false)
 label(title,297,y+40,23,GOLD)
 label(line,297,y+69,15,WHITE)

func archive():
 var undo=tab==0
 var height=396 if not rows else 269+74*rows.size()
 var y=paper(("试境" if g.laboratory else "云桥")+"　·　"+("回退记录" if undo else "合卷备份"),height)
 frieze(y+78,"旧日留痕" if undo else "展开合卷","最近四次变更前的行迹。只保留在本机。" if undo else "仅载入你选中的一卷，保留其余手动存档。")
 if not rows:
  center("尚无旧卷",297,y+235,686,18,WHITE)
  center("读档、导入、覆盖手卷或重新开始时，旧进度会在此留存。",284,y+265,712,15,WHITE)
 for i in range(rows.size()):
  var a=rows[i]
  var v=a.data
  var top=y+172+74*i
  g.modules.cloud.face(v.lead,Rect2(284,top+10,54,54))
  label(str(a.tag).left(22)+"　"+d.people[v.lead]+" · Lv. %d"%v.level,350,top+31,17,GOLD,545)
  label(g.modules.cloud.location(v)+"　"+str(a.get("date",""))+"　"+g.modules.cloud.progress(v),350,top+54,14,Color("a2c9bf"),546)
  choice("查阅",905,top+18,87,load_copy.bind(i))
  g.draw_line(Vector2(274,top+73),Vector2(1006,top+73),Color("d9c88244"))
 if g.laboratory:
  choice("导入文件",300,y+height-68,122,browse)
  choice("导出当前",438,y+height-68,122,export_pack.bind(false))
  choice("合卷备份",576,y+height-68,122,export_pack.bind(true))
  choice("回到存档",836,y+height-68,132,g.open_page.bind(6))
 else: choice("回到存档",579,y+height-68,122,g.open_page.bind(6))

func compare(a):
 paper("重返　·　"+str(a.tag).left(14),440)
 for j in range(2):
  var v=s if j==0 else a.data
  var left=273+j*374
  g.draw_rect(Rect2(left,220,358,231),Color("03182477" if j==0 else "2e626644"))
  g.draw_rect(Rect2(left,220,358,231),Color("779a9d55") if j==0 else GOLD,false,1)
  g.modules.cloud.face(v.lead,Rect2(left+140,241,78,78))
  center("当前进度" if j==0 else "即将载入",left,344,358,15,WHITE)
  center(d.people[v.lead]+" · Lv.%d"%v.level,left,372,358,18,GOLD)
  center(g.modules.cloud.location(v),left,400,358,16,WHITE)
  center("星砂 %d · 第 %d 周目"%[v.dust,v.ext.tides.cycle],left,427,358,15,WHITE)
 center("确认后将替换自动进度，手卷保持原样。",277,488,726,17,WHITE)
 choice("返回查阅",515,511,121,back)
 primary("确认载入",645,511,121,load_copy.bind(pending))

func defaults():
 for j in range(4): g.prefs[j]=[1,2,0,0][j]
 set_pref(0,1)

func comfort():
 paper("行旅　·　舒适设置",604)
 frieze(136,"听 雨 亭","在这里试读对白。偏好保存在本机。")
 var groups=[["慢读","标准","快读","即显"],["固定","轻微","原幅"],["原始","放大"],["流畅","精简"]]
 for i in range(4):
  var top=240+i*69
  var width=521.0/groups[i].size()
  label(["对白速度","战斗镜头","对白字号","界面动效"][i],286,top+30,17,GOLD)
  g.draw_line(Vector2(274,top+59),Vector2(1006,top+59),Color("d3b57933"))
  for j in range(groups[i].size()):
   var name_text=groups[i][j]
   var left=472+j*width
   if j==g.prefs[i]: primary(name_text,left,top+4,width-5,set_pref.bind(i,j))
   else: choice(name_text,left,top+4,width-5,set_pref.bind(i,j))
 center("雨声渐小，石阶上的水洼里，泊着一轮圆月。".left(1+int((elapsed-sample_start)*[14,24,46,900][g.prefs[0]])),272,541,736,17+5*g.prefs[2],WHITE)
 choice("恢复默认",461,596,122,defaults)
 choice("返回设置",594,596,122,enter.bind(3))
 primary("完成",727,596,93,back)

func energy():
 eco=not eco
 Engine.max_fps=30 if eco else 0
 if not write_json(g.original_root+"eco.json",eco): say("省电偏好只在本次生效")

func settings():
 shell("云 岫 寻 踪",556,670)
 center("风过青篁 37.3　·　"+("测试进度独立保存" if g.laboratory else "探索进度自动保存在本机"),368,119,544,16,WHITE)
 choice("舒适设置",500,146,132,enter.bind(2))
 choice("存档与回退",644,146,139,g.open_page.bind(6))
 var hints=[
  ["音律","I 试听场景曲，调节乐曲、音效和环境声。封面右上角音符可一键静音。"],
  ["栖云","F 回洞府。点灵兽谱追踪灵兽，备一枚凝露丹。B 选装备，琢玉阁可洗练与觉醒。"],
  ["寒渊","R 进入蛟龙挑战。合击按 V，战诀内查看弱点与连锁。演练不消耗正式进度。"],
  ["问道","序章后按 Y 看章节，按 U 管理境界、经脉及流派。突破大境前先将角色编入队伍。"],
  ["云桥","C 入镇，N 追踪主线或委托。点地名走进房间，空格交谈，点时辰候时。"],
  ["探路","WASD 或方向键移动，Shift 加速。点道路寻路，靠近目标按空格互动。"],
  ["秘境","J 进入秘境，G 引路，M 开地图，＋/− 缩放雷达。点亮两座机关后进入密道取印。"],
  ["寻灵","在听泉谷和丹枫渡各点亮两座灵台，沿北侧山门前进，去望月台会一会镇守。"],
  ["战斗","空格普攻，D 防御，Tab 换目标。A 自动，X 倍速。Esc 打开战诀。"],
  ["行囊","Esc 打开仙册，左右键换类，↑↓ 选物，Tab 切换操作按钮，回车确认。"]]
 for j in range(5):
  var hint=hints[j+scroll]
  label(hint[0],394,222+55*j,17,GOLD)
  text(hint[1],446,222+55*j,414,16,WHITE)
 choice("▲",868,201,30,func():scroll-=1,false,28,16,scroll>0)
 choice("▼",868,445,30,func():scroll+=1,false,28,16,scroll<5)
 var labels=["栖云曲集","省电 · 30 帧" if eco else "画质 · 流畅","操作手册","实景教学","回到封面","队伍与仙术","开发者模式","回本境入口","存档目录","导出存档","导入存档","重新启程"]
 var actions=[open.bind("music"),energy,open.bind("manual"),open.bind("guide"),g.home,g.open_page.bind(0),open.bind("lab"),g.visit.bind(s.area),open_folder,export_pack.bind(false),browse,new_trip]
 for j in range(labels.size()):
  if g.laboratory and j in [3,4]: continue
  choice("再次确认" if pending==9 and j==11 else labels[j],388+(j%4)*127,492+int(j/4)*40,119,actions[j],pending==9 and j==11,34,16)
 primary("继续探索",557,628,165,g.resume_field)
