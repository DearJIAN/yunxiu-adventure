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
var browse=false
var direct_book=false
var audio=AudioStreamPlayer.new()
var audio_output=true
var slots=[]
var preview=0.0
var song=0
var chosen_song=-1

func picture(key):
 if not textures.has(key):
  textures[key]=load("res://assets/"+key+".webp")
  # Same alpha cutoff as petAtlas11. Keep source atlases untouched.
  if key in ["pets","folk371","arts1372","sigil373"]:
   var threshold=207 if key=="arts1372" else (202 if key=="folk371" else 166)
   if key=="sigil373": threshold=93
   var img=textures[key].get_image()
   if img.is_compressed(): img.decompress()
   img.convert(Image.FORMAT_RGBA8)
   var pixels=img.get_data()
   for index in range(3,pixels.size(),4): pixels[index]=clampi(roundi((pixels[index]-threshold)*(1.65 if key=="sigil373" else 5.6)),0,255)
   textures[key]=ImageTexture.create_from_image(Image.create_from_data(img.get_width(),img.get_height(),false,Image.FORMAT_RGBA8,pixels))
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
 if id>=36: return modules.street_art.prop(id-32,c,w)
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

func open_page(n,direct=false):
 if n==7: return modules.town.enter(0)
 if n==8 and modules.travel.active(): return open_mode("travel")
 if n==8: return open_mode("map") if s.ext.story.room<0 else open_mode("village","map")
 if screen=="field":
  cache_scene()
  modules.land.stop()
  hero=s.lead
 if screen=="title": return_book="title"
 if screen!="album": hero=s.lead
 direct_book=direct or screen=="title"
 modules.music.chime("turn")
 page=n
 modules.cloud.begin_page(screen=="album")
 screen="album"
 current=""
 trail.clear()
 row=0
 cat=0
 preview=0
 browse=false
 modules.cloud.recall()
 target=Vector2.INF
 if n==6:
  slots=[modules.records.slot(1),modules.records.slot(2),modules.records.slot(3)]
  modules.records.thumbnails()

func back_page():
 if page!=0 and not direct_book:
  hero=s.lead
  return open_page(0)
 close_book()

func turn_page(n):
 if n==page: return
 modules.cloud.remember()
 open_page(n)

func close_book():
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
 if h<0 or h>=party_size() or h==s.lead: return
 s.party.erase(h)
 s.party.push_front(h)
 if s.party.size()>3: s.party.pop_back()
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
 if page==1 and cat==6: return range(db.bagItems.size(),db.bagItems.size()+3+modules.river.keepsakes().size())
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
 # The album and battle menu list moves in school order, however they were learned.
 for id in range(db.scrolls9[h].size()):
  if id in s.schools[h] and not db.scrolls9[h][id].has("passive"): list.append(db.scrolls9[h][id])
 for id in range(h*3,h*3+3):
  if id in s.heart: list.append(db.heart22[id])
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
 modules.cloud.recall()

func select_equipment(id):
 if id==s.wear[hero][cat]: return
 if id>=144 and id not in s.owned: return smith()
 obtain(id)
 row=maxi(0,options().find(id))

func purchase(i):
 var it=db.bagItems[i]
 if it.price<=0: return
 if s.cash<it.price: return message("铜钱不足")
 s.cash-=it.price
 s.items[i]+=1
 note_item(i)
 message(it.name+" × 1")
 store_slot()

func temper(i):
 modules.craft.temper(i)

func cast_preview():
 preview=1.5

func smith():
 open_mode("shop",5)

func stay():
 if s.cash<20: return message("铜钱不足")
 s.cash-=20
 s.clock=390
 s.ext.story.day+=1
 modules.town.populate()
 rest()
 store_slot()
 message("一夜好梦，精与神已恢复")


func slot_action(index,write):
 if index<1 or index>slots.size(): return
 if not write and slots[index-1]==null: return message("此卷空白或无法读取")
 modules.records.request_slot(index,write)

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

func import_html(files):
 modules.records.import_files(files)

func sync_music(dt=0.016):
 modules.music.sync(dt)

func play_song(n):
 chosen_song=n
 s.music=true

func open_quests():
 open_mode("practice",4)

func progress_list():
 return [count_done(0,9),count_done(1,9),max(count_done(2,7),int(s.flags.get("won",false))),s.picked,s.made,s.brew,int(s.flags.get("cleared",false))]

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
