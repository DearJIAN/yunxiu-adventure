extends "res://systems/street_dialogue.gd"
## 支线的阶段只在玩家选定答复之后推进。先落物件和结果，再写同一份行旅档。
const HERBS=[12,13,14,15,28,29]
const HERB_TALES=[
 "翻过叶片看，背面发紫。方嫂家的窗台上也有一盆，阿满总认成薄荷。",
 "晒得刚好，花心还有一层金粉。听书听到嗓子干，吴先生便来讨这味。",
 "你看这层白霜，是果子自己的糖。守夜人爱把它揣在袖里。",
 "细须一根没断。山里人挖到这么一棵，常在原处留颗红籽。",
 "要认花心那一圈小白点。谷里的雾一散，它就收起花瓣了。",
 "姜叶的尖朝着溪水，周篙管它叫小船桨。雨夜行船，他的壶里常有这味。"]
const LANTERN=["","愿渡船夜夜平安","愿故人早归","愿同行的人长相伴"]
var closed_id=0
var herb=0

func enter(arg):
 if arg is String and (arg.begins_with("bill33_") or arg.begins_with("return33_") or arg=="show34"): return g.modules.playhouse.talk(arg)
 if arg is Array:
  closed_id=arg[1]
  var hours=river.hours(closed_id)
  return speak(-1,"门闩已经落下。檐下的木牌上写着「"+hours+" 开门」。巷口有条长凳，可以等一等。",[["等到开门",wait_open],["改日再来",back]],d.places8[closed_id]+" · 歇业")
 if arg is String and arg.ends_with("30"): return g.modules.trail30.talk(arg,self)
 match arg:
  "washer": washer()
  "boat": boat()
  "parcel":
   if q.search==2: speak(4,"方青说今天要走听泉谷东南那道弯。我昨晚替他收好这包伤药，他嫌占地方，偏给落下了。",[["收好红布药包",advance.bind(3)],["稍后来取",back]],"",12)
   else: identify(0)
  "wild":
   if q.search!=3 or not q.pouch: return back()
   speak(9,"是我娘托你来的？我在石缝里崴了脚。竹筒敲到第二下就滚进了河里，第三下怎么也敲不响了。",[["敷药，扶他回家",rescue.bind(1)],["背上药篓，陪他慢走",rescue.bind(2)],["等一等",back]])
  "homecoming":
   if q.search!=4 or town.room!=8: return back()
   speak(7,"回来就好，回来就好。竹筒丢了，再砍一截就是……还站着干什么？快坐下吃饭。",[["坐下一起吃",advance.bind(5)],["等会儿再来",back]],"方嫂 · 归家")
  "supper","son": supper()
  "picker": meet_again()
  "pawn","ledger": pawn()
  "oldbell": smith()
  "tea","oldtea","kettle": tea()
  "book","ferry_log","press","reader": book(arg)
  "keeper","prayer","road": shrine(arg)
  "float","lanterns": lantern(arg)
  "chime": ring()
  "teller","drinker": tale(arg)
  "shoes": on_the_bank()
  "inn": inn()
  "friend": at_table(river.companions()[0])
  "lights": watch_lights()
  "eaves": listen_rain()
  "food": stall()
  "loom": inspect(0,"织机旁的小梭子","梭身刻着一列小小的日子。最早那个写着「满月」，最后一行写着「方青出师」。",22)
  _: back()

func wait_open():
 land.wait_until(river.OPEN[closed_id][0])
 river.visit(closed_id)

func inspect(id,title,body,prop_id=-1):
 river.remember(q.inspected,id)
 speak(-1,body,[["再去别处看看",back]],title,prop_id)

