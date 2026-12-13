extends "res://systems/page.gd"
const BOOK=preload("res://systems/bills.gd").STORIES
const STAGE=17
var town:
 get: return g.modules.town
var river:
 get: return g.modules.river
var land:
 get: return g.modules.land
var chat:
 get: return g.modules.neighbors
var art:
 get: return g.modules.street_art

func install():
 d.places8.append("回澜水台")
 d.parent8.append(9)
 d.walkAreas8.append([[178,477,1090,566],[397,397,1043,610],[514,366,995,698],[622,688,818,968],[528,289,588,403],[959,287,1006,402],[533,257,997,303],[1032,509,1285,552],[1262,402,1413,520]])
 d.walkAreas8[1]=[[112,221,659,363],[243,145,607,411],[598,235,674,314],[148,362,590,412]]
 d.walkAreas8[7]=[[105,241,636,338],[229,159,608,394],[173,318,580,386],[318,369,433,435]]

func tag(i):
 return "bill33_"+str(i)

func state(i):
 return int(s.done.get(tag(i),0))

func places():
 var r=town.room
 if r==9: town.add("boat34",Vector2(1030,591),"渡船 · 回澜水台")
 if r==14 and s.done.has("path34"): town.add("via34",Vector2(1278,254),"藤径 · 水台")
 if r==STAGE:
  town.add("back34",Vector2(217,511),"回东埠")
  town.add("path34",Vector2(1390,409),"穿过月洞门" if s.done.has("path34") else "紫藤深处")
  town.add("show34",Vector2(750,272),"开锣" if s.step>=5 else "戏台旧幕")
  if not s.done.has("gift34"): town.add("gift34",Vector2(722,933),"阶下竹篮")
 for i in range(BOOK.size()):
  var n=state(i)
  if n>=3:
   if i in [1,2,3,5,6,8,9] and r==BOOK[i][1][0]:
    var start=BOOK[i][1]
    river.site("return33_"+str(i),start[1],start[2],"再访 · "+BOOK[i][0])
   continue
  var a=BOOK[i][n+1]
  if r!=a[0]: continue
  var pt=town.project(Vector2(a[1],a[2]))
  var spot=river.site(tag(i),pt.x,pt.y,a[3])
  if a[4]>=0 and r==STAGE:
   spot.face=a[4]
   spot.h=96
  elif a[4]<0: spot.h=45

func act(id):
 match id:
  "boat34": town.enter(STAGE,Vector2(279,514))
  "back34": town.enter(9,Vector2(1014,544))
  "via34": town.enter(STAGE,Vector2(1303,498))
  "path34":
   if not s.done.has(id):
    s.done[id]=true
    river.mark("掀开紫藤帘，石阶通到听风竹径的望江亭。")
   town.enter(14,Vector2(1278,254))
  "gift34":
   s.done[id]=true
   s.items[39]+=2
   river.mark("石阶下捡到两碗温着的酒酿圆子。")
   town.populate()
   say("竹篮里还焐着两份酒酿圆子。")
  "show34": open("neighbors",id)

