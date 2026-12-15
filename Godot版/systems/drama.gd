extends "res://systems/page.gd"

const PAST=[
 ["这回轮到我来数。数到十，你得把那孩子的手抓牢。","这回别光顾着追影子。那孩子一直等你回头。"],
 ["名册给你之前，我想先看一眼书脊。","这回名册我替你收，免得它又受潮。"],
 ["你的记忆我留得很好。这次，让我也送你一段。","上一盏灯已经熄了。这一盏，为你点。"],
 ["你上回把这封信念给全镇听。这次，大声些，有人在檐下等。","这一次，把窗打开念吧。外面有人想听。"],
 ["我记得那晚桥上站满了人。","独自上桥的滋味，你已经尝过了。"],
 ["有人正在回来的路上。","有些告别是为了再见。"],
 ["你又回来了。灯上的油，我刚添过。","你又回来了。柳树比去年高了一头。","你又回来了。家家的窗子都还亮着。","你又回来了。面还在锅里。"]
]
var who=2
var lines=[]
var index=0
var options=[]
var chosen=0
var complete=false
var playing=false
var stamp=0.0
var after=Callable()
var other=""
var gift=[]
var portraits={}
var action=0
var pattern=[]
var title_epoch=0.0
var a: Dictionary:
 get: return x.story
var town:
 get: return g.modules.town

func page_from_title(n):
 g.return_book="title"
 g.open_page(n)

func title():
 pic("dawn",0,0,1280,720)
 var cloud=g.modules.cloud
 cloud.gradient("dawn-left",VIEW,[Color("0212199f"),Color("061b2449"),Color("03141e00")],0,[0,0.27,0.57])
 cloud.gradient("dawn-foot",Rect2(0,501,1280,219),[Color("03141e00"),Color("031720a6")],1)
 if not g.prefs[3]:
  for i in range(26):
   var pos=Vector2(12.8*(i*73%100)+sin(i+elapsed*0.43)*24,fposmod(7.2*(i*47%100)-elapsed*11,720))
   var r=1+0.6*sin(elapsed+i)
   g.draw_circle(pos,r,Color("ffefb891"))
   g.draw_circle(pos,r*3,Color("ffffce15"))
 var arrive=clamp((elapsed-title_epoch)/0.66,0.0,1.0) if not g.prefs[3] else 1.0
 var dy=pow(1.0-arrive,3)*26
 var seen=s.flags.get("intro",false) or s.phase>0 or a.history.size()>0
 pic("logo15",60,60+dy,486,314,Color(1,1,1,arrive))
 center("云 桥 旧 梦",62,373+dy,480,22,Color("ffe8ad"))
 for dir in [-1,1]:
  var start=Vector2(302+dir*91,365+dy)
  g.draw_line(start,start+Vector2(dir*84,0),Color("eed79899"))
  g.draw_set_transform(start,PI/4)
  g.draw_rect(Rect2(-4,-4,8,8),Color("ffe8ad"))
  g.draw_set_transform(Vector2.ZERO)
 var subtitle="一人一伞　·　山川入梦"
 if seen: subtitle=s.nameplate+(" · " if s.nameplate else "")+d.people[s.lead]+"　Lv. %d　／　%s　·　第 %d 周目"%[s.level,cloud.location(s),x.tides.cycle]
 center(subtitle,36,425+dy,535,15,Color("ebfff8"))
 primary("继续旅程" if seen else "启程入谷",126,452+dy,354,g.start_trip,54,22)
 label("◇",149,486+dy,18,Color("735024"))
 label("›",452,487+dy,23,Color("735024"))
 choice("初入江湖　·　实景教学",126,524+dy,354,open.bind("guide"),false,45,18)
 for j in range(3):
  var box=Rect2(174+86*j,582+dy,80,38)
  center(["存档","手册","曲集"][j],box.position.x,box.position.y+24,80,17,Color("ebfff8") if box.has_point(mouse) else Color("ffe8ad"))
  g.hit(box,[page_from_title.bind(6),open.bind("manual"),open.bind("music")][j])
  if j<2: label("◇",252+j*86,606+dy,13,Color("ffe8ad"))
 choice("♫　音律已开" if s.music else "♪　开启音律",1134,22,111,toggle_music,false,36,14)
 label("云 岫 寻 踪　 /　二 十 九 卷　 云 桥 灯 火",35,698,12,Color("ebfff8"))

func toggle_music():
 s.music=not s.music
 if s.flags.get("intro",false): save()

