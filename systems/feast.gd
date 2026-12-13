extends "res://systems/page.gd"
## 一盏人间。七席与正传的七次抉择相连，席间对白由已保存的选择生成。
const DIR=[-3,1,3,-1]
const CLOSE=["桥头的灯一明一暗。大家把桌子抬到了桥头，陪守灯人一起守岁。","一阵风来，老渡口的两株柳树把影子投进汤碗。","七个人都从自家窗上拆了一截蓝线，合在一起，刚好够串起一桌的灯。","一双手捞葱，一双手添葱。婆婆扭头笑道，连面都要坨了，你们俩还没吵完！"]
var view="home"
var guest=0
var mark=-1
var hint=-1
var table=-1
var iv: Dictionary:
 get: return x.invites
var card: Dictionary:
 get: return iv.rows[guest]
var q: Dictionary:
 get: return d.tales20[guest]
var path:
 get: return d.paths20[guest]
var joined: int:
 get: return iv.rows.filter(func(item):return item.end>=0).size()

func enter(arg):
 home()
 if arg is int: place(arg)

func home():
 view="home"

func back():
 match view:
  "home":super.back()
  "frame","choose":place(guest)
  "skip":problem()
  _:home()

func click(_at,b,pressed):
 if pressed and b==MOUSE_BUTTON_RIGHT: back()

func key(k):
 if k==KEY_ESCAPE: return back()
 if view=="place" and k in range(KEY_1,KEY_3+1): return look(k-KEY_1)
 if view=="frame":
  if k in range(KEY_1,KEY_9+1): move(k-KEY_1)
  if k==KEY_H: nudge()
 if view=="table" and k in range(KEY_1,KEY_7+1): feast(k-KEY_1)

func can(i):
 return i==0 or (s.phase==7 and s.step>d.vows13[i])

func remembered():
 if s.step<=d.vows13[guest]: return "我们这儿，下雨天借伞不收钱。只是你还伞的时候，得讲一个路上的故事。"
 var i=x.chronicle.ending if guest==6 else x.chronicle.decisions.get(str(d.vows13[guest]),0)
 return q.reply[i] if i in range(q.reply.size()) else q.reply[0]

func place(i):
 guest=i
 mark=-1
 view="place" if can(i) else "locked"

func look(i):
 if view!="place": return
 mark=i
 card.seen|=1<<i
 save()
 g.modules.music.chime("turn",0.89+i*0.15)

func problem():
 if card.seen!=7: return
 if card.solved: return decision()
 view="frame"
 hint=-1

func shift(i,j):
 if (i%3==0 and j==3) or (i%3==2 and j==1): return -1
 var k=i+DIR[j]
 return k if k in range(9) else -1

func toggle(mask,n):
 mask^=1<<n
 for i in range(4):
  var k=shift(n,i)
  if k>=0: mask^=1<<k
 return mask

func glow():
 var on=0
 if path==null:
  for j in range(9): on|=card.grid[j]<<j
  return on
 var todo=[path[0]]
 while todo:
  var j=todo.pop_back()
  if on&(1<<j): continue
  on|=1<<j
  for i in range(4):
   if not card.grid[j]&(1<<i): continue
   var k=shift(j,i)
   if k>=0 and card.grid[k]&(1<<((i+2)%4)): todo.append(k)
 return on

func full():
 if path==null: return 511
 return path.reduce(func(bits,k):return bits|(1<<k),0)

func nudge():
 if path!=null:
  for i in range(path.size()):
   var j=path[i]
   var mask=0
   if i>0: mask|=1<<DIR.find(path[i-1]-j)
   if i<path.size()-1: mask|=1<<DIR.find(path[i+1]-j)
   if card.grid[j]!=mask:
    hint=j
    return
 else:
  var on=glow()
  for bits in range(1,512):
   var mask=on
   var first=-1
   for i in range(9):
    if bits&(1<<i):
     if first<0: first=i
     mask=toggle(mask,i)
   if mask==511:
    hint=first
    return

func move(n):
 if view!="frame" or card.solved or n not in range(9): return
 if path!=null:
  var v=card.grid[n]
  if not v:return
  card.grid[n]=((v<<1)&15)|(v>>3)
 else:
  var bits=toggle(glow(),n)
  for i in range(9): card.grid[i]=(bits>>i)&1
 card.moves+=1
 hint=-1
 card.solved=glow()==full()
 save()
 g.modules.music.chime("confirm" if card.solved else "turn",0.65+n*0.087)

func reset():
 if card.solved: return
 card.grid=d.initial.invites.rows[guest].grid.duplicate()
 card.moves=0
 hint=-1
 save()

func ask():
 if view=="frame" and card.seen==7 and not card.solved: view="skip"

