extends "res://systems/page.gd"
## 第一章的亲历记录随本周目的 done 保存。对白结束才写入结果。
var scene=""
var began=0.0
var play:
 get: return g.modules.drama
var town:
 get: return g.modules.town
var active: bool:
 get: return g.screen=="dialogue" and scene!=""

func begin(title,content,fn=Callable(),answers=[]):
 play.chat(1,content,fn,answers)
 scene=title
 began=elapsed

func together():
 return 0 in s.party and 1 in s.party and s.phase>=5

func dispute(_i):
 begin("临水客栈 · 两把伞",[
  [1,"借我一把伞。上竹涧，得赶在涨水前。"],
  [0,"你手上的血才止住。你留在店里，我去。"],
  [1,"上回你也是这么说的。结果呢？我在洞里听见石头塌下来，喊了你六遍。",true],
  [0,"我怕你跟进来。"],
  [1,"我也怕。沈听澜，你就不能应一声？",true]
 ],agree,["约好两短一长","把伞柄交给她"])

func agree(i):
 if s.step!=0: return
 s.done["whistle32" if i==0 else "handle32"]=true
 play.finish_scene()

func before(script):
 if s.step in [0,4]:
  for line in script: line[0]=1-line[0]
 if s.step==1:
  if s.done.has("whistle32"):
   script.push_front([1,"两短一长。你要是吹跑了调，我也认得。"])
   script.push_front([0,"刚才在后院试了几声口哨。沈婆婆说，再吹就让我睡后院。"])
  elif s.done.has("handle32"):
   script.push_front([1,"我走前头，你拉着伞尾。说好了，谁都不许撒手。"])
 if s.step==3:
  if s.done.has("whistle32"): script.append([0,"听见两短一长，就往我的声音这边来。"])
  elif s.done.has("handle32"): script.append([0,"伞尾在我手里。你往前走。"])
 if s.step==4:
  if s.done.has("crossed32"): script.push_front([1,"两个人回来了。好，好。把湿鞋脱在门外，别踩我刚拖的地。"])
  if s.quay.search>=6: script.append([1,"方青送来的那双草鞋在床下。一大一小，他说量脚的时候你俩都不在。"])
  if s.quay.bell==4: script.append([1,"方才那阵雾里，靠你们送回船头的铃，最后一船人靠了岸。"])
  if s.quay.bell==5: script.append([1,"庙里那枚铃一响，河边的人家就收了晒着的被褥。好险，差点全湿了。"])
  script.append([1,"伞缝里还有张白纸。听澜，你娘走前说过，等你带着撑伞的人回来，才许拆。她怎么知道会有两个人？",true])
  g.modules.playhouse.finale(script)
 if s.step==5:
  if s.done.has("sat32"): script.push_front([1,"这回我先拆信。你替我听着，别让茶壶又烧干了。"])
  elif s.done.has("left32"): script.push_front([1,"上回你替我留了门。这回，换我替你把风。"])
  elif s.done.has("crossed32"): script.push_front([1,"在竹涧里喊你，你好歹还应一声。别一个人把信藏起来。"])

func after_battle():
 var lines=[[0,"月棠？",true]]
 if s.done.has("whistle32"):
  lines.append_array([[0,"……嘘，嘘——咻。"],[1,"听见了！别动，桥板在你脚下。我把竹竿伸过去，抓紧！"],[0,"我这回……吹准了么？"],[1,"没。方圆十里，也就你能跑成这个调。"]])
 elif s.done.has("handle32"):
  lines.append_array([[1,"伞尾还在么？",true],[0,"在。底下是空的，你别过来！"],[1,"那就把脚抬起来。三、二……拉！"],[0,"你连一都没数。"],[1,"你也没松手。"]])
 else: lines.append_array([[1,"拉住我的袖子，慢些。"],[0,"竹影落回水底了。走，回家。"]])
 begin("听竹涧 · 水静以后",lines,landed)

func landed(_i):
 if s.step!=3: return
 s.done.crossed32=true
 play.finish_scene()

func lodging():
 if not together() or s.done.has("night32") or not play.night(): return false
 g.resume_field()
 begin("临水客栈 · 瓦上有声",[
  [0,"楼上有谁在挪瓦片？"],
  [1,"别再往前了。左边第三片是松的。"],
  [0,"原来是你。沈婆婆找了一晚上的桂花酒……"],
  [1,"只倒了半盅。剩下半盅，你要不要？"]
 ],roof,["挨着她坐下","替她掩上门","回房睡下"])
 return true

func roof(i):
 if i==0:
  begin("临水客栈 · 半盅桂花",[
   [0,"怎么是水？"],
   [1,"半盅是酒，剩下的当然是水。",false],
   [1,"我娘怕打雷。每逢下雨，我就把茶壶搁在炉子上。等壶嘴叫起来，她就说，听，天上也有人煮茶。",true],
   [0,"那天在洞里……你喊我的时候，也怕得很吧。",true],
   [1,"嗯。所以明儿赶路，茶壶归你背。"]
  ],bed.bind(i))
 else: bed(0,i)

func bed(_answer,i):
 if s.done.has("night32"): return
 s.done.night32=true
 if i==0: s.done.sat32=true
 if i==1: s.done.left32=true
 g.stay()
 town.populate()

