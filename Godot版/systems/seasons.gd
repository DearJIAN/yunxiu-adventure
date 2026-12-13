extends "res://systems/page.gd"
## 四时同游。读回信改变常用招式，旧物允许重选，重玩不会再发首通奖励。
const SONGS=[[0,2,1,3],[4,1,2,0,3,1,4]]
const NOTES=[293.66,329.63,369.99,440.0,493.88]
const COSTS=[[1,2,4],[1,2,5,10]]
const LIMITS=[7,17]
const GUIDES=["听客人点单。依次选汤底、口感和配菜，再端面。","点选香料放上秤，再点一下取下。每种限用一份。","点击听钟，记住亮起的顺序后依次点钟。静音也可以玩。","点有灯一岸的一至两人。船速按较慢者算，返程也要有人带灯。"]
const AFTER=[["加了一勺清汤。第一回开张，锅底都见了光。","阿满把两双筷子并在一起，郑重其事地道了一声谢。"],["两只秤盘齐平了。一阵清香从纸背冒出来。","最后一阵香气散开时，竹匾上落满了金色的蝶粉。"],["石阶下的雾松开了一道缝。","远处也传来了一串钟声。这一回，没有多，也没有少。"],["灯交到最后一位客人手中。","水面上浮起一小片红枫，渡口传来一声脆响。"]]
const BADGES=["偷香客行动后夺走我方每人 3 神，普攻回神。","逐香蝶出手时散播蝶粉，治疗或净化可以应对。","山灵抵挡首轮攻势，护盾破后全力出手。","锁江客身旁的水灵每行动一次，就会为它补上薄盾。"]
var view="hall"
var hero=0
var line=0
var script_rows=[]
var replay=false
var choosing=false
var reply=-1
var hint=""
var second=0
var picks=[]
var orders=0
var guided=false
var tries=0
var clock=0.0
var beat=-1
var listen=false
var bank=0
var used=0
var history=[]
var stars=0
var fresh=false
var q: Dictionary:
 get: return d.seasons14[hero]
var st: Dictionary:
 get: return x.seasons[hero]
var song: Array:
 get: return SONGS[second]
var cost: Array:
 get: return COSTS[second]
var end_bank: int:
 get: return 15+(1<<cost.size())

func enter(arg):
 view="hall"
 hint=""
 if arg is int: visit(arg)
 elif arg=="book": book(s.lead)

func back():
 match view:
  "hall": super.back()
  "book","visit": view="hall"
  _: visit(hero)

func click(_at,b,pressed):
 if b==MOUSE_BUTTON_RIGHT and pressed: back()

func key(k):
 if k==KEY_ESCAPE: return back()
 if k==KEY_E and view=="hall": return back()
 if view=="scene":
  if k in [KEY_1,KEY_2]: choose(k-KEY_1)
  if k==KEY_X: forward(true)
  if k in [KEY_ENTER,KEY_SPACE]: forward()
 elif view=="game":
  if hero==2 and k in range(KEY_1,KEY_5+1): ring(k-KEY_1)
  if k==KEY_H: help()
 elif view=="visit" and k in [KEY_ENTER,KEY_SPACE]: episode()
 elif view in ["won","gift"] and k in [KEY_ENTER,KEY_SPACE]: back()

func frame(dt):
 if view=="game" and hero==2 and listen:
  clock+=dt
  var next=floori(clock/0.8)
  if next==beat: return
  if next>=song.size():
   listen=false
   beat=-1
   hint="轮到你了。点钟或按数字 1–5 回应。"
   return
  beat=next
  ding(song[next])
  hint="第 %d 声　·　%s　%d"%[next+1,d.bells14[song[next]],song[next]+1]

func visit(i,msg=""):
 hero=i
 view="visit"
 hint=msg
 listen=false

func inspect(i):
 var clue=d.clues14[hero][i]
 if not i in st.clues:
  st.clues.append(i)
  save()
  g.modules.music.chime("turn",1+i*0.155)
 visit(hero,clue[2]+"　"+clue[3])

func book(i):
 view="book"
 hero=i

func set_skill(i):
 if i not in st.opened: return
 st.path=i
 save()
 g.modules.music.chime("confirm")

