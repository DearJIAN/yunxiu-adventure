extends "res://tests/support/street.gd"

func with_sound():
 AudioServer.set_bus_mute(0,true)
 return true

func run():
 start_street()
 var m=g.modules.music
 check(m.clips.size()==44,"voice bank")
 for clip in m.clips.values():
  var stream=load("res://assets/sfx/"+clip+".wav")
  check(stream.get_length()>0.25 and stream.data.size()>2000,clip)
 for id in m.ELEMENTS+["wood","gravel","sweep","cricket","bamboo"]:
  m.chime(id)
  check(m.sounds[id].get_length()>0.07 and m.fx.any(func(ch):return ch.playing and ch.stream==m.sounds[id]),id)
 for i in [14,16,17]:
  town.enter(i)
  g.sync_music(0.7)
  check(g.song=={14:28,16:29,17:30}[i] and g.audio.playing and g.audio.stream.get_length()>36,"region "+str(i))
  g.sync_music(1)
 s.clock=1340
 g.elapsed+=100
 g.sync_music()
 check(m.ambience_channels[0].stream==m.sounds.cricket,"night")
 s.clock=1210
 g.elapsed+=30
 m.ambience_channels[0].stop()
 g.sync_music()
 check(river.wet and not m.ambience_channels[0].playing,"storm suppresses crickets")
 g.open_mode("music")
 g.play_song(31)
 g.sync_music()
 check(g.song==31 and g.audio.playing and m.tail.playing,"preview and fade")
 await shot("37_music")
 press(KEY_RIGHT)
 g.sync_music()
 check(g.song==0,"wrap")
 g.resume_field()
 g.modules.echoes.dispute(0)
 g.sync_music()
 check(m.voice.playing and m.spoken.begins_with("借我"),"line starts")
 g.prefs[7]=0
 g.sync_music()
 check(not m.voice.playing,"voice toggle")
 g.prefs[7]=1
 g.sync_music()
 press(KEY_X)
 g.sync_music()
 check(not m.voice.playing,"skip")
 press(KEY_1)
 g.resume_field()
 g.modules.echoes.after_battle()
 g.modules.drama.index=1
 g.sync_music()
 check(m.voice.playing and m.voice.stream.resource_path.ends_with("whistle37.mp3"),"two short one long")
 g.resume_field()
 s.step=3
 s.phase=7
 g.begin(5,3,3,"plot",d.scenes9[3].foe)
 g.sync_music()
 check(g.song==31 and g.audio.playing,"boss theme")
 g.sound()
 g.sync_music()
 check(g.audio.stream_paused and not m.tail.playing,"silence")
 m.shutdown()
 await create_timer(0.18).timeout
