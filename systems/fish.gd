extends "res://systems/page.gd"
## 六港垂钓和观鱼池共用游鱼运动。拉力只受实际收线时间影响。
const THEMES=["竹间浅池","珊瑚船湾","月下晶窟","龙宫遗梦"]
const TIERS=["常见","珍品","灵品","传说"]
const UNLOCK=[0,6,9,16]
const EXTENT=Vector2(1280,720)
var view="pier"
var source="field"
var tier=0
var chosen=0
var school=[]
var drops=[]
var food=[]
var quiet=false
var phase="ready"
var pull=false
var line=0.0
var tension=0.0
var slack=0.0
var hook=Vector2.ZERO
var duration=0.0
var wait=0.0
var t=0.0
var selected=0
var result_text=""
var title=""
var length_mm=0
var coins=0
var f: Dictionary:
 get: return x.fishing
var species: Dictionary:
 get: return d.breeds17[chosen]
var known: int:
 get: return 16-f.best.count(0)
var skill: int:
 get: return int(known>=3)+int(known>=9)

func enter(arg):
 source="house" if arg=="pond" else "port" if arg is int else "field"
 if arg is int: f.port=arg
 tier=0
 if source=="house": tank()
 else: set_view("pier")

func set_view(which):
 view=which
 quiet=false
 pull=false

func school_for(ids):
 school=[]
 food=[]
 drops=[]
 t=0.0
 for i in range(ids.size()):
  var id=ids[i]
  var y=0.37+i*0.42/maxi(1,ids.size()-1)
  school.append({"id":id,"p":Vector2(0.24+0.5*fposmod(i*0.62+0.14,1),y),"v":Vector2(0.079 if i%2 else -0.069,0),"dir":1 if i%2 else -1,"home":y,"seed":1.7*i+0.15*id})

func tank():
 set_view("pond")
 school_for(f.pond)

func back():
 if quiet:
  quiet=false
  return
 if view=="pier" or (source=="house" and view=="pond"): return super.back()
 if view=="store": return tank()
 if view=="detail": return set_view("atlas")
 set_view("pier")

func key(k):
 if k in [KEY_Z,KEY_ESCAPE]: return back()
 if view=="pond":
  if k==KEY_SPACE: feed()
  if k==KEY_H: hide_ui()
 if view!="angle": return
 if k in [KEY_SPACE,KEY_ENTER]: action()
 if k in [KEY_LEFT,KEY_RIGHT,KEY_X]: change(-1 if k==KEY_LEFT else 1)
 if k==KEY_F: assist()

func release(k):
 if k in [KEY_ENTER,KEY_SPACE]: pull=false

func click(_at,button,down):
 if button==MOUSE_BUTTON_LEFT and not down: pull=false
 if button==MOUSE_BUTTON_RIGHT and down: back()

func water_click():
 if quiet:
  quiet=false
  return
 if view=="pond": return feed(mouse/EXTENT)
 if phase=="ready":
  var distance=151.2
  var near=-1
  for i in range(school.size()):
   var delta=mouse.distance_to(school[i].p*EXTENT)
   if delta<distance:
    distance=delta
    near=i
  if near<0: return say("点一条鱼，或点右下角抛浮子")
  selected=near
  chosen=school[near].id
 action()

func accessible(i):
 return i==0 or i in x.seaway.visits

func locals(i):
 return d.breeds17.filter(func(v):return v.port==i)

func can(i):
 return i<12 or known>=12

func visit(i):
 if not accessible(i):
  if not g.gate("sail"): return say(d.gateTable.sail.hint)
  if g.trail and g.trail.back()=="sail":
   g.leave_mode()
   g.modules.sail.to_port(i)
  else: open("sail",i)
  return say("初次造访需先靠岸，进港后可选垂钓")
 f.port=i
 save()
 set_view("pier")