func episode(kind="normal"):
 var p=st.step
 if kind=="normal":
  if p in [1,3]: return pastime(int(p==3))
  if p==5: return start_battle()
  if p==7: return
 if kind=="branch" and (st.clues.size()<3 or p<7): return
 replay=kind=="replay"
 if replay and p!=7: return
 choosing=kind=="branch" or p==6
 reply=-1
 line=0
 if replay: script_rows=q.opening+q.middle+q.reveal+q.reply[st.last]
 elif choosing: script_rows=[[d.role14[hero],"我想好要怎么做了。"]]
 else: script_rows=q.opening if p==0 else q.middle if p==2 else q.reveal
 view="scene"

func choose(i):
 if not choosing or view!="scene": return
 line=0
 script_rows=q.reply[i]
 reply=i
 choosing=false

func forward(skip=false):
 if view!="scene" or choosing: return
 if not skip and line<script_rows.size()-1:
  line+=1
  return
 if replay: return visit(hero)
 if reply!=-1:
  fresh=st.step!=7
  st.last=reply
  st.path=reply
  if reply not in st.opened: st.opened.append(reply)
  if fresh:
   s.dust+=80
   s.cash+=120
   g.gain(55)
  st.step=7
  save()
  g.modules.music.chime("confirm")
  view="gift"
  return
 st.step+=1
 save()
 visit(hero)

func pastime(n):
 if st.step!=7 and st.step!=1+n*2: return
 second=n
 picks=[-1,-1,-1] if not hero else []
 orders=0
 guided=false
 tries=0
 clock=0
 beat=-1
 listen=false
 bank=0
 used=0
 history=[]
 hint=GUIDES[hero]
 view="game"

func mini_win():
 if view!="game": return
 fresh=st.step==1+second*2
 if fresh:
  st.step+=1
  s.cash+=35
 stars=1 if guided else 2 if tries else 3
 st.best=maxi(st.best,stars)
 view="won"
 save()
 g.modules.music.chime("confirm")

func help():
 guided=true
 match hero:
  0:
   var order=d.orders14[second][orders]
   for i in range(3):
    if order[i+1]!=picks[i]:
     hint="试试「"+d.cookLabels14[i][order[i+1]]+"」。"
     return
   hint="这碗正合心意，可以端面了。"
  1:
   var solution=[0,3,5] if second else [2,3]
   if balanced():
    hint="两边一般重，可以合香。"
    return
   for j in picks:
    if j not in solution:
     hint="取下「"+d.scents14[j][0]+"」。"
     return
   for j in solution:
    if j not in picks:
     hint="再放入「"+d.scents14[j][0]+"」。"
     return
  2:
   listen=false
   hint="钟谱已显示。可以边看边敲。"
  3:
   var p=plan(bank)
   if not p or p[0]+used>LIMITS[second]: hint="余下时间不足。退一步看看。"
   else: hint="让 "+"和".join(p[2][0].map(func(i):return d.riders14[i]))+" 带灯"+("返回。" if bank>=16 else "过河。")

func assist():
 if view!="game": return
 guided=true
 match hero:
  0:
   while view=="game":
    picks=d.orders14[second][orders].slice(1,4)
    serve()
  1:
   picks=[0,3,5] if second else [2,3]
   weigh()
  2:
   listen=false
   for i in song.slice(picks.size()): ring(i)
  3:
   var route=plan(bank)
   if not route or route[0]+used>LIMITS[second]:
    bank=0
    used=0
    route=plan(0)
   for pair in route[2]:
    picks=pair
    cross()

func ingredient(i,j):
 picks[i]=j
 g.modules.music.chime("turn",0.78+i*0.13+j*0.04)

func serve():
 if -1 in picks:
  hint="还差一味。选齐三行再端。"
  return
 var order=d.orders14[second][orders]
 for i in range(3):
  if picks[i]!=order[i+1]:
   tries+=1
   hint=["汤底不对，再听一听。","面条软硬不对，再换一次。","客人对葱花有话要说。"][i]
   return
 orders+=1
 picks=[-1,-1,-1]
 if orders>=d.orders14[second].size(): return mini_win()
 hint="上一碗收了个空碗回来。下一位！"
 g.modules.music.chime("confirm")

func amount():
 return picks.reduce(func(v,j):return v+d.scents14[j][1],0)

func balanced():
 return picks.size()==2+second and amount()==7+5*second and ((5 in picks and 1 not in picks) if second else 2 in picks)

func spice(i):
 if i in picks: picks.erase(i)
 elif picks.size()>=2+second:
  hint="秤盘已满，先取下一味。"
  return
 else: picks.append(i)
 g.modules.music.chime("turn",0.63+0.1*i)
 hint=GUIDES[1]

