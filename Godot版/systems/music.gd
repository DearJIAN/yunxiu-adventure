extends "res://systems/page.gd"
## 28 legacy cues and four chapter themes. Short chimes, footfalls, water
## and wind are synthesized separately, with independent volume settings.
const LEAD=["竹笛","琵琶","二胡","竹笛","古筝","二胡","二胡","琵琶","琵琶","二胡","竹笛","古筝","二胡","琵琶","二胡","琵琶","古筝","竹笛","二胡","竹笛","古筝","二胡","古筝","琵琶","二胡","竹笛","古筝","琵琶","竹笛","弦乐","拨弦","鼓笛"]
const RATE=22050
var fx=[]
var combo
var solo
var sounds={}
var wind
var rain
var falls
var ambience_channels=[]
var last_call=-1
var last_place=-2
var next_street=0.0
var next_tile=0.0
var player=0
var last_chime=-2.0
var next_bird=6.0
var start=0
var dragging=-1
var custom=-1
var beats=0.0
var generator=RandomNumberGenerator.new()
var volume=0.0
var tail
var old_level=0.0
var voice
var clips={}
var spoken=""
var next_night=0.0
const ELEMENTS=["thunder","gust","water","ember","stone"]

func sync_line(enabled):
 var play=g.modules.drama
 var text_line=""
 if enabled and g.prefs[7] and g.prefs[5] and g.screen=="dialogue" and not play.complete and play.index<play.lines.size():
  text_line=play.lines[play.index][1]
 if text_line!=spoken:
  spoken=text_line
  voice.stop()
  if spoken=="……嘘，嘘——咻。":
   voice.stream=load("res://assets/sfx/whistle37.mp3")
   voice.play()
  elif clips.has(spoken):
   voice.stream=load("res://assets/sfx/"+clips[spoken]+".wav")
   voice.play()
 voice.volume_db=linear_to_db(maxf(0.00001,g.prefs[5]*(0.0026 if spoken=="……嘘，嘘——咻。" else 0.009)))

func toggle_voice():
 g.modules.records.set_pref(7,1-g.prefs[7])

func foot(pitch):
 if g.modules.travel.active(): return chime({"road":"gravel","ferry":"wood"}.get(x.travel.place,"step"),pitch)
 var room=x.story.room
 chime("wood" if room in [1,2,3,5,6,7,8,10,11,12,13] else "gravel" if room<0 or room in [14,15,16] else "step",pitch)

func opening(q):
 combo.begin(q)
 solo.begin(q)
 if q.get("ult",false) and not combo.handles(q) and not solo.handles(q): chime("magic",1.4)

func rush(f):
 combo.advance(f)
 solo.advance(f)
 if f.rush or f.time<f.hit-0.2: return
 f.rush=true
 if combo.handles(f.skill) or solo.handles(f.skill): return
 var element=f.skill.el
 if element<0: chime("strike")
 else: chime(["clap29","turn","tile29","magic","bell29"][element%5],1.0+0.06*element)

func contact(f):
 if combo.handles(f.skill): combo.contact(f)
 elif solo.handles(f.skill): solo.contact(f)
 else: impact(f.skill,f.hits)

func impact(q,hits):
 if q.name=="普攻": chime("sweep",0.9+0.05*hits)
 elif q.el in range(5) and not q.get("guard",false): chime(ELEMENTS[q.el],0.94+0.04*hits)
 else: chime("strike" if q.power else "confirm",0.88+hits*0.05)