func cast(id=-1):
 if id>=0:
  if not can(id): return say("记录十二种鱼后，传说鱼才会现身")
  var port=d.breeds17[id].port
  if not accessible(port): return visit(port)
  f.port=port
 var list=locals(f.port).filter(func(v):return can(v.id)).map(func(v):return v.id)
 selected=maxi(0,list.find(id))
 chosen=list[selected]
 school_for(list)
 set_view("angle")
 phase="ready"
 line=0.0
 tension=0.0
 slack=0.0
 save()

func change(n=1):
 if phase!="ready": return
 selected=cycle(selected+n,school.size())
 chosen=school[selected].id

func assist():
 f.relax=not f.relax
 save()

func easy():
 f.relax=true
 cast(chosen)

func action():
 if view!="angle": return
 match phase:
  "ready":
   phase="cast"
   duration=0.0
   wait=randf_range(1.15,2.0)
   hook=school[selected].p
   drops.append([hook,t])
  "bite":
   phase="reel"
   duration=0.0
   tension=0.12
   pull=true
   slack=0.0
  "reel": pull=true

func step(dt):
 var r=species.rarity
 duration+=dt
 if phase=="cast" and duration>=wait:
  phase="bite"
  duration=0.0
  drops.append([hook,t])
  g.modules.music.chime("confirm",1.48)
 elif phase=="bite":
  if f.relax and duration>0.85: action()
  elif duration>3.4-r*0.38: gone("鱼已游开。金圈出现时就可以提竿。")
 elif phase=="reel":
  if f.relax:
   if tension>0.69: pull=false
   elif tension<0.26: pull=true
  var tug=sin(5*duration+0.7*chosen)>0.36
  tension=clampf(tension+dt*(0.38+r*0.138+(0.235 if tug else 0.0)-skill*0.058 if pull else -0.86),0,1)
  line=clampf(line+dt*(0.44+skill*0.042-r*0.062 if pull else -0.041),0,1)
  slack=slack+dt if not pull and tension<0.025 else 0.0
  if tension>=1: gone("鱼挣开了。拉力到七成就松手，回落到三成左右再继续。")
  elif slack>2.8: gone("放线太久了，下次别让线空着。")
  elif line>=1: caught()

func gone(reason):
 result_text=reason+"　这次没有消耗任何物品。"
 title="水波渐远"
 set_view("lost")

func caught():
 if view!="angle" or phase!="reel": return
 var old=f.best[chosen]
 length_mm=roundi(species.size*randf_range(7.0,13.7))
 coins=6+species.rarity*5+(0 if old else 16)
 f.best[chosen]=maxi(length_mm,old)
 f.count[chosen]+=1
 x.seaway.coins+=coins
 if not old and f.pond.size()<6: f.pond.append(chosen)
 title="首次记录" if not old else "刷新纪录" if length_mm>old else "又见故人"
 result_text="已放归水中，留影收入鱼谱　%d / 16"%known
 if not old:
  for item in d.trophies17:
   if item[0]==known:
    if known==16: s.dust+=150
    result_text=item[1]+"　·　"+item[2]
 save()
 g.modules.music.chime("win")
 set_view("caught")

func book(n):
 tier=n
 set_view("atlas")

func detail(id):
 chosen=id
 tier=species.rarity
 set_view("detail")

func orders(id=-1):
 if view!="orders": return
 var sum=0
 var count=0
 for q in d.breeds17:
  if (id<0 or id==q.id) and f.best[q.id] and not q.id in f.mail:
   f.mail.append(q.id)
   sum+=10+q.rarity*8
   count+=1
 if count:
  s.dust+=sum
  save()
  say("寄出 %d 份　·　星砂 +%d"%[count,sum])

func select_fish(i):
 if not f.best[i]: return
 if i in f.pond: f.pond.erase(i)
 elif f.pond.size()<6: f.pond.append(i)
 else: return say("池内已有六种，请先移出一种")
 save()

func theme(i):
 if known<UNLOCK[i]: return
 f.biome=i
 save()

