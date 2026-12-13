extends "res://systems/page.gd"
## 栖云小筑。座位、客人和灵兽都从存档读取，重读旧笺保留当年的选择。
var page=0
var seat=0
var guest=0
var note=0
var pet=0
var retry=false
var shelf=0
var h: Dictionary:
 get: return x.house
var shop:
 get: return g.modules.shop
var familiar: Array:
 get: return d.familiars[pet]
var friend: Dictionary:
 get: return h.pets[pet]

func enter(arg):
 if arg is int:
  pet=arg
  retry=false
  page=10
 elif arg=="pets": see_pet(maxi(h.follows,0))
 else: page=0

func set_page(i):
 page=i

func key(k):
 match k:
  KEY_F,KEY_ESCAPE: back()
  KEY_LEFT,KEY_RIGHT:
   var change=-1 if k==KEY_LEFT else 1
   if page<7: set_page(cycle(page+change,7))
   elif page==9: see_pet(cycle(pet+change,6))
  KEY_1,KEY_2:
   if page==10: tame(k-KEY_1)
   if page==8: write(k-KEY_1)

func back():
 if page==8: page=7
 elif page==7: page=5
 elif page in [1,2,3,4,5,6,9]: page=0
 else: super.back()

func report(t):
 save()
 g.modules.music.chime("confirm")
 if t: say(t)

func pick_seat(i):
 seat=i
 page=4

func decorate(i):
 if not i in h.decor:
  if not shop.payment(d.decor11[i][2]): return
  h.decor.append(i)
 var before=h.slots[seat]
 if i in h.slots: h.slots[h.slots.find(i)]=-1
 if before!=i: h.slots[seat]=i
 report(d.decor11[i][1] if before!=i else "收起了"+d.decor11[i][0])

func plant(i):
 if h.pots[i]==0:
  if not shop.payment(5): return
  h.pots[i]=1
  report("灵草已种下")
 elif h.pots[i]==3:
  var n=4 if 2 in h.slots else 3
  h.pots[i]=0
  h.harvest+=1
  s.leaf+=n
  report("月露草 +"+str(n))

func water():
 if not h.focus or not (1 in h.pots or 2 in h.pots): return
 h.focus-=1
 for i in range(3):
  if h.pots[i] in [1,2]: h.pots[i]+=1
 report("灵草长了一阶段")

func brew(i):
 var cost=1 if 3 in h.slots else 2
 if i==2 and (h.follows<0 or h.pets[h.follows].xp>=270): return
 if not shop.payment(0,[cost,3,2][i],int(i==2)): return
 s.brew+=1
 match i:
  0:
   s.items[0]+=2
   g.note_item(0)
  1: g.rest()
  2:
   var p=h.pets[h.follows]
   p.xp=mini(270,p.xp+45)
 report(["凝露丹 +2","全队精、神已满","灵兽丹已炼成并喂服"][i])

func rest(i):
 if not h.focus: return
 h.focus-=1
 h.practice+=1
 var n=50 if 1 in h.slots else 35
 s.cult[i]+=n
 if 4 in h.slots:
  for j in h.visitors:
   if j!=i: s.cult[j]+=10
 report(d.people[i]+" 静修 · 修为 +"+str(n))

func invite(i):
 if i in h.visitors: h.visitors.erase(i)
 elif h.visitors.size()<2: h.visitors.append(i)
 else: return
 report(d.people[i]+("搬进了小筑" if i in h.visitors else "回到了镇上"))

func display(id):
 if id in h.altar: h.altar.erase(id)
 elif h.altar.size()<3 and id in s.owned and g.modules.craft.piece(id).star: h.altar.append(id)
 else: return
 report("")

func tea(i):
 if not i in h.visitors: return
 guest=i
 page=7

func allowed(j):
 return str(guest*4+j) in h.letters or [true,s.phase>=5,s.step>=[3,3,12,16][guest],s.step==35][j]

func read(j):
 if not allowed(j): return
 if not h.focus and not str(guest*4+j) in h.letters: return say("灵气不足，正式战斗获胜后再来品茶")
 note=j
 page=8

