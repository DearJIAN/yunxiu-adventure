extends "res://duel.gd"

const INK=Color("153c48")
const GOLD=Color("ffe8ad")
const WHITE=Color("ebfff8")
const PAGES=["队列","行囊","装备","仙术","修行","行记","系统","云桥镇","山河"]
const CATS=["heal","buff","throw","food","herb","odd"]
const TYPES=["回复","辅助","投掷","吃食","药材","奇门"]
var font=SystemFont.new()
var textures={}
var zones=[]
var cursor=Vector2.ZERO
var confirm=""
var browse=false
var audio=AudioStreamPlayer.new()
var slots=[]
var preview=0.0
var song=0
var chosen_song=-1

func picture(key):
 if not textures.has(key): textures[key]=load("res://assets/"+key+".webp")
 return textures[key]

func tile(key,n,cols,rows,center,side):
 var img=picture(key)
 var cell=img.get_size()/Vector2(cols,rows)
 var dim=Vector2.ONE*side
 draw_texture_rect_region(img,Rect2(center-dim/2,dim),Rect2(Vector2(int(n)%cols,floor(n/cols))*cell,cell))

func gear_icon(id,c,w):
 var art=db.relic[id].art
 if id<144: tile("wardrobe",art,12,12,c,w)
 elif id<152: tile("folk",art,4,6,c,w)
 else: tile("market28",id-152,4,4,c,w)

func thing_icon(id,c,w):
 if id<12: tile("consumables",id,4,3,c,w)
 elif id<28: tile("folk",id-12,4,6,c,w)
 else: tile("market28",id-20,4,4,c,w)

func portrait(h,rect):
 var img=picture(["outfits","lin","pair","pair"][h])
 var w=img.get_height()*0.5
 var src=Rect2(w if h==3 else 0,0,w,min(img.get_height(),rect.size.y*w/rect.size.x))
 draw_texture_rect_region(img,rect,src)

func txt(t,x,y,size=22,color=INK,w=-1,align=HORIZONTAL_ALIGNMENT_LEFT):
 draw_string(font,Vector2(x,y),str(t),align,w,size,color)

func para(t,x,y,w,size=21,color=INK):
 draw_multiline_string(font,Vector2(x,y),str(t),HORIZONTAL_ALIGNMENT_LEFT,w,size,-1,color,TextServer.BREAK_MANDATORY|TextServer.BREAK_GRAPHEME_BOUND)

func box(x,y,w,h,dark=false):
 var r=Rect2(x,y,w,h)
 draw_rect(r,Color("113b45ef") if dark else Color("e9faf8ee"))
 draw_rect(r,GOLD if dark else Color("287487"),false,2)
 draw_rect(r.grow(-4),Color("dcc58a"),false,1)

func hit(rect,fn):
 zones.append([rect,fn])

func button(label,x,y,w,fn,active=false,h=40):
 var r=Rect2(x,y,w,h)
 draw_rect(r,Color("ffe3a0") if active else Color("c0e7e7f6"))
 draw_rect(r,Color("9f7430") if active else Color("55949b"),false,1)
 txt(label,x,y+h*0.5+7,20,Color("8a431a") if active or r.has_point(cursor) else INK,w,HORIZONTAL_ALIGNMENT_CENTER)
 hit(r,fn)

func open_page(n):
 page=n
 screen="album"
 row=0
 cat=0
 browse=false
 confirm=""
 target=Vector2.INF
 if n==6: slots=[read_data(save_root+"1.json"),read_data(save_root+"2.json"),read_data(save_root+"3.json")]

func close_book():
 screen="field"
 confirm=""
 store_slot()

func choose_cat(n):
 cat=n
 row=0

func select_person(i):
 hero=i
 row=0

func change_lead(h):
 if not h in s.party: s.party[2]=h
 s.party.erase(h)
 s.party.push_front(h)
 s.lead=h
 select_person(h)
 store_slot()