func feed(pt=Vector2(0.5,0.46)):
 if not school: return set_view("pier")
 for i in range(6):
  var drop=(pt+Vector2(randf_range(-0.075,0.075),-randf()*0.15)).clamp(Vector2(0.1,0.15),Vector2(0.9,0.81))
  food.append({"p":drop,"t":t,"drift":randf_range(-0.021,0.021)})
 if food.size()>30: food=food.slice(-30)
 drops.append([pt,t])

func swim(dt):
 for v in food: v.p+=Vector2(v.drift,0.056)*dt
 food=food.filter(func(v):return v.p.y<0.92 and t-v.t<7)
 drops=drops.filter(func(entry):return t-entry[1]<1.15)
 for i in range(school.size()):
  var v=school[i]
  var h=t+v.seed
  var active=view=="angle" and i==selected and phase!="ready"
  var dive=active and phase=="reel"
  var aim=Vector2.ZERO
  if active:
   aim=hook+Vector2(cos(h*6)*0.02,0)
   if dive:
    aim.x+=0.075*sin(duration*4.5)
    aim.y=lerpf(hook.y,0.29,line)+0.019*sin(duration*7)
  elif food:
   var morsel=food[(v.id+i)%food.size()]
   aim=morsel.p
   if aim.distance_to(v.p)<0.047:
    food.erase(morsel)
    drops.append([aim,t])
  else:
   aim.x=v.p.x+v.dir*0.4
   aim.y=(v.home if view=="angle" else 0.25+i*0.59/maxi(1,school.size()-1))+sin(h*0.75)*(0.026 if view=="angle" else 0.091)
  var wanted=(aim-v.p)*(6 if active else 1.05 if food else 0.23)
  v.v.x=lerpf(v.v.x,clampf(wanted.x,-0.44,0.44),1-exp(-dt*(12 if dive else 3)))
  v.v.y=lerpf(v.v.y,clampf(wanted.y*1.65,-0.38,0.38),1-exp(-dt*4))
  if v.p.x<0.13: v.dir=1
  elif v.p.x>0.87: v.dir=-1
  elif abs(v.v.x)>0.04: v.dir=sign(v.v.x)
  v.p=(v.p+v.v*dt).clamp(Vector2(0.1,0.135),Vector2(0.9,0.88))

func frame(delta):
 var remaining=minf(delta,0.25)
 while remaining>0 and view in ["angle","pond"]:
  var dt=minf(remaining,1.0/60)
  t+=dt
  if view=="angle": step(dt)
  swim(dt)
  remaining-=dt

func hide_ui():
 quiet=not quiet

func draw():
 if view in ["angle","pond"]: return water()
 pic("water17",0,0,1280,720)
 g.draw_rect(VIEW,Color("0218258f"))
 match view:
  "pier": pier()
  "atlas","orders","store": gallery()
  "detail","lost","caught": specimen()

func sheet(tit,w,height):
 var top=360-height*0.5
 var left=640-w*0.5
 dark(left,top,w,height,0.89)
 center("—　"+tit+"　—",left,top+48,w,26,GOLD)
 g.hit(Rect2(left+w-50,top+4,44,39),back)
 center("×",left+w-44,top+33,36,25,GOLD)