func echo():
 if note==1: return "桥头那次，你伸手接住了我。" if x.story.bond>=3 else "桥头那次，我们各自走了一段。"
 if note==2:
  var home=x.chronicle.decisions.get("2",-1)==0
  return ["送阿满回家时，他一直没敢说。" if home else "追镜像那日，阿满跑丢了鞋。","阿满一路被护送回来，还嚷着要上山。" if home else "你追去竹林后，阿满常常跑来找我。","谢谢你把记忆分给我。" if x.chronicle.decisions.get("11",-1)==0 else "我听了你的话，试着放下旧灯。","你见过渡口那枚朱雀印了吧。"][guest]
 if note==3:
  return ["守灯那天以后，每逢天亮，桥头便多了两碗面。","桥索落水以后，柳梢上多了许多纸燕子。","蓝线系上了家家户户的窗棂。","客栈里，两个声音都答应了一声。"][x.chronicle.ending]
 return ""

func write(decision=-1):
 if not h.focus or not guest in h.visitors: return
 var id=str(guest*4+note)
 if decision>=0 and (id in h.letters or not allowed(note)): return
 h.focus-=1
 var n=25 if 0 in h.slots else 12
 s.cult[guest]+=n
 for i in range(6):
  var pair=d.pairs10[i]
  if guest in pair and pair[1-pair.find(guest)] in s.party: x.union.bond[i]=mini(99,x.union.bond[i]+1)
 if decision>=0:
  h.letters[id]=decision
  if h.letters.size()==16:
   s.dust+=200
   return report("十六笺集齐 · 星砂 +200")
 report(("茶笺已收藏 · " if decision>=0 else "")+"修为 +%d　同队好感 +1"%n)

func see_pet(i):
 page=9
 pet=i

func tame(decision):
 var dest=g.xy(d.lairs11[pet])
 if friend.caught or s.area!=familiar[1] or x.story.room>=0: return
 if g.pos().distance_to(dest)>72:
  g.resume_field()
  return g.modules.land.pursue(dest,"wild22:"+str(pet))
 if decision!=familiar[7]:
  retry=true
  return
 if not s.items[0]: return say("缺一枚凝露丹。到药铺或洞府炼制后再回来。")
 s.items[0]-=1
 friend.caught=true
 h.follows=pet
 page=9
 report(familiar[0]+"已与你结缘")

func follow():
 if not friend.caught: return
 h.follows=-1 if h.follows==pet else pet
 report("灵兽回到洞府" if h.follows<0 else "同行 · "+familiar[0])

func feed():
 if not friend.caught or not s.items[0] or friend.xp>=270: return
 s.items[0]-=1
 friend.xp=mini(270,friend.xp+15)
 report("灵兽成长 +15")

func can_evolve():
 return friend.caught and friend.form<2 and friend.xp>=(60 if not friend.form else 180)

func evolve():
 if not can_evolve(): return
 var cost=55 if friend.form else 25
 if s.dust<cost or not shop.payment(0,0,1+friend.form): return say("进化材料不足")
 s.dust-=cost
 friend.form+=1
 report("进化 · "+grade(pet))

func grade(i):
 return ["幼灵","通灵","化形"][h.pets[i].form]

func track():
 if not friend.caught: track_wild(familiar[1],d.lairs11[pet],familiar[0])

func track_wild(area,obj,name_text):
 if area>=4 and not g.modules.realm.known(area): return say("需先取得上一层灵印")
 if area>0 and area<3 and s.area!=area and not g.laboratory and g.count_done(area-1,9)<2: return say("先去"+d.names[area-1]+"点亮灵台，再进山门")
 if x.story.room>=0: g.modules.town.enter(-1)
 if area!=s.area:
  g.visit(area)
  g.prepare()
 g.resume_field()
 if g.modules.land.pursue(g.xy(obj),"wild%d:%d"%[obj.type,obj.index]): say("正在寻访 · "+name_text+"　遇敌后可回洞府继续追踪")

func walk(length):
 var i=h.follows
 if i<0: return
 h.scent+=length*(1+0.25*h.pets[i].form)
 if h.scent<1000: return
 h.scent-=1000
 h.finds+=1
 var gem=randi()%5
 h.gems[gem]+=1
 s.dust+=6
 var zone=x.world[s.area]
 var boxes=g.objects.filter(func(o):return o.type==16 and not o.id in zone.found)
 boxes.sort_custom(func(v,w):return g.pos().distance_to(g.xy(v))<g.pos().distance_to(g.xy(w)))
 if boxes: zone.found.append(boxes[0].id)
 report(d.familiars[i][0]+"发现 "+d.gems11[gem][0]+"石与星砂 × 6"+("，地图已标出藏匣" if boxes else ""))