func bridge():
 if not together() or s.done.has("reply32"): return
 var words=[]
 if s.done.has("sat32"):
  words=[[1,"听，桥那头在煮茶。"],[0,"那是雷吧？"],[1,"你小点声。我好不容易才哄好了自己。"]]
 elif s.done.has("left32"):
  words=[[1,"那晚门留着一道缝，底下透着光。我踩着那道光才没摔下去。"],[0,"我还怕你嫌亮。"],[1,"下回也给我留着。"]]
 if words: begin("云桥 · 过桥时",words,replied)

func replied(_i):
 s.done.reply32=true
 town.populate()

func journal(lines):
 if s.done.has("whistle32"): lines.append(["两短一长","和月棠约好，听见口哨就应声。"])
 if s.done.has("handle32"): lines.append(["同撑一伞","我把伞柄交给月棠，自己拉住伞尾。"])
 if s.done.has("crossed32"): lines.append(["听竹涧","竹影沉下去的时候，月棠拉了我一把。"])
 if s.done.has("sat32"): lines.append(["瓦上夜话","半盅桂花，半盅清水。明日茶壶归我背。"])
 if s.done.has("left32"): lines.append(["檐下留灯","我把门掩上，给她留了一线光。"])
 if s.done.has("reply32"): lines.append(["过桥时","月棠说，桥头有人煮茶。" if s.done.has("sat32") else "下回夜里，也替她留一线光。"])

const MOODS={
 "临水客栈 · 两把伞":[0,0,2,1,1],
 "临水客栈 · 瓦上有声":[3,0,3,-1],
 "临水客栈 · 半盅桂花":[3,-1,1,1,-1],
 "听竹涧 · 水静以后":[3,0,2,3,-1,-1],
 "云桥 · 过桥时":[0,3,-1]}

func expression():
 var list=MOODS.get(scene,[])
 if scene=="听竹涧 · 水静以后" and play.index==2 and not (s.done.has("whistle32") or s.done.has("handle32")): return 0
 return list[play.index] if play.index<list.size() else 0

func draw():
 var roof_scene=scene.begins_with("临水客栈 · ") and scene!="临水客栈 · 两把伞"
 var river=scene.begins_with("听竹涧")
 var key="bamboo" if river else ("bridgenight29" if roof_scene or play.night() else "bridge")
 var sec=elapsed-began
 var k=1.0 if g.prefs[3] else smoothstep(0,1.1,sec)
 var src=Rect2(64-32*k,20 if roof_scene else 160,1360+64*k,765+36*k)
 if scene=="临水客栈 · 两把伞" or river:
  key="bamboo36" if river else "inn34"
  var extent=g.picture(key).get_size()
  var frame=Vector2(extent.x,extent.x*9/16.0)*(0.95+0.05*k)
  src=Rect2((extent-frame)*0.5,frame)
 crop(key,src,VIEW)
 if river: g.modules.land.bamboo_air()
 var cloud=g.modules.cloud
 cloud.gradient("sky32",VIEW,[Color("041623b8"),Color("0c263326"),Color("051526df")],1,[0,0.53,1])
 var l=play.lines[play.index]
 var side=bool(l[0])
 for h in range(2):
  var active_face=side==bool(h)
  var w=300 if active_face else 270
  var px=(776 if h else 201)+(1-k)*(90 if h else -90)
  var progress=1.0 if g.prefs[3] else smoothstep(0,0.54,play.stamp)
  var toward=-1 if h else 1
  var y=134 if active_face else 166
  if river and play.index>=2:
   var pull=progress if play.index==2 else 1.0
   px+=toward*(74+86*pull)
   if h==0: y+=68*(1-pull)
  elif scene=="临水客栈 · 两把伞" and play.index>=2:
   px+=toward*(69 if play.index>2 else 69*progress)
  if active_face and not g.prefs[3]:
   y+=sin(progress*PI)*(13 if expression()==1 else -6)
   px+=toward*sin(progress*PI)*(29 if expression()==2 else 6)
  g.portrait(h,Rect2(px,y,w,w*1.9))
 if river and s.done.has("handle32") and play.index>=1:
  var transfer=1.0 if g.prefs[3] or play.index>=3 else (smoothstep(0,0.54,play.stamp) if play.index==2 else 0.0)
  g.modules.street_art.umbrella(Vector2(545+153*transfer,442),276,1,true)
 g.draw_rect(Rect2(0,0,1280,62),Color("02131dd4"))
 center(scene,0,41,1280,24,GOLD)
 var box=Rect2(68,445,1144,233)
 g.draw_rect(box,Color("061922f5"))
 g.draw_rect(box.grow(-6),Color("b69b65"),false,1)
 var hero=1 if side else 0
 var mood=expression()
 if mood<0:
  var cell=g.picture("portraits").get_width()/4
  crop("portraits",Rect2(hero*2*cell,0,cell,cell),Rect2(94,475,158,158))
 else:
  var cell=g.picture("emotion35").get_size()/Vector2(4,2)
  crop("emotion35",Rect2(Vector2(mood,hero)*cell,cell).grow(-3),Rect2(94,475,158,158))
 label(d.people[hero],284,499,25,GOLD)
 text(l[1] if play.complete else l[1].left(int(play.stamp*play.cps())),284,542,873,21,WHITE)
 if play.complete:
  var width=852/play.options.size()
  for i in range(play.options.size()):
   choice(play.options[i],283+i*width,603,width-12,play.answer.bind(i),i==play.chosen,43,18)
 else:
  g.hit(Rect2(278,467,887,120),play.forward)
  choice("自动" if not play.playing else "停止自动",658,603,144,play.auto_chat)
  choice("略过",824,603,144,play.forward.bind(true))
  choice("继续",990,603,144,play.forward,true)
