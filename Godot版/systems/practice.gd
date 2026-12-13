extends "res://systems/page.gd"
## 每位同伴独立的境界、经脉、四个流派与剑谱。
var page=0
var branch=0
var offset=0
var selected=-1
var hero: int:
 get: return g.hero

func enter(arg):
 if arg!=4 and not g.gate("grow"):
  say(d.gateTable.grow.hint)
  return back()
 if g.origin=="field": g.hero=s.lead
 set_page(0 if arg==null else arg)
 branch=0

func set_page(which):
 page=which
 offset=0
 selected=-1

func choose(h):
 g.hero=h
 offset=0
 selected=-1

func choose_branch(id):
 branch=id

func click(_at,b,down):
 if down and b in [4,5]: offset=max(0,offset+b*2-9)

func key(k):
 match k:
  KEY_ESCAPE,KEY_U: back()
  KEY_Q: choose((hero+1)%g.party_size())
  KEY_LEFT,KEY_RIGHT:
   if page!=4: set_page(cycle(page+(1 if k==KEY_RIGHT else -1),4))
  KEY_DOWN,KEY_UP: offset=max(0,offset+(1 if k==KEY_DOWN else -1))

func threshold(h):
 var stage=s.rank[h]
 return [30+stage*8,1+stage/15,1+stage/12]

func rank_name(stage):
 return d.realms75[stage/3]+" · "+d.sigils9[stage%3]

func enough(h):
 var c=threshold(h)
 return s.rank[h]<29 and s.cult[h]>=c[0] and s.leaf>=c[1] and s.ore>=c[2]

func rise():
 if not enough(hero): return say("修为或材料不足")
 if s.rank[hero]%3==2:
  if not hero in s.party: return say("请先让该角色出战")
  var rank=s.rank[hero]/3
  g.trial("practice",{"type":7,"n":1+rank*2,"size":1+min(4,rank),"hero":hero,"ascend":hero,"title":"突破 · 心魔"})
 else: promote(hero)

func result(won,record):
 g.hero=record.hero
 g.open_mode("practice",0)
 g.hero=record.hero
 if won: promote(record.hero)
 else: say("心魔未破，材料仍在")

func promote(h):
 if not enough(h): return
 var q=threshold(h)
 s.points[h]+=4 if s.rank[h]%3==2 else 2
 s.cult[h]-=q[0]
 s.leaf-=q[1]
 s.ore-=q[2]
 s.rank[h]+=1
 g.rest()
 save()
 g.modules.music.chime("confirm")
 say(d.people[h]+" · "+rank_name(s.rank[h]))

func learn(id):
 var cost=0
 var trial=g.laboratory and x.workshop.allSkills
 if page==1:
  cost=s.veins[hero][id]+1
  if cost>5: return say("此脉已通")
 elif page==2:
  if id in s.schools[hero]: return
  if id%4 and not id-1 in s.schools[hero] and not trial: return say("请先习得前式")
  cost=[1,2,3,5][id%4]
  if trial: cost=0
 else: return
 if s.points[hero]<cost: return say("技能点不足")
 var loss=g.modules.craft.snapshot()
 s.points[hero]-=cost
 if page==1: s.veins[hero][id]+=1
 elif trial:
  for j in range(id-id%4,id+1):
   if not j in s.schools[hero]: s.schools[hero].append(j)
 else: s.schools[hero].append(id)
 g.modules.craft.refresh(loss)
 g.modules.music.chime("confirm")
 say("有所领悟")

func draw():
 if page==4: return board()
 shell("问 道　·　"+d.people[hero]+"　　 技能点 "+str(s.points[hero]),822,610)
 for h in range(g.party_size()):
  var left=253+h*195
  var r=Rect2(left,129,186,60)
  g.draw_rect(r,Color("504f31") if h==hero else Color("0e252c"))
  g.draw_rect(r,GOLD if h==hero else Color("a1875988"),false,1)
  g.modules.cloud.face(h,Rect2(left+6,137,46,46))
  label(d.people[h],left+61,153,16,GOLD)
  label(rank_name(s.rank[h]),left+61,177,14,WHITE)
  g.hit(r,choose.bind(h))
 for i in range(4): choice(["境界突破","经脉","流派","技能总览"][i],363+i*141,204,130,set_page.bind(i),page==i,37,16)
 match page:
  0: stages()
  1: veins()
  2: schools()
  3: abilities()
 choice("十二心诀　·　6",388,600,196,open.bind("manuals",hero*3))
 choice("编队",593,600,126,g.open_page.bind(0))
 choice("返回",730,600,126,back,true)