func talk(id):
 if id=="show34": return curtain()
 if id.begins_with("return33_"):
  var key=int(id.get_slice("_",1))
  var b=BOOK[key]
  var who=b[1][4]
  var replies={
   1:["你看，这药包还没包好，柴倒先送来了。","方嫂送了罐新茶，轮到我欠她的了。"],
   2:["左边这一道歪的？我故意的。师父要在，准能瞧出来。","徒弟昨天终于落了锤。嚯，比我当年敲得还歪。"],
   3:["拓片上的字都快叫我摸平了。你若再碰见他，捎句话，鞋底我管补。","今早有人来取走了当票。出门那几步走得好稳。"],
   5:["我爹连鱼尾巴都舍不得咬，硬是留到了第二天。","周篙今儿又来了。你猜怎么着？他要跟我爹学编篓。"],
   6:["你说我回个好字，是不是又该轮到她写了？","我闺女来信了。别的没问，光问那窝小猫。"],
   8:["妹妹敲筷子比你还快。我得好好练练，才追得上她。","梅花谢了，枝上又发了叶。我想，明春还唱这一折。"],
   9:["架子上空了一格，檐下便少一个等雨停的人。","补过的伞面撑在窗外，方嫂的水波在雨里游。"]}
  return chat.speak(who,replies[key][state(key)-3],[],b[0]+" · "+(river.NAMES[who] if who>=0 else "伞架旁的字条"))
 var i=int(id.get_slice("_",1))
 var n=state(i)
 if n>=3: return chat.back()
 var b=BOOK[i]
 var a=b[1+n]
 var choices=[]
 if n<2: choices.append(["接下此事" if n==0 else "记住线索",advance.bind(i,n,0)])
 else:
  for j in range(2): choices.append([b[4+j][0],advance.bind(i,n,j)])
 choices.append(["稍后再说",chat.back])
 chat.speak(a[4],a[5],choices,b[0]+" · "+(river.NAMES[a[4]] if a[4]>=0 else a[3]))

func advance(i,n,j):
 if state(i)!=n: return
 var b=BOOK[i]
 s.done[tag(i)]=n+1+j
 town.populate()
 if n<2:
  var next=b[n+2]
  var clue=d.places8[next[0]]+" · "+next[3]
  save()
  chat.back()
  say(clue)
  return
 var item=b[6]
 s.items[item]+=1
 river.mark(b[0]+"。"+b[4+j][1])
 chat.speak(-1,b[4+j][1]+"　收下了"+d.bagItems[item].name+"。",[],b[0]+" · 后来")

func logs(rows):
 for i in range(BOOK.size()):
  var n=state(i)
  if n not in [1,2]: continue
  var a=BOOK[i][n+1]
  rows.append([BOOK[i][0],d.places8[a[0]]+" · "+a[3],tag(i),"看线索"])

func clue(id):
 var i=int(id.get_slice("_",1))
 var n=state(i)
 if n not in [1,2]: return
 var a=BOOK[i][n+1]
 if town.room==a[0]:
  g.resume_field()
  town.find(id)
 else:
  var where=d.places8[a[0]]
  if a[0]==17: where="云桥东埠乘船到回澜水台"
  if a[0]>=14 and a[0]<=16: where="东埠水神庙后上山，去"+where
  say(where+" · "+a[3])

func finale(script):
 if state(0)>=3: script.append([1,"阿满敲响了头一面锣。镇子里的人听见了，都知道孩子们回来了。"])
 if state(9)>=3: script.append([1,"你在伞架上看见素衣两字了吧？你娘也在那儿等过一场戏。"])
 script.append([1,"水退了，东埠有船去回澜水台。若不急着赶路，就替我去听一折吧。"])

func curtain():
 if s.step<5: return chat.speak(-1,"幕布卷得高高的。台柱上刻着一条水线，旁边新添一行字，待竹涧水退再开锣。",[],"回澜水台")
 var lines=["第一声锣落下，幕上一只纸燕飞过断桥。桥这头的孩子伸出手，桥那头也伸出一只手。"]
 if state(0)>=3: lines.append("阿满在幕后稳稳歇了一拍，等爹的篙子落在船板上。" if state(0)==3 else "阿满站到台前，抬手一敲。岸边那个拼命鼓掌的人，手上还缠着船绳。")
 if state(4)>=3: lines.append(BOOK[4][state(4)+1][1])
 if state(8)>=3: lines.append("茶娘唱到桥断处，帘外又有个细细的嗓子接了上去。")
 if state(10)>=3: lines.append("乐师一起收了手。风吹过后山的竹子，接住了那一节空白。")
 lines.append("台上的孩子说，我不怕桥断，我怕喊你你听不见。台下一个白发婆婆摘下斗笠。听得见，她说。")
 lines.append("散场锣敲过，周篙的船还在。船头留着两盏灯。" if state(11)==3 else ("一声橹响，满船是笑声。" if state(11)==4 else "众人踏着月色往渡口走。戏台的灯，一盏接一盏地灭了。"))
 verse(lines,0)