func assist():
 if view!="skip" or card.seen!=7: return
 card.solved=true
 card.help=true
 save()
 decision()

func decision():
 if not card.solved: return
 view="letter" if card.end>=0 else "choose"

func choose(i):
 if view!="choose" or not card.solved or card.end!=-1: return
 card.end=i
 s.dust+=18
 s.cash+=60
 save()
 g.modules.music.chime("confirm")
 view="letter"

func feast(i=-1):
 if joined<7: return say("七张请帖备齐便可开席")
 table=i
 if not iv.served:
  iv.served=true
  s.dust+=155
  s.cash+=360
  save()
  g.modules.music.chime("win")
 view="table"

func window(title,w=767,h=662):
 cover("feast20",VIEW)
 shade_rect(VIEW,Color("22162aaa"),Color("2e1527da"))
 var r=Rect2((1280-w)/2.0,(720-h)/2.0,w,h)
 g.draw_rect(r.grow(4),Color("150f1f55"))
 shade_rect(r,Color("2c2131fc"),Color("502331f9"),true)
 g.draw_rect(r,Color("dfc692a9"),false,1)
 g.draw_rect(r.grow(-5),Color("b8806780"),false,1)
 center("—   "+title+"   —",r.position.x,r.position.y+49,w,26,GOLD)
 center("×",r.end.x-44,r.position.y+36,36,24,GOLD)
 g.hit(Rect2(r.end.x-49,r.position.y+5,44,42),back)

func art(i,r):
 part("loom20" if i<4 else "wish20",i%4,2,2,r)
 g.draw_rect(r,Color("c29a72aa"),false,1)

func draw():
 match view:
  "home": invitations()
  "place": location()
  "frame": loom()
  "choose","letter": letter()
  "locked","skip": dialog()
  "table": guests()

func invitations():
 window("一 盏 人 间")
 var banner=Rect2(290,105,700,125)
 cover("feast20",banner,Color.WHITE,Vector2(0.5,0.28))
 shade_rect(banner,Color("1f0f1a11"),Color("29142af4"))
 label("云桥春宴　·　已邀 %d / 7"%joined,309,189,20,GOLD)
 label("你在问道长生做过的抉择，故人都还记得。",309,214,14,WHITE)
 for i in range(8):
  var left=290+355*(i%2)
  var y=248+90*(i/2)
  var box=Rect2(left,y,345,82)
  var title="桃花入席"
  var msg="赴宴 · 七人同席" if joined==7 else "再请 %d 位故人"%(7-joined)
  var active=i==7 or can(i)
  if i<7:
   var t=d.tales20[i]
   var a=iv.rows[i]
   title=t.name
   msg="已赴约 · "+t.gift if a.end>=0 else g.CAST[t.who]+"　"+("待商量" if a.solved else t.task if a.seen==7 else "待寻访") if active else "待完成「"+d.scenes9[d.vows13[i]].title+"」"
  g.draw_rect(box,Color("ffffff0d"))
  art(i,Rect2(left+6,y+6,108,70))
  label(title,left+127,y+36,16,GOLD)
  label(msg,left+127,y+60,14,WHITE)
  if not active: g.draw_rect(box,Color("1a182c88"))
  g.draw_rect(box,GOLD if box.has_point(mouse) else Color("d2a07880"),false,1)
  g.hit(box,feast if i==7 else place.bind(i))
 choice("去做序章" if s.phase<7 else "查看主线",462,624,122,open.bind("chapters"),false,37,16)
 choice("图解",597,624,83,open.bind("manual",17),false,37,16)
 choice("回到旅途",692,624,124,back,true,37,16)

func location():
 window(q.name,805,666)
 var r=Rect2(272,95,736,305)
 art(guest,r)
 g.draw_rect(Rect2(289,345,142,38),Color("24172cde"))
 center(q.site,289,371,142,18,GOLD)
 for i in range(3):
  var a=q.spots[i]
  spot(r.position+r.size*Vector2(a[0],a[1])*0.01,str(i+1),look.bind(i),mark==i or not (card.seen&(1<<i)),18)
 var msg=q.intro if mark<0 else "【"+q.spots[mark][2]+"】"+q.spots[mark][3]
 text(msg,277,436,725,18,WHITE)
 g.modules.seasons.portrait(q.who,Rect2(283,497,86,86))
 text(remembered(),393,530,594,18,GOLD)
 choice("请帖簿",476,616,130,home)
 if card.seen!=7: center("寻访 %d / 3"%[range(3).filter(func(i):return card.seen&(1<<i)).size()],624,643,187,18,WHITE)
 else: choice("重读请帖" if card.end>=0 else "商量" if card.solved else q.task,627,616,181,problem,true)