func weigh():
 if balanced(): return mini_win()
 tries+=1
 hint="再看香笺。斤两、味数和指定的香料都要相符。"

func ding(i):
 g.modules.music.chime("turn",NOTES[i]/493.88)
 g.modules.music.chime("magic",NOTES[i]*2.01/622.25)

func play():
 listen=true
 beat=-1
 clock=0
 picks=[]
 hint="听山谷回声……"

func ring(i):
 if listen or view!="game": return
 ding(i)
 if song[picks.size()]!=i:
  tries+=1
  hint="这一声不对。保留前面的节拍，再敲一次。"
  return
 picks.append(i)
 if picks.size()==song.size(): return mini_win()
 hint="已应 %d 声。"%picks.size()

func trips(pos):
 var ids=range(cost.size()).filter(func(i):return bool(pos&(1<<i))==bool(pos&16))
 var out=[]
 for i in ids:
  out.append([pos^16^(1<<i),cost[i],[i]])
  for j in ids:
   if i<j: out.append([pos^16^(1<<i)^(1<<j),cost[j],[i,j]])
 return out

func plan(pos):
 var best={}
 var queue=[[0,pos,[]]]
 while queue:
  queue.sort_custom(func(a,b):return a[0]<b[0])
  var item=queue.pop_front()
  if item[1] in best: continue
  if item[1]==end_bank: return item
  best[item[1]]=item[0]
  for trip in trips(item[1]):
   if not trip[0] in best: queue.append([item[0]+trip[1],trip[0],item[2]+[trip[2]]])
 return []

func rider(i):
 if bool(bank&(1<<i))!=bool(bank&16): return
 if i in picks: picks.erase(i)
 elif picks.size()>=2:
  hint="小船只坐得下两人。"
  return
 else: picks.append(i)
 hint=GUIDES[3]

func undo():
 if not history: return
 var old=history.pop_back()
 bank=old[0]
 used=old[1]
 picks=[]
 hint=GUIDES[3]

func cross():
 for trip in trips(bank):
  if not (trip[2].size()==picks.size() and trip[2].all(func(i):return i in picks)): continue
  if used+trip[1]>LIMITS[second]:
   tries+=1
   hint="天色已晚。请退一步，重新安排座次。"
   return
  history.append([bank,used])
  bank=trip[0]
  used+=trip[1]
  picks=[]
  if bank==end_bank: return mini_win()
  var remaining=plan(bank)
  if not remaining or used+remaining[0]>LIMITS[second]:
   tries+=1
   hint="这条路线赶不上了，点「退一步」试试另一种走法。"
  else: hint=GUIDES[3]
  return
 hint="请先选一位或两位带灯的人。"

func start_battle():
 if st.step!=5: return
 var stage=["courts14",768*(hero%2)+1,512*(hero/2)+1,766,510]
 g.trial("seasons",{"type":q.type,"n":s.level,"size":[2,3,2,3][hero],"stage":stage,"title":q.boss})

func trial_start():
 for u in g.allies:
  u.hp=u.max
  u.mp=u.cap
 for v in g.mobs:
  v.trait=""
  v.max=(72+29*s.level) if v.i else (186+68*s.level)
  v.hp=v.max
  v.atk=(10 if v.i else 19)+4*s.level
  v.def=s.level
  v.spd=(89 if v.i else 107)+2*s.level
  v.next=g.period(v)
 var boss=g.mobs[0]
 boss.name=q.boss
 boss.el=q.el
 boss.tall=true
 if hero==2: g.modules.clash.shield(boss,0.27)

func trial_after(u,f):
 if not u.foe or f.skip: return 1.0
 var boss=g.mobs[0]
 match hero:
  0:
   if not u.i:
    for v in g.live(g.allies):
     v.mp=maxi(0,v.mp-3)
     g.pop(v,"偷香 −3","ffcca6")
  1:
   if not u.i and g.live(g.allies):
    var v=g.weakest(g.live(g.allies))
    v.status.poison=2
    g.pop(v,"蝶粉","98ffaf")
  3:
   if u.i and boss.hp: g.modules.clash.shield(boss,0.08)
 return 1.0

func trial_hint():
 return BADGES[hero]

func trial_portrait(v,p,r):
 if v.i: return false
 part("locals14",hero,2,2,Rect2(p-Vector2.ONE*r,Vector2.ONE*2*r))
 return true