func header():
 draw_texture_rect(picture("sky26"),Rect2(Vector2.ZERO,SIZE),false)
 box(28,24,1224,55,true)
 txt("云 岫 寻 踪    /    "+PAGES[page],51,60,26,GOLD)
 txt("铜钱 %d    星砂 %d    月露草 %d    青晶矿 %d"%[s.cash,s.dust,s.leaf,s.ore],670,59,20,WHITE)
 button("返回",1150,32,86,close_book)
 draw_rect(Rect2(0,606,1280,114),Color("dffcf5c9"))
 for i in range(9):
  var x=77+i*141
  var r=Rect2(x-62,606,124,110)
  if i==page: draw_circle(Vector2(x,650),48,Color("ffe3a9cb"))
  tile("jade26",[0,1,2,3,4,5,6,8,9][i],4,3,Vector2(x,648),83 if i==page or r.has_point(cursor) else 70)
  txt(PAGES[i],x-60,705,21,Color("864100") if i==page else INK,120,HORIZONTAL_ALIGNMENT_CENTER)
  hit(r,open_page.bind(i))

func team_view():
 var count=party_size()
 var w=min(362,1180/count)
 for h in range(count):
  var x=640-w*count/2+w*h
  var v=stats(h)
  box(x,94,w-10,495)
  txt(db.people[h]+"  ·  "+db.roles[h],x+20,129,24)
  portrait(h,Rect2(x+w/2-126,138,245,225))
  txt("等级 %d　%s系　%s"%[s.level,db.disciplines[db.affinity[h]],"领队" if h==s.lead else ("出战" if h in s.party else "候补")],x+19,387,19)
  for j in range(2):
   var val=[s.hp[h],s.mp[h]][j]
   var y=412+j*28
   txt(["精","神"][j],x+17,y,18)
   draw_rect(Rect2(x+43,y-12,w-168,10),Color("bcd2d4"))
   draw_rect(Rect2(x+43,y-12,(w-168)*val/v[2+j],10),[Color("dc5a4c"),Color("228cb1")][j])
   txt("%d/%d"%[val,v[2+j]],x+w-119,y,17)
  txt("攻 %d   防 %d   身法 %d"%[v[0],v[1],db.swift[h]+v[4]-100+s.level+4*s.veins[h][4]],x+18,473,19)
  txt("经验 %d / %d"%[s.xp,45+(s.level-1)*25],x+18,505,19)
  button("领队",x+13,530,78,change_lead.bind(h),s.lead==h)
  button("装备",x+97,530,78,person_page.bind(h,2))
  button("仙术",x+181,530,78,person_page.bind(h,3))
 if count==1:
  para("山\n色\n入\n衣\n袂",990,170,40,30)
  para("云\n深\n闻\n泉\n声",930,273,40,30)

func person_page(h,n):
 select_person(h)
 open_page(n)

func options():
 var ids=[]
 if page==1 or page==7:
  for it in db.bagItems:
   if it.cat==CATS[cat] and (s.items[it.id]>0 if page==1 else it.price>0): ids.append(int(it.id))
 elif page==2:
  for id in range(db.gear.size()):
   if db.gear[id][1]==cat and (browse or id in s.owned): ids.append(id)
 elif page==3:
  for j in range(6 if not cat else 4): ids.append(j if not cat else (cat-1)*4+j)
 return ids

func spell_at(id):
 return db.books[hero][id] if cat==0 else db.artsList4[id]

func pick(n):
 row=n
 preview=0

func shift(n):
 row=clampi(row+n,0,max(0,options().size()-1))

func toggle_catalog():
 browse=not browse
 row=0

func purchase(i):
 var it=db.bagItems[i]
 if s.cash<it.price: return message("铜钱不足")
 s.cash-=it.price
 s.items[i]+=1
 message(it.name+" × 1")
 store_slot()