func verse(lines,i):
 if i==lines.size():
  if not s.done.has("play34"):
   s.done.play34=true
   river.mark("替沈婆婆听完一折《桥那头》。原来她也在人群里。")
  return chat.back()
 act_index=i
 chat.speak(-1,lines[i],[["下一折" if i+1<lines.size() else "散场",verse.bind(lines,i+1)],["离席",chat.back]],"回澜水台 · 桥那头")

var act_index=0

func performing():
 return town.room==STAGE and g.screen=="mode" and g.current=="neighbors" and chat.heading=="回澜水台 · 桥那头"

func audience():
 if not performing(): return
 # 戏文里出现的街坊坐在两侧，台心留给玩家。
 var guests=[0,10]
 for pair in [[0,5],[1,4],[2,2],[3,11],[4,14],[5,3],[6,1],[7,15],[8,13],[9,7],[10,12],[11,8]]:
  if state(pair[0])>=3: guests.append(pair[1])
 for k in range(guests.size()):
  var side=1 if k%2 else -1
  var pos=Vector2(751+side*(93+72*((k/2)%3)),409+68*(k/6))
  art.person(guests[k],land.view(pos),68,k==0 and act_index==0,side==1)
 var beat=0.0 if g.prefs[3] else elapsed
 var at=land.view(Vector2(760+97*sin(beat*0.85),137+13*cos(beat*1.7)))
 var wing=16+8*sin(beat*5)
 var bird=PackedVector2Array([Vector2(22,0),Vector2(5,-5),Vector2(-7,-wing),Vector2(-5,-4),Vector2(-24,-8),Vector2(-13,0),Vector2(-24,9),Vector2(-5,4),Vector2(-7,wing),Vector2(5,4)])
 g.draw_set_transform(at,0,Vector2(1 if cos(beat*0.85)>0 else -1,1))
 g.draw_colored_polygon(bird,Color("422133"))
 g.draw_set_transform(Vector2.ZERO)

func paint():
 var r=town.room
 var outside=r==STAGE
 var dim=river.period==3
 var key="stage34" if outside else ("inn34" if r==1 else "herb34")
 var size=Vector2(1536,1024) if outside else Vector2(768,512)
 g.draw_texture_rect(g.picture(key),Rect2(land.view(Vector2.ZERO),size*land.zoom),false)
 if outside:
  land.climate()
  for i in range(6):
   var pos=land.view(Vector2(467+i*113,233))
   if dim or s.step>=5:
    art.lamp(pos,42,48)
    art.prop(2,pos,31)
  if dim:
   for point in [Vector2(203,481),Vector2(584,731),Vector2(892,729),Vector2(1115,419)]:
    art.lamp(land.view(point),56,62)
  if performing():
   art.lamp(land.view(Vector2(756,157)),107,56)
  if s.done.has("path34"): art.lamp(land.view(Vector2(1414,365)),58,86)
  if town.sites.has("gift34"): art.prop(11,land.view(Vector2(722,908)),51)
  if not g.prefs[3]:
   for i in range(30):
    var t=elapsed+i*14.7
    var pt=land.view(Vector2(1210+sin(t*0.43)*96+cos(i)*116,170+fposmod(t*31,423)))
    g.draw_line(pt,pt+Vector2(4,2*sin(t)),Color("e3b8ffcb"),2.5,true)
   for i in range(9):
    art.ripple(land.view(Vector2(195+i*21,723+i*24)),9+6*sin(elapsed+i),0.37)
 else:
  var warm=[Color("ffbe6f29"),Color.TRANSPARENT,Color("e8783929"),Color("18184488")][river.period]
  g.draw_rect(VIEW,warm)
  var hearth=land.view(Vector2(672,134) if r==7 else Vector2(106,132))
  art.lamp(hearth,103,82)
  if not g.prefs[3]: art.steam(hearth)
  if dim:
   for px in [267,493]: art.lamp(land.view(Vector2(px,80)),132,172)
