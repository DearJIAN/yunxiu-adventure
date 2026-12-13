extends "res://systems/page.gd"

var info

func enter(arg):
 info=arg

func retry():
 if g.fight_key!="plot" or info!=null: return
 var b=g.battle
 g.resume_field()
 g.begin(b.type,b.n,b.size,"plot",b.get("original31",{}))

func key(k):
 if k==KEY_R: return retry()
 if k in [KEY_ENTER,KEY_ESCAPE,KEY_SPACE]: back()

func draw():
 if info==null:
  shell("暂避锋芒",670,320)
  center("已在本境入口恢复。保留已获经验与装备。",330,340,620,20,WHITE)
  center("敌人每三次行动发动重击，防御可减伤并恢复神。",330,388,620,17,GOLD)
  center("也可以先去支路找宝箱，换上更强的装备。",330,421,620,17,GOLD)
  if g.fight_key=="plot":
   choice("再战 R",465,448,160,retry,true)
   choice("重新出发",655,448,160,back)
  else: choice("重新出发",560,448,160,back,true)
  return
 var finale=info.boss and s.area==2
 shell(("天门重开" if finale else "镇守已破") if info.boss else "战斗胜利",670,634)
 var a=g.score
 g.modules.cloud.face(g.allies[0].id,Rect2(360,121,88,88))
 label(g.grade(),476,189,70,GOLD)
 label("%d 手　·　伤害 %d"%[a.round,a.damage],557,156,23,WHITE)
 label("连锁 %d　合击 %d　打断 %d　倒下 %d"%[a.links,a.joints,a.breaks,a.outs],557,190,16,GOLD)
 var count=g.mobs.size()
 center(("背袭先手 · " if g.battle.ambush else "")+"击败 "+g.mobs[0].name+("等 %d 只"%count if count>1 else ""),327,244,626,21,WHITE)
 for i in range(info.rows.size()):
  var left=344+i%2*303
  var y=267+i/2*48
  g.draw_rect(Rect2(left,y,286,42),Color("1e4042aa"))
  label(info.rows[i][0],left+16,y+28,18,WHITE)
  label(info.rows[i][1],left+144,y+28,18,GOLD,123,HORIZONTAL_ALIGNMENT_RIGHT)
 if info.level<s.level:
  center("境界提升　Lv. %d → Lv. %d　精、神已回满"%[info.level,s.level],317,503,646,20,Color("9ee5ca"))
  if info.level<3 and s.level>=3: center("全员领悟绝技 · 天河落等",317,536,646,18,GOLD)
 else: center("距离升级还需 %d 点经验"%(45+25*(s.level-1)-s.xp),317,505,646,17,WHITE)
 var reply=g.modules.cadence.remark()
 if reply: center(reply,317,569,646,17,Color("b8ffe4"))
 elif not info.boss and g.fight_key!="guard30": center("普通怪物将在野外探索 75 秒后重现",317,569,646,16,WHITE)
 choice("继续探索",562,604,156,back,true)
