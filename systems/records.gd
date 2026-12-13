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

func preferences():
 var p=g.read_data(g.original_root+"prefs.json")
 if p is Array and p.size()==7:
  for j in range(7):
   if p[j] is int: g.prefs[j]=clampi(p[j],0,[3,2,1,1,100,100,100][j])

func set_pref(j,n):
 g.prefs[j]=n
 sample_start=elapsed
 if not write_json(g.original_root+"prefs.json",g.prefs): say("个人偏好只在本次生效")

func path(id):
 return g.save_root+str(id)+".json"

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
 g.modules.land.clear_view()
 g.modules.town.populate()
 g.modules.town.nearest=""
 g.modules.hub.recount()
 g.hero=s.lead
 g.resume_field()
 g.previous_area=-1
 g.map_id=-1
 g.near={}
 g.heading=0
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

func valid_extensions(ext):
 if not ext is Dictionary: return false
 # Collection and test enemy lists are variable-length arrays.
 var shape=d.initial.duplicate(true)
 shape.life.collection=[]
 shape.workshop.lineup=[]
 shape.house.items={}
 if not fill(shape,ext): return false
 for p in ext.theatre.plays:
  if p.scene<0 or p.scene>3 or p.ends<0 or p.ends>3: return false
 if not indices(ext.heart.open,12) or not indices(ext.tides.birds,7): return false
 if not indices(ext.seaway.visits,6) or not indices(ext.seaway.found,12): return false
 if ext.seaway.phase<0 or ext.seaway.phase>19 or ext.seaway.ship not in [0,1,2]: return false
 if ext.story.room not in range(-1,9): return false
 return true

func native(v):
 if not v is Dictionary or v.get("version")!=1 or not v.has_all(["items","wear","level","phase","step","party","lead","pos","area","owned","hp","mp","done"]): return null
 if not indices(v.party,4) or v.party.is_empty() or v.party.size()>3 or not v.lead in v.party: return null
 if not indices(v.owned,160) or not indices(v.get("heart",[]),12): return null
 if not v.area is int or v.area not in range(7) or not v.step is int or v.step not in range(36) or not v.phase is int or v.phase not in range(8): return null
 var shape=g.template.duplicate(true)
 shape.erase("ext")
 shape.owned=[]
 shape.party=[]
 if not fill(shape,v): return null
 if v.items.size()!=36 or v.level<1 or not indices(v.rank,30) or not indices(v.quests,3): return null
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
 if not valid_extensions(v.ext): return null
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
 v.pace=clampi(g.number28(source.get("pace",100)),50,300)
 v.speed=source.get("speed",1) if source.get("speed",1) in [1,2,4] else 1
 v.auto_battle=source.get("auto",false)==true
 v.incense=g.number28(v.ext.life.incense,45)
 if indices(source.get("recent26"),36): v.recent=source.recent26.duplicate()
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
  source.items=[]
  source.items.resize(36)
  source.items.fill(0)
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
  options.append({"tag":NAMES[row.slot],"data":v})
 return options

func import_files(files):
 if not g.screen in ["title","album","mode"] or files.size()!=1 or files[0].get_extension().to_lower()!="json": return
 if g.screen=="mode" and g.current!="records": return
 var file=FileAccess.open(files[0],FileAccess.READ)
 if not file or file.get_length()>8388608: return say("无法读取或文件超过 8 MB")
 var pack=JSON.parse_string(file.get_as_text())
 file.close()
 var candidates=read_pack(g.normalize(pack))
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
 tab=0 if arg==null else arg
 if tab==0: rows=history()
 pending=-1
 sample_start=elapsed

func load_copy(i):
 if pending!=i:
  pending=i
  return say("再按一次读取　现有旅程将保留在回退记录中")
 if not remember("载入前",s): return
 if not write_json(path(0),rows[i].data): return say("写入失败")
 failed_auto=false
 activate(rows[i].data.duplicate(true))
 say("已读取，原手卷未改动")

func open_folder():
 OS.shell_open(ProjectSettings.globalize_path(g.save_root.get_base_dir()))

func new_trip():
 if pending!=9:
  pending=9
  return say("再次确认重新启程　当前旅程将存入回退记录")
 if not remember("重新启程前",s): return
 if not write_json(path(0),g.template): return say("写入失败")
 failed_auto=false
 activate(g.template.duplicate(true))
 g.start_trip()

func draw():
 backdrop("sky26")
 ribbon("听雨亭","测试档　·　与普通旅程隔离" if g.laboratory else "行旅存档　·　当前旅程与手卷分别记录")
 for i in range(3):
  if i==1 and tab!=1: continue
  btn(["回退记录","导入预览","视听设置"][i],46+195*i,103,181,enter.bind(i),tab==i)
 btn("导入文件",669,103,164,browse)
 btn("导出当前",846,103,164,export_pack.bind(false))
 btn("备份合卷",1022,103,192,export_pack.bind(true))
 panel(46,162,1168,439)
 if tab!=2:
  if not rows: label("暂无回退记录，可将旧版普通存档或合卷拖入此页。",94,251,24)
  for i in range(min(rows.size(),5)):
   var r=rows[i]
   var v=r.get("data",{})
   if not v is Dictionary or not v.has_all(["area","level","step","time"]): continue
   var y=188+i*79
   pic(d.scenes[v.area],72,y,105,62)
   label(r.tag,200,y+26,22)
   label(r.get("date",""),200,y+53,16)
   label("%s　等级 %d　正传 %d／35　行旅 %d 分钟"%[d.names[v.area],v.level,v.step,v.time/60],462,y+38,21)
   btn("确认读取" if pending==i else "读取",1021,y+10,160,load_copy.bind(i),pending==i)
 else:
  var names=["对白速度","战斗镜头","对白字号","界面动效","乐曲音量","音效音量","环境音量"]
  var choices=[["慢读","标准","快读","即显"],["固定","轻微","原幅"],["原始","放大"],["流畅","精简"]]
  for i in range(7):
   var y=184+i*50
   label(names[i],81,y+28)
   if i<4:
    for j in range(choices[i].size()): btn(choices[i][j],220+113*j,y,104,set_pref.bind(i,j),g.prefs[i]==j)
   else:
    btn("−",222,y,70,set_pref.bind(i,max(0,g.prefs[i]-10)))
    meter(306,y+14,270,11,g.prefs[i],100)
    btn("＋",592,y,70,set_pref.bind(i,min(100,g.prefs[i]+10)))
  pic("dawn",718,192,464,254)
  text("雨声渐小，石阶上的水洼里，泊着一轮圆月。".left(1+int((elapsed-sample_start)*[14,24,46,900][g.prefs[0]])),721,491,450,22+5*g.prefs[2])
 btn("打开存档目录",50,626,212,open_folder)
 btn("重新启程",1003,626,211,new_trip,pending==9)
 center("可保留最近四次读取、回退或覆盖之前的旅程。",275,653,710,20,WHITE)