func start():
 g.resume_field()
 g.modules.land.clear_view()
 if g.laboratory or g.practicing: return
 if a.recover: return rescue()
 if not s.flags.get("intro",false) and s.phase==0 and not a.history:
  # Capture the new valley after the title has disappeared.
  g.intro=true
  await RenderingServer.frame_post_draw
  g.intro=false
  if g.screen!="field": return
  chat(2,[[0,"……又是那个梦。桥断在水雾里，总有人唤我别回头。",true,1],[0,"一夜没回，沈婆婆怕是又在门口等了。得赶紧回云桥镇的临水客栈。"],[1,"谷口新长了不少月露草，岩边也有青晶矿。若想先逛逛，按 C 随时回镇便是。"]],welcome,["回临水客栈（开启序章）","先在听泉谷游历"])

func welcome(i):
 s.flags.intro=true
 if i==0: guide()
 else: say("按 C 进云桥镇 · 按 N 查看行记")

func chat(person,content,fn=Callable(),answers=[]):
 g.modules.echoes.scene=""
 if g.screen=="field" and not g.intro: g.cache_scene()
 g.modules.land.stop()
 g.screen="dialogue"
 g.timer=0
 who=person
 lines=content
 index=0
 after=fn
 options=answers
 chosen=0
 complete=false
 playing=false
 stamp=0.0

func cps():
 return [14,24,46,1000000][g.prefs[0]]

func tick(dt):
 if complete: return
 stamp+=dt
 if playing and not g.modules.music.voice.playing and stamp>1.6+lines[index][1].length()/float(cps()): forward()

func forward(skip=false):
 if complete: return
 var duration=lines[index][1].length()/float(cps())
 if stamp<duration and not skip:
  stamp=duration
  return
 if not skip and index<lines.size()-1:
  index+=1
  stamp=0
  return
 index=lines.size()-1
 complete=true
 if not options: answer(0)

func answer(i):
 if not complete or g.screen!="dialogue": return
 var history=a.history
 for l in lines: history.append(g.CAST[who if l[0] else 0]+"　"+l[1])
 if options: history.append("抉择　"+options[i])
 a.history=history.slice(-140)
 complete=false
 var fn=after
 after=Callable()
 g.resume_field()
 if fn.is_valid(): fn.call(i)
 if g.screen!="fight": save()

func dialogue_key(k):
 if complete:
  if k in [KEY_LEFT,KEY_UP,KEY_RIGHT,KEY_DOWN]: chosen=cycle(chosen+(1 if k in [KEY_RIGHT,KEY_DOWN] else -1),options.size())
  if k in [KEY_ENTER,KEY_SPACE]: answer(chosen)
  if k>=KEY_1 and k<KEY_1+options.size(): answer(k-KEY_1)
 elif k in [KEY_ENTER,KEY_SPACE]: forward()
 elif k==KEY_A: auto_chat()
 elif k in [KEY_ESCAPE,KEY_X]: forward(true)

func auto_chat():
 playing=not playing

func face(person,sad,active,left,mood=-1):
 var size=219
 var key=person*2+int(sad) if mood<0 else 100+person*4+mood
 if not portraits.has(key):
  var tex=g.picture("portraits")
  var length=tex.get_width()/4
  var img=tex.get_image().get_region(Rect2i((key%4)*length,((key/4)%4)*length,length,length))
  if mood>=0:
   var sheet=g.picture("emotion35")
   var cell=sheet.get_size()/Vector2(4,2)
   img=sheet.get_image().get_region(Rect2i(Rect2(Vector2(mood,person)*cell,cell).grow(-3)))
  if person>=8:
   g.modules.cloud.face(person-6,Rect2(-250,-250,210,210))
   img=g.textures["face%d"%(person-6)].get_image()
  img.convert(Image.FORMAT_RGBA8)
  var muted=img.duplicate()
  muted.adjust_bcs(0.8,0.92,0.24)
  portraits[key]=[ImageTexture.create_from_image(img),ImageTexture.create_from_image(muted)]
 var y=158 if active else 164
 var points=PackedVector2Array()
 var uv=PackedVector2Array()
 var corner=Vector2(left+size/2.0,y+size/2.0)
 for j in range(49):
  points.append(corner+Vector2.LEFT.rotated(PI*j/48)*size/2.0)
 points.append(Vector2(left+size,y+size))
 points.append(Vector2(left,y+size))
 for p in points: uv.append((p-Vector2(left,y))/float(size))
 g.draw_colored_polygon(points,Color.WHITE if active else Color("ffffffb8"),uv,portraits[key][int(not active)])
 points.append(points[0])
 g.draw_polyline(points,Color("ffe8ad") if active else Color("bbac8b99"),2,true)
 if active:
  for n in range(1,4): g.draw_arc(corner,size/2+n*2,PI,TAU,48,Color("fffbb433"),2,true)
 center(g.CAST[person],left,y+size+26,size,17,Color("ffe8ad") if active else Color("c5c5b5"))