func sample(tone):
 var noise=tone in ["wind","rain","falls30"]
 var spec={"choose":[739.99,0.15,0.24],"confirm":[987.77,0.44,0.25],"turn":[493.88,0.24,0.24],"strike":[153,0.21,0.45],"magic":[622.25,0.67,0.26],"step":[85,0.075,0.26],"wind":[0,2.4,0.26],"rain":[0,2.1,0.17],"bird":[1980,0.52,0.09],"win":[783.99,1.1,0.28],
 "falls30":[0,3.6,0.33],"clap29":[473,0.31,0.61],"oar29":[128,1.84,0.68],"tile29":[1740,0.32,0.3],"bell29":[828,2.15,0.32]}[tone]
 var count=int(spec[1]*RATE)
 var bytes=PackedByteArray()
 bytes.resize(count*2)
 var low=0.0
 var slow=0.0
 for i in range(count):
  var t=float(i)/RATE
  var f=float(i)/count
  var m=TAU*spec[0]*t
  var a=generator.randf_range(-1.0,1.0)
  low=lerpf(low,a,0.28)
  slow=lerpf(slow,low,0.042)
  var v=0.0
  match tone:
   "falls30": v=(1.6*slow+0.52*low+0.18*a)*(0.85+0.12*sin(4*TAU*f)+0.03*sin(19*TAU*f))*min(1,800*min(f,1-f))
   "wind": v=(slow+0.05*low)*min(1,350*min(f,1-f))
   "rain": v=(low*0.48+a*0.21)*min(1,350*min(f,1-f))
   "bell29": v=sin(m)*0.46+sin(m*1.003)*0.24+sin(m*2.17)*0.19+sin(m*3.08)*0.1
   "clap29": v=(low+sin(m)*0.45+sin(m*1.47)*0.36)*exp(-f*5)
   "tile29": v=(a*0.6+sin(m*(1+0.6*f))*0.39+sin(m*0.25)*0.35)*exp(-f*10)
   "oar29":
    var lift=sin(m*(1.0+0.21*f)+0.35*sin(f*55))*0.13*exp(-f*6)
    var wash=(slow*2.4+low*0.58+a*0.095)*sin(f*PI)*sin(f*PI)
    v=(wash+lift)*minf(1,t*32)*minf(1,(1.0-f)*15)
   "step": v=low+slow+sin(m)*0.12
   "strike": v=slow+low+sin(m*(1-0.42*f))*0.46
   "bird": v=sin(m+sin(t*19)*42)*sin(f*PI*2)*sin(f*PI*2)
   "magic": v=sin(m)*0.44+sin(m*1.498)*0.25+sin(m*2.007)*0.17+low*0.18
   "win": v=0.4*sin(m)+0.26*sin(m*1.25)+0.2*sin(m*1.5)+0.11*sin(m*2)
   _: v=sin(m)*0.64+sin(m*2.006)*0.23+sin(m*3.9)*0.05
  if not noise and tone!="oar29": v*=min(1.0,t*224)*exp(-f*4.5)*minf(1.0,(1-f)*22)
  bytes.encode_s16(2*i,clampi(roundi(32760*v*spec[2]),-32766,32766))
 var stream=AudioStreamWAV.new()
 stream.format=AudioStreamWAV.FORMAT_16_BITS
 stream.mix_rate=RATE
 stream.data=bytes
 if noise:
  stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
  stream.loop_end=count
 return stream

func layer(stream=null):
 var node=AudioStreamPlayer.new()
 g.add_child(node)
 node.volume_db=-80
 if stream:
  node.stream=stream
  if g.audio_output: node.play()
 return node

func setup():
 generator.seed=2812
 d.titles12.append_array(["风过青篁","石罅流星","隔水开锣","逆流千节"])
 d.labels12.append_array(["听风竹径","流萤水洞","回澜水台","逆生竹王"])
 clips=g.read_data("res://data/voice37.json")
 tail=layer()
 voice=layer()
 combo=preload("res://systems/combo_sound.gd").new(g)
 solo=preload("res://systems/solo_sound.gd").new(g)
 for tone in ELEMENTS+["wood","gravel","sweep","cricket","bamboo"]:
  sounds[tone]=load("res://assets/sfx/"+tone+"37.mp3")
 for name in ["choose","confirm","turn","strike","magic","step","wind","rain","bird","win","bell29","clap29","oar29","tile29"]: sounds[name]=sample(name)
 for j in range(3):
  sounds["call%d"%j]=load("res://assets/sfx/call%d.wav"%j)
  ambience_channels.append(layer())
 for j in range(6): fx.append(layer())
 wind=layer(sounds.wind)
 rain=layer(sounds.rain)
 sounds.falls30=sample("falls30")
 falls=layer()
 g.audio.volume_db=-80

func shutdown():
 if combo: combo.reset()
 if solo: solo.reset()
 for channel in fx+ambience_channels+[wind,rain,falls,g.audio,tail,voice]:
  if is_instance_valid(channel):
   channel.stop()
   channel.stream=null

func chime(tone="choose",pitch=1.0):
 if not g.audio_output or not s.music or not g.prefs[5] or not fx: return
 if tone=="choose":
  if elapsed-last_chime<0.09: return
  last_chime=elapsed
 var channel=fx[player]
 channel.stream=sounds[tone]
 channel.volume_db=linear_to_db(g.prefs[5]*0.0055)
 channel.pitch_scale=pitch
 channel.play()
 player=(player+1)%fx.size()