func trial_sprite(v,p,h,pose,alpha):
 if v.i: return false
 var box=d.sprites14[hero]
 var air=hero==1
 var move=sin(PI*g.fx.time/g.fx.len) if g.fx and v.id==g.actor.id else 0.0
 var l=h*(1.1 if air else 1.06)
 var w=l*box[2]/box[3]
 var a=sin(g.clock*(4 if air else 2.4))*(0.065 if air else 0.014)
 g.draw_set_transform(p-Vector2(move*w*0.12,l*(0.5+a+(0.065 if air else 0.0))),a*0.64+(0.09 if pose==2 else 0.0))
 crop("locals14",Rect2(box[0],box[1],box[2],box[3]),Rect2(-w/2,-l/2,w,l),Color(1,1,1,alpha))
 g.draw_set_transform(Vector2.ZERO)
 return true

func petals(i,r,t,num):
 var tint=Color(d.seasons14[i].color)
 tint.a=0.77
 for j in range(num):
  var v=fposmod(t*(0.67 if i==1 else 0.096)+j*0.772,1)
  var p=r.position+Vector2(fposmod(j*0.328+0.04*sin(j+v*4),1),v)*r.size
  g.draw_set_transform(p,0.13 if i==1 else v*4+j,Vector2(1,3.6 if i==1 else 1.6))
  g.draw_circle(Vector2.ZERO,1.8,tint,true,-1,true)
 g.draw_set_transform(Vector2.ZERO)

func trial_weather():
 petals(hero,VIEW,g.clock,40)

func result(won,rec):
 if won and st.step==5:
  st.step=6
  save()
 visit(hero,"云开雾散。听一听"+d.people[hero]+"最后的心意。" if won else "这回没能过关。重试不会消耗丹药。" if rec.lost else "战前状态已还原，随时都能再来。")

func draw():
 match view:
  "hall": hall()
  "scene","visit": scene()
  "won","gift": take_home()
  "book": book_page()
  "game": game()

func portrait(h,r):
 if h in [0,1,8,9]:
  var person=d.role14.find(h)
  var key="face%d"%person if person else "face"
  if not g.textures.has(key): g.modules.cloud.face(person,Rect2(-300,-300,2,2))
  var pts=PackedVector2Array()
  var uv=PackedVector2Array()
  for j in range(48):
   var offset=Vector2.from_angle(j*TAU/48)*0.5
   pts.append(r.get_center()+offset*r.size)
   uv.append(Vector2(0.5,0.5)+offset)
  g.draw_colored_polygon(pts,Color.WHITE,uv,g.textures[key])
  g.draw_arc(r.get_center(),r.size.x/2,0,TAU,48,GOLD,1.6,true)
 else: part("portraits",h*2,4,4,r)

func art(i,r):
 if view=="hall":
  var dims=g.picture("seasons").get_size()
  var size=Vector2(dims.x*0.5,dims.x*0.5*r.size.y/r.size.x)
  crop("seasons",Rect2((dims-size)*Vector2(i%2,i/2),size),r)
 else:
  part("seasons",i,2,2,r)
  petals(i,r,elapsed,21)
 shade_rect(Rect2(r.position+Vector2(0,r.size.y*0.28),Vector2(r.size.x,r.size.y*0.72)),Color("03182200"),Color("081523e5"))

func hall():
 shell("四 时 同 游",798,615)
 label("同行故事　%d / 4"%x.seasons.filter(func(v):return v.step==7).size(),275,142,15,WHITE)
 label("心得　%d / 8"%x.seasons.reduce(func(n,v):return n+v.opened.size(),0),885,142,15,GOLD,119,HORIZONTAL_ALIGNMENT_RIGHT)
 for i in range(4):
  var a=d.seasons14[i]
  var t=x.seasons[i]
  var left=274+i%2*372
  var y=155+i/2*198
  var r=Rect2(left,y,360,186)
  art(i,r)
  g.draw_rect(r,GOLD if r.has_point(mouse) else Color("a6a88688"),false,1)
  g.draw_rect(Rect2(left+14,y+14,129,26),Color("091920dd"))
  center(a.season+"　/　"+a.site,left+14,y+32,129,14,GOLD)
  portrait(d.role14[i],Rect2(left+20,y+108,58,58))
  label(a.name,left+92,y+139,23,GOLD)
  label(d.people[i]+"　·　"+("回访" if t.step==7 else d.acts14[t.step]),left+92,y+163,14,WHITE)
  meter(left+12,y+177,336,3,t.step,7,Color(a.color))
  g.hit(r,visit.bind(i))
 center("选择同伴进入短篇。沿途寻找三件旧物，结伴学会新招。",248,569,784,15,WHITE)
 choice("同游招式",461,601,125,book.bind(s.lead),false,37,16)
 choice("行记",598,601,83,g.open_page.bind(5),false,37,16)
 choice("回到旅途",693,601,125,back,true,37,16)