func temper(i):
 var key=str(i)
 var n=s.up.get(key,0)
 var cost=2+n+db.relic[i].q
 if n>=15 or s.dust<cost: return message("已到上限或星砂不足")
 s.up[key]=n+1
 s.dust-=cost
 store_slot()
 message("已强化至 +%d"%(n+1))

func cast_preview():
 preview=1.5

func browse_view():
 var cats=TYPES if page in [1,7] else (db.slots if page==2 else ["特技"]+db.disciplines)
 for i in range(cats.size()):
  button(cats[i],1143,115+i*71,91,choose_cat.bind(i),cat==i,54)
 var ids=options()
 row=clampi(row,0,max(0,ids.size()-1))
 var start=int(row/5)*5
 box(527,102,595,270)
 button("‹",540,114,48,shift.bind(-5))
 button("›",1055,114,48,shift.bind(5))
 button(db.people[hero]+"  ·  "+cats[cat]+"   %d / %d"%[row+1 if ids else 0,ids.size()],600,114,445,select_person.bind((hero+1)%party_size()))
 for j in range(start,min(start+5,ids.size())):
  var id=ids[j]
  var t=""
  if page==2:
   t=db.gear[id][0]+"　"+("穿戴中" if id==s.wear[hero][cat] else ("持有" if id in s.owned else ("寻访" if id>=144 else "打造")))
  elif page==3:
   t=spell_at(id).name+"　"+("已习得" if cat==0 or id in s.known[hero] else "%d 星砂"%db.artsCost4[id%4])
  else:
   t=db.bagItems[id].name+"　× %d"%s.items[id]+("     %d 铜钱"%db.bagItems[id].price if page==7 else "")
  button(t,541,160+(j-start)*40,565,pick.bind(j),row==j,39)
 box(527,384,595,202)
 if page==2:
  button("只看持有" if browse else "全部图谱",45,98,140,toggle_catalog,browse)
  for j in range(6):
   button(db.slots[j]+" · "+db.gear[s.wear[hero][j]][0],38+j%2*236,450+int(j/2)*46,230,choose_cat.bind(j),cat==j)
 elif page==7:
  button("客栈休息 · 20 钱",52,105,204,stay)
  button("铁匠铺与信物",270,105,195,smith)
 elif page==1: button("散件与信物",50,105,160,smith)
 if not ids:
  txt("此类尚未收集",557,438)
  return
 var id=ids[row]
 var center=Vector2(262,295+sin(s.time*2)*4)
 if page in [1,7]:
  tile("jade26",7,4,3,Vector2(263,475),255)
  thing_icon(id,center,233)
  var it=db.bagItems[id]
  para(it.get("story",it.name),550,424,540,22)
  para(it.desc,550,487,540,20)
  if page==1:
   var recipe=db.recipes28.get(str(id))
   button("制"+db.bagItems[recipe].name if recipe!=null else "使用",851,530,247,consume.bind(id))
   txt("精 %d　神 %d"%[s.hp[hero],s.mp[hero]],553,558)
  else: button("购入",865,530,230,purchase.bind(id))
 elif page==2:
  gear_icon(id,center,236)
  var info=db.itemStory[id] if id<144 else db.looseGear[id-144][5]
  if id in s.owned: info=db.gifts28.get(str(id),info)
  if id>=144 and db.looseGear[id-144].size()>10: info+="　"+db.looseGear[id-144][10]
  para(info,546,411,554,18)
  var proposed=s.wear[hero].duplicate()
  proposed[cat]=id
  var a=stats(hero)
  var b=stats(hero,proposed)
  var diff=[]
  for j in range(a.size()):
   if a[j]!=b[j]: diff.append("%s %d→%d"%[db.marks[j],a[j],b[j]])
  para("　".join(diff) if diff else "攻 %d　防 %d　精 %d　神 %d"%[a[0],a[1],a[2],a[3]],547,475,553,17)
  if id in s.owned:
   button("强化 +%d"%s.up.get(str(id),0),551,532,197,temper.bind(id))
   button("已穿戴" if s.wear[hero][cat]==id else "换上",852,532,247,equipped.bind(id))
  else:
   var cost="打造 · %d 星砂"%price(id)
   if id>=144:
    var g=db.looseGear[id-144]
    cost="购入 · %d 铜钱"%g[6] if g[6] else "领取 · %s %d 次"%[g[9],g[8]]
   button(cost,739,532,355,obtain.bind(id))
 else:
  center=Vector2(270,334)
  tile("jade26",9,4,3,center,385)
  for j in range(5):
   var at=center+Vector2.UP.rotated(TAU*j/5)*180
   tile("icons26",16+j,4,6,at,93 if cat==j+1 else 68)
   hit(Rect2(at-Vector2.ONE*38,Vector2.ONE*76),choose_cat.bind(j+1))
  var skill=spell_at(id)
  if cat: tile("artsIcons",id%4*5+cat-1,5,4,center,109)
  else: tile("tactics",hero*6+id,6,4,center,107)
  if preview>0:
   for j in range(24):
    var at=center+Vector2.RIGHT.rotated(TAU*j/24+preview)*fmod(preview*190,162)
    draw_circle(at,5,[Color.PLUM,Color.AQUAMARINE,Color.SKY_BLUE,Color.ORANGE,Color.GOLD][skill.el])
  txt(skill.name+"　耗神 %d"%skill.cost,550,422)
  para(skill.desc,550,463,540)
  button("观招",551,529,151,cast_preview)
  if cat and not id in s.known[hero]: button("领悟",850,529,240,learn.bind(id))