func scene_track():
 if g.modules.echoes.active and g.modules.echoes.scene.begins_with("听竹涧"): return 0
 if g.screen=="title": return 12
 if g.screen=="mode" and g.current=="music" and g.chosen_song>=0: return g.chosen_song
 if g.modules.travel.active() and (g.screen=="field" or g.screen=="mode" and g.current in ["travel","gate_shop"]):
  return {"road":1,"ferry":19,"egret":18}.get(x.travel.place,7)
 if x.story.room in [14,16,17] and (g.screen=="field" or (g.screen=="mode" and g.current=="neighbors")): return {14:28,16:29,17:30}[x.story.room]
 if g.screen=="mode":
  var owner=g.modules[g.current]
  if owner.has_method("track_id"): return owner.track_id()
  if g.current=="chapters" and s.step==35: return 12
  if g.current=="hub" and owner.get("atlas"): return 12
  var songs={"house":11,"forge":11,"shop":7,"sail":19,"fish":18,"case":22,"spire":25,"feast":26,"album":16,"manuals":25,"theatre":20,"frost":10,"tides":13}
  if songs.has(g.current): return songs[g.current]
 if g.screen=="fight":
  if g.modules.strokes.bamboo(): return 31
  if g.battle.has("song"): return g.battle.song
  if custom>=0: return custom
  return 9 if g.mobs and g.mobs[0].type==7 else 8
 return 7 if x.story.room>=0 else s.area

func sync(dt):
 combo.sync()
 solo.sync()
 var n=clampi(scene_track(),0,31)
 if g.song!=n:
  tail.stop()
  if g.audio_output and s.music and g.audio.playing and volume>0.01:
   tail.stream=g.audio.stream
   old_level=volume
   tail.volume_db=g.audio.volume_db
   tail.play(g.audio.get_playback_position())
  g.song=n
  g.audio.stream=load("res://music/%02d.mp3"%n)
  if g.audio_output: g.audio.play()
  volume=0
 var is_on=s.music and g.audio_output
 g.audio.stream_paused=not is_on
 sync_line(is_on)
 if tail.playing:
  old_level=move_toward(old_level,0.0,dt*0.44)
  if not is_on or old_level<0.001 or not g.prefs[4]: tail.stop()
  else: tail.volume_db=linear_to_db(old_level)
 var story=g.modules.echoes
 var level=0.36
 if story.active:
  level=0.11
  if story.scene.begins_with("听竹涧"): level=0.0 if elapsed-story.began<1.1 else 0.26
 if voice.playing: level=minf(level,0.095)
 volume=move_toward(volume,level*g.prefs[4]/100.0,dt*0.74)
 g.audio.volume_db=linear_to_db(maxf(0.00001,volume))
 var outdoors=g.screen=="field" and (g.modules.travel.active() or x.story.room<0 or x.story.room in [14,17] or g.modules.river.outdoors)
 var ambience=(1.0 if outdoors else 0.08)*g.prefs[6]/100.0 if is_on else 0.0
 wind.volume_db=linear_to_db(maxf(0.00001,ambience*(0.68+0.23*sin(elapsed*0.6))))
 var wet=g.modules.river.wet and (g.modules.travel.active() or x.story.room!=16)
 rain.volume_db=linear_to_db(maxf(0.00001,ambience*(0.73 if wet else 0.0)))
 street_sound(is_on,wet)
 if outdoors and is_on and g.prefs[6] and not wet and elapsed>next_night and (g.modules.drama.night() or x.story.room==14):
  next_night=elapsed+generator.randf_range(5,11)
  atmosphere(0,"bamboo" if x.story.room==14 else "cricket",0.16,0.93)
 if outdoors and elapsed>next_bird:
  next_bird=elapsed+generator.randf_range(8,22)
  if is_on and not wet and s.clock>=320 and s.clock<1100 and g.prefs[6]: atmosphere(0,"bird",0.4,generator.randf_range(0.72,1.21))
 if not is_on:
  for node in fx:
   if node.playing: node.stop()

func atmosphere(index,id,gain,pitch=1.0):
 var channel=ambience_channels[index]
 channel.stream=sounds[id]
 channel.pitch_scale=pitch
 channel.volume_db=linear_to_db(maxf(0.00001,gain*g.prefs[6]/100.0))
 channel.play()