func scene():
 shell(q.name,839,650)
 label(q.season+"　/　"+q.site+"　·　"+d.people[hero],255,124,17,WHITE)
 label("旧物 %d / 3　经历 %d / 7"%[st.clues.size(),st.step],766,124,17,GOLD,258,HORIZONTAL_ALIGNMENT_RIGHT)
 var r=Rect2(255,144,770,357)
 art(hero,r)
 g.draw_rect(r,Color("b79d71"),false,1)
 if view=="scene":
  var who=script_rows[line][0]
  g.draw_rect(Rect2(255,360,770,141),Color("081d24e0"))
  portrait(who,Rect2(282,380,96,96))
  label(g.CAST[who],400,399,19,GOLD)
  text(script_rows[line][1],400,434,588,20,WHITE)
  label("%d ／ %d"%[line+1,script_rows.size()],897,397,16,WHITE,99,HORIZONTAL_ALIGNMENT_RIGHT)
  if choosing:
   for i in range(2): row(q.choice[i],"领悟「"+d.skills14[hero][i].name+"」",264+i*381,542,373,choose.bind(i),i==0,69)
  else:
   choice("读至末尾",460,556,151,forward.bind(true))
   choice("继续　›" if line<script_rows.size()-1 else "收起",628,556,177,forward,true)
  return
 var done=st.step==7
 var tip=q.epilogue[st.last] if done else [q.brief,"来试试"+q.task+"。做错了可以重来。","一桩旧事有了新的眉目。","再试一次。这回要多想一步。","天色忽变，有客自远方来。","守在这里的"+q.boss+"已经现身。战斗后恢复精、神与药品。","接下来的选择会决定先学哪一招。"][st.step]
 for i in range(3):
  var a=d.clues14[hero][i]
  spot(r.position+r.size*Vector2(a[0],a[1])*0.01,"壹贰叁"[i],inspect.bind(i),not i in st.clues,17)
 g.draw_rect(Rect2(810,444,195,39),Color("0e1e20db"))
 center("留念 · "+q.reward if done else "其"+"一二三四五六七"[st.step]+" · "+d.acts14[st.step],810,471,195,18,GOLD)
 text(hint if hint else tip,257,541,767,18,WHITE)
 if done:
  if st.clues.size()<3: center("找齐画面中三件旧物，可重选故事的最后一幕。",250,588,780,16,GOLD)
  choice("同游录",263,610,112,back)
  choice("重读",384,610,94,episode.bind("replay"))
  choice("初试",487,610,95,pastime.bind(0))
  choice("再试",591,610,95,pastime.bind(1))
  choice("招式",695,610,90,book.bind(hero))
  choice("重选心意",794,610,212,episode.bind("branch"),true,39,17,st.clues.size()==3)
 else:
  choice("同游录",475,600,141,back)
  choice(d.acts14[st.step]+"　›",631,600,174,episode,true)

func take_home():
 var mini=view=="won"
 shell(q.task+" · 事成" if mini else "同游 · "+q.name,721,389)
 var skill=d.skills14[hero][st.path]
 center(g.modules.tides.badges(stars) if mini else "领悟「"+skill.name+"」",286,286,707,29,GOLD)
 text(AFTER[hero][second] if mini else q.epilogue[st.last],329,342,620,20,WHITE)
 if not mini: center(skill.desc,303,399,674,18,WHITE)
 var msg=("同行经历已更新　·　铜钱 +35" if fresh else "本次为重玩　·　奖励已领")+"　最高 %d 星"%st.best if mini else "铜钱 +120　星砂 +80　修为 +55" if fresh else "心意已定　·　可随时更换招式"
 center(msg,296,450,689,17,GOLD)
 choice("返回"+q.site,531,483,218,back,true)