func dialogue():
 if g.modules.echoes.active: return g.modules.echoes.draw()
 shell("",684,540,"",false)
 var cloud=g.modules.cloud
 var in_grove=s.phase==7 and s.step==3 and s.area==3 and after==scene_end
 if in_grove:
  cover("bamboo36",Rect2(301,92,678,220),Color.WHITE,Vector2(0.5,0.40))
 else:
  crop("bridge",Rect2(0,119,1536,547),Rect2(301,92,678,220),Color("ffffff5c"))
 cloud.gradient("chat8",Rect2(301,92,678,220),[Color("051a2388"),Color("051a23ff")],1)
 center("—　 听 竹 涧　·　逆 生 竹 王　 —" if in_grove else "—　 云 桥　·　人 间 事　 —",300,137,680,25,Color("ffe8ad"))
 var l=lines[index]
 var sad=l.size()>2 and l[2]
 var mood=l[3] if l.size()>3 and l[3] is int else -1
 face(0,not l[0] and sad,not l[0],370,mood if not l[0] else -1)
 face(who,l[0] and sad,bool(l[0]),692,mood if l[0] and who==1 else -1)
 g.draw_rect(Rect2(329,427,622,115),Color("041820dd"))
 g.draw_rect(Rect2(329,427,622,115),Color("806f4e"),false,1)
 label(g.CAST[who if l[0] else 0],348,461,18,Color("ffe8ad"))
 text(l[1] if complete else l[1].left(int(stamp*cps())),348,500,582,20 if g.prefs[2] else 17,Color("ebfff8"))
 if complete:
  var columns=min(2,options.size())
  var w=min(292,588/columns)
  for i in range(options.size()):
   var y=553+35*(i/2) if options.size()>2 else 565
   choice(options[i],640-(w+10)*columns*0.5+(i%2)*(w+10),y,w,answer.bind(i),i==chosen,32 if options.size()>2 else 40,16)
 else:
  g.hit(Rect2(329,427,622,115),forward)
  label("⌄",924,524+2*sin(elapsed*6),17,Color("ebfff8"))
  choice("停止自动" if playing else "自动播放",451,565,120,auto_chat)
  choice("跳过对白",583,565,120,forward.bind(true))
  choice("继续　›",715,565,115,forward,true)

func reward(title,desc,cash,dust,visit=-1):
 s.cash+=cash
 s.dust+=dust
 gift=[title,desc,cash,dust,visit]
 save()
 open("drama","gift")

func enter(arg):
 other=arg
 pattern=[]

func key(k):
 if k in [KEY_ESCAPE,KEY_ENTER,KEY_SPACE] and other=="join": joined()
 elif k in [KEY_ESCAPE,KEY_ENTER,KEY_SPACE] and other=="gift": back()
 elif k==KEY_ESCAPE: back()