func street_sound(is_on,wet):
 var room={"ferry":-3,"egret":-4}.get(x.travel.place,-1) if g.modules.travel.active() else x.story.room
 var active=is_on and g.prefs[6]>0 and g.screen=="field"
 if last_place!=room or not active:
  for channel in ambience_channels:
   if channel.playing: channel.stop()
  last_place=room
  next_street=elapsed+2.5
 if g.screen=="dialogue" and s.phase==0 and not s.flags.get("intro",false) and is_on and g.prefs[6]:
  if not falls.playing:
   falls.stream=sounds.falls30
   falls.play()
  falls.volume_db=linear_to_db(g.prefs[6]*0.004)
 elif active and room in [14,16]:
  var near_water=Vector2(180,490) if room==14 else Vector2(790,290)
  if not falls.playing:
   falls.stream=sounds.falls30
   falls.play()
  var distance=g.modules.land.pos().distance_to(near_water)
  falls.volume_db=linear_to_db(g.prefs[6]*0.007*clampf(1.0-distance/980,0.12,1))
 elif falls.playing: falls.stop()
 if not active: return
 if g.modules.travel.active():
  if x.travel.place in ["ferry","egret"] and elapsed>=next_street:
   next_street=elapsed+generator.randf_range(5.2,10.7)
   atmosphere(0,"oar29",0.32 if x.travel.place=="ferry" else 0.18,generator.randf_range(0.85,1.03))
  return
 if room<0: return
 var river=g.modules.river
 var land=g.modules.land
 if room>=14:
  if elapsed>=next_street:
   next_street=elapsed+3.1
   if room==16: atmosphere(0,"tile29",0.17,0.54)
   elif room==14: atmosphere(0,"bird",0.43,1.15)
   elif wet: atmosphere(1,"tile29",0.47)
  return
 var roof=ambience_channels[1]
 if wet and elapsed>next_tile and not (roof.playing and roof.stream==sounds.bell29):
  next_tile=elapsed+generator.randf_range(0.36,1.43)
  atmosphere(1,"tile29",0.38 if river.outdoors else 0.19,generator.randf_range(0.7,1.16))
 if not wet and roof.playing and roof.stream==sounds.tile29: roof.stop()
 if elapsed<next_street: return
 next_street=elapsed+generator.randf_range(4.1,8.7)
 if river.outdoors:
  var stall=g.modules.town.sites.get("food")
  var mark=river.day*4+river.period
  if stall!=null and river.period<3 and mark!=last_call and land.pos().distance_to(stall.at)<490:
   last_call=mark
   atmosphere(2,"call%d"%river.period,0.29)
  if room==river.QUAY or absf(land.pos().y-595)<195:
   var oar=0.77 if room==river.QUAY else 0.32
   atmosphere(0,"oar29",oar,generator.randf_range(0.79,1.04))
  if room==river.QUAY and s.quay.bell==4 and land.pos().y>600:
   atmosphere(1,"bell29",0.3,0.93)
 elif room==13 and s.quay.bell==5:
  atmosphere(0,"bell29",0.43,0.81)
 elif room==1 and river.period==1:
  atmosphere(0,"clap29",0.28,0.94)

func enter(arg):
 g.chosen_song=g.song if arg==null else int(arg)
 start=(g.chosen_song/12)*12
 dragging=-1

func back():
 g.chosen_song=-1
 dragging=-1
 super.back()

func key(k):
 match k:
  KEY_I,KEY_ESCAPE: back()
  KEY_SPACE: g.sound()
  KEY_PAGEUP: turn(-1)
  KEY_PAGEDOWN: turn(1)
  KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN:
   var delta={KEY_LEFT:-1,KEY_RIGHT:1,KEY_UP:-2,KEY_DOWN:2}[k]
   g.play_song(cycle(g.chosen_song+delta,32))
   start=g.chosen_song/12*12

func turn(n):
 start=clampi(start+n*12,0,24)

func click(at,b,pressed):
 if not pressed:
  if b==1 and dragging>=0:
   g.modules.records.set_pref(4+dragging,g.prefs[4+dragging])
   dragging=-1
  return
 if b in [4,5]: return turn(2*b-9)
 if b!=1 or absf(at.y-548)>18: return
 for j in range(3):
  if absf(at.x-318-j*310)<=115:
   dragging=j
   motion(at)

