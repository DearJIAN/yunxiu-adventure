extends "res://systems/page.gd"
## 云桥灯火。东埠与旧街共用同一个时钟、天气和行旅存档。
## 沿用 0..8 的房间和 0..35 的物品编号，新增内容只追加到表尾。
const QUAY=9
const EAST=[[221,406,10],[640,395,11],[1022,407,12],[1375,405,13]]
const LANTERN_SPOTS=[Vector2(686,606),Vector2(849,773)]
const GATHERER=Vector2(1164,847)
const NAMES=["沈婆婆","顾伯","石九","阿锦","苏禾","阿满","卢老爹","方嫂","周篙","方青","吴先生","邱三","金掌柜","茶娘秋水","陆砚","许婆婆"]
const OPEN={6:[300,1140],10:[420,1080],11:[360,1320],12:[480,1140]}
const FOOD=[
 ["桂糖豆花",8,38,6,"红糖先落到碗底。卢老爹说，吃到最后一口才知道甜。"],
 ["梅印花馍",14,68,10,"蒸笼里的白面开了花，一朵歪梅是阿满亲手按的。"],
 ["荷叶炙鱼",24,120,8,"鱼是周篙午后收的网。拆开一层荷叶，炭火香先跑出来。"],
 ["酒酿圆子",18,40,26,"留给赶夜路的人。沈婆婆总在碗底多卧一颗小圆子。"]]
const DEFAULTS={
 "search":0,"rescue":0,"supper_day":-1,"bell":0,"tea":false,"book":false,
 "pledge":0,"hearth":0,"lantern":0,"heard":[],"talked":[],"taste":[],
 "inspected":[],"rain_chat":false,"story":0,"tale_part":0,"pouch":false}
var q: Dictionary:
 get: return s.quay
var town:
 get: return g.modules.town
var land:
 get: return g.modules.land
var day: int:
 get: return x.story.day
var period: int:
 get: return period_at(s.clock)
var wet: bool:
 get: return land.weather() in [1,3]
var outdoors: bool:
 get: return x.story.room in [0,QUAY]

func install():
 d.places8.append_array(["云桥东埠","永安当铺","枕流茶馆","半页书肆","水神庙"])
 d.parent8.append_array([0,QUAY,QUAY,QUAY,QUAY])
 d.inn8.append(null)
 for i in range(4): d.inn8.append(["threshold29",i%2,i/2])
 d.walkAreas8.append_array([
  [[124,410,1460,596],[894,585,1057,824],[187,386,282,427],[589,379,709,423],[984,382,1084,429],[1329,381,1439,428]],
  [[117,292,609,439],[458,264,557,310]],
  [[190,207,577,425],[164,356,617,424]],
  [[247,252,671,430],[153,391,268,430]],
  [[126,233,635,435],[305,197,462,270]]])
 d.lessonGates.append(null)
 d.lessons.append(["街巷","云桥灯火","quaynight29","前往东埠",[
  [38,22,"听书与尝鲜","城内 Tab 候时","清晨到桥头找豆花，午后去客栈听书。下雨时找找檐下的熟人。"],
  [17,42,"街巷图与店门","M 切地图，左右键换街","书肆和当铺入夜落闩。点门牌能等到开张，客栈与药铺整夜都在。"],
  [60,71,"过河寻人","N 查看行记","方嫂在云桥长街河边捶衣。若应了她的事，可由渡口或庙后去听泉谷。行囊的材料页可查看信物。"]]])
 for f in FOOD:
  var id=d.bagItems.size()
  var item={"id":id,"name":f[0],"cat":"food","price":f[1],"el":4,
   "desc":"单人回 %d 精、%d 神"%[f[2],f[3]],"story":f[4],"battle":{"healAmt":f[2],"manaAmt":f[3]}}
  d.bagItems.append(item)
  d.battleItems.append({"name":f[0],"el":4,"cost":0,"desc":item.desc,"power":0,"hits":1,
   "target":"friend","item":true,"itemId":id,"healAmt":f[2],"manaAmt":f[3]})

func valid(v):
 var data=v.quay
 var bounds={"search":7,"rescue":3,"bell":6,"pledge":3,"lantern":4,"hearth":4,"story":3,"tale_part":3}
 for field in bounds:
  if not data[field] is int or data[field]<0 or data[field]>=bounds[field]: return false
 var lengths={"heard":16,"talked":4,"taste":4,"inspected":16}
 for field in lengths:
  if data[field].size()>lengths[field] or not g.modules.records.indices(data[field],lengths[field]): return false
  var seen={}
  for value in data[field]:
   if seen.has(value): return false
   seen[value]=true
 if not data.supper_day is int or data.supper_day < -1 or data.supper_day>v.ext.story.day: return false
 if (data.search>=5)!=(data.supper_day>=0) or (data.search>=4)!=(data.rescue>0): return false
 if (data.bell>=2)!=(data.pledge>0) or data.pouch!=(data.search==3): return false
 if v.clock<0 or v.clock>=1440 or not v.ext.story.day is int or v.ext.story.day<0: return false
 return true