func washer():
 match q.search:
  0:
   var where="昨儿夜里，我在河边收衣裳，" if not river.wet else "雨点子落在桶底，吓了我一跳。昨夜里，"
   speak(7,where+"听见对岸有人敲了两下竹筒。我家方青上山，总要敲第三下，催我多摆双筷子。这回我等到天亮。",[["替你问问船夫",advance.bind(1)],["再陪她听一会儿",listen_water]])
  1: speak(7,"东埠木栈桥上，常有个戴斗笠的船夫。你喊一声周篙，他就应。",[["去东埠",river.seek],["再等等",back]])
  2,3: speak(7,"他那只背篓，是我拿旧藤椅拆了编的。隔着一条河我也认得。",[["照行记去找",river.seek],["让她安心些",back]])
  4: supper()
  _:
   var body="今天听见三声了。头两下敲在竹筒上，第三下是那孩子拿筷子敲碗。"
   if s.step>=35: body="桥修好的那日，方青连敲了九下。我骂他，咱家哪来那么多碗，他说是给你们留的。"
   speak(7,body)

func listen_water():
 speak(7,"你听，最响的是船桨，轻轻的那个是鱼。唉，水声我倒是越来越听得明白了。",[["替你问问船夫",advance.bind(1)],["默默离开",back]])

func advance(stage):
 if q.search+1!=stage or stage not in [1,2,3,5,6]: return
 q.search=stage
 if stage==3: q.pouch=true
 if stage==5:
  q.supper_day=river.day
  s.items[37]+=2
  g.note_item(37)
 if stage==6:
  s.items[28]+=1
  g.note_item(28)
 town.populate()
 var entry={1:"应下方嫂的托付，去东埠问周篙。",2:"船夫把断竹筒交给了我。去药铺问苏禾。",3:"接过红布药包，去听泉谷东南石径。",5:"方青回家了。方嫂往我怀里塞了两只梅印花馍。",6:"次日桥头，方青亲手送来一枝白蕊草。"}
 river.mark(entry[stage])
 match stage:
  1: speak(7,"劳烦你了。他下山要搭周篙的船，往东一直走，过了铁匠铺就是东埠。",[["沿街走过去",back],["去问周篙",river.seek]])
  2: speak(8,"拿着这半截竹筒去问苏禾。方青每回出门，总要把采什么、往哪儿去，写在药铺的门板背面。",[["去回春药铺",river.seek],["我记下了",back]],"周篙 · 半截竹筒",20)
  3: speak(4,"红布药包我系了个活扣。走东埠坐船也好，从水神庙后走也好，往谷东南找便是了。",[["从渡口进谷",river.seek],["收进随身行囊",back]],"苏禾 · 红布药包",12)
  5: speak(7,"我瞧你吃得快，想必还赶路。带两只馍防着饿。明儿你打桥头过，替我看看那小子是不是又跑了。",[["收下花馍 × 2",back],["去客栈歇脚",town.enter.bind(1)]],"方嫂 · 一桌家常",5)
  6: speak(9,"这枝白蕊草送给你。往后我每回来都敲满三声，你在远处听见，也知道是我。",[["收下白蕊草",back]],"方青 · 隔水三声")

func boat():
 if q.search==1:
  return speak(8,"河里漂来半根竹筒，还缠着方家那种蓝线。方青昨日过了河，说要赶在花开前进山。",[["他还说了什么",advance.bind(2)],["稍后再问",back]])
 var reply="橹一抬，桥底的月亮就分成了两半。" if river.period==3 else "等第一声鸡叫才解缆。后来有人赶早市，我就把鸡也带上了船。"
 if river.wet: reply="雨打篷顶，听着乱，其实一阵一阵的。等急的那阵过去，船就好摇了。"
 if s.done.has("out30"): reply="今早从洞口下来三个人，一脚泥，手上却举着干干净净的灯。荒祠那条路，终于又有人走了。"
 if q.search>=4: reply="方家的小子一回来就缠着我要那截竹筒。说是锯短些，还能做支口哨。"
 if q.bell==4: reply="今日雾里有人循着铃声上岸，张口就问这趟还收不收钱。我把旧规矩又说了一遍。"
 if s.step>=35: reply="那夜没有人催我解缆。整条河的灯都在等你们回来。"
 var choices=[]
 if q.bell==3: choices.append(["把铃留给渡船",give_bell.bind(4)])
 choices.append(["去听泉谷",river.exit_to_valley.bind(q.search==3)])
 choices.append(["谈谈东埠的旧事",ferry_tale])
 choices.append(["告辞",back])
 speak(8,reply,choices)