func smith():
 open_page(2)
 browse=true
 row=options().find(144)

func stay():
 if s.cash<20: return message("铜钱不足")
 s.cash-=20
 rest()
 store_slot()
 message("一夜好梦，精与神已恢复")


func promote():
 var n=s.rank[hero]
 if n>=29: return message("已臻圆满")
 if s.cult[hero]<30+n*8 or s.leaf<1 or s.ore<1: return message("修行材料不足")
 s.cult[hero]-=30+n*8
 s.points[hero]+=3
 s.leaf-=1
 s.ore-=1
 s.rank[hero]+=1
 store_slot()

func slot_action(index,write):
 var key=str(index)+str(write)
 if slots[index-1]!=null and confirm!=key:
  confirm=key
  return message("再按一次确认"+("覆盖" if write else "读取")+"卷 %d"%index)
 confirm=""
 if write:
  if store_slot(index):
   slots[index-1]=s.duplicate(true)
   message("已记录")
 elif restore_slot(index):
  store_slot()
  message("已读取行旅记录")
 else: message("此卷空白或无法读取")

func sound():
 s.music=not s.music
 audio.stream_paused=not s.music

func other_pages():
 if page==6:
  if cat==1:
   music_page()
   return
  for j in range(3):
   var y=102+j*132
   box(82,y,1116,118)
   txt("卷 %d"%(j+1),113,y+65,28)
   var a=slots[j]
   if a!=null:
    draw_texture_rect(picture(db.scenes[a.area]),Rect2(222,y+13,152,92),false)
    txt("%s　%s　等级 %d"%[db.names[a.area],db.people[a.lead],a.level],403,y+48)
    txt("行旅 %d 分　正传 %d / 35"%[a.time/60,a.step],403,y+85,19)
   else: txt("空白卷轴",410,y+64)
   button("保存",857,y+38,135,slot_action.bind(j+1,true))
   button("读取",1010,y+38,135,slot_action.bind(j+1,false))
  button("乐曲 · "+("开" if s.music else "关"),82,524,223,sound)
  button("栖云曲集",423,524,223,choose_cat.bind(1))
  button("回到封面",975,524,224,home)
  return
 if page==8:
  for i in range(7):
   var x=55+i%4*302
   var y=98+int(i/4)*236
   draw_texture_rect(picture(db.scenes[i]),Rect2(x,y,271,175),false)
   button(db.names[i],x,y+175,271,visit.bind(i),i==s.area)
  button("云桥镇",960,425,270,open_page.bind(7))
  return
 box(526,105,659,470)
 if page==4:
  portrait(hero,Rect2(140,100,262,488))
  var n=s.rank[hero]
  button("‹",560,130,55,select_person.bind(posmod(hero-1,party_size())))
  button("›",1085,130,55,select_person.bind((hero+1)%party_size()))
  txt(db.people[hero]+" · "+db.realms75[int(n/3)]+" "+["初境","中境","圆满"][int(n)%3],685,160,25)
  for j in range(4): button(["境界","经脉","流派","心诀"][j],551+149*j,188,141,choose_cat.bind(j),cat==j)
  if cat:
   train_view()
   return
  txt("修行第 %d 阶　/　30"%(n+1),570,260,26)
  draw_rect(Rect2(570,267,563,9),Color("aaccc9"))
  draw_rect(Rect2(570,267,563*(n+1)/30,9),Color("2d9286"))
  txt("下阶收益　攻击 +2　防御 +1　精 +9　神 +2",570,332)
  txt("修为 %d / %d　月露草 1　青晶矿 1"%[s.cult[hero],30+n*8],570,388)
  button("凝神进阶",573,464,250,promote)
  button("镜像试炼",859,464,250,begin.bind(4,s.level,1,"mirror"))
 elif page==5:
  box(75,105,424,470)
  txt("行旅所向",108,163,32)
  para(objective(),108,234,360,23)
  txt("采集 %d　制药 %d　胜战 %d"%[s.picked,s.brew,s.fights],108,357,20)
  txt("装备收集 %d / 160"%s.owned.size(),108,400,20)
  button("追踪此事",113,467,322,track)
  button("往事",554,118,155,choose_cat.bind(0),cat==0)
  button("镇务堂委托",742,118,199,choose_cat.bind(1),cat==1)
  if cat==1:
   quests_view()
   return
  txt("往事　·　正传 %d / 35"%s.step,560,202,25)
  for i in range(min(6,s.step)):
   var j=int(s.step)-1-i
   var q=db.scenes9[j]
   txt(q.name+"　"+q.title+"　"+s.choices.get(str(j),""),561,252+i*51,19)
  if s.step==0: txt("一人一伞，初入听泉谷。",561,235)