func period_at(time):
 if time<300 or time>=1140: return 3
 if time<540: return 0
 return 1 if time<990 else 2

func trading(id):
 return id not in OPEN or (s.clock>=OPEN[id][0] and s.clock<OPEN[id][1])

func hours(id):
 if id not in OPEN: return "昼夜可访"
 var hours_pair=OPEN[id]
 return "%02d:%02d–%02d:%02d"%[hours_pair[0]/60,hours_pair[0]%60,hours_pair[1]/60,hours_pair[1]%60]

func remember(list,id):
 if not id in list: list.append(id)

func mark(line):
 x.story.history.append("云桥 · "+line)
 if x.story.history.size()>160: x.story.history.pop_front()
 save()

func visit(id):
 if not trading(id): return open("neighbors",["closed",id])
 town.enter(id)

func exit_to_valley(seek=false):
 if s.area!=0:
  g.visit(0)
  g.prepare()
 town.enter(-1)
 if seek and q.search==3:
  land.safe_time=maxf(land.safe_time,5)
  land.pursue(GATHERER,"picker29")
  say("往东沿石径走，方青在南岸的弯道上。")

func seek(search=true):
 var step=q.search if search else q.bell
 if search and step==3: return exit_to_valley(true)
 var dest
 var target
 if search:
  dest=[0,QUAY,7,-1,8,0,0][step]
  target=["washer","boat","parcel","","supper","picker","picker"][step]
  if step==0 and period==3: dest=8
  if step==5 and (day<=q.supper_day or period==3):
   town.enter(1)
   return open("village","wait")
 else:
  dest=[10,10,5,QUAY,QUAY,13][step]
  target=["pawn","pawn","oldbell","boat","boat","keeper"][step]
 if not trading(dest):
  town.enter(QUAY)
  return visit(dest)
 town.enter(dest)
 town.find(target)

func logs():
 var steps=["桥边有人在听水声","到云桥东埠，问问船夫周篙","去回春药铺，取苏禾留的红布药包","从东埠去听泉谷，沿东南石径找方青","回南街织户小院，和方嫂吃饭","过一夜，再到桥头看看方青","那双筷子终于用上了"]
 var bell=["永安当铺有张旧当票","赎出旧铃，或替书肆抄一页渡簿","带双鱼铃去铁匠铺给石九看","交给周篙，或送到水神庙","渡船逢雾也能认得回家的路","水神庙又有了报汛的铃声"]
 var rows=[]
 if q.search:
  rows.append(["街坊 · 隔水三声",steps[q.search],"" if q.search==6 else "search29","明日再见" if q.search==5 and day<=q.supper_day else ("候至天明" if q.search==5 and period==3 else "寻访")])
 if q.bell:
  rows.append(["旧物 · 双鱼铃",bell[q.bell],"" if q.bell>=4 else "bell29","去渡口" if q.bell==3 else "寻访"])
 g.modules.playhouse.logs(rows)
 return rows

# 行囊的材料页按任务状态投影随身信物，无需在存档中另存可重复出售的副本。
func keepsakes():
 var items=[]
 if q.search==2:
  items.append(["半截竹筒","周篙从水里捞起的半截竹筒。蓝线浸得发黑，里头还夹着几片碎叶。","去回春药铺，问苏禾那日的去向。",20,true])
 if q.pouch:
  items.append(["红布药包","苏禾把结打成了活扣。荷包里还缝着一角写了方青名字的旧布。","听泉谷东南的石径，方青该在那儿。",12,true])
 if q.bell==1:
  items.append(["永安当票","鱼纹玉坠系着一张旧票。七年前的落款，至今没有销印。","付三十六文赎铃，或到半页书肆誊一页渡簿。",9,false])
 if q.bell in [2,3]:
  items.append(["双鱼铃","铃身一半旧铜一半新，轻轻一晃，声音拖得很长。","拿给铁匠石九辨认。" if q.bell==2 else "归还东埠或水神庙。",8,false])
 return items

func site(id,xpos,ypos,title,who=-1,height=84):
 town.add(id,Vector2(xpos,ypos),title)
 var item=town.sites[id]
 item.event=true
 if who>=0:
  item.face=who
  item.h=height
  item.umbrella=wet and outdoors and not id in ["food","eaves","teller","kid","oldtea"]
 return item

func object_site(id,xpos,ypos,title,index,height=50):
 var obj=site(id,xpos,ypos,title)
 obj.prop=index
 obj.h=height

