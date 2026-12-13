extends "res://systems/page.gd"
## 雨夜灯谜。线索和指证可回看。请同伴相助走与手动调查相同的结案和发奖分支。
var view="files"
var room=0
var light=false
var seen=0
var who=0
var choice_id=0
var picks=[]
var bells=[]
var hint=""
var story: Dictionary:
 get: return x.rainCase
var scene: Dictionary:
 get: return d.acts18[room]
var act: Dictionary:
 get: return story.cases[room]
var witness: Array:
 get: return scene.witness[who]
var total: int:
 get: return story.cases.reduce(func(n,v):return n+v.seen.size(),0)
var unfinished: int:
 get: return story.cases.find_custom(func(v):return not v.proved)

func enter(_arg):
 light=false
 files()

func files():
 view="files"
 hint=""

func back():
 match view:
  "files": super.back()
  "witness","join","clue": seek(room)
  _: files()

func key(k):
 if k==KEY_ESCAPE: return back()
 if view=="seek":
  if k in range(KEY_1,KEY_6+1): look(k-KEY_1)
  if k==KEY_H: glow()
 elif view in ["witness","join"] and k==KEY_H: tip()
 elif view=="files" and k==KEY_ENTER: onward()

func click(_at,b,pressed):
 if b==MOUSE_BUTTON_RIGHT and pressed: back()

func seek(i):
 if i not in range(3) or (i>0 and not story.cases[i-1].proved): return
 room=i
 view="seek"
 picks=[]
 hint=""

func glow():
 light=not light

func look(i):
 if not i in range(6): return
 seen=i
 if i not in act.seen:
  act.seen.append(i)
  save()
  g.modules.music.chime("turn",1.24)
 view="clue"

func ask(i):
 who=i
 if i not in act.asks:
  act.asks.append(i)
  save()
 view="witness"
 hint=""

func present(i):
 if view!="witness" or i not in act.seen or who in act.told: return
 var object=scene.objects[i]
 if i!=witness[3]:
  hint="「"+object[4]+"」还不能推翻这句话。"+object[5]
  return
 act.told.append(who)
 save()
 hint=""
 g.modules.music.chime("confirm")

func link():
 if act.told.size()!=2: return
 view="result" if act.proved else "join"
 hint=""

func use_evidence(i):
 if i not in act.seen: return
 if view=="witness": return present(i)
 if view!="join": return
 hint=""
 if i in picks: picks.erase(i)
 else:
  if picks.size()>=2: picks.pop_front()
  picks.append(i)

func submit():
 if view!="join" or act.proved or act.told.size()!=2: return
 if picks.size()!=2:
  hint="还要选满两件物证。"
  return
 if not scene.proof.all(func(i):return i in picks and i in act.seen):
  hint="这两件之间还缺一道联系。可以重新选，也可以回现场找更多证据。"
  return
 act.proved=true
 s.dust+=22
 s.cash+=120
 view="result"
 save()
 g.modules.music.chime("confirm")

func tip():
 story.hints+=1
 if view=="witness":
  hint="月棠轻声说，「"+witness[4]+"」"+("物证已在手中。" if witness[3] in act.seen else "这件物证还没找到。")
 if view=="join":
  hint=["匣子能留下痕迹，纸上能写下托付。","轿子里缺少活人的位置，珠子却像指节。","水推什么转动？又是谁留下的图纸？"][room] if scene.proof.all(func(i):return i in act.seen) else "合证所需的物证尚未找齐，回现场打开光点看看。"
 save()

func assist():
 if view=="witness":
  if witness[3] not in act.seen: look(witness[3])
  ask(who)
  present(witness[3])
 elif view=="join":
  for i in scene.proof:
   if i not in act.seen: look(i)
  link()
  picks=scene.proof.duplicate()
  submit()
 elif view=="gate":
  for i in range(bells.size(),3): bell(i)

func onward():
 if unfinished>=0: return seek(unfinished)
 gate()