func tail(pos):
 var j=h.follows
 var side=74+7*h.pets[j].form
 var shift=Vector2(sin(g.heading*PI/4),-cos(g.heading*PI/4))*67
 if abs(shift.x)<23: shift.x=49
 var pt=pos-shift-Vector2(0,side*0.46+5*sin(elapsed*4))
 part("pets",j,3,2,Rect2(pt-Vector2.ONE*side/2,Vector2.ONE*side))

func draw():
 if page==10: return meeting()
 if page==9: return pet_book()
 if page==8: return paper()
 if page==7: return letters()
 shell("栖 云 小 筑",816,614)
 for j in range(7):
  var r=Rect2(260+j*110,126,105,34)
  if j==page: g.modules.cloud.gradient("cottage",r,[Color("f4da9d"),Color("dda863")],1)
  else:
   g.draw_rect(r,Color("265058cc") if r.has_point(mouse) else Color("091c22bb"))
   g.draw_rect(r,Color("ae936563"),false,1)
  center(d.scenes11[j],r.position.x,149,105,16,INK if j==page else GOLD)
  g.hit(r,set_page.bind(j))
 cover("home",Rect2(260,171,762,382))
 for i in range(h.altar.size()):
  var id=h.altar[i]
  var p=Vector2(415+52*i,235)
  g.gear_icon(id,p,47)
  g.hit(Rect2(p-Vector2.ONE*25,Vector2.ONE*50),open.bind("forge",id))
 for i in range(3):
  var p=[Vector2(483,430),Vector2(650,445),Vector2(837,430)][i]
  if h.slots[i]>=0:
   part("furniture",h.slots[i],3,2,Rect2(p-Vector2(80,88),Vector2(160,106)))
  else:
   g.draw_circle(p,18,Color("140e08ce"),true,-1,true)
   center("＋",p.x-20,p.y+8,40,21,GOLD)
  if i==seat and page==4: g.draw_arc(p,22,0,TAU,36,GOLD,2,true)
  g.hit(Rect2(p-Vector2(72,60),Vector2(144,84)),pick_seat.bind(i))
 for j in range(h.visitors.size()):
  var i=h.visitors[j]
  var pos=Vector2(548+193*j,363)
  g.modules.arena.person(i,0,pos,124,1)
  g.modules.arena.tab(d.people[i],Rect2(pos.x-47,pos.y-7,94,28),tea.bind(i))
  g.hit(Rect2(pos-Vector2(60,125),Vector2(120,134)),tea.bind(i))
 for i in range(6):
  if not h.pets[i].caught: continue
  var r=Rect2(399+i*83,472+4*sin(i+elapsed*3),79,79)
  part("pets",i,3,2,r)
  g.hit(r,see_pet.bind(i))
 g.modules.arena.tab("药圃　%d/3"%h.pots.count(3),Rect2(295,469,104,32),set_page.bind(1))
 g.modules.arena.tab("炼丹炉",Rect2(911,307,74,32),set_page.bind(2))
 g.modules.arena.tab("藏珍阁",Rect2(334,232,74,32),set_page.bind(6))
 g.modules.arena.tab("静修 · %d"%h.focus,Rect2(596,208,91,32),set_page.bind(3))
 console()
 shop.wallet(644)

