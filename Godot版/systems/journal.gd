extends "res://systems/page.gd"
const HONOURS=["初战告捷","久经沙场","锦衣藏阁","神工","山野行家","药香","锤炼","货通南北","踏遍一境","四象归位","三境归晴","万家灯火"]
const TARGET=[1,20,30,15,6,3,2,1,100,1,1,7]
const UNITS=["胜利","胜利","装备种类","强化等级","采集","制药","锻造","出售","探索率","秘境","主线首领","交付委托"]
var tab=0
var shelf=0
var start=0

func enter(which):
 tab=which if which!=null else 0
 shelf=0
 start=0

func medals():
 var max_map=0
 for i in range(7): max_map=max(max_map,g.exploration(i))
 var rank=(s.up.values()+[0]).max()
 return [s.fights,s.fights,s.collection.size(),rank,s.picked,s.brew,s.made,x.life.sold,max_map,int(s.flags.get("cleared",false)),int(s.flags.get("won",false)),s.quests.count(2)]

func claim(i):
 if i in x.life.awards or medals()[i]<TARGET[i]: return
 x.life.awards.append(i)
 s.dust+=20
 g.modules.music.chime("confirm")
 save()
 say(HONOURS[i]+"　星砂 +20")

func turn(value):
 shelf=cycle(shelf+value,d.suits.size()+1)
 start=0

func scroll(n):
 start=clampi(start+n,0,10 if tab==1 else 6)

func click(_at,b,pressed):
 if pressed and b in [4,5]: scroll(b*2-9)

func key(k):
 match k:
  KEY_L,KEY_ESCAPE: back()
  KEY_LEFT,KEY_RIGHT: turn(-1 if k==KEY_LEFT else 1)
  KEY_DOWN,KEY_UP: scroll(-1 if k==KEY_UP else 1)

func draw():
 shell("云岫万物志",817,665)
 var titles=["怪物图鉴","装备 %d / 160"%s.collection.size(),"成就 %d / 12"%x.life.awards.size()]
 for i in range(3): choice(titles[i],383+i*177,101,161,enter.bind(i),tab==i)
 match tab:
  0:
   for j in range(4):
    var y=175+j*103
    var part_rect=d.monsterRects[j]
    crop("beasts",Rect2(part_rect[0],part_rect[1],part_rect[2],part_rect[3]),Rect2(299,y,92,82))
    label(d.titles[j+4],427,y+34,22,GOLD)
    label(["寒息 · 冰冻　推荐雷系","毒藤 · 中毒　推荐净化","封羽 · 封印　推荐水系","落雷 · 眩晕　推荐土系"][j],427,y+64,17,WHITE)
    label("主怪讨伐 %d"%x.life.kills[j] if x.life.kills[j] else "尚未讨伐",786,y+49,17,GOLD)
  1:
   var loose=shelf==d.suits.size()
   var ids=range(144,160) if loose else d.suits[shelf].ids
   var title="散件与信物" if loose else d.suits[shelf].name
   center(title+"　%d / %d"%[shelf+1,d.suits.size()+1],394,188,486,21,GOLD)
   choice("‹",413,158,54,turn.bind(-1))
   choice("›",811,158,54,turn.bind(1))
   start=clampi(start,0,max(0,ids.size()-6))
   for j in range(start,min(start+6,ids.size())):
    var y=211+(j-start)*65
    var i=ids[j]
    var item=d.gear[i]
    g.gear_icon(i,Vector2(325,y+28),57)
    label(item[0],378,y+24,18,GOLD)
    var lines=[d.slots[item[1]],g.modules.cloud.stat(1 if item[1]==5 else item[1],g.gear_value(i))]
    for fx in d.relic[i].fx: lines.append(g.modules.cloud.stat(fx[0],fx[1]))
    label("　".join(lines),378,y+49,15,WHITE,426)
    var state="已持有" if i in s.owned else ("曾收集" if i in s.collection else ("查看来历" if loose else "查看打造"))
    choice(state,832,y+10,128,open.bind("forge",i))
   if ids.size()>6: arrows(ids.size())
  2:
   var counts=medals()
   start=clampi(start,0,6)
   for j in range(start,start+6):
    var y=174+(j-start)*73
    g.tile("icons26",j*2,4,6,Vector2(326,y+23),50)
    label(HONOURS[j],385,y+28,20,GOLD)
    label("%d / %d　·　%s"%[min(counts[j],TARGET[j]),TARGET[j],UNITS[j]],565,y+28,17,WHITE)
    var done=j in x.life.awards
    choice("已领取" if done else "领 20 星砂",817,y+3,130,claim.bind(j),false,39,16,not done and counts[j]>=TARGET[j])
   arrows(12)
 choice("返回",584,625,118,back,true)

func arrows(total):
 choice("上页",966,228,56,scroll.bind(-6),false,34,14,start>0)
 choice("下页",966,546,56,scroll.bind(6),false,34,14,start+6<total)