func draw():
 if other=="join":
  var h=gift[0]
  shell("同行 · "+d.people[h],744,524)
  g.portrait(h,Rect2(310,192,205,378))
  label(d.people[h]+" 加入队伍",568,267,28,Color("8a5a1e"))
  text(["","竹林深处，笛音初歇。她把你的伞折好，放在身旁。","雪原无声，执剑的人从风里走来。","红衣过桥，掌中一点灯火久久未熄。"][h],569,333,376,19,JADE_INK)
  label("按 T 可调整出战与领队",569,456,17,Color("8a5a1e"))
  choice("一同上路",649,506,168,joined,true)
 elif other=="pattern":
  var q=d.scenes9[s.step]
  shell(q.title,770,446)
  text("　".join(q.lines),303,232,673,20,JADE_INK)
  for i in range(5): choice(d.disciplines[i],356+i*116,332,103,seal.bind(i))
  var result=[]
  for i in range(q.puzzle.size()): result.append(d.disciplines[pattern[i]] if i<pattern.size() else "◇")
  center("　".join(result),340,415,600,24,Color("8a5a1e"))
  choice("重置",397,484,117,func():pattern.clear())
  choice("请同伴代解",529,484,182,finish_scene.bind(0),true)
  choice("稍后再试",727,484,149,back)
 else:
  var ceremony="章结" in gift[0]
  shell(("章结 · " if ceremony else "行记 · ")+gift[0],860 if ceremony else 672,520 if ceremony else 399)
  if ceremony:
   pic("bridge",330,150,620,240)
   g.draw_rect(Rect2(330,150,620,240),Color("c9a45c"),false,2)
   center(gift[0],330,428,620,26,Color("8a5a1e"))
   text(gift[1],340,462,600,18,JADE_INK)
   center("铜钱 +%d　　星砂 +%d"%[gift[2],gift[3]],340,512,600,20,Color("8a5a1e"))
   choice("查看行记",449,548,150,g.open_page.bind(5))
   choice("继续旅途",619,548,150,back,true)
  else:
   part("items",15,4,4,Rect2(598,237,84,84))
   text(gift[1],349,357,581,19,JADE_INK)
   center("铜钱 +%d　　星砂 +%d"%[gift[2],gift[3]],351,432,578,21,Color("8a5a1e"))
   choice("查看行记",429,473,128,g.open_page.bind(5))
   choice("收下",577,473,122,back,true)
   if gift[4]>=0 and g.gate("feast"): choice("春宴请帖",716,473,138,open.bind("feast",gift[4]))

func seal(value):
 var required=d.scenes9[s.step].puzzle
 if value!=required[pattern.size()]:
  pattern.clear()
  return say("顺序有误，留意碑文中的暗示")
 pattern.append(value)
 if pattern==required: finish_scene()

func joined():
 var fn=gift[1]
 g.resume_field()
 fn.call()

func join_card(h,fn):
 g.recruit()
 g.announce_gates()
 gift=[h,fn]
 open("drama","join")
 save()

func set_phase(n):
 s.phase=n
 a.phase=n
 g.announce_gates()
 save()

func speak(n):
 if n==2 and s.phase==1:
  return chat(2,[[1,"听澜，把窗推开。今早那只燕子又衔来一根蓝线。"],[0,"我昨夜梦见桥断了，有人站在水下，叫我别回头。",true],[1,"又是这个梦……先替婆婆跑一趟吧。去听泉谷采两株月露草，趁鲜回来。",true]],asked)
 if n==2 and s.phase in [2,3] and s.leaf>=2:
  return chat(2,[[1,"叶尖还挂着水。把草药分成两包，另一包给听竹涧的采药人。"],[0,"竹涧都封了三年了，谁还会去？",true],[1,"昨晚有人借了你娘的伞。她走时问我，七百年前的路还在不在。",true]],given)
 if n==3 and s.phase==6:
  return chat(3,[[1,"让我看清楚……玉背这行小字，是你母亲教我刻的。",true],[0,"可那块石碑已经立了七百年。",true],[1,"你和月棠一同来的？也罢，钥匙交给两个人保管。" if a.choice else "你一个人藏着这样的秘密，未免太辛苦了。"],[1,"去北边看看吧。竹海里的灯，今夜会再亮一次。"]],end_prologue)
 if s.phase==7 and s.step<35 and d.scenes9[s.step].area==-a.room and d.scenes9[s.step].who==n: return perform()
 # 同一位店主身兼几段故事时，先应主线，再问随身旧物。
 if a.room==7 and n==6 and s.quay.search==2: return open("neighbors","parcel")
 if a.room==5 and n==4 and s.quay.bell==2: return open("neighbors","oldbell")
 if a.room==0:
  if n==7 and not a.child:
   return chat(7,[[1,"我家的风筝掉进桥底下了！",true],[0,"先别下水，我去找根竹竿。"],[1,"捞上来啦！给你这个。起雾时桥心会发光，可别告诉别人。"]],kite)
  if n==3 and not a.night and night():
   return chat(3,[[1,"夜里灯芯总是灭，你能给我两块青晶矿，镇住这阵风吗？",true]],lantern)
  if n==1 and s.phase>=5 and not a.friend:
   return chat(1,[[1,"桥下的水声和我家乡一样。你也听见那支曲子了吗？"],[0,"小时候娘在织机旁唱过。",true],[1,"原来你已找到那张图样。能陪我把河灯放进水里吗？" if a.box else "旧宅里还有一张河灯图样。找到它，我们再来。"]],moon)
  if n in [4,5,6]: return chat(n,[[1,d.voices[n-2]]],shop.bind(n-2))
  return chat(n,[[1,"竹林里还藏着一条老路，得有人记得它。" if n==1 else "水里有两个月亮，一个留给你。"]])
 if n==2 and s.phase==0: return guide()
 return chat(n,[[1,d.voices[n-2],n==3],[0,["我想歇歇脚。","今晚还有什么差事？","让我看看刚出炉的成品。","今天可有新货？","我带了些新采的草药。"][n-2]]],shop.bind(n-2))