func console():
 var hint=""
 match page:
  0:
   label("松下无人，只有泉声。" if h.follows<0 else d.familiars[h.follows][0]+"在窗边等你。",260,579,16,GOLD)
   label("灵兽 %d/6　同住 %d/2　神器 %d/3　灵气 %d/6"%[h.pets.filter(func(p):return p.caught).size(),h.visitors.size(),h.altar.size(),h.focus],260,607,15,WHITE)
   choice("灵兽谱",585,576,105,see_pet.bind(maxi(0,h.follows)),true,37,16)
   choice("琢玉阁",703,576,101,open.bind("forge",s.wear[s.lead][0]),false,37,16)
   choice("观鱼池",817,576,101,open.bind("fish","pond"),false,37,16)
   choice("离开",930,576,89,back,false,37,16)
  1:
   for i in range(3):
    var n=h.pots[i]
    choice(["播种 · 5 钱","萌芽 · 1/3","含苞 · 2/3","收获月露草"][n],295+161*i,561,153,plant.bind(i),n==3,35,16,n==3 or (n==0 and s.cash>=5))
   choice("引灵浇灌 · 1 灵气",781,561,192,water,false,35,16,h.focus>0 and (1 in h.pots or 2 in h.pots))
   hint="正式战每胜一次，灵草长一阶段。浇灌让所有幼苗提前长一阶段。成熟可得 %d 株。"%(4 if 2 in h.slots else 3)
  2:
   var cost=1 if 3 in h.slots else 2
   choice("凝露丹 × 2 · 月露草 "+str(cost),303,561,223,brew.bind(0),false,35,16,s.leaf>=cost)
   choice("全队恢复 · 月露草 3",534,561,209,brew.bind(1),false,35,16,s.leaf>=3)
   choice("灵兽丹 · 草 2 矿 1",751,561,202,brew.bind(2),false,35,16,s.leaf>=2 and s.ore and h.follows>=0 and h.pets[h.follows].xp<270)
   hint="凝露丹可在战斗中使用或喂养灵兽。灵兽丹炼成即喂给同行灵兽，成长 +45。"
  3,5:
   for i in range(g.party_size()):
    var on=i in h.visitors
    var action=("送别" if on else "邀请") if page==5 else "静修"
    choice(d.people[i]+" · "+action,640-g.party_size()*89+178*i,561,170,rest.bind(i) if page==3 else invite.bind(i),false,35,16,h.focus>0 if page==3 else on or h.visitors.size()<2)
   hint="至多两人同住。点屋内同伴读茶笺。首读或小坐花一缕灵气，增加修为和同队好感。" if page==5 else "每次消耗一缕灵气，获得 %d 修为。正式战斗胜利积攒灵气，最多存六缕。已静修 %d 次。"%[50 if 1 in h.slots else 35,h.practice]
  4:
   for i in range(6):
    var left=264+i*126
    var active=h.slots[seat]==i
    var caption="收起" if active else "移到此处" if i in h.slots else "放置" if i in h.decor else str(d.decor11[i][2])+" 钱购置"
    var r=Rect2(left,557,120,48)
    g.draw_rect(r,Color("645036" if active else "112f34"))
    part("furniture",i,3,2,Rect2(left+2,561,50,37))
    label(d.decor11[i][0],left+52,576,15,GOLD)
    label(caption,left+52,596,13,WHITE)
    g.hit(r,decorate.bind(i))
   hint="当前为"+["左席","中席","右席"][seat]+"。"+(d.decor11[h.slots[seat]][1]+"。" if h.slots[seat]>=0 else "")+"点击室内位置，再选器物。替换的家具会收回。"
  6:
   var list=s.owned.filter(func(i):return h.items.get(str(i),{}).get("star",0)>0)
   shelf=clampi(shelf,0,max(0,list.size()-3))
   if list:
    choice("‹",268,563,38,turn.bind(-3),false,38,18,shelf>0)
    choice("›",967,563,38,turn.bind(3),false,38,18,shelf+3<list.size())
    for i in range(shelf,mini(shelf+3,list.size())):
     var id=list[i]
     var on=id in h.altar
     choice(d.gear[id][0]+(" · 取回" if on else " · 陈列"),316+(i-shelf)*216,563,208,display.bind(id),on,38,16,on or h.altar.size()<3)
    hint="可同时陈列三件觉醒神器。陈列不影响穿戴。"
   else:
    choice("前往寒渊",498,562,130,open.bind("frost"),false,35,16)
    choice("查看装备",643,562,130,open.bind("forge"),false,35,16)
    hint="尚无觉醒神器。先用龙鳞觉醒飞霜剑或其他珍品，便能放入藏珍阁。"
 if hint: center(hint,255,623,770,15,WHITE)

func turn(j):
 shelf+=j

func letters():
 shell(d.people[guest]+" · 灯下茶笺",728,483)
 g.modules.cloud.face(guest,Rect2(376,198,81,81))
 label("灵气 %d / 6　藏笺 %d / 16"%[h.focus,h.letters.size()],497,229,21,GOLD)
 label("首读获得修为与好感，重读免费。",497,264,17,WHITE)
 for j in range(4):
  var hint=["","序章救援后","完成"+d.scenes9[[2,2,11,15][guest]].title+"后","终章落幕后"][j]
  if allowed(j): hint="回看旧笺" if str(guest*4+j) in h.letters else "品茶 · 一缕灵气"
  var left=313+333*(j%2)
  var y=308+j/2*87
  row("壹贰叁肆"[j]+"　"+d.cups11[guest][j][0],hint,left,y,320,read.bind(j),allowed(j),75)
 choice("返回小筑",431,506,136,back)
 choice("小坐片刻 · 一缕灵气",582,506,245,write,false,39,17,h.focus>0)