func pier():
 sheet("鱼 跃 星 河",706,674)
 label("鱼谱 %d / 16　·　%s竿"%[known,d.rods17[skill]],320,116,16,WHITE)
 label("%d 银贝"%x.seaway.coins,789,116,16,GOLD,165,HORIZONTAL_ALIGNMENT_RIGHT)
 for i in range(6):
  var r=Rect2(320+219*i%657,136+108*(i/3),210,99)
  part("ports16",i,2,3,r)
  g.draw_rect(r,Color("0513202e" if accessible(i) else "0613225e"))
  g.draw_rect(Rect2(r.position+Vector2(0,66),Vector2(210,33)),Color("071720a0"))
  if i==f.port: g.draw_rect(r,GOLD,false,2)
  label(d.bays16[i].name,r.position.x+10,r.position.y+89,17,GOLD)
  var list=locals(i)
  var n=list.filter(func(v):return f.best[v.id]>0).size()
  label("%d / %d"%[n,list.size()] if accessible(i) else "去靠岸",r.position.x+120,r.position.y+89,15,WHITE,80,HORIZONTAL_ALIGNMENT_RIGHT)
  g.hit(r,visit.bind(i))
 var local=locals(f.port)
 var w=655.0/local.size()
 for i in range(local.size()):
  var id=local[i].id
  var r=Rect2(320+w*i,357,w-10,144)
  g.draw_rect(r,Color("102d37cf" if not r.has_point(mouse) else "1b454ac4"))
  g.draw_rect(r,Color("8ba78866"),false,1)
  part("fish17",id,4,4,Rect2(r.get_center().x-45,362,90,90),Color(1,1,1,1 if can(id) else 0.22))
  center(local[i].name if can(id) else "传说",r.position.x,465,r.size.x,17,GOLD)
  center("%.1f 厘米"%(f.best[id]/10.0) if f.best[id] else "待寻" if can(id) else "集满 12 种",r.position.x,489,r.size.x,14,WHITE)
  g.hit(r,cast.bind(id))
 var hint="十六种鱼均已入谱。龙宫遗梦已开放。"
 for item in d.trophies17:
  if item[0]>known:
   hint="再记录 %d 种 · %s　%s"%[item[0]-known,item[1],item[2]]
   break
 center(hint,302,536,676,16,WHITE)
 choice("鱼谱",468,563,88,book.bind(tier),false,37,16)
 choice("观测委托",569,563,122,set_view.bind("orders"),false,37,16)
 choice("观鱼池",703,563,109,tank,false,37,16)
 choice("协助已开" if f.relax else "开启协助",469,624,145,assist,false,36,16)
 choice("在"+d.bays16[f.port].name+"下竿",624,624,188,cast,true,36,16)
 center("点鱼可定向下竿。协助模式自动控制拉力，仍可记录鱼谱。",303,685,674,15,WHITE)

func gallery():
 sheet({"atlas":"六屿鱼谱　%d / 16"%known,"store":"布置观鱼池","orders":"守灯人的观测册"}[view],866,630)
 if view=="orders":
  label("已寄出 %d / 16　　星砂 %d"%[f.mail.size(),s.dust],258,132,18,GOLD)
  text("阿九想知道幼鱼什么时候回港，托你把每种鱼的首次记录寄给他。每种可领一次奖励，观鱼池中的留影照常保留。",260,164,764,16,WHITE)
 else:
  for i in range(4):
   var available=view=="atlas" or known>=UNLOCK[i]
   var caption=TIERS[i] if view=="atlas" else THEMES[i]+(" · %d 种"%UNLOCK[i] if not available else "")
   choice(caption,257+i*194,122,181,book.bind(i) if view=="atlas" else theme.bind(i),i==(tier if view=="atlas" else f.biome),38,16,available)
  if view=="store": center("点留影可放入或移出，已选 %d / 6"%f.pond.size(),252,193,776,17,GOLD)
 var entries=d.breeds17.filter(func(v):return v.rarity==tier if view=="atlas" else f.best[v.id]>0 and (view=="store" or not v.id in f.mail))
 if not entries:
  center(("阿九在海图背面写满了你的发现。" if f.mail.size()==16 else "手头没有待寄的记录，去水边看看吧。") if view=="orders" else "还没有留影，去垂钓吧。",264,380,752,20,WHITE)
 for j in range(entries.size()):
  var v=entries[j]
  var owned=f.best[v.id]>0
  var r=Rect2(255+j%4*194,219+j/4*86,186,79)
  if view=="atlas": r=Rect2(257+j%2*388,193+j/2*165,375,154)
  g.draw_rect(r,Color("4f4734bb" if view=="store" and v.id in f.pond else "15373ccc"))
  g.draw_rect(r,Color("b5c7be66"),false,1)
  var h=136 if view=="atlas" else 66
  part("fish17",v.id,4,4,Rect2(r.position.x+5,r.get_center().y-h*0.5,h,h),Color(1,1,1,1 if owned else 0.27))
  var left=r.position.x+h+12
  label(v.name,left,r.get_center().y-3,18,GOLD)
  if view=="atlas":
   label(d.bays16[v.port].name+" · "+("%.1f 厘米"%(f.best[v.id]*0.1) if owned else "未记录"),left,r.get_center().y+24,17,WHITE)
   g.hit(r,detail.bind(v.id))
  elif view=="store":
   label("移出" if v.id in f.pond else "入池",left,r.get_center().y+21,15,WHITE)
   g.hit(r,select_fish.bind(v.id))
  else:
   label("寄出 +%d 星砂"%(10+v.rarity*8),left,r.get_center().y+20,14,WHITE)
   g.hit(r,orders.bind(v.id))
 match view:
  "orders":
   choice("查鱼谱",430,597,123,book.bind(tier))
   choice("回钓场",563,597,124,back,true)
   if entries: choice("全部寄出 · %d 份"%entries.size(),697,597,166,orders)
  "store": choice("回观鱼池",561,598,158,tank,true)
  "atlas":
   center("点击留影，可看习性、位置与最大尺寸。传说鱼在记录十二种后出现。",254,555,772,16,WHITE)
   choice("钓场",499,598,121,back)
   choice("观鱼池",639,598,144,tank,true)