func gate():
 if unfinished>=0: return
 view="resolve" if story.gate else "gate"
 bells=[]
 hint="依照桥图上留下的口诀，按顺序开启三道水门。"

func trace():
 hint=d.acts18[2].objects[5][5]

func bell(i):
 if view!="gate" or i in bells: return
 if i!=bells.size():
  bells=[]
  hint="水流倒涌，三门已合。重新对照桥图试试。"
  g.modules.music.chime("strike",0.86)
  return
 bells.append(i)
 g.modules.music.chime("turn",[0.79,1.0,1.33][i])
 hint="　→　".join(bells.map(func(j):return d.namesGate18[j]))+"　·　闸已开"
 if bells.size()==3:
  story.gate=true
  save()
  view="resolve"

func ending(i,commit=false):
 if not story.gate or i not in [0,1]: return
 hint=""
 if not i in story.ends:
  if not commit or view!="resolve": return
  story.ends.append(i)
  s.dust+=45
  s.cash+=240
  save()
  g.modules.music.chime("confirm")
  hint="铜钱 +240　星砂 +45"
 choice_id=i
 view="end"

func draw():
 match view:
  "files": cases()
  "seek": location()
  "clue": detail()
  "witness": testimony()
  "join": deduction()
  "result": solution()
  "gate": locks()
  "resolve": finale()
  "end": epilogue()
  "memories": memories()

func window(title,w,h):
 cover("street18",VIEW)
 shade_rect(VIEW,Color("050f23b4"),Color("1e1217cd"))
 var r=Rect2((1280-w)/2.0,(720-h)/2.0,w,h)
 cover("inn18",r)
 shade_rect(r,Color("091b2ffa"),Color("2a2026fb"),true)
 g.draw_rect(r,Color("c09c6b"),false,1)
 g.draw_rect(r.grow(-6),Color("96714d7b"),false,1)
 center("—   "+title+"   —",r.position.x,r.position.y+46,w,26,GOLD)
 center("×",r.end.x-43,r.position.y+32,36,25,GOLD)
 g.hit(Rect2(r.end.x-49,r.position.y+4,44,39),back)

func cases():
 window("雨 夜 灯 谜",778,529)
 label("云桥悬案　·　灯会失踪录",282,190,15,WHITE)
 label("物证 %d / 18"%total,891,190,15,GOLD)
 for i in range(3):
  var q=d.acts18[i]
  var a=story.cases[i]
  var left=280+i*244
  var r=Rect2(left,210,231,276)
  var locked=unfinished!=-1 and i>unfinished
  cover(q.art,r)
  shade_rect(Rect2(left,316,231,170),Color("08182700"),Color("081424"))
  g.draw_rect(Rect2(left,413,231,73),Color("0615237d"))
  label("第 %d 幕　·　%s"%[i+1,q.site],left+16,410,14,GOLD)
  label(q.title,left+16,447,22,GOLD)
  label("前幕待解" if locked else "✓　已合证" if a.proved else "物证 %d/6　质证 %d/2"%[a.seen.size(),a.told.size()],left+16,471,14,WHITE)
  if locked: g.draw_rect(r,Color("141a22a3"))
  else: g.hit(r,seek.bind(i))
  g.draw_rect(r,GOLD if i==unfinished or not locked and r.has_point(mouse) else Color("76625088"),false,1.5)
 text("三年前，桥头空轿伸出了一只手。那晚影戏班主失去了踪迹，镇上却再也没发过大水。红绡想知道，父亲最后去了哪儿。",279,520,716,15,WHITE)
 choice("返回",432,568,84,back,false,37,16)
 choice("卷宗 · %d / 2"%story.ends.size(),528,568,143,memorize,false,37,16)
 var cmd="前往"+d.acts18[unfinished].site if unfinished>=0 else "水门夜破" if not story.gate else "重温抉择" if story.ends else "去见红绡"
 choice(cmd,684,568,167,onward,true,37,16)

func memorize():
 view="memories"

func photo(i,r):
 part("folk18",i,3,2,r)
 g.draw_rect(r,Color("dfc48d"),false,1)

