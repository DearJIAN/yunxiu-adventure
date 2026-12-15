extends "res://systems/page.gd"
## 章节、对白、支线追踪共用原存档中的故事标记。
var view="log"
var page_index=-1
var offset=0
var picked=0
var progress: Dictionary:
 get: return x.story
var town:
 get: return g.modules.town

func enter(arg):
 view=arg if arg else ("log" if s.phase<7 else "book")
 page_index=-1
 offset=max(0,progress.history.size()-11) if view=="history" else 0
 picked=0
 if view=="book" and s.phase<7: view="log"

func back():
 if view=="recap": return enter("book")
 if view=="history": return enter("log")
 super.back()

func key(k):
 match k:
  KEY_ESCAPE,KEY_N,KEY_Y: back()
  KEY_ENTER,KEY_G:
   if view!="history": g.track()
  KEY_UP: scroll(-1)
  KEY_DOWN: scroll(1)
  KEY_PAGEUP: scroll(-6)
  KEY_PAGEDOWN: scroll(6)

func click(_at,b,pressed):
 if pressed and b in [4,5]: scroll(b*2-9)

func scroll(n):
 if view=="log":
  picked=clampi(picked+n,0,max(0,rows().size()-1))
  offset=clampi(offset,min(picked,offset),max(0,picked-8))
 else:
  offset=max(0,offset+n)

func nav(total,capacity,left=1006):
 if total<=capacity: return
 choice("上页",left,127,57,scroll.bind(-capacity),false,33,15,offset>0)
 center("%d/%d"%[offset+1,total],left,353,57,14,GOLD)
 choice("下页",left,535,57,scroll.bind(capacity),false,33,15,offset+capacity<total)

func follow(which):
 if which is String and which.begins_with("bill33_"): return g.modules.playhouse.clue(which)
 if which in ["search29","bell29"]: return g.modules.river.seek(which=="search29")
 if which=="story": return g.track()
 if which=="book": return enter("book")
 if which=="board": return g.open_quests()
 if which in ["feast","seasons"]: return open(which)
 if which in ["hunt","fog"]:
  if which=="hunt": progress.hunting=true
  town.enter(-1)
  if which=="fog" and g.modules.land.weather()!=4: return open("village","wait")
  for o in g.objects:
   if o.type in [4,5,6] and g.available(o): return g.modules.land.pursue(g.xy(o),o.key)
  return say("等待妖群刷新或前往另一境")
 if which=="box" and progress.room==8:
  g.resume_field()
  return g.modules.land.pursue(Vector2(151,288),"box")
 town.enter(0)
 if which=="box": return town.find("door8")
 var night=g.modules.drama.night()
 if (which=="mist" and g.modules.land.weather()!=4) or (which=="night" and not night) or (which in ["friend","child"] and night): return open("village","wait")
 town.find({"child":"npc7","friend":"npc1","night":"npc3","mist":"mist"}[which])

func rows():
 var a=progress
 var v=[]
 if s.phase<7:
  v.append(["主线 · 云桥旧梦",d.aims8[s.phase],"story","追踪" if s.phase else "开始序章"])
 else:
  v.append(["天痕长歌 · "+(d.scenes9[s.step].name if s.step<35 else "长歌已尽"),d.scenes9[s.step].title if s.step<35 else "查看结局","book","章节"])
  v.append(["序章 · 云桥旧梦","已结",""])
 v.append_array(g.modules.river.logs())
 v.append_array([
  ["春宴 · 一盏人间","%d / 7　·　云桥七席"%x.invites.rows.filter(func(q):return q.end>=0).size() if g.gate("feast") else "推进主线至《天痕再现》后开启","feast","请帖簿" if g.gate("feast") else "未开启"],
  ["同伴 · 四时同游","%d / 4　·　专属招式与往事"%x.seasons.filter(func(q):return q.step>=7).size() if g.gate("seasons") else "推进主线至《天痕再现》后开启","seasons","去同游" if g.gate("seasons") else "未开启"],
  ["支线 · 镇务堂","%d / 7 已交付"%s.quests.count(2),"board","委托簿"],
  ["悬赏 · 山野除祟","战胜三队野怪　%d/3"%a.hunt,"" if a.paid else "hunt","寻敌" if a.hunting else "揭榜"],
  ["奇遇 · 纸鸢","白天去长街西侧找阿满","" if a.child else "child"],
  ["夜巡 · 守夜人","入夜带两块青晶矿找顾伯","" if a.night else "night"],
  ["人物 · 月棠 · 灯影","好感 %d　竹涧救人后带旧信在白天相见"%a.bond,"" if a.friend else "friend"],
  ["隐藏 · 织户旧信","在南街旧宅里找一只木匣","" if a.box else "box"],
  ["隐藏 · 雾中拾珠","雾天去桥心寻找微光","" if a.mist else "mist"],
  ["奇遇 · 雾中来客","大雾时野外妖群的首领会化作雾灵","" if a.fog else "fog"]])
 var rank=func(e): return 0 if e[2] in ["story","book"] else (3 if e[2]=="" else (2 if e.size()>3 and e[3]=="未开启" else 1))
 v.sort_custom(func(a,b):return rank.call(a)<rank.call(b))
 return v