func home():
 store_slot()
 screen="title"

func track():
 if s.phase in [0,1,3,6]: open_page(7)
 elif s.phase==2:
  if s.leaf>=2: open_page(7)
  else: visit(0)
 elif s.phase<7: visit(3 if s.phase==4 else 4)
 elif s.step<35:
  var area=db.scenes9[s.step].area
  if area<0: open_page(7)
  else: visit(area)

func book():
 header()
 if page==0: team_view()
 elif page in [1,2,3,7]: browse_view()
 else: other_pages()
 if page==7:
  button("镇务堂委托",51,163,202,open_quests)
  button("客栈与镇务堂 · "+objective(),37,541,466,town_plot)

func town_plot():
 pass

func set_focus(i):
 focus=i

func set_ally(h):
 ally=h

func set_tab(i):
 combat_tab=i
 offset=0

func toggle_auto():
 auto=not auto

func change_speed():
 pace=2 if pace==1 else (4 if pace==2 else 1)

func turn_list(n):
 offset=n

func fight_view():
 draw_texture_rect(picture(db.scenes[s.area]),Rect2(Vector2.ZERO,SIZE),false)
 draw_rect(Rect2(Vector2.ZERO,SIZE),Color("08283266"))
 box(28,20,1224,68,true)
 txt(last_hit,52,63,26,GOLD)
 button("自动",850,34,114,toggle_auto,auto)
 button("%d 倍"%pace,980,34,96,change_speed)
 button("撤退",1094,34,126,retreat)
 for i in range(s.party.size()):
  var h=s.party[i]
  var y=140+i*112
  box(50,y,325,96,true)
  tile(["steps","girlwalk","hanwalk","zhaowalk"][h],6,3,5,Vector2(450,y+40),111)
  txt(db.people[h]+("　行动" if h==act else ""),70,y+33,23,GOLD if h==ally else WHITE)
  txt("精%d　神%d　盾%d%s"%[s.hp[h],s.mp[h],buffs[h].shield,"　毒" if buffs[h].poison else ""],70,y+72,19,WHITE)
  hit(Rect2(50,y,325,96),set_ally.bind(h))
 for i in range(mobs.size()):
  var m=mobs[i]
  var y=105+78*i
  var r=db.boxes[m.type]
  draw_texture_rect_region(picture("sprites"),Rect2(785,y-6,90,86),Rect2(r[0],r[1],r[2],r[3]))
  button("%s · %s   %d / %d"%[db.titles[m.type],db.disciplines[m.el],m.hp,m.max],890,y,336,set_focus.bind(i),focus==i,63)
  if m.hp<=0: draw_rect(Rect2(785,y-6,441,74),Color("102b37b0"))
 if effect>0: draw_arc(hit_pos,70*(1-effect)+10,0,TAU,48,Color(1,0.83,0.44,effect),5,true)
 box(25,511,1230,193,true)
 if act>=4: return
 button("普攻",44,530,140,perform.bind(basic()))
 button("防御",44,584,140,perform.bind({"name":"防御","cost":0,"power":0,"target":"self"}))
 button("技 / 物",44,638,140,set_tab.bind(1-combat_tab))
 var skills=db.books[act].duplicate() if not combat_tab else []
 if not combat_tab:
  for id in s.known[act]: skills.append(db.artsList4[id])
  for id in s.schools[act]:
   if not db.scrolls9[act][id].has("passive"): skills.append(db.scrolls9[act][id])
  for id in s.heart:
   if int(id/3)==act: skills.append(db.heart22[id])
 else:
  for it in db.battleItems:
   if it!=null and s.items[it.itemId]>0: skills.append(it)
 var hint="点选队友或敌人，再选择招式"
 for j in range(offset,min(skills.size(),offset+8)):
  var skill=skills[j]
  var x=213+(j-offset)%4*231
  var y=534+int((j-offset)/4)*55
  button(skill.name+" "+("×%d"%s.items[skill.itemId] if combat_tab else "神%d"%skill.cost),x,y,216,perform.bind(skill))
  if Rect2(x,y,216,40).has_point(cursor): hint=skill.desc
 txt(hint,214,673,21,WHITE)
 if skills.size()>8: button("翻页",1140,535,92,turn_list.bind(offset+8 if offset+8<skills.size() else 0))