func rescue(how):
 if q.search!=3 or not q.pouch: return
 q.search=4
 q.pouch=false
 q.rescue=how
 town.enter(8,Vector2(362,335))
 river.mark("在谷东南找到方青。"+("扶他过桥。" if how==1 else "替他背篓，一道走回家。"))
 # 切换房间会退出原来的对话，在家中重新接上方嫂的话。
 open("neighbors","homecoming")

func supper():
 if q.search<4:
  return inspect(1,"窗前的空碗","一副碗筷，一盏罩着碟子的热汤。方嫂在桌对面也摆了一张凳子，凳面擦得一尘不染。")
 if q.search==4: return speak(7,"坐啊。就一碟子青菜，筷子可有的是。",[["留下吃饭",advance.bind(5)],["稍后再来",back]],"方嫂 · 添碗",11)
 var note="方青把那根借来做拐的竹竿削成了两双筷子。" if q.rescue==1 else "篓带上多垫了一层软布。方青说，那天他才看见你肩上的红印。"
 inspect(2,"新添的一双筷子",note+"　窗纸透着亮，桌上再也没有扣住的碗了。",11)

func meet_again():
 if q.search==5 and river.day>q.supper_day:
  var thanks="你扶我走过的那段路，我刚自己又走了一遍。" if q.rescue==1 else "那天你背我的篓子，怎么不说沉？这回换我替你背一程吧。"
  return speak(9,thanks+"我没往山里跑，就在桥头等你。",[["你腿好些了么",advance.bind(6)],["等会儿聊",back]])
 speak(9,"我娘喊我吃饭了。你要不要也来？我去多拿双筷子。")

func pawn():
 if q.bell==0:
  return speak(12,"七年前押在这儿的两尾鱼，一尾衔铃，一尾衔玉。押东西的人说「等最后一船人回家，我再来赎」。这张票一直没销。",[["细看当票",take_ticket],["还给掌柜",back]],"金掌柜 · 旧当票",9)
 if q.bell==1:
  return speak(12,"票钱三十六文。若手头不便，去半页书肆替我誊一页旧渡簿，也抵得过了。你愿意替它找个去处么？",[["付三十六文",redeem.bind(1)],["去书肆誊渡簿",copy_book],["放回去",back]],"金掌柜 · 铜钱 %d"%s.cash,8)
 if q.bell==2: return speak(12,"这铃有一半是新铜。铁匠铺的石九一摸就知道是谁铸的。",[["去见石九",river.seek.bind(false)],["告辞",back]])
 speak(12,["这匣子空了，倒像有件事还没做完。","我听见水上有响动了。收摊也能摸黑过河了。","庙里头一摇铃，我就把铺子后门开开，给赶来避水的人。"][q.bell-3])

func take_ticket():
 if q.bell!=0: return
 q.bell=1
 river.mark("永安当铺有一张未赎的双鱼铃当票。")
 pawn()

func copy_book():
 town.enter(river.QUAY)
 if not river.trading(12): return river.visit(12)
 town.find("door12")

func redeem(method):
 if q.bell!=1: return
 if method==1:
  if s.cash<36: return say("铜钱不够。去书肆誊一页渡簿也能赎铃。")
  s.cash-=36
 q.pledge=method
 q.bell=2
 var why="付了三十六文，收好双鱼铃。" if method==1 else "誊好渡簿，替当铺销了票。陆砚送来了双鱼铃。"
 river.mark(why)
 speak(12 if method==1 else 14,why+" 铃底有个歪歪扭扭的「九」字。",[["找石九辨认",river.seek.bind(false)],["收好双鱼铃",back]],"双鱼铃 · 旧铜",8)