func paper():
 var msg=d.cups11[guest][note]
 var answer=h.letters.get(str(guest*4+note),-1)
 var past=h.letters.get(str(guest*4),-1)
 shell(msg[0],823,532)
 g.modules.cloud.face(guest,Rect2(275,196,124,124))
 label(d.people[guest],432,206,23,GOLD)
 var y=251
 if note==3 and past>=0:
  label("初来那日，你说过“"+d.cups11[guest][0][2+past*2]+"”",432,y,17,Color("acd7cc"))
  y+=38
 text(echo()+msg[1],432,y,565,19,WHITE)
 if answer<0:
  for j in range(2):
   choice(msg[2+j*2],268+378*j,432,366,write.bind(j),false,48,17)
 else:
  label("你　“"+msg[2+answer*2]+"”",429,424,18,GOLD)
  text(msg[3+answer*2],429,463,563,18,WHITE)
 choice("查看茶笺",493,540,140,back)
 choice("归舍",646,540,130,set_page.bind(0))

func meeting():
 shell("灵 兽 奇 遇",730,555)
 part("pets",pet,3,2,Rect2(530,142,220,220))
 center(familiar[0],320,379,640,22,GOLD)
 text("它退了半步。慢些，再试一次吧。" if retry else familiar[4],329,426,628,18,WHITE)
 for j in range(2): choice(familiar[5+j],328+319*j,502,305,tame.bind(j),false,42,17)
 center("结缘要赠一枚凝露丹，现有 %d 枚。答错不会消耗。"%s.items[0],329,588,622,17,WHITE)

func pet_book():
 shell("灵 兽 谱",882,605)
 for i in range(6):
  var left=231+138*i
  var r=Rect2(left,133,129,137)
  g.draw_rect(r,Color("544737" if pet==i else "15363b"))
  part("pets",i,3,2,Rect2(left+23,136,83,83))
  center(d.familiars[i][0],left,238,129,16,GOLD)
  center("同行中" if h.follows==i else grade(i) if h.pets[i].caught else d.names[d.familiars[i][1]],left,259,129,14,WHITE)
  g.hit(r,see_pet.bind(i))
 if friend.form: g.modules.cloud.gradient("spiritCloud",Rect2(218,272,301,283),[Color("63d5d983"),Color("3395b000")],2)
 part("pets",pet,3,2,Rect2(233,277,259,259))
 label(familiar[0]+" · "+familiar[2],512,310,23,GOLD)
 text(familiar[3]+"。每三次我方行动助战一次。",512,352,510,17,WHITE)
 if friend.caught:
  var level=mini(10,1+friend.xp/30)
  var form=friend.form
  label(grade(pet)+" · Lv. "+str(level),512,399,19,GOLD)
  meter(676,386,288,10,30 if level==10 else friend.xp%30,30,Color("87dec0"))
  label("成长圆满" if level==10 else "%d / 30　同行胜利 +10　喂养 +15"%(friend.xp%30),512,430,16,WHITE)
  label("化形圆满" if form==2 else "%d 级可进化，消耗 %d 青晶矿、%d 星砂。"%[7 if form else 3,1+form,55 if form else 25],512,461,16,WHITE)
  choice("喂凝露丹 · "+str(s.items[0]),512,488,179,feed,false,39,16,level<10 and s.items[0]>0)
  choice("进化",704,488,110,evolve,false,39,16,can_evolve())
  choice("留在洞府" if h.follows==pet else "同行助战",827,488,159,follow,true)
 else:
  label("栖息于 "+d.names[familiar[1]],512,408,21,GOLD)
  text("点击野外灵兽尝试结缘，记得备一枚凝露丹。秘境需要按顺序开启。",512,448,500,16,WHITE)
  choice("前往寻访",512,498,165,track,true)
 center("同行寻宝 · %d / 1000 里程　已找到 %d 份珍藏　星砂 %d　青晶矿 %d"%[int(h.scent),h.finds,s.dust,s.ore],234,569,812,17,WHITE)
 choice("回洞府",567,592,145,back)
