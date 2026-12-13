extends "res://tests/support/street.gd"
## 这一组实际启动解码与播放，只将本测试进程的总线静音，保留系统声音设置。
func with_sound():
 AudioServer.set_bus_mute(0,true)
 return true

func run():
 var music=g.modules.music
 var channels=music.ambience_channels
 start_street()
 g.sync_music()
 check(g.song==7 and g.audio.playing and music.wind.playing and music.rain.playing,"street music and loops")
 for name in ["call0","call1","call2","oar29","tile29","bell29","clap29"]:
  var stream=music.sounds.get(name)
  check(stream is AudioStreamWAV and stream.get_length()>0.2 and stream.data.size()>6000,"playable local sound "+name)
 for i in range(3):
  s.clock=[390,720,1050][i]
  town.enter([0,9,0][i])
  g.sync_music()
  land.set_pos(town.sites.food.at)
  g.elapsed+=3
  g.sync_music()
  check(channels[2].playing and channels[2].stream==music.sounds["call%d"%i],"vendor "+str(i))
  channels[2].stop()
  g.elapsed+=10
  g.sync_music()
  check(not channels[2].playing,"one call per period")
 land.wait_until(land.next_rain())
 g.elapsed+=2
 g.sync_music()
 check(river.wet and channels[1].playing and channels[1].stream==music.sounds.tile29,"rain on tiles")
 q.bell=4
 q.pledge=2
 x.story.day=0
 s.clock=720
 town.enter(9,Vector2(966,718))
 g.sync_music()
 g.elapsed+=4
 g.sync_music()
 check(channels[0].playing and channels[0].stream==music.sounds.oar29,"oar from landing")
 check(channels[1].playing and channels[1].stream==music.sounds.bell29,"hanging bell")
 g.sync_music()
 check(channels[1].playing,"dry weather keeps bell ringing")
 g.open_mode("village","map")
 g.sync_music()
 check(channels.all(func(node):return not node.playing),"stop location sounds behind map")
 town.enter(1)
 g.sync_music()
 g.elapsed+=3
 g.sync_music()
 check(channels[0].playing and channels[0].stream==music.sounds.clap29,"storyteller at noon")
 g.modules.trail30.go(16)
 g.sync_music()
 var far=music.falls.volume_db
 land.set_pos(Vector2(790,290))
 g.sync_music()
 check(music.falls.playing and music.falls.volume_db>far,"waterfall distance")
 town.enter(1)
 g.sync_music()
 check(not music.falls.playing,"water stays in cave")
 music.chime("bell29")
 check(music.fx.any(func(node):return node.playing),"effect sounds")
 g.sound()
 g.sync_music()
 check(g.audio.stream_paused and music.fx.all(func(node):return not node.playing),"music switch")
 check(channels.all(func(node):return not node.playing),"ambience muted")
 music.shutdown()
 check(g.audio.stream==null and music.wind.stream==null and music.rain.stream==null,"release audio")
 await create_timer(0.18).timeout