func night():
 return s.clock>=1140 or s.clock<300

func shop(_i,which):
 open("shop",which)

func kite(_i):
 a.child=true
 reward("纸鸢","阿满把最后一枚压岁钱也塞给了你。",12,15)

func lantern(_i):
 if s.ore<2: return say("夜巡委托 · 带两块青晶矿再来")
 s.ore-=2
 a.night=true
 reward("守夜人","桥上六盏河灯一一点亮。",110,25)

func moon(_i):
 if not a.box: return
 a.friend=true
 a.bond+=2
 reward("月棠 · 灯影","一盏河灯漂向远山。林月棠好感 +2。",50,40)

func woke(_i):
 set_phase(1)
 say("下楼找沈婆婆 · 按 N 查看行记")

func asked(_i):
 set_phase(2)
 say("行记已更新 · N 追踪月露草")

func given(_i):
 s.leaf-=2
 set_phase(4)
 reward("伞上旧痕","听竹涧里传来一声短笛。按 N 接续追踪。",60,20)

func end_prologue(_i):
 set_phase(7)
 reward("第一章 · 竹海惊变","两人共守一诺。月棠送你一袋星砂。" if a.choice else "顾伯替你把古玉缝进了衣襟。",150,100 if a.choice else 60)

func found(_i):
 set_phase(6)
 reward("七百年","古玉渐暖。回镇务堂向顾伯问个明白。",80,50)

func rescue():
 a.recover=true
 set_phase(5)
 g.recruit()
 chat(1,[[1,"多谢。我叫林月棠。这一路我都在找一块刻着人名的玉。"],[0,"刚才的笛声，是你吹的？",false,0],[1,"那是我娘留下的曲子。你愿意和我一起进星髓洞吗？",true]],promise,["把梦告诉她，一起寻玉","暂时保密，替她探路"])

func promise(i):
 a.recover=false
 a.choice=i==0
 var bonus=3 if i==0 else 1
 a.bond+=bonus
 x.union.bond[0]=maxi(x.union.bond[0],2)
 # Award the gift now so that a save during the join card is safe.
 s.cash+=60
 s.dust+=25
 join_card(1,show_gift.bind(["竹下初逢","月棠好感 +%d。合击「青莲渡世」已领悟。循密道取青龙印。"%bonus,60,25,-1]))

func show_gift(value):
 gift=value
 open("drama","gift")

func secret():
 return a.friend and a.child and a.night and a.bond>=5 and x.chronicle.decisions.values().count(0)>=4

func homecoming():
 return x.tides.cycle>1 and x.tides.birds.size()==7 and not x.tides.marks.has(0)

func perform():
 if s.phase==4: return chat(1,[[1,"别过来！竹叶背后还有一只青芽灵。",true,2],[0,"靠着我，先把血止住。"],[1,"那把伞……你是沈家的人？",true,3]],battle.bind({"type":5,"n":1,"size":2}))
 if s.phase==5: return chat(1,[[1,"看，洞口有一道新裂纹。你手里的伞柄，正好能抵进去。"],[0,"石缝里竟然有块玉，背面刻着……沈听澜。",true,3],[1,"这洞口七百年前就封死了。怎么可能？",true]],found)
 if s.phase<7: return guide()
 if s.step>=35: return open("chapters")
 var q=d.scenes9[s.step]
 var script=[]
 if x.tides.cycle>1 and q.first:
  var choices=PAST[q.chapter]
  var prior=x.tides.past[q.chapter]
  script.append([1,choices[prior if prior in range(choices.size()) else 0]])
 for j in range(q.lines.size()):
  script.append([1-j%2,q.lines[j],j==0 or q.lines[j].ends_with("？")])
 g.modules.echoes.before(script)
 if s.step==0: return chat(q.who,script,g.modules.echoes.dispute)
 var choices=q.choice.duplicate() if q.choice else []
 if s.step==34 and secret(): choices.append("解开蓝线，请万家共守")
 if s.step==34 and homecoming(): choices.append("把七只燕子放回河上")
 chat(q.who,script,scene_end,choices)

