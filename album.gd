extends "res://duel.gd"

const INK=Color("153c48")
const GOLD=Color("ffe8ad")
const WHITE=Color("ebfff8")
const PAGES=["队列","行囊","装备","仙术","修行","行记","系统","云桥镇","山河"]
const CATS=["heal","buff","throw","food","herb","odd"]
const TYPES=["回复","辅助","投掷","吃食","药材","奇门"]
var font=FontVariation.new()
var textures={}
var zones=[]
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
 var src=Rect2(w if h==3 else 0,0,w*(0.965 if h<2 else 1),min(img.get_height(),rect.size.y*w/rect.size.x))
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
 if n==7: return modules.town.enter(0)
 if n==8: return open_mode("map") if s.ext.story.room<0 else open_mode("village","map")
 if screen=="field":
  cache_scene()
  modules.land.stop()
  hero=s.lead
 if screen=="title": return_book="title"
 modules.music.chime("turn")
 page=n
 modules.cloud.begin_page()
 screen="album"
 current=""
 trail.clear()
 row=0
 cat=0
 preview=0
 browse=false
 confirm=""
 target=Vector2.INF
 if n==6:
  slots=[modules.records.slot(1),modules.records.slot(2),modules.records.slot(3)]
  modules.records.thumbnails()

func close_book():
 confirm=""
 if return_book=="title":
  return_book=""
  screen="title"
  return
 resume_field()
 store_slot()

func choose_cat(n):
 modules.cloud.remember()
 cat=n
 modules.cloud.recall()

func select_person(i):
 modules.cloud.remember()
 hero=i
 modules.cloud.recall()

func change_lead(h):
 if not h in s.party: s.party[2]=h
 s.party.erase(h)
 s.party.push_front(h)
 s.lead=h
 select_person(h)
 store_slot()

func exploration(area):
 return int(100.0*s.ext.world[area].seen.size()/maxi(db.maps[area].samples.size(),1))

func person_page(h,n):
 open_page(n)
 select_person(h)

func options():
 var ids=[]
 if page==1 and cat==6: return [36,37,38]
 if page==1 and cat==7: return s.recent.filter(func(i):return s.items[i]>0)
 if page==1 or page==7:
  for it in db.bagItems:
   if it.cat==CATS[cat] and (s.items[it.id]>0 if page==1 else it.price>0): ids.append(int(it.id))
 elif page==2:
  for id in range(db.gear.size()):
   if db.gear[id][1]==cat and id in s.owned: ids.append(id)
  if browse:
   for id in range(db.gear.size()):
    if db.gear[id][1]==cat and not id in s.owned and (id>=144 or db.relic[id].q<=quality_limit()): ids.append(id)
 elif page==3:
  for j in range(exclusive(hero).size() if not cat else 4): ids.append(j if not cat else (cat-1)*4+j)
 return ids

func quality_limit():
 if laboratory or practicing or s.ext.progress.legacy: return 5
 if s.phase<7: return 1
 return 2+int(s.step>=10)+int(s.step>=15)+int(s.step>=20)

func exclusive(h):
 var list=db.books[h].duplicate()
 for id in s.schools[h]:
  if not db.scrolls9[h][id].has("passive"): list.append(db.scrolls9[h][id])
 for id in s.heart:
  if int(id/3)==h: list.append(db.heart22[id])
 return list

func spell_at(id):
 return exclusive(hero)[id] if cat==0 else db.artsList4[id]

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
 note_item(i)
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

func smith():
 open_mode("shop",5)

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
   slots[index-1]=modules.records.slot(index)
   modules.records.thumbnails()
   message("已记录")
 elif modules.records.slot(index)!=null and modules.records.remember("读取卷 %d 前"%index,s) and restore_slot(index):
  store_slot()
  message("已读取行旅记录")
 else: message("此卷空白或无法读取")

func sound():
 s.music=not s.music
 audio.stream_paused=not s.music

func home():
 if laboratory or practicing or not temporary.is_empty(): return message("请先结束试游或试炼")
 if return_book!="title" and s.flags.get("intro",false): store_slot()
 modules.drama.title_epoch=elapsed
 resume_field()
 screen="title"

func track():
 modules.drama.guide()

func book():
 modules.cloud.draw()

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


func import_html(files):
 modules.records.import_files(files)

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


func sync_music(dt=0.016):
 modules.music.sync(dt)

func play_song(n):
 chosen_song=n
 s.music=true

func count_done(area,kind):
 var n=0
 for o in db.maps[area].things:
  if o.type==kind and s.done.has("%d:%d"%[area,o.id]): n+=1
 return n

func open_quests():
 open_mode("practice",4)

func progress_list():
 var seals=0
 for i in range(3,7): seals+=count_done(i,15)
 return [count_done(0,9),count_done(1,9),count_done(2,7),s.picked,s.made,s.brew,int(seals>=4)]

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