# Only accept normal single-slot exports. Never replace an existing slot.
func import_html(files):
 if screen!="title" or files.size()!=1 or files[0].get_extension().to_lower()!="json": return
 var file=FileAccess.open(files[0],FileAccess.READ)
 if not file or file.get_length()>8388608: return message("无法读取该存档")
 var pack=read_data(files[0])
 if not pack is Dictionary or pack.get("game")!="yunxiu" or pack.get("lab",true)!=false:
  return message("仅接受旧版普通模式「导出当前」文件")
 var converted=decode_html(pack.get("data"))
 if converted==null: return message("存档内容不完整，原有卷轴未改动")
 for i in range(1,4):
  if FileAccess.file_exists(save_root+str(i)+".json"): continue
  var previous=s
  s=converted
  var ok=store_slot(i)
  s=previous
  if ok:
   open_page(6)
   message("已导入卷 %d　核对后选择读取"%i)
  return
 message("没有空白卷轴，未覆盖任何进度")


func train_view():
 txt("可用技能点 %d"%s.points[hero],562,264)
 var hint="移到招式上查看效果"
 if cat==1:
  for i in range(6):
   var n=s.veins[hero][i]
   var x=560+295*(i%2)
   var y=282+63*int(i/2)
   button(db.channels9[i]+"　%d / 5"%n,x,y,275,study.bind(i),n==5)
   if Rect2(x,y,275,40).has_point(cursor): hint=["精上限 +18","攻击 +3、暴击 +2%","神上限 +6、五灵伤害 +3%","防御 +3","身法 +4、闪避 +1%","异常命中 +5%、护盾量 +5%"][i]+"　消耗 %d 点"%(n+1)
 else:
  for i in range(16 if cat==2 else 3):
   var id=i if cat==2 else hero*3+i
   var skill=db.scrolls9[hero][id] if cat==2 else db.heart22[id]
   var x=548+i%4*151
   var y=274+48*int(i/4)
   var known=id in (s.schools[hero] if cat==2 else s.heart)
   button(skill.name,x,y,144,study.bind(id),known)
   if Rect2(x,y,144,40).has_point(cursor):
    hint=skill.desc+("　已习得" if known else "　消耗 %d 点"%([1,2,3,5][i%4] if cat==2 else 5))
 para(hint,556,507,584,19)