func location():
 window(scene.site+" · "+scene.title,1000,645)
 var r=Rect2(173,117,637,413)
 pic(scene.art,r.position.x,r.position.y,r.size.x,r.size.y)
 g.draw_rect(r,Color("b59775"),false,1.2)
 g.hit(r,say.bind("这里没有新线索，试试「同伴指点」。"))
 if r.has_point(mouse):
  for j in range(10):
   g.draw_circle(mouse,39-j*3,Color("ffdb8e04"),true,-1,true)
 for i in range(6):
  var o=scene.objects[i]
  var pt=r.position+r.size*Vector2(o[0],o[1])*0.01
  var size=r.size*Vector2(o[2],o[3])*0.01
  var zone=Rect2(pt-size/2,size).intersection(r)
  var done=i in act.seen
  g.hit(zone,look.bind(i))
  if light or done or zone.has_point(mouse):
   spot(pt,"✓" if done else "◇",look.bind(i),not done,14)
  choice(o[4] if done else "未查 · "+str(i+1),173+(i%3)*215,548+43*(i/3),207,look.bind(i),false,36,16,done)
 text(scene.goal,840,145,262,19,GOLD)
 text(scene.line,840,220,263,16,WHITE)
 for i in range(2):
  var person=scene.witness[i][0]
  var y=339+88*i
  var box=Rect2(836,y,263,79)
  g.draw_rect(box,Color("284052b9" if box.has_point(mouse) else "0a182099"))
  photo(person,Rect2(844,y+8,63,63))
  label(d.actors18[person],925,y+30,19,GOLD)
  label("已核对" if i in act.told else "待出示物证" if i in act.asks else "询问",925,y+58,16,WHITE)
  g.hit(box,ask.bind(i))
 choice("隐藏光点" if light else "同伴指点",836,522,128,glow,false,37,16)
 choice("案卷",976,522,123,files,false,37,16)
 if act.told.size()==2: choice("回看合证" if act.proved else "两证合推",836,574,263,link,true)
 else: text("在图上找线索，点人物听证词。数字 1–6 可直接查看。",839,590,253,16,WHITE)

func detail():
 var o=scene.objects[seen]
 window("物证 · "+o[4],717,420)
 var r=Rect2(323,225,220,192)
 var tex=g.picture(scene.art)
 var dims=tex.get_size()
 var size=dims*Vector2(maxi(20,o[2])*0.012,maxi(22,o[3])*0.012)
 var origin=(dims*Vector2(o[0],o[1])*0.01-size/2).clamp(Vector2.ZERO,dims-size)
 crop(scene.art,Rect2(origin,size),r)
 g.draw_rect(r,GOLD,false,1)
 text(o[5],574,274,368,20,WHITE)
 choice("回到现场",464,463,156,back)
 choice("卷宗",636,463,145,memorize)

func evidence(y):
 for j in range(act.seen.size()):
  var i=act.seen[j]
  choice(scene.objects[i][4],302+(j%3)*230,y+(j/3)*48,215,use_evidence.bind(i),i in picks,40)
 if not act.seen: center("尚未查到物证，先去现场看看。",292,y+37,704,18,WHITE)

func testimony():
 window("问询 · "+d.actors18[witness[0]],784,590)
 var done=who in act.told
 photo(witness[0],Rect2(304,158,122,122))
 text(witness[1],461,186,505,19,WHITE)
 text("“"+witness[2]+"”",461,252,507,19,GOLD)
 text(witness[5] if done else hint if hint else "出示与这句证词矛盾的物证。",306,345,664,17,WHITE)
 if not done: evidence(427)
 choice("回到现场",565 if done else 391,570,152,back,true)
 if not done:
  choice("听月棠说",557,570,155,tip)
  choice("请同伴相助",727,570,167,assist)