func specimen():
 var i=chosen
 sheet(TIERS[species.rarity]+" · "+species.name if view=="detail" else title,704,540)
 part("fish17",i,4,4,Rect2(523,139,234,234))
 if view=="lost":
  text(result_text,361,420,573,18,WHITE)
  choice("回钓场",406,539,133,back)
  choice("用协助模式",549,539,156,easy)
  choice("再试一次",715,539,146,cast.bind(i),true)
  return
 if view=="caught": center("%s　%.1f 厘米　　　银贝 +%d"%[species.name,length_mm*0.1,coins],310,393,660,22,GOLD)
 text(species.lore,348,436,583,18,WHITE)
 if view=="caught":
  center(result_text,312,501,656,17,Color("a2efd0"))
  choice("回钓场",396,548,132,back)
  choice("看鱼谱",542,548,139,detail.bind(i))
  choice("继续垂钓",695,548,165,cast.bind(i),true)
 else:
  center(d.bays16[species.port].name+"　·　"+("纪录 %.1f 厘米　共 %d 次"%[f.best[i]*0.1,f.count[i]] if f.best[i] else "尚未入谱" if can(i) else "先记录十二种鱼"),319,501,642,18,Color("a2efd0"))
  choice("鱼谱",410,548,122,back)
  if f.best[i]: choice("移出鱼池" if i in f.pond else "留影入池",548,548,156,select_fish.bind(i))
  if can(i): choice("去钓这条" if accessible(species.port) else "前往"+d.bays16[species.port].name,716,548,156,cast.bind(i),true)