func study(id):
 var cost=0
 if cat==1:
  cost=s.veins[hero][id]+1
  if cost>5: return message("此脉已通")
 elif cat==2:
  if id in s.schools[hero]: return
  if id%4 and not id-1 in s.schools[hero]: return message("请先习得左侧前式")
  cost=[1,2,3,5][id%4]
 else:
  if id in s.heart: return
  cost=5
 if s.points[hero]<cost: return message("技能点不足")
 s.points[hero]-=cost
 if cat==1: s.veins[hero][id]+=1
 elif cat==2: s.schools[hero].append(id)
 else: s.heart.append(id)
 store_slot()
 message("有所领悟")


func sync_music():
 var n=int(s.area)
 if screen=="fight": n=9 if mobs[0].type==7 else 8
 elif screen=="album" and page==7: n=7
 elif screen=="album" and page==6 and cat==1 and chosen_song>=0: n=chosen_song
 if song!=n:
  song=n
  audio.stream=load("res://music/%02d.mp3"%song)
  audio.play()
  audio.stream_paused=not s.music

func play_song(n):
 chosen_song=n
 s.music=true

func music_page():
 for i in range(28): button(db.titles12[i],50+(i%4)*300,110+int(i/4)*60,277,play_song.bind(i),i==song)
 button("返回存档",510,540,250,choose_cat.bind(0))

func count_done(area,kind):
 var n=0
 for o in db.maps[area].things:
  if o.type==kind and s.done.has("%d:%d"%[area,o.id]): n+=1
 return n

func open_quests():
 open_page(5)
 cat=1

func progress_list():
 var seals=0
 for i in range(3,7): seals+=count_done(i,15)
 return [count_done(0,9),count_done(1,9),count_done(2,7),s.picked,s.made,s.brew,int(seals>=4)]

func quests_view():
 var progress=progress_list()
 for i in range(7):
  var q=db.commissions[i]
  var line=218+i*52
  txt(q[0],549,line,21)
  txt(q[1] if i!=6 else "集齐四境秘匣中的灵印",660,line,17)
  txt("%d/%d"%[min(progress[i],q[3]),q[3]],975,line,18)
  button(["接取","交付","已结"][s.quests[i]],1041,line-28,119,quest_action.bind(i),s.quests[i]==1)

func quest_action(i):
 if s.quests[i]==2: return
 if i in [1,2] and s.quests[i-1]!=2: return message("先完成上一封委托")
 var q=db.commissions[i]
 if not s.quests[i]:
  s.quests[i]=1
  message("接下「"+q[0]+"」　酬金 %d"%q[4])
 elif progress_list()[i]>=q[3]:
  s.quests[i]=2
  s.cash+=q[4]
  message(q[5]+"　铜钱 +%d"%q[4])
 else: return message("尚未达成委托")
 store_slot()