func smith():
 if q.bell!=2: return inspect(3,"石九的旧拓片","两尾鱼，一尾新，一尾旧，鱼尾处并排留着两个人的指印。",8)
 speak(2,"那年我才十二岁，这歪字是我的手笔。我爹在水神庙报汛，我娘在渡船上接人。只凑出一副好铜来，铃就两头轮着挂。",[["后来呢",know_bell],["稍后再问",back]],"石九 · 认旧物",8)

func know_bell():
 if q.bell!=2: return
 q.bell=3
 river.mark("石九认出了双鱼铃。可挂回渡船，也可送到水神庙。")
 speak(2,"后来爹典了铃，换最后一趟的桐油钱。船上说是娘的铃，庙里说是爹的铃。我说，哪边能多叫回一个人，就往哪边挂。",[["去看渡船",river.seek.bind(false)],["去水神庙",town.enter.bind(13)],["再想想",back]])

func give_bell(where):
 if q.bell!=3: return
 q.bell=where
 town.populate()
 var landing=where==4
 river.mark("双鱼铃挂回了"+("东埠渡船。雾里可以认路了。" if landing else "水神庙。逢汛可唤回乡亲。"))
 ring_sound()
 speak(8 if landing else 15,"船刚离岸，铃就响了。河那头有个孩子大声答，好嘞！" if landing else "许婆婆把红线系了两个结，一个朝外，一个朝里。远处的渡船响了一声橹。",[["听一听",ring],["离开",back]],"东埠 · 回音" if landing else "水神庙 · 回音",8)

func ring_sound():
 g.modules.music.chime("bell29")

func ring():
 ring_sound()
 inspect(4,"双鱼铃","水推着船帮，铃声忽近忽远。远处有人也摇了两下手里的小铃。" if q.bell==4 else "风打檐角，铃舌贴着鱼尾轻叩。庙前玩耍的阿满也抬起了头。",8)

func ferry_tale():
 speak(8,"那时候夜船没灯，有人提一盏火从庙里走出来。茶馆的秋水说她看得真切，我只顾摇船，没瞧清。",[["去枕流茶馆",river.visit.bind(11)],["听罢离开",back]])

func tea():
 q.tea=true
 river.remember(q.inspected,5)
 var end="你在渡簿里看见的是他爹的名？那天他娘穿的蓑衣上，也写着那个名字。" if q.book else "书肆里写着另一个名字。我记人，从不看落款。"
 var choices=[["听下去",teacup]]
 if q.bell==0: choices.append(["去看看当票",river.seek.bind(false)])
 if river.can_buy_food() and town.room==11: choices.append(["买一只花馍",stall])
 choices.append(["放下茶碗",back])
 speak(13,"那晚雨下得急，掌船的是石九他娘。铃铛绑在腕上，手一伸就响。"+end,choices)

func teacup():
 speak(13,"我爹给过河的人一人倒一碗姜茶。壶见了底，又冲白水。你手里这只碗，就是那时候磕掉的角。",[],"秋水 · 旧茶碗",23)

func book(arg):
 if arg=="reader": return speak(14,"我要赶头一班船去收旧书。辰时开半页书肆，若见我没回来，替我把门口那摞书往里推推。")
 q.book=true
 river.remember(q.inspected,6)
 var words="渡簿上只记了他爹的名。末船载了十七人，一文渡钱也没收。"
 words+="秋水说看见了他娘？你看这两个指印，确实一大一小。" if q.tea else "可收尾这行字，笔画比开头细了好多。"
 var choices=[]
 if q.bell==1: choices.append(["替当铺誊这一页",redeem.bind(2)])
 if q.bell==0: choices.append(["去当铺问旧物",river.seek.bind(false)])
 choices.append(["摸摸旧刻版",rub])
 choices.append(["合上簿子",back])
 speak(14,words,choices,"陆砚 · 旧渡簿",21)

func rub():
 inspect(7,"刻版","字都是反着的，只有一行正着。刻版的人嫌孩子们来得慢，在桌边教他们写自己的名字。")