func log_view():
 var review=view=="history"
 jade_shell("对 白 回 顾" if review else "任 务 提 示",1060,636)
 if review:
  var history=progress.history
  offset=clampi(offset,0,max(0,history.size()-11))
  if not history: center("还没有结束的对话记录。",264,295,760,20,JADE_SOFT)
  for i in range(offset,min(history.size(),offset+11)):
   var line=history[i]
   label(line,190,148+40*(i-offset),16,Color("a87c2e") if line.begins_with("抉择") else JADE_INK,880)
  nav(history.size(),11)
 else:
  var all=rows()
  picked=clampi(picked,0,all.size()-1)
  offset=clampi(offset,0,max(0,all.size()-9))
  var entry=all[picked]
  var complete=entry[2]==""
  jade_box(Rect2(140,96,450,462),Color("fdf8ea"),Color("d8c391"),12,1)
  cover(art_of(entry),Rect2(156,112,418,236))
  g.draw_rect(Rect2(156,112,418,236),Color("c9a45c"),false,2)
  label(entry[0],156,386,22,JADE_INK,418)
  text(entry[1],156,414,418,17,Color("8a5a1e"))
  text(note_of(entry),156,448,418,16,JADE_SOFT)
  if complete: center("已完成",156,532,418,18,Color("2e7d5b"))
  else: jade_primary(entry[3] if entry.size()>3 else "追踪",275,500,180,follow.bind(entry[2]))
  jade_box(Rect2(612,96,420,462),Color("eef7f9"),Color("8fb8bf"),12,1)
  for i in range(offset,min(all.size(),offset+9)):
   var e=all[i]
   var y=108+49*(i-offset)
   var r=Rect2(626,y,392,43)
   if i==picked:
    g.modules.cloud.gradient("questpick",r,[Color("fff3c4"),Color("ffd76e00")],0)
   elif r.has_point(mouse):
    g.draw_rect(r,Color("dceef2"))
   label(e[0],640,y+28,16,JADE_SOFT if e[2]=="" else JADE_INK,290)
   var locked=e.size()>3 and e[3]=="未开启"
   label("已完成" if e[2]=="" else ("未开启" if locked else "进行中"),936,y+28,14,Color("2e7d5b") if e[2]=="" else (JADE_SOFT if locked else Color("b07d2a")),70)
   g.draw_line(Vector2(640,y+43),Vector2(1004,y+43),Color("c4dde2"))
   g.hit(r,select_row.bind(i))
  if all.size()>9:
   jade_choice("上页",1044,120,64,scroll.bind(-9),false,34,15,offset>0)
   center("%d/%d"%[picked+1,all.size()],1044,340,64,14,JADE_SOFT)
   jade_choice("下页",1044,500,64,scroll.bind(9),false,34,15,offset+9<all.size())
 jade_choice("任务日志" if review else "对白回顾",343,590,147,enter.bind("log" if review else "history"))
 jade_choice("候时",502,590,101,open.bind("village","wait"))
 jade_choice("天痕长歌",615,590,146,enter.bind("book"),false,39,17,s.phase>=7)
 jade_choice("继续游历",773,590,143,back,true)

func select_row(i):
 picked=i

func art_of(entry):
 var key=str(entry[2])
 if key.begins_with("bill33_"): return "inn18"
 return {"story":"bridge","book":"bamboo36","feast":"feast20","seasons":"seasons","board":"town","hunt":"demoField","child":"quay29","night":"bridgenight29","friend":"bamboo36","box":"rooms","mist":"bridgerain29","fog":"forest21","search29":"quay29","bell29":"quaynight29"}.get(key,"bridge")

