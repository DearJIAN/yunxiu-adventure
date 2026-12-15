extends RefCounted
## One-shot foley on the action clock. No wall timers or speculative hits.
## The opener, handoff, real contacts and decay are separate stereo recordings.
signal cue_played(duo:int, cue:String, ordinal:int, pitch:float, gain:float)
const RELEASE=1.08
const TAIL_DELAY=0.27
const LEVEL={"open":0.49,"release":0.44,"hit":0.48,"last":0.58,"tail":0.38}
var g
var players:Array[AudioStreamPlayer]=[]
var voices=[]
var cursor=0
var duo=-1
var clips={}
var released=false
var finished=false
var cancelled=false

func _init(game):
 g=game
 for i in range(6):
  players.append(g.modules.music.layer())
  voices.append({})

func identify(skill:Dictionary) -> int:
 return skill.get("duo",-1)

func folder(id:int) -> String:
 return "res://assets/sfx/combo/%d/"%id

func accent(ordinal:int) -> float:
 # 万剑归宗: 3 + 3 + 2, the eighth contact is the separate final accent.
 return [1.04,0.78,0.93,1.08,0.80,0.96,1.035][ordinal-1] if duo==1 and ordinal in range(1,8) else 1.0

func stop():
 for channel in players:
  if is_instance_valid(channel) and channel.stream:
   channel.stop()
   channel.stream=null
   channel.stream_paused=false

func reset():
 stop()
 duo=-1
 clips.clear()
 released=false
 finished=false
 cancelled=false
 cursor=0

func cancel():
 if duo<0: return
 cancelled=true
 stop()

func begin(skill:Dictionary):
 reset()
 if g.actor.foe: return
 duo=identify(skill)
 if duo<0: return
 var stems=["open","release","last","tail"]
 for ordinal in range(1,skill.hits): stems.append("hit%d"%ordinal)
 # A partial pack falls back as a unit, never layering a generic hit on top.
 for stem in stems:
  var path=folder(duo)+stem+".ogg"
  var stream=load(path) as AudioStreamOggVorbis if ResourceLoader.exists(path,"AudioStreamOggVorbis") else null
  if not stream or stream.loop or stream.get_length()<=0:
   clips.clear()
   return
  clips[stem]=stream
 play("open")

func handles(skill:Dictionary) -> bool:
 return duo>=0 and identify(skill)==duo and (cancelled or not clips.is_empty())

func advance(f):
 if cancelled or clips.is_empty() or not handles(f.skill): return
 if not released and f.time>=RELEASE:
  released=true
  if f.time<f.hit: play("release")
 if not finished and f.hits==f.skill.hits and f.time>=f.hit+(f.hits-1)*0.16+TAIL_DELAY:
  finished=true
  play("tail",f.hits)

func contact(f):
 if cancelled: return
 var last=f.hits==f.skill.hits
 # If a stalled frame resolves several overdue contacts, play only the latest.
 if not last and f.time>=f.hit+f.hits*0.16: return
 play("last" if last else "hit",f.hits)

func enabled() -> bool:
 return g.audio_output and g.s.music and g.prefs[5]>0 and g.screen=="fight"

func mix(channel,voice):
 var pace=g.pace
 # Fit the whole phrase to the film, but keep the impacts weighty even at 4x.
 var pitch=1.0 if pace==1 else 1.08 if pace==2 else 1.16
 if voice.cue=="open": pitch=pace
 elif voice.cue=="release": pitch=sqrt(pace)
 var trim=1.0 if pace==1 else 0.88 if pace==2 else 0.74
 var gain=LEVEL[voice.cue]*trim*voice.accent*g.prefs[5]/100.0
 channel.pitch_scale=pitch
 channel.volume_db=linear_to_db(gain)
 channel.stream_paused=g.modules.arena.paused or g.pause_left>0
 return gain

func play(cue:String,ordinal:int=0):
 if not enabled(): return
 var channel=players[cursor]
 var voice={"cue":cue,"accent":accent(ordinal) if cue=="hit" else 1.0}
 voices[cursor]=voice
 cursor=(cursor+1)%players.size()
 channel.stream=clips["hit%d"%ordinal if cue=="hit" else cue]
 var gain=mix(channel,voice)
 channel.play()
 cue_played.emit(duo,cue,ordinal,channel.pitch_scale,gain)

func sync():
 if duo<0: return
 if g.screen!="fight": return reset()
 if cancelled or clips.is_empty(): return
 if not enabled(): return stop()
 for i in range(players.size()):
  var channel=players[i]
  if channel.playing or channel.stream_paused: mix(channel,voices[i])
