extends "res://tests/joint_cinema.gd"
## Run live audio players behind a muted master, in isolated combat saves.
## Confirm what actually played, including relative level, pitch and ordinal.
var track
var moves=[]
var records_heard=[]
var current_id=-1
var generic_cursor=-1
var pack="res://assets/sfx/combo/"
var stem_count=54

func with_sound():
 AudioServer.set_bus_mute(0,true)
 return true

func configure():
 track=g.modules.music.combo
 for id in range(7): moves.append(q.joint(id))

func start_move(id:int):
 arrange(id)
 generic_cursor=g.modules.music.player
 press(KEY_V)
 press(KEY_1+id)

func heard(id:int,cue:String,ordinal:int,pitch:float,gain:float):
 var f=g.fx
 var tag="%d/%s/%d"%[id,cue,ordinal]
 var stem="hit%d"%ordinal if cue=="hit" else cue
 var path=pack+str(id)+"/"+stem+".ogg"
 check(id==current_id and f.hits==ordinal,tag+" follows live move")
 var expected=0.0 if cue=="open" else 1.08 if cue=="release" else 1.38+(ordinal-1)*0.16+(0.27 if cue=="tail" else 0.0)
 check(f.time>=expected-0.00001 and f.time<expected+0.02001*g.pace,tag+" action clock")
 var voice=track.players[(track.cursor+track.players.size()-1)%track.players.size()]
 check(voice.playing and voice.stream and voice.stream.resource_path==path and not voice.stream.loop,tag+" non-looping live stream")
 check(is_equal_approx(db_to_linear(voice.volume_db),gain) and gain>0 and gain<=0.58,tag+" gain")
 var rate=1.0 if g.pace==1 else 1.08 if g.pace==2 else 1.16
 if cue=="open": rate=g.pace
 elif cue=="release": rate=sqrt(g.pace)
 check(is_equal_approx(pitch,rate),tag+" pitch")
 records_heard.append(stem)

func trial(id:int,speed=1,skip=-1,quiet=false,reduce=false):
 current_id=id
 records_heard.clear()
 g.prefs[3]=int(reduce)
 g.prefs[5]=0 if quiet else 100
 # Keyed speed changes also apply immediately to a running opener.
 start_move(id)
 var move=moves[id]
 var tag=move.name+" "+str(speed)+"x "
 if not check(g.fx and g.fx.skill.name==move.name and track.handles(g.fx.skill),tag+" owns move"): return []
 var f=g.fx
 if speed>1: press(KEY_X)
 if speed==4: press(KEY_X)
 track.sync()
 check(g.pace==speed and (quiet or is_equal_approx(track.players[0].pitch_scale,float(speed))),tag+" live rate")
 var sequence=["open","release"]
 for j in range(1,move.hits): sequence.append("hit%d"%j)
 sequence.append_array(["last","tail"])
 check(track.clips.size()==sequence.size(),tag+" complete set")
 var shortened=false
 for tick in range(360):
  if not is_same(f,g.fx): break
  if not shortened and skip>=0 and f.hits==skip:
   press(KEY_S)
   shortened=true
   check(track.cancelled and track.players.all(func(p):return not p.playing and not p.stream),tag+" instant silence")
  g.tick_fight(0.02)
 if quiet: sequence=[]
 elif skip==0: sequence=["open"]
 elif skip>0: sequence=sequence.slice(0,2+skip)
 check(records_heard==sequence,tag+" cue order: "+str(records_heard))
 check(g.modules.music.player==generic_cursor,tag+" no layered generic sounds")
 check(not is_same(f,g.fx) and f.hits==move.hits and shortened==(skip>=0),tag+" real contacts and handoff")
 return [snapshot(),g.score.duplicate(true),g.actor.id,g.now,g.focus,f.hits]

func controls():
 current_id=0
 records_heard.clear()
 g.prefs[3]=0
 g.prefs[5]=100
 start_move(0)
 if not check(g.fx and track.handles(g.fx.skill),"controls opener"): return
 var p=track.players[0]
 g.tick_fight(0.1)
 press(KEY_ESCAPE)
 g.sync_music()
 press(KEY_S)
 g.tick_fight(0.8)
 check(p.stream_paused and is_equal_approx(g.fx.time,0.1) and not track.cancelled,"guide holds voice and ignores skip")
 press(KEY_ESCAPE)
 g.prefs[5]=50
 g.sync_music()
 check(not p.stream_paused and is_equal_approx(db_to_linear(p.volume_db),0.245),"resume at half SFX level")
 g.pause_left=0.5
 g.sync_music()
 check(p.stream_paused,"hold on phase messages")
 g.pause_left=0
 s.music=false
 g.sync_music()
 check(not p.playing and p.stream==null,"hard mute stops voice")
 g.tick_fight(1.0)
 s.music=true
 g.sync_music()
 check(records_heard==["open"] and not p.playing,"no replay of muted handoff")
 g.tick_fight(0.28)
 check(records_heard==["open","hit1"],"unmute at next real contact")
 g.screen="field"
 g.sync_music()
 check(track.duo==-1 and track.clips.is_empty() and track.players.all(func(v):return v.stream==null),"no sound after leaving")
 g.prefs[5]=100
 arrange(0)
 var before=g.modules.music.player
 press(KEY_SPACE)
 if check(g.fx and not track.handles(g.fx.skill),"normal attack bypass"):
  g.tick_fight(0.41)
  check(g.modules.music.player!=before,"normal attack retains generic sound")

func run():
 g.set_process(false)
 g.prepare()
 q=g.modules.clash
 s.music=true
 configure()
 track.cue_played.connect(heard)
 var count=0
 for id in moves.size():
  var normal=trial(id)
  if normal.is_empty(): continue
  count+=records_heard.size()
  check(trial(id,1,-1,true)==normal,"same result muted "+str(id))
  check(trial(id,1,-1,false,true)==normal,"same result reduced "+str(id))
  for rate in [2,4]: check(trial(id,rate)==normal,"same result at %dx %d"%[rate,id])
  check(trial(id,1,0)==normal,"same result after opening skip "+str(id))
  if moves[id].hits>1: check(trial(id,1,1)==normal,"same result after late skip "+str(id))
 check(count==stem_count,"all stems exercised")
 print(pack," • ",moves.size()," moves / ",count," one-shots")
 controls()
 track.cue_played.disconnect(heard)