func shrine(arg):
 if arg=="road": return speak(15,"穿过庙后的松林便是听泉谷。向南那条路背阴，石头上滑，你慢些走。",[["沿山道进谷",river.exit_to_valley.bind(q.search==3)],["留在庙里",back]])
 if arg=="prayer": return inspect(8,"祈水牌","最旧的牌子上没写求什么，只有十七个手印。最下面那个只有半枚铜钱大。")
 var choices=[]
 if q.bell==3: choices.append(["把铃挂回庙里",give_bell.bind(5)])
 choices.append(["庙后去听泉谷",river.exit_to_valley.bind(q.search==3)])
 choices.append(["看祈水牌",shrine.bind("prayer")])
 choices.append(["告辞",back])
 speak(15,"听，铃一响，巷子里就有人来帮我收晾在门口的香。" if q.bell==5 else "这根绳子本来拴着一只小铃。上游水涨，我一摇，大家便知道该往高处走了。",choices)

func inn():
 var choices=[["投宿 · 二十文",sleep_here],["打听近事",rumour]]
 if g.party_size()>1: choices.append(["和同伴坐坐",at_table.bind(river.companions()[0])])
 choices.append(["吃食与客房",open.bind("shop",0)])
 var line1="楼上还有间靠水的房，推开窗就能看见石桥。"
 if river.period==1: line1="吴先生又开讲了。趁邱三还没接话，赶紧挑个位子。"
 elif river.period==3: line1="灶上还有一锅酒酿圆子，过了桥闻见香味，就知道你该回来了。"
 if q.search==5 and q.supper_day==river.day: line1="方家的灯还亮着。明儿一早，桥头准又多一个背篓的小子。"
 speak(0,line1+"　住到明早，同行的人也都能歇足。",choices,"沈婆婆 · 铜钱 %d"%s.cash)

func sleep_here():
 if s.cash<20: return say("投宿要二十文。只想等时辰，在街边按 Tab 即可。")
 if g.modules.echoes.lodging(): return
 g.stay()
 back()

func rumour():
 var tip="方嫂今儿在河边等人。入了夜，去南街织户小院找她就好。"
 if q.search in [1,2,3,4,5]: tip=river.logs()[0][1]+"，这是方家托人捎来的话。"
 elif q.search>=6: tip="方家院里的饭桌越换越大。如今我做了新菜，也想端过去挤一挤。"
 elif s.step>=35: tip="你们不在的这些日子，好些人都来借窗边的位子，望着桥头。"
 elif s.step>=5: tip="守灯人换了新灯油。你们从山里回来那晚，他一宿都没合眼。"
 if river.wet: tip+="　这阵雨来得巧。听，檐下又有人拌嘴了。"
 else: tip+="　再往东走走，永安当铺有张压了七年的当票。"
 speak(0,tip,[["再坐一会儿",inn],["出门去看看",town.enter.bind(0)]])

func at_table(h):
 var guests=river.companions()
 if h not in guests: return back()
 var title=["沈听澜","林月棠","谢寒川","陆昭宁"][h]
 var first=not h in q.talked
 river.remember(q.talked,h)
 var body=["我小时候总趴在这扇窗边写字，笔一搁，就用剩下的墨画桥下的小船。","你记不记得那盏漂反了的河灯？我以为它认得路，跟着跑了两里。后来才看见，灯底卡了条小鱼。","你点的那壶酒我没动。碗里的酒少了……是我拿来烫杯，烫了三回。","这窗子有一格的花样画反了。我住第一晚就发现了，没舍得告诉婆婆。"][h]
 if not first: body=["下次来，看我给你画一条船。","今晚去桥上吧。我想再看一回。","今日倒是有两只杯子了。","你也看出来了？别说，给下一个人找。"][h]
 if s.step>=35: body=["我以前总想看看河那头。真走出去，最常想起的却是这扇窗。","从前盼着每夜都有灯可放。如今你我能在这儿安安稳稳坐着，我倒希望今夜就这么过。","最远那张桌子我一直替你们占着。小二问有几位，我还是照从前报的。","刚才经过窗下，听见里头有人笑。我一下没想起来，我们已经到家了。"][h]
 var choices=[["把茶推给对方",pour.bind(h)],["听她说完" if h in [1,3] else "听他说完",back]]
 if g.party_size()>2: choices.append(["换个座位",at_table.bind(guests[(guests.find(h)+1)%guests.size()])])
 speak(-1,body,choices,title+" · 窗边",-1,h)

