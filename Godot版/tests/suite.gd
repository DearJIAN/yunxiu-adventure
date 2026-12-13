extends SceneTree
var g
var records
var root_path=""
var errors=[]
var checks=0
var s: Dictionary:
 get: return g.s
var x: Dictionary:
 get: return g.s.ext
var d: Dictionary:
 get: return g.db

func _initialize():
 boot.call_deferred()

func with_sound():
 return false

func boot():
 seed(28)
 root_path="user://acceptance-%d-%d/"%[OS.get_process_id(),Time.get_ticks_usec()]
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root_path))
 g=load("res://valley.tscn").instantiate()
 if not g.has_method("init_game"):
  printerr("Unable to load the main scene script")
  g.free()
  quit(1)
  return
 g.save_root=root_path+"normal-"
 # Muting only after _ready still starts two looping WAVs and an MP3.
 # Isolated suites load and check the streams without scheduling playback.
 g.audio_output=with_sound()
 root.add_child(g)
 records=g.modules.records
 await process_frame
 await run()
 check(records.native(g.s.duplicate(true))!=null,"current journey can be reloaded")
 await finish()

func run():
 pass

func check(condition,name):
 checks+=1
 if not condition:
  print("FAIL ",name)
  errors.append(name)
 return condition

func late():
 var data=g.read_data("res://examples/灯影拾年-散场后.json")
 var loaded=records.read_pack(data)
 if not check(loaded.size()==1,"old HTML archive"): return
 records.activate(loaded[0].data)
 g.prepare()

func shot(name):
 g.timer=0
 g.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw
 var dest="res://.godot/acceptance/shots/"+name+".webp"
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dest.get_base_dir()))
 check(root.get_texture().get_image().save_webp(dest,true,0.91)==OK,"screenshot "+name)

func press(k):
 var ev=InputEventKey.new()
 ev.pressed=true
 ev.keycode=k
 g._input(ev)

func click(left,y):
 var ev=InputEventMouseButton.new()
 ev.position=Vector2(left,y)
 ev.button_index=MOUSE_BUTTON_LEFT
 ev.pressed=true
 g._input(ev)
 ev.pressed=false
 g._input(ev)

func finish():
 print("RESULT ",errors.is_empty()," • ",checks," checks")
 if errors.is_empty():
  for f in DirAccess.get_files_at(root_path):
   DirAccess.remove_absolute(ProjectSettings.globalize_path(root_path+f))
  DirAccess.remove_absolute(ProjectSettings.globalize_path(root_path))
 g.queue_free()
 await process_frame
 quit(int(not errors.is_empty()))