func motion(at):
 if dragging>=0: g.prefs[4+dragging]=clampi(roundi((at.x-215-310*dragging)/2.06),0,100)

func time_fmt(t):
 return "%02d:%02d"%[int(t)/60,int(t)%60]

func draw():
 shell("栖 云 曲 集",980,627)
 var i=g.chosen_song
 var col=Color("17293c")
 g.draw_rect(Rect2(156,53,968,613),Color(col,0.66))
 center("—   栖 云 曲 集   —",150,94.5,980,27,GOLD)
 g.draw_rect(Rect2(178,130,924,1),Color("d2b77480"))
 cover("lake",Rect2(175,147,371,357))
 g.modules.cloud.gradient("discShadow",Rect2(175,147,371,357),[Color("00182222"),Color("001524fd")],1)
 var pt=Vector2(360,265)
 g.draw_set_transform(pt,0 if not s.music or g.prefs[3] else elapsed*TAU/26)
 var bridge=g.picture("bridge")
 var points=PackedVector2Array()
 var uv=PackedVector2Array()
 var aspect=Vector2(float(bridge.get_height())/bridge.get_width(),1)
 for n in range(80):
  var v=Vector2.from_angle(n*TAU/80)
  points.append(v*91)
  uv.append(v*aspect*0.5+Vector2.ONE*0.5)
 g.draw_polygon(points,PackedColorArray([Color.WHITE]),uv,bridge)
 g.draw_arc(Vector2.ZERO,62,0,TAU,128,Color("0f2c35bc"),59,true)
 g.draw_arc(Vector2.ZERO,33,0,TAU,128,Color("f8da97"),1.3,true)
 g.draw_arc(Vector2.ZERO,91,0,TAU,128,Color("fde9ae"),1.3,true)
 for j in range(12): g.draw_arc(Vector2.ZERO,38+j*4,0,TAU,120,Color("defbff31"),0.8,true)
 g.draw_circle(Vector2.ZERO,8,GOLD,true,-1,true)
 g.draw_circle(Vector2.ZERO,5,INK,true,-1,true)
 center("樂",-28,-52,56,20,GOLD)
 g.draw_set_transform(Vector2.ZERO)
 center(d.titles12[i],184,382,352,24,GOLD)
 var song_time=g.audio.get_playback_position()
 var length=g.audio.stream.get_length()
 meter(218,396,284,4,song_time,length,WHITE)
 center(time_fmt(song_time)+" / "+time_fmt(length) if s.music else "点击曲目试听",177,427,367,15,WHITE)
 choice("静音" if s.music else "开启声音",299,448,121,g.sound,false,36)
 for k in range(start,min(32,start+12)):
  var r=Rect2(567+k%2*268,148+(k-start)/2*57,261,50)
  var active=k==i
  var tint=Color("2a4252") if not r.has_point(mouse) else Color("375566")
  if active: g.modules.cloud.gradient("music-active",r,[Color("fff7d8"),Color("d6ac69")])
  else: g.draw_rect(r,tint)
  var fg=INK if active else WHITE
  label("%02d"%(k+1),r.position.x+18,r.position.y+31,19,fg)
  label(d.titles12[k],r.position.x+52,r.position.y+22,17,fg)
  label(d.labels12[k]+" · "+LEAD[k],r.position.x+52,r.position.y+41,13,fg)
  g.hit(r,g.play_song.bind(k))
 choice("‹",915,73,37,turn.bind(-1),false,31,19,start>0)
 center("%d / 3"%(1+start/12),955,94,62,15,WHITE)
 choice("›",1020,73,37,turn.bind(1),false,31,19,start<24)
 for j in range(3):
  var left=215+j*310
  var pct=g.prefs[j+4]
  label(["乐曲","音效","环境"][j],left-43,553,16,GOLD)
  meter(left,544,206,7,pct,100,Color("f7ce83"))
  g.draw_circle(Vector2(left+pct*2.06,547),7,Color("ebc079"),true,-1,true)
  label(pct,left+220,553,16,WHITE)
 center("程序配乐与中文合成试音　·　离开曲集后回到场景音乐",225,592,650,15,WHITE)
 choice("对白语音 · 开" if g.prefs[7] else "对白语音 · 关",877,567,166,toggle_voice,false,36,16)
 choice("返回游戏",579,614,123,back)