func pour(h):
 q.hearth=h
 river.mark("窗边的茶凉了，又续了一壶。")
 speak(-1,["听澜用两指拢起一小撮茶末。推一推，就成了座远山。","月棠把两根筷子搭在碗沿，敲了半支曲子。后半支，你替她接上了。","寒川看了看杯子，笑了一下，伸手替你把窗户关上。","昭宁用指尖蘸了茶水，在桌上把画反的那朵花又画了一遍。"][h],[["且坐片刻",back]],"临水客栈 · 茶未凉",23)

func listen_rain():
 var words="方嫂说这场雨能下一宿。卢老爹说等豆花凉了就晴，怕我吃白食，硬让我把碗捂在手上。"
 if q.rain_chat: words="太阳一出来，他还真把那碗豆花送我了。凉的。"
 if not q.rain_chat:
  q.rain_chat=true
  river.mark("在檐下听邱三与街坊打赌。")
 speak(11,words,[["听听檐雨",rain_answer],["先走一步",back]])

func rain_answer():
 speak(-1,"瓦沟里积了一颗水珠，迟迟不掉。邱三悄悄把碗往里挪了一寸。",[["抖开油纸伞",back]],"檐下")

func on_the_bank():
 var body="酒醒得早，就替我闺女接趟船。她怕客人踩湿鞋，非叫我把跳板擦干。"
 if river.period==2: body="河边石板叫日头晒了一天。光脚踩上去，烫得你能跳过半条街。"
 if q.story==1: body="捞鞋那段，你也信？我往河里扔的是只草鞋。塞进袖子里带回家的，是只小得不能再小的绣鞋。"
 if q.story==2: body="那就是她的船。瞧见没？船头多了个小木匣，给过河的娃娃放鞋的。"
 speak(11,body,[["再陪他走一段",alongside],["去赶船",to_boat]])

func alongside():
 speak(11,"邱三走得很慢。遇见一道石缝，他就伸脚，把夹在缝里的小石头拨到路边。",[["陪他走到岸边",back]],"东埠 · 石缝")

func to_boat():
 back()
 town.find("boat")

func tale(arg):
 if arg=="drinker":
  var hint="我闺女还惦记着那班船。先生可讲不清她为什么光着脚，你听我补两句。" if q.story==1 else "你等他讲到「水里的月亮」就咳一声。每回到这儿他就收钱，可我知道下半折。"
  return speak(11,hint,[["接着听" if q.tale_part else "听吴先生开讲",tell.bind(q.tale_part)],["不揭他的短",back]])
 if town.room!=1: return speak(10,"午后去客栈听书罢。替我占个靠窗的位子，也替邱三占一个。没了他，书讲起来怪冷清。")
 tell(q.tale_part)

func tell(part_no):
 var repeat=q.story==1
 q.tale_part=part_no if part_no<3 else 0
 var cast=[10,11,10,11]
 var story=["却说那书生过桥，看见两个月亮。天上一个，水里一个。他把衣裳一撩，偏要捞水里那个——","咳！他掉了两文钱，摸黑下去捡！还捡了一只我的鞋。","……岸上的醉汉只剩一只鞋，竟也不去找。诸位猜他为何不去？","我把另一只也扔了。下雨泥深，赤脚走得快。后来，还是那书生把鞋送回了我家。"]
 if repeat: story=["这回说那七年前的末班船。最后靠岸的是个孩子，两只脚都是光的。","别又看我。那是我闺女。","小姑娘把鞋让给了一个陌生人，自己踩着爹的脚背走过石桥。","如今她的鞋比我还大了。先生，今儿这壶茶算我的。"]
 if part_no==0: g.modules.music.chime("clap29")
 if part_no==3:
  q.story=2 if repeat else 1
  var note="吴先生讲完了《"+("末班船" if repeat else "捞月")+"》，邱三也讲完了他的。"
  if "云桥 · "+note not in x.story.history: river.mark(note)
  else: save()
 var choices=[["且听下文",tell.bind(part_no+1)],["先去赶路",back]] if part_no<3 else [["替二位添茶",finish_tale],["散场",back]]
 speak(cast[part_no],story[part_no],choices)