func water():
 var angle=view=="angle"
 if angle: pic("water17",0,0,1280,720)
 else: part("pool17",f.biome,2,2,VIEW)
 for i in range(52):
  var at=Vector2(fposmod(i*0.618,1)*1280+sin(t*1.4+i)*8,720*(1-fposmod(i*0.227+t*(0.045+i%4*0.018),1)*(0.755 if angle else 1)))
  g.draw_arc(at,(i%4+1)*0.9+0.5,0,TAU,17,Color(0.86,0.98,1,0.22+0.18*sin(i+2*t)),1.15,true)
 for v in drops:
  var age=t-v[1]
  g.draw_set_transform(v[0]*EXTENT,0,Vector2(1,0.36))
  g.draw_arc(Vector2.ZERO,(0.016+0.123*age)*720,0,TAU,48,Color(0.94,0.99,1,maxf(0,0.76-age*0.65)),2,true)
 g.draw_set_transform(Vector2.ZERO)
 for v in food: g.draw_circle(v.p*EXTENT,3.6,Color("ffce75"),true,-1,true)
 if angle and phase!="ready":
  var p=(school[selected].p if phase=="reel" else hook)*EXTENT
  var points=PackedVector2Array()
  for i in range(33):
   var r=i/32.0
   points.append(Vector2(307,125)*pow(1-r,2)+Vector2(473,720*(0.12+0.13*(1-tension)))*2*r*(1-r)+p*r*r)
  g.draw_polyline(points,Color("ffad80" if tension>0.72 else "fff9d1"),1.4,true)
  g.draw_line(p-Vector2(0,7),p+Vector2(0,7),Color("ff744e"),9,true)
 for i in range(school.size()):
  var v=school[i]
  var side=90+18.72*d.breeds17[v.id].rarity
  var p=v.p*EXTENT
  if angle and i==selected:
   var radius=side*0.64+sin(t*5)*5
   var hot=phase=="bite"
   g.draw_set_transform(p,0,Vector2(1,0.72))
   g.draw_arc(Vector2.ZERO,radius,0,TAU,60,Color("fff491" if hot else "ffe5aacc"),4 if hot else 1.8,true)
   g.draw_set_transform(Vector2.ZERO)
   if hot: center("！",p.x-13,p.y-radius*0.77,26,31,WHITE)
  g.draw_set_transform(p,0.052*sin(t*3.2+v.seed)+v.dir*v.v.y*0.65,Vector2(-v.dir,1))
  part("fish17",v.id,4,4,Rect2(-Vector2.ONE*side*0.5,Vector2.ONE*side))
  g.draw_set_transform(Vector2.ZERO)
 g.hit(VIEW,water_click)
 if quiet: return
 var caption=d.bays16[f.port].name+"　·　"+d.rods17[skill]+"竿" if angle else THEMES[f.biome]
 g.draw_rect(Rect2(0,0,1280,79),Color("031e29a8"))
 choice("‹　钓场" if angle else "‹　返回",32,18,126,back)
 center(caption,211,51,858,25,GOLD)
 if not angle:
  choice("布置",1112,18,127,set_view.bind("store"))
  g.draw_rect(Rect2(0,638,1280,82),Color("071d2d94"))
  choice("去垂钓",338,656,143,set_view.bind("pier"))
  choice("投食" if school else "还没有留影，去垂钓吧",495,656,268,feed,true)
  choice("隐去界面",778,656,162,hide_ui)
 else:
  choice("协助 开" if f.relax else "协助 关",1111,18,131,assist,f.relax)
  var params={"ready":["抛浮子","点鱼，或左右切换，空格下竿"],"cast":["等一等","等鱼靠近，金圈亮起再提竿"],"bite":["提竿！","咬钩了！按住此处或空格"],"reel":["协助中","会自动收放，静候鱼跃出水"] if f.relax else ["松开！","拉力过高，松手让它缓一缓"] if tension>0.72 else ["收线中","留意拉力，变红前松手"] if pull else ["按住收线","线要松了，快按住！" if slack>1 else "按住收线，拉力快满就松开"]}[phase]
  if phase=="ready": choice("换一条　→",1088,121,154,change)
  dark(155,605,970,93,0.84)
  label(species.name+"　·　"+TIERS[species.rarity],188,645,22,GOLD)
  label(params[1],188,675,16,WHITE)
  label("收线",540,640,17,WHITE)
  label("拉力",540,673,17,WHITE)
  meter(592,627,267,12,line,1,Color("57e4c9"))
  meter(592,660,267,12,tension,1,Color("fc724d" if tension>0.72 else "f3d676"))
  choice(params[0],892,622,197,action,phase=="bite",61,21)
