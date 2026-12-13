extends "res://systems/page.gd"
## 只在施招、受击时改变战况。预告与绘制不消耗随机数或回合。
const NOTES={"流风诀":" · 破甲，打断蓄力","磐石心":" · 架势中可反击","回春术":" · 净化回神 5","净泉雨":" · 净化回神 5","沧海珠":" · 代挡下次单攻并反击","金城阵":" · 唤灵守阵"}
var ui:
 get: return g.modules.arena
var clash:
 get: return g.modules.clash

func install():
 for h in range(4):
  for m in d.books[h]:
   m.desc+=NOTES.get(m.name,"")
   if h==2: m.desc+=" · 换系增伤 25%"

func bamboo(v,turn):
 var late=v.hp*2<=v.max
 if turn%2==1 and not late: return null
 var q=d.bossCards10[v.trait][1].duplicate()
 q.heavy=true
 if late:
  if turn%2==1:
   q.name="裂竹穿云"
   q.target="foe"
   q.power=1.6
   q.hits=2
   q.erase("bad")
  else:
   q.name="百节回春"
   q.power=0.64
   q.selfShield=0.08
 return q

func phase(v):
 if v.trait!="逆生竹王" or not v.hp or v.hp*2>v.max or v.get("bent",false): return
 v.bent=true
 g.pause_banner("逆竹折腰　·　穿云单攻与群毒交替，流风诀可破势",1.35)

func cast(f,u):
 if g.battle.demo or g.battle.trial: return
 var m=f.skill
 if u.foe:
  u.erase("broken")
  if m.target=="foe" and m.power:
   var victim=f.targets[0]
   var ally=victim.get("ward",-1)
   for v in g.live(g.allies):
    if v.id==ally and not v.status.get("ice",0) and not v.status.get("stun",0):
     victim.erase("ward")
     f.protected=victim
     f.targets=[v]
     g.pop(v,"护阵","94ffdb")
     g.battle.saved=true
     break
  return
 if m.name=="磐石心": u.counter=true
 if u.id==2 and m.power and m.el>=0 and not m.has("itemId") and not m.has("duo"):
  if u.has("last_el") and u.last_el!=m.el:
   f.shift=true
   g.pop(u,"转灵","aef5ff")
  u.last_el=m.el

func contact(f,u,v):
 if u.foe or g.battle.demo or g.battle.trial: return
 var m=f.skill
 if m.name=="流风诀" and v.hp:
  v.pierce=2
  if clash.intent(v,true).get("heavy",false):
   v.broken=true
   g.score.breaks+=1
   g.pop(v,"破势","ffdfa5",true)
 if m.name=="沧海珠" and v.hp: v.ward=u.id
 if u.id==1 and m.get("clean",false) and clash.afflicted(v) and not f.has("cleansed"):
  f.cleansed=true
  clash.heal(u,0,5)
  g.pop(u,"净脉","aaffd7")
 if not v.hp and m.target in ["dead","revive"]:
  g.pop(v,"回魂","bbffdf",true)
  g.battle.raised=true

func remark():
 if g.battle.get("raised",false): return "林月棠　「慢点起身。听得见我说话么？」"
 if g.battle.get("saved",false): return "陆昭宁　「下回换你替我挡，我可记着了。」"
 if 4 in g.score.used: return "林月棠　「你居然还记得竹林里那几声笛子。」"
 if g.score.breaks>0: return "沈听澜　「它刚一沉肩，我就知道要坏事。」"
 return ""

func flourish(f,u):
 var m=f.skill
 var t=f.time-f.hit
 var a=ui.window(t,-0.39,0.48,0.18)
 if m.get("duo",-1)==4 and f.time<1: ui.ink("月棠，还是竹林里那支曲子！",Vector2(835,460),20,WHITE)
 if a<=0 or g.prefs[3]: return
 var start=ui.point(u)-Vector2(0,ui.height(u)*0.5)
 for v in f.targets:
  var end=ui.point(v)-Vector2(0,ui.height(v)*0.45)
  if not u.foe and u.id==0 and m.power and m.cost and not m.has("duo"):
   for j in range(3):
    var k=clampf((t+0.36-j*0.075)*3.8,0,1)
    var prev=start
    for n in range(12):
     var r=k*(n+1)/12.0
     var pos=start.lerp(end,r)-Vector2(0,(45+j*43)*sin(PI*r))
     g.draw_line(prev,pos,Color("9dfff6",a*r*0.8),1+3*r,true)
     prev=pos
    g.draw_line(prev,prev+Vector2(34,17),Color(WHITE,a),4,true)
  if m.get("clean",false) or m.target in ["dead","revive"]:
   for j in range(18):
    var k=fposmod(j*0.618+t,1)
    var pos=end+Vector2(56*sin(j*4+t*3),60-k*133)
    g.draw_circle(pos,3+9*k,Color("8dffd9",a*(1-k)*0.38))
    g.draw_circle(pos,2,Color(WHITE,a))
  if m.name in ["沧海珠","金城阵"] or f.has("protected"):
   var p=end+Vector2(66,-36-35*sin(a*PI))
   part("pets",2,3,2,Rect2(p-Vector2.ONE*44,Vector2.ONE*88),Color(1,1,1,a))
   g.draw_arc(end,78,-1.4,1.4,32,Color("a1ffe0",a),4,true)
  if f.has("shift"):
   for i in range(5):
    var dir=Vector2.RIGHT.rotated(i*TAU/5+t*4)
    g.draw_line(end+dir*38,end+dir*108,Color(ui.tint(m.el),a),3,true)