func deduction():
 window("两证合推 · "+scene.title,790,491)
 text(scene.question,308,226,666,21,GOLD)
 evidence(304)
 text(hint if hint else "选中两件物证，再点一下可取消。",305,446,672,18,WHITE)
 choice("回到现场",326,513,136,back)
 choice("听月棠说",475,513,137,tip)
 choice("请同伴相助",626,513,158,assist)
 choice("合证",798,513,144,submit,true)

func solution():
 window("合证 · "+scene.title,758,410)
 center("　＋　".join(scene.proof.map(func(i):return scene.objects[i][4])),281,277,718,23,GOLD)
 text(scene.conclusion,317,334,643,20,WHITE)
 choice("重查现场",448,476,176,seek.bind(room))
 choice("前往水门" if room==2 else "下一幕",641,476,185,gate if room==2 else seek.bind(room+1),true)

func locks():
 window("水门夜破",822,659)
 var r=Rect2(265,103,750,397)
 pic("gate18",265,103,750,397)
 for i in range(3):
  var center_pt=r.position+r.size*Vector2([0.30,0.502,0.705][i],0.47)
  var zone=Rect2(center_pt-Vector2(62,75),Vector2(124,150))
  if zone.has_point(mouse) or i in bells:
   g.draw_arc(center_pt,54,0,TAU,56,Color("adfff1") if i in bells else GOLD,2,true)
  g.hit(zone,bell.bind(i))
  choice(d.namesGate18[i]+("　✓" if i in bells else ""),center_pt.x-58,center_pt.y+72,116,bell.bind(i),i in bells)
 text(hint,279,543,723,18,WHITE)
 choice("返回",364,606,111,back)
 choice("再看桥图",487,606,128,trace)
 choice("重置水门",628,606,129,gate)
 choice("请同伴相助",771,606,155,assist,true)

func finale():
 window("一盏灯的去处",772,510)
 photo(3,Rect2(300,201,111,111))
 label("红绡",436,230,20,GOLD)
 text("爹留下的戏本里有这一页。你看，水门一开，桥上的人都活下来了。纸上的白狐却少了一只手。",436,267,538,19,WHITE)
 var extra="你把玉坠、蓝粉和小孩系的绳结放在一起。叶停舟忽然低下头。“他用半件戏衣把我拉出来，又下水去找第二个人。等我醒来，他只剩这枚坠子。”" if total==18 else "水门旁只剩一截湿透的红绳。叶停舟举起灯，看了很久。"
 text(extra,299,368,670,19,WHITE)
 label("她把最后一根金线递给你。桥上的人还没有散。",299,479,19,GOLD)
 choice("陪她唱完这出戏",408,540,221,ending.bind(0,true),true)
 choice("把水图交给镇民",647,540,221,ending.bind(1,true))

func epilogue():
 var tale=d.tales18[choice_id]
 window(tale[0],754,511)
 for i in range(4): text(tale[i+1],306,[228,305,360,447][i],666,19,GOLD if i==1 else WHITE)
 center(hint,307,520,664,17,GOLD)
 choice("雨夜卷宗",474,546,153,memorize)
 choice("回到案卷",648,546,153,files,true)

func memories():
 window("雨夜卷宗",781,580)
 for i in range(3):
  var a=story.cases[i]
  var q=d.acts18[i]
  var y=155+111*i
  var r=Rect2(296,y,688,98)
  g.draw_rect(r,Color("234151bd" if r.has_point(mouse) else "102334ae"))
  cover(q.art,Rect2(303,y+6,130,86))
  label(q.site+"　　%d / 6"%a.seen.size(),454,y+27,18,GOLD)
  text(q.conclusion if a.proved else "尚未合证",454,y+54,513,15,WHITE)
  g.hit(r,seek.bind(i))
 center("寻获 %d 件物证，已听取 %d 份证词。"%[total,story.cases.reduce(func(n,v):return n+v.asks.size(),0)],292,526,692,19,GOLD)
 choice("回到案卷",382,564,150,files)
 for i in range(story.ends.size()):
  var id=story.ends[i]
  choice(d.tales18[id][0],546+i*181,564,168,ending.bind(id),true)