func stages():
 var stage=s.rank[hero]
 for i in range(10):
  var r=Rect2(251+i*78,255,70,61)
  g.draw_rect(r,Color("473927") if stage/3==i else Color("13272cbd"))
  g.draw_rect(r,GOLD if stage/3==i else Color("a1875988"),false,1)
  var color=GOLD if stage/3==i else (Color("9be5d6") if stage/3>i else Color("a0b0af"))
  center(d.realms75[i],r.position.x,r.position.y+25,70,15,color)
  center(["○○○","●○○","●●○","●●●"][clampi(stage-i*3+1,0,3)],r.position.x,r.position.y+48,70,11,color)
 dark(251,328,773,206,0.66)
 center(rank_name(stage),265,376,752,22,GOLD)
 if stage>=29:
  center("九天之上，再无桎梏。",265,435,752,19,WHITE)
  return
 var c=threshold(hero)
 center("下一阶 · "+rank_name(stage+1)+"　攻击 +2　防御 +1　精 +9　神 +2",265,414,752,17,WHITE)
 center("修为 %d / %d　月露草 %d / %d　青晶矿 %d / %d"%[s.cult[hero],c[0],s.leaf,c[1],s.ore,c[2]],265,454,752,17,GOLD)
 choice("挑战心魔" if stage%3==2 else "凝神进阶",457,482,139,rise,true)
 choice("寻草",607,482,98,g.modules.shop.hunt.bind(19))
 choice("采矿",716,482,98,g.modules.shop.hunt.bind(20))
 center("战斗积累修为，候补得一半。每升大境需通过试炼，失败保留突破材料。",249,570,782,16,WHITE)

func veins():
 for j in range(6):
  var left=256+j%2*388
  var y=266+j/2*93
  var n=s.veins[hero][j]
  g.draw_rect(Rect2(left,y,373,81),Color("0a2027ab"))
  g.tile("icons26",[6,0,12,19,21,23][j],4,6,Vector2(left+33,y+39),45)
  label(d.channels9[j]+"　%d / 5"%n,left+68,y+29,19,GOLD)
  label(d.channelDesc9[j],left+68,y+60,14,WHITE)
  choice("圆通" if n==5 else "%d 点"%(n+1),left+281,y+19,78,learn.bind(j),false,39,15,n<5)
 center("每次打通一重，效果累加。阴阳维脉的异常命中加成按百分点计算。",243,566,795,16,WHITE)

func schools():
 for i in range(4):
  choice(d.paths9[hero][i]+"流",389+i*126,258,114,choose_branch.bind(i),branch==i,34,16)
 for j in range(4):
  var id=branch*4+j
  var q=d.scrolls9[hero][id]
  var y=306+j*69
  g.modules.cloud.glyph(q,Vector2(299,y+28),48)
  var kind="心法" if q.has("passive") else ("绝技" if q.get("ult",false) else d.disciplines[q.el]+"系")
  label(kind+" · "+q.name,345,y+21,18,GOLD)
  label(q.desc+("　消耗 %d 神"%q.cost if q.get("cost",0)>0 else ""),345,y+48,15,WHITE,490)
  var known=id in s.schools[hero]
  var locked=j>0 and not id-1 in s.schools[hero] and not (g.laboratory and x.workshop.allSkills)
  choice(("已生效" if q.has("passive") else "已学会") if known else ("需前式" if locked else str([1,2,3,5][j])+" 点领悟"),857,y+9,133,learn.bind(id),false,38,15,not known and not locked)
  g.draw_line(Vector2(267,y+61),Vector2(1007,y+61),Color("a88f4d55"))

func abilities():
 var all=g.exclusive(hero)+s.known[hero].map(func(j):return d.artsList4[j])
 offset=clampi(offset,0,all.size()-5)
 center("已学的专属技能与五行仙术在战斗中全部可用，无需装配。",260,274,752,16,GOLD)
 for i in range(offset,min(all.size(),offset+5)):
  var q=all[i]
  var y=289+(i-offset)*59
  g.modules.cloud.glyph(q,Vector2(299,y+25),44)
  label(q.name,343,y+20,18,GOLD)
  label(q.desc,343,y+44,14,WHITE,470)
  label("%d 神"%q.get("cost",0),837,y+31,16,WHITE)
 choice("上页",920,302,81,scroll.bind(-5),false,35,16,offset>0)
 choice("下页",920,526,81,scroll.bind(5),false,35,16,offset+5<all.size())

func scroll(n):
 offset+=n

func board():
 shell("顾伯 · 镇务堂委托",856,654)
 var progress=g.progress_list()
 for i in range(7):
  var y=108+i*69
  var q=d.commissions[i]
  row(q[0]+"　·　酬金 %d"%q[4],q[5] if s.quests[i]==2 else q[1],254,y,501,g.quest_action.bind(i))
  center("%d / %d"%[min(progress[i],q[3]),q[3]],762,y+37,97,17,GOLD)
  choice(["接取","交付","已完成"][s.quests[i]],866,y+12,151,g.quest_action.bind(i),false,40,16,s.quests[i]!=2)
 choice("返回镇上",406,611,133,open.bind("shop"))
 choice("出城探索",565,611,133,g.modules.town.enter.bind(-1))
 choice("返回",724,611,133,back,true)