func finish_tale():
 speak(10,"你还肯添茶，我就再讲一折。等他喝完这杯，我们再开场。",[["再听一折",tell.bind(0)],["改天再来",back]])

func watch_lights():
 var body="我跟顾伯说好了，他巡完一趟街，我放一盏灯。你也来呀。"
 if x.story.child: body="上回你替我捞风筝，这回我替你看着灯。顺着水走就行，不会再卡在桥底了。"
 if q.lantern: body="我认得你那盏！它在岸边转了两个圈才走。它肯定是回头看你呢。"
 speak(5,body,[["去桥边",watch_bridge],["陪她站一会儿",back]])

func watch_bridge():
 back()
 town.find("float")

func lantern(arg):
 if arg=="lanterns": return speak(15,"我正把花瓣一片片扣好。入夜你再来，桥头和码头边都能放灯。")
 if q.lantern:
  return inspect(9,"河上的灯","近岸那盏灯打了个旋。灯心里的小纸条依稀还看得清，「"+LANTERN[q.lantern]+"」。",2)
 speak(-1,"一盏还没写愿笺的灯，轻轻碰了碰石阶。",[["渡船平安",wish.bind(1)],["故人早归",wish.bind(2)],["与君长伴",wish.bind(3)],["静静看看",back]],"河灯 · 寄愿",2)

func wish(id):
 if q.lantern: return
 q.lantern=id
 river.mark("在河边放了一盏灯。"+LANTERN[id]+"。")
 speak(-1,"「"+LANTERN[id]+"。」灯往岸边靠了两次，终于追上了前面那片灯影。",[["目送它远去",back]],"河灯 · 愿笺",2)

func stall():
 var slot=river.period
 if not river.can_buy_food(): return back()
 var f=river.FOOD[slot]
 var body=f[4]+"　"+d.bagItems[36+slot].desc+"。　每份 %d 文，行囊里有 %d 份。"%[f[1],s.items[36+slot]]
 speak(6,body,[["买一份",buy.bind(slot)],["下顿吃什么",menu],["改日再来",back]],f[0]+" · 铜钱 %d"%s.cash,slot+4)

func buy(slot):
 river.buy_food(36+slot)
 stall()

func menu():
 speak(6,"天一亮在桥头吃豆花，巳时去东埠挑花馍。日头偏西回桥头吃鱼，入夜了就去客栈喝圆子。下雨时午饭挪去茶馆，晚饭挪去客栈。",[["再看看",stall],["多谢",back]])

func identify(delta):
 if delta==0:
  herb=0
  for i in range(HERBS.size()):
   if s.items[HERBS[i]]>0:
    herb=i
    break
 else: herb=cycle(herb+delta,HERBS.size())
 var id=HERBS[herb]
 var result=d.recipes28[str(id)]
 var title=d.bagItems[id].name+" × %d"%s.items[id]
 var can=s.items[id]>0
 var choices=[["换一味",identify.bind(1)],["配一份" if can else "去药柜",mix.bind(id) if can else open.bind("shop",4)],["药铺买卖",open.bind("shop",4)],["告辞",back]]
 speak(4,HERB_TALES[herb]+"　这一味可配成「"+d.bagItems[result].name+"」，"+d.bagItems[result].desc+"。",choices,"苏禾 · "+title,10)

func mix(id):
 if id not in HERBS or s.items[id]<=0: return
 g.consume(id)
 identify(0)