func river_lamp(east):
 var at=LANTERN_SPOTS[int(east)]
 object_site("float",at.x,at.y,"看河灯" if q.lantern else "放河灯",2,44)

func door(p):
 var title=d.places8[p[2]].get_slice(" · ",0)
 if not trading(p[2]): title+=" · 歇"
 town.add("door"+str(p[2]),Vector2(p[0],p[1]),title)

func companions():
 return range(g.party_size()).filter(func(id):return id!=s.lead)

func arrange():
 var r=x.story.room
 if r==0:
  site("east",1410,440,"东埠渡口  ›")
  if period!=3:
   var shelter=wet
   if q.search!=4 and day!=q.supper_day: site("washer",122 if shelter else 505,341 if shelter else 458,"方嫂",7,86).umbrella=false
   if period==0 or (period==2 and not shelter):
    site("food",478 if shelter else 947,351 if shelter else 453,FOOD[period][0],6,82)
   if shelter:
    site("eaves",354,351,"檐下闲谈",11,80)
  else:
   river_lamp(false)
   site("lights",936,459,"阿满",5,62)
  if q.search>=5 and day>q.supper_day and period!=3:
   site("picker",638,323,"方青",9,81)
 elif r==1:
  site("inn",453,230,"问宿 · 闲话")
  if period==1:
   site("teller",354,251,"听书",10,99)
   site("drinker",576,327,"邱三",11,93)
  elif period==3 or (wet and period==2):
   site("food",565,304,FOOD[period][0],6,92)
  if g.party_size()>1: site("friend",174,341,"同桌").companion=companions()[0]
 elif r==5:
  if q.bell in [2,3]: object_site("oldbell",282,293,"问旧铃",8,49)
 elif r==7:
  object_site("parcel",219,271,"红布药包" if q.search==2 else "辨药",12 if q.search==2 else 10,68)
 elif r==8:
  if q.search>=4:
   object_site("supper",448,295,"回家吃饭" if q.search==4 else "多一双筷子",11,82)
   if day<=q.supper_day or q.search==4 or period==3: site("son",525,225,"方青",9,94)
  else: site("supper",457,273,"一只空碗")
  if period==3 or q.search==4 or day==q.supper_day: site("washer",270,259,"方嫂",7,93)
  site("loom",590,301,"旧梭子")
 elif r==QUAY:
  for p in EAST: door(p)
  site("west",144,546,"‹  云桥长街")
  site("boat",986 if not wet else 888,765 if not wet else 537,"船夫周篙",8,93)
  if period==1 and not wet: site("food",432,568,"梅印花馍",6)
  if period==3: river_lamp(true)
  if period in [0,2] and not wet:
   # 邱三在早渡和收摊时沿河踱步。位置只由天时决定，重读时仍能遇到。
   var wave=s.clock*TAU/51.0
   var walker=site("shoes",537-145*cos(wave),524,"邱三",11,80)
   walker.moving=true
   walker.dir=2 if sin(wave)>0 else 6
  if wet:
   site("eaves",503,414,"檐下闲谈",11,84)
   site("oldtea",774,418,"茶娘秋水",13)
  elif period==0:
   site("reader",1115,563,"候船的书生",14,81)
  elif period==2:
   site("lanterns",1246,563,"系灯的人",15,78)
  if q.bell==4: object_site("chime",1054,673,"双鱼铃",8,46)
 elif r==10:
  site("pawn",276,302,"金掌柜",12,96)
  site("ledger",596,307,"木匣")
 elif r==11:
  site("tea",437,225,"秋水",13,97)
  site("kettle",201,308,"旧茶碗")
  if period==1 and wet: site("food",561,340,"梅印花馍",6,92)
  if period in [0,2]: site("teller",259,235,"吴先生",10,94)
 elif r==12:
  site("book",348,256,"陆砚",14,94)
  site("press",253,360,"刻版")
  site("ferry_log",582,286,"渡簿")
 elif r==13:
  site("keeper",214,293,"许婆婆",15,94)
  site("prayer",534,251,"祈水牌")
  site("road",616,367,"去听泉谷")
  if q.bell==5: object_site("chime",376,235,"双鱼铃",8,58)

func can_buy_food():
 return (period==0 and x.story.room==0) or (period==1 and ((wet and x.story.room==11) or (not wet and x.story.room==QUAY))) or (period==2 and not wet and x.story.room==0) or (x.story.room==1 and (period==3 or (wet and period==2)))

func buy_food(id):
 if id!=36+period or not can_buy_food(): return say("这一锅已卖完，换个时辰再来。")
 if s.cash<d.bagItems[id].price: return say("铜钱不足")
 remember(q.taste,period)
 g.purchase(id)