func note_of(entry):
 var key=str(entry[2])
 if key.begins_with("bill33_"): return "镇务堂的委托线索，查清来历再交付。"
 return {"story":"云桥旧梦未了，跟着当前目标走，迷路时按 G 追踪。","book":"天痕长歌的主线章节，终章问道长生，完成后可在此回顾每一幕。","feast":"集齐云桥七席的请帖，春宴之日自有分晓。","seasons":"与同伴四时同游，解锁专属招式与往事。","board":"镇务堂委托簿，接取、交付都在堂中办理。","hunt":"战胜三队野怪后回镇务堂领赏。","child":"阿满的纸鸢挂在了长街西侧，白天去寻他。","night":"入夜后带两块青晶矿去找守夜的顾伯。","friend":"月棠的旧信与灯影，竹涧救人之后再相见。","box":"南街旧宅的木匣里，藏着织户的旧信。","mist":"雾天桥心有微光，雾中拾珠靠的是缘分。","fog":"大雾时野外妖群首领会化作雾灵，小心迎战。","search29":"应了方嫂的事，去河边寻人。","bell29":"铃声所指之处，或有故人消息。"}.get(key,"行记所载，照此追踪即可。")

func recap(i):
 view="recap"
 page_index=i

func recap_view():
 shell(d.chapters9[page_index][0],822,577)
 var n=0
 for j in range(s.step):
  var q=d.scenes9[j]
  if q.chapter!=page_index: continue
  var y=158+n*80
  label(q.title,283,y,19,GOLD)
  if s.choices.has(str(j)): label("抉择 · "+s.choices[str(j)],600,y,17,GOLD)
  text(q.lines[-1],283,y+29,704,17,WHITE)
  n+=1
 if not n: center("此章尚未完成第一幕。",319,299,642,17,WHITE)
 choice("返回章节",553,578,171,back,true)

func book():
 if s.step>=35: return ending()
 var q=d.scenes9[s.step]
 shell("天痕长歌 · "+q.name,1040,585)
 var prev=d.scenes9[s.step-1] if s.step>0 else null
 center("上回说到："+(prev.lines[-1] if prev else "云桥旧梦初醒，古玉刻着自己的名字。"),163,124,950,16,JADE_SOFT)
 for i in range(7):
  var l=155+i*140
  var id=[3,4,5,6,1,0,2][i]
  var r=Rect2(l,152,131,163)
  crop(d.scenes[id],Rect2(449,55,736,917),r)
  g.modules.cloud.gradient("chapdark",r,[Color("07131b35"),Color("041722f9")],1)
  var steps=0
  for j in range(s.step):
   if d.scenes9[j].chapter==i: steps+=1
  if i>q.chapter: g.draw_rect(r,Color("09152292"))
  center("壹贰叁肆伍陆终"[i]+"　%d/5"%steps,l,257,131,14,Color("ebfff8"))
  center(d.chapters9[i][0],l,292,131,21,Color("ffe8ad"))
  if i<=q.chapter:
   g.draw_rect(r,Color("ffe8ad") if i==q.chapter else Color("dfc88d66"),false,2)
   g.hit(r,recap.bind(i))
 center(q.lead,163,363,950,20,WHITE)
 dark(187,399,907,109,0.65)
 label(q.title,216,443,23,GOLD)
 var blocked=q.area>=4 and g.count_done(q.area-1,15)==0 and not g.laboratory
 var hint=d.places8[-q.area]+" · "+g.CAST[q.who] if q.area<0 else d.names[q.area]+(" · 遭遇战 Lv.%d"%q.foe.n if q.foe else (" · 灵印谜题" if q.puzzle else " · 寻访"))
 label("先取得"+d.sealNames[q.area-4]+"印" if blocked else hint,217,479,18,WHITE)
 choice("寻印" if blocked else "前往",891,429,164,g.track,true,47,19)
 choice("任务日志",297,560,152,enter.bind("log"))
 choice("对白回顾",466,560,152,enter.bind("history"))
 choice("春宴请帖",635,560,152,open.bind("feast"))
 choice("继续游历",804,560,152,back)

func ending():
 var scene=d.endings9[x.chronicle.ending]
 shell("终章 · "+scene[0],929,563)
 pic("bridge",222,154,836,285)
 g.modules.cloud.gradient("end",Rect2(222,154,836,285),[Color("07151a33"),Color("04131ad5"),Color("02151cf9")],1,[0,0.44,1])
 text(scene[1],269,292,745,21,WHITE)
 center("沈听澜与月棠的旅程　·　三十五幕　好感 %d"%progress.bond,216,495,855,20,GOLD)
 for j in range(5):
  choice(["回顾","赴春宴","支线","归潮录 · 二周目","继续游历"][j],256+156*j,548,144,[enter.bind("history"),open.bind("feast"),enter.bind("log"),open.bind("tides"),back][j],j==4)

func draw():
 if view=="book": book()
 elif view=="recap": recap_view()
 else: log_view()