func book_page():
 shell("同游招式",780,498)
 for i in range(4): choice(d.people[i],288+i*177,189,167,book.bind(i),i==hero)
 for j in range(2):
  var skill=d.skills14[hero][j]
  var unlocked=j in st.opened
  var y=262+j*108
  g.draw_rect(Rect2(289,y,698,92),Color("14323a"))
  label(skill.name if unlocked else "未曾领悟",305,y+32,21,GOLD)
  label("耗神 %d　·　"%skill.cost+skill.desc if unlocked else q.choice[j],305,y+66,17,WHITE)
  choice("使用中" if unlocked and st.path==j else "切换" if unlocked else "待习得",851,y+27,119,set_skill.bind(j),unlocked and st.path==j,38,17,unlocked)
 center("每人每战可施展一次。收齐三件旧物后，重选心意可领悟另一招。",256,506,768,17,WHITE)
 choice("返回",486,536,146,back)
 choice("前往"+q.site,649,536,169,visit.bind(hero),true)

func game():
 shell(q.task+" · "+("再试" if second else "初试"),817,548)
 label(q.site+"　·　"+d.people[hero],271,173,17,WHITE)
 label(("贰" if second else "壹")+"　／　贰",893,173,17,GOLD)
 match hero:
  0: kitchen()
  1: scale_pan()
  2: chimes()
  3: ferry()
 center(hint,254,508,772,17,GOLD)
 choice("暂离",364,558,90,back)
 choice("重来",467,558,98,pastime.bind(second))
 choice("下一步提示" if guided else "看提示",578,558,151,help)
 choice("请同伴相助",742,558,170,assist,true)

func kitchen():
 var order=d.orders14[second][orders]
 portrait(order[0],Rect2(287,199,78,78))
 label("第 %d 碗　·　"%[orders+1]+g.CAST[order[0]],388,227,18,GOLD)
 text(order[4],388,261,611,18,WHITE)
 for row_id in range(3):
  label(["汤底","口感","配菜"][row_id],322,331+53*row_id,18,WHITE)
  for j in range(d.cookLabels14[row_id].size()):
   choice(d.cookLabels14[row_id][j],400+j*117,303+53*row_id,108,ingredient.bind(row_id,j),picks[row_id]==j)
 choice("端面",798,347,149,serve,true,54,20)

func scale_pan():
 center("三味十二钱，须有晚桂，不用雪芽。" if second else "两味七钱，须有霞珀。",252,234,778,21,GOLD)
 for i in range(6):
  var item=d.scents14[i]
  var left=287+118*i
  choice(item[0],left,278,108,spice.bind(i),i in picks,87,19)
  center("%d 钱"%item[1],left,354,108,15,Color(item[2]))
 label("秤上 %d 味　　合计 %d / %d 钱"%[picks.size(),amount(),7+second*5],399,435,19,WHITE)
 choice("合香",729,404,141,weigh,true,44)

func chimes():
 var names=song.map(func(i):return d.bells14[i])
 center("　".join(names) if guided else "细听山中钟声　　共 %d 声"%song.size(),254,228,772,21,GOLD)
 for i in range(5):
  var left=343+i*123
  var lit=listen and beat>=0 and song[beat]==i
  var r=Rect2(left,274,103,104)
  g.draw_rect(r,Color("735037") if lit else Color("193239"))
  g.draw_rect(r,GOLD if lit or r.has_point(mouse) else Color("9c8659"),false,1)
  center(d.bells14[i],left,326+int(lit)*6,103,33,GOLD)
  center(str(i+1),left,359,103,16,WHITE)
  g.hit(r,ring.bind(i))
 label("已应　"+" ".join(picks.map(func(i):return d.bells14[i])),350,441,18,WHITE)
 choice("重新听钟" if listen or picks else "听钟",785,410,143,play,true,44)

func ferry():
 center("灯在"+("对岸" if bank&16 else "此岸")+"　　　剩余 %d / %d 刻"%[LIMITS[second]-used,LIMITS[second]],253,227,775,20,GOLD)
 for side in range(2):
  label(["此岸","对岸"][side],293,294+side*79,20,GOLD if bool(bank&16)==bool(side) else WHITE)
 for i in range(cost.size()):
  var right=bool(bank&(1<<i))
  choice("%s　%d 刻"%[d.riders14[i],cost[i]],365+i*157,259+int(right)*79,144,rider.bind(i),i in picks,56,17,right==bool(bank&16))
 choice("退一步",494,419,129,undo,false,40,17,not history.is_empty())
 choice("带灯返回" if bank&16 else "撑船渡河",637,419,154,cross,true)