func loom():
 window(q.task,820,554)
 var bits=glow()
 for n in range(9):
  var r=Rect2(280+n%3*111,179+n/3*111,103,103)
  var on=bits&(1<<n)
  var ink=GOLD if on else Color("97869a")
  g.draw_rect(r,Color("764036" if on else "2d2132"))
  g.draw_rect(r,Color("91eadd") if hint==n else GOLD if r.has_point(mouse) else Color("c1927388"),false,4 if hint==n else 1)
  var mid=r.get_center()
  if path!=null:
   for j in range(4):
    if card.grid[n]&(1<<j): g.draw_line(mid,mid+Vector2.from_angle((j-1)*PI/2)*52,ink,5,true)
   if n in [path[0],path[-1]]:
    g.draw_circle(mid,19,Color("35242f"),true,-1,true)
    center("起" if n==path[0] else "终",r.position.x,mid.y+6,103,19,GOLD)
   elif card.grid[n]: g.draw_circle(mid,6,ink,true,-1,true)
  else:
   if on: g.draw_circle(mid,37,Color("ffd89833"),true,-1,true)
   center("灯",r.position.x,mid.y+10,103,30,ink)
  if not card.solved: g.hit(r,move.bind(n))
 label("第 %d 席　·　已经动了 %d 步"%[guest+1,card.moves],653,228,17,WHITE)
 label("光已经传到彼岸" if card.solved else "请碰一碰亮框的那格" if hint>=0 else "一线穿云" if path!=null else "明暗相生",653,282,23,GOLD)
 text("转动线段，让起点、终点和沿途所有格子连成一条金线。" if path!=null else "按下一盏灯，自己与上下左右的灯一同明暗翻转。点亮全部九盏。",653,342,340,19,WHITE)
 text("点击格子或按数字 1～9，按从左到右、从上到下排序。",653,446,340,17,GOLD)
 if card.solved:
  choice("和"+g.CAST[q.who]+"商量",457,556,188,decision,true)
  choice("回到现场",660,556,149,back)
 else:
  choice("提示一步",351,556,142,nudge,true)
  choice("重来",507,556,97,reset)
  choice("请同伴代劳",619,556,164,ask)
  choice("回到现场",798,556,139,back)

func dialog():
 if view=="locked":
  window("故人尚未归来",635,304)
  var step=d.scenes9[d.vows13[guest]]
  text("完成主线「"+step.name+" · "+step.title+"」的抉择后，这位故人就会出现在请帖簿。",372,341,537,19,WHITE)
  choice("请帖簿",470,427,156,home)
  choice("查看主线",647,427,164,open.bind("chapters"),true)
 else:
  window("请同伴帮忙？",608,277)
  text("同伴会替你完成余下的机关，故事和奖励都保留。",400,348,501,19,WHITE)
  choice("再试一会",469,408,155,problem)
  choice("请同伴代劳",643,408,169,assist,true)

func letter():
 var done=view=="letter"
 window(q.gift if done else "有一事请教",760,544)
 art(guest,Rect2(294,159,692,176))
 if done:
  var answer=q.options[card.end]
  label(g.CAST[q.who]+"　·　"+answer[0],309,382,18,GOLD)
  text(answer[1],309,425,665,19,WHITE)
  center("已赠星砂 18　铜钱 60　"+("同伴相助" if card.help else "%d 步"%card.moves),290,523,701,16,GOLD)
  choice("请帖簿",474,557,150,home,true)
  choice("前往春宴",642,557,160,feast,false,39,17,joined==7)
 else:
  g.modules.seasons.portrait(q.who,Rect2(309,370,97,97))
  text(q.voice,433,408,539,20,GOLD)
  for i in range(2): choice(q.options[i][0],337+308*i,528,296,choose.bind(i),not i)

func guests():
 window("桃花入席" if table<0 else g.CAST[d.tales20[table].who],822,602)
 var r=Rect2(264,130,752,298)
 cover("feast20",r)
 g.modules.seasons.petals(0,r,elapsed,15)
 shade_rect(Rect2(264,275,752,153),Color("2a111e00"),Color("29192aff"))
 var words=CLOSE[x.chronicle.ending] if table<0 else d.tales20[table].options[iv.rows[table].end][2]
 text(words,295,375,699,20,WHITE)
 for i in range(7):
  var rect=Rect2(294+i*101,451,83,83)
  g.modules.seasons.portrait(d.tales20[i].who,rect)
  g.draw_rect(rect,GOLD if table==i or rect.has_point(mouse) else Color("dfc79755"),false,2)
  g.hit(rect,feast.bind(i))
 center("点一位客人，听听他们的近况。首次开席赠星砂 155、铜钱 360。",269,569,741,17,GOLD)
 choice("请帖簿",481,594,144,home)
 choice("桃花入席",642,594,159,feast,true)