func scene_end(i):
 var q=d.scenes9[s.step]
 if s.step==34 and options[i]=="把七只燕子放回河上":
  return chat(2,[[1,"你问我叫什么名字。我叫沈素衣。七百年前，她也叫沈素衣。"],[0,"竹篮漂过来那天，您在桥的这一头，她在另一头。"],[1,"一个我养你长大，一个我替你记住了回去的路。河水落下去，我们俩总有一个要走。",true],[0,"我捡了七只燕子。现在路在这里，谁都不用走。"],[1,"……那今晚吃什么？"],[0,"两碗汤面，一碗不要葱。再给我一副筷子。我坐中间。"]],func(_v):finish_scene(3))
 if q.foe: return battle(0,q.foe)
 if q.puzzle: return open("drama","pattern")
 finish_scene(i)

func battle(_i,foe):
 g.begin(foe.type,foe.n,foe.get("size",1),"plot",foe)

func won():
 g.resume_field()
 if s.phase==4: rescue()
 elif s.phase==7 and s.step==3: g.modules.echoes.after_battle()
 elif s.phase==7: finish_scene()

func finish_scene(i=0):
 if s.step>=35: return
 g.resume_field()
 var q=d.scenes9[s.step]
 if q.choice:
  x.chronicle.decisions[str(s.step)]=i
  s.choices[str(s.step)]=q.choice[i] if i<q.choice.size() else ["解开蓝线，请万家共守","把七只燕子放回河上"][i-2]
  if i==0: a.bond+=1
 s.step+=1
 x.chronicle.step=s.step
 var xp=90 if q.final else 35
 if not x.tides.rewatch:
  g.gain(xp)
  s.items[0]+=3 if q.final else 1
 x.tides.rewatch=false
 if s.step==35:
  x.chronicle.ending=i
  if not i in x.tides.ends: x.tides.ends.append(i)
  save()
  return open("chapters")
 var next=d.scenes9[s.step]
 var cash=200 if q.final else 45
 var dust=70 if q.final else 15
 s.cash+=cash
 s.dust+=dust
 var data=[q.name+" · 章结" if q.final else q.title,("下一章　"+next.name+" · "+next.title+"\n"+next.lead+"　　修为 +"+str(xp)) if q.final else ("下一幕　"+next.name+" · "+next.title+"　　修为 +"+str(xp)),cash,dust,q.chapter if q.choice else -1]
 if s.step in [15,20]:
  join_card(2 if s.step==15 else 3,show_gift.bind(data))
 else:
  g.announce_gates()
  save()
  show_gift(data)

func guide():
 g.modules.travel.detach()
 g.resume_field()
 var land=g.modules.land
 if a.recover: return rescue()
 if s.phase==0:
  town.enter(3,Vector2(318,271))
  return chat(2,[[1,"听澜，醒醒。楼下的茶都凉啦！"],[0,"又是那座桥。水下的人，到底是谁？",true],[1,"用方向键走到门边，按空格出门。也可以直接点金色的地名。"]],woke)
 if s.phase==3 and s.leaf<2: set_phase(2)
 if s.phase in [1,3,6] or (s.phase==2 and s.leaf>=2):
  var destination=4 if s.phase==6 else 1
  if a.room==destination: return town.find("npc3" if destination==4 else "npc2")
  if a.room in [2,3]: return town.find("back")
  if a.room!=0: town.enter(0)
  return town.find("door"+str(destination))
 if a.room>=0: town.enter(-1)
 if s.phase==2:
  if s.area!=0: g.visit(0)
  if g.map_id!=s.area: g.prepare()
  return land.follow()
 if s.step>=35: return open("chapters")
 var dest=3 if s.phase==4 else (4 if s.phase==5 else d.scenes9[s.step].area)
 if dest<0:
  town.enter(-dest)
  return perform()
 for j in range(3,dest):
  if g.count_done(j,15)==0 and not g.laboratory:
   dest=j
   break
 if s.area!=dest:
  if s.area<3 and dest>=3: s.flags.anchor=s.area
  g.visit(dest)
 if g.map_id!=s.area: g.prepare()
 if g.plot_point().is_finite(): return land.pursue(g.plot_point(),"plot")
 land.follow()
