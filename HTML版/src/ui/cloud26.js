'use strict';
// 云海仙册。浏览角色不改变领队，子页退回原选择。
const pages26=['队列','行囊','装备','仙术','修行','行记','系统'];
const book26={page:0,h:0,cat:0,row:0,all:false,child:false,direct:false};
const ico26=(i,main=false)=>'<i aria-hidden="true" class="'+(main?'jadeIcon':'smallIcon')+'" style="background-position:'+i%4*100/3+'% '+Math.floor(i/4)*(main?50:20)+'%"></i>';
const key26=(key,label,sel=false,off=false)=>'<button data-do="c26_'+key+'" aria-pressed="'+sel+'" '+(off?'disabled':'')+'>'+label+'</button>';
const stamp26=(n)=>[Math.floor(n/3600),Math.floor(n/60)%60,Math.floor(n)%60].map(x=>String(x).padStart(2,'0')).join(':');
const frame26=(title,html)=>'<section class="glass26"><h3>'+title+'</h3>'+html+'</section>';
const rail26=(cats)=>'<aside class="rail26">'+cats.map(([i,n],j)=>key26('cat_'+j,ico26(i)+'<span>'+n+'</span>',j===book26.cat)).join('')+'</aside>';
const who26=()=>key26('prev','‹')+people[book26.h]+key26('next','›');
const art26=h=>'<div class="art26"><img src="'+assets[['outfits','lin','pair','pair'][h]]+'" class="h'+h+'" alt="'+people[h]+'"></div>';
const lotus26=art=>'<div class="lotus26"><div>'+art+'</div>'+ico26(7,true)+'</div>';
function choose26(list){
 book26.row=Math.min(Math.max(0,book26.row),Math.max(0,list.length-1));
 return list[book26.row]
}
function rows26(list,html){
 return '<div class="rows26">'+(list.map((x,j)=>key26('row_'+j,html(x,j),j===book26.row)).join('')||'<p>此类尚未收集</p>')+'</div>'
}
function circle26(h,large=false){
 const v=totals(state.builds[h]);
 return '<div class="circle26">'+ico26(9,true)+'<div class="center26">'+(large?(book26.cat?disciplines[book26.cat-1]:'技'):disciplines[affinity[h]])+'</div>'+[2,3,0,1,4].map((e,j)=>{
  const a=j*Math.PI*.4;
  return '<span style="left:'+(50+43*Math.sin(a))+'%;top:'+(50-43*Math.cos(a))+'%">'+key26('el_'+e+'_'+h,ico26(16+e)+'<b>'+disciplines[e]+(large?'':' '+v[8+e]+'%')+'</b>',large&&book26.cat===e+1)+'</span>'
 }).join('')+'</div>'
}
function team26(){
 const team=joinedHeroes(),single=team.length===1;
 return '<div class="lineup26 '+(single?'alone26':'')+'">'+team.map(h=>{
  const [hp,mp]=vitals(h),v=totals(state.builds[h]),lead=h===state.hero,active=state.party.includes(h);
  return '<section class="glass26 person26"><h3>'+people[h]+'　<small>'+roles[h]+' · '+status27(h)+'</small></h3><div class="paint26">'+art26(h)+'<em>'+state.lv+' 级</em></div><div class="vital26">'+
   bar4('精',hp,v[2],'#de6953')+bar4('神',mp,v[3],'#219bce')+bar4('经验',state.xp,need(),'#d69436')+
   '<p>攻 '+v[0]+'　防 '+v[1]+'　身法 '+speedOf(h)+'</p></div>'+circle26(h)+
   '<div class="tools26">'+(lead?'<b>领队</b>':key26('lead_'+h,'领队'))+(lead?'':active?(team.length>3?key26('swap_'+h,'换下'):'出战'):key26('join_'+h,'出战'))+key26('kit_'+h,'装备')+key26('magic_'+h,'仙术')+'</div></section>'
 }).join('')+'</div>'+(single?'<div class="poem26">山色入衣袂<br>云深闻泉声</div><aside class="solo27"><b>'+people[state.hero]+' · '+disciplines[affinity[state.hero]]+'系</b><p>'+travel27(state)+'</p><p>'+state.builds[state.hero].map(plusName).join('　')+'</p></aside>':'')
}
const category26=k=>k==='recent'?'新得':itemCats4[k];
const types26=['heal','buff','throw','food','herb','odd','mat','recent'];
const tales26=['露珠封在青瓷瓶里，开塞时带着谷口的凉意。','药罐边系着一卷干净的布条。','折起紫纸的四角，药末便不会在行囊中洒开。','桃花初绽时收的露水，映着一抹春色。','丹纹深红，握在掌心微微发热。','黄褐色的药粉盛在一只石匣里。','青纹一转，衣袖便无风自起。','白丸卧在荷叶间，略带莲心的苦味。','珠心藏着一声闷雷。','蓝符边缘卷着细小的风涡。','针尖萦绕着终年不化的寒气。','镖尾掠过夜色，留下一线火光。','河岸的紫苏叶背泛红，采药人用细绳束成一把。','秋日晒干的菊花，落水又舒展开。','一串红果藏在山道旁的绿叶下。','参须细密，药师用红线轻轻束住。','苏禾把新采的紫苏叶碾成膏，装进青釉罐。','碗底沉着金色小花，入口微苦。','油纸拆开，能闻见山果的酸甜。','一壶慢煎的参汤，壶嘴还冒着白汽。','青团里裹着豆沙，底下垫一片新叶。','压成桃花的酥饼，碰一下便落满袖碎屑。','桥边酒铺的秋酿，坛口还系着红绸。','临水客栈的招牌，汤上漂着几粒葱花。','纸翼画着来时的山路。','篓底留了一撮带露的药土。','行脚人过山时常带的一炉淡香。','铜铃响起，余音如一圈圈水纹。'];
function stock26(){
 const cat=types26[book26.cat];
 if(cat==='recent')return (state.recent26||[]).map(id=>bagItems[id]).filter(it=>it&&itemCount4(it.id)).map(it=>({...it,count:itemCount4(it.id),art:itemIcon4(it.id)}));
 if(cat==='mat')return [['月露草',stock().leaf,'炼药用的山野灵草'],['青晶矿',stock().ore,'锻造与炼制材料'],['星砂',state.dust,'打造、强化、领悟仙术']].map(([name,count,desc],j)=>({name,count,desc,art:ico26([4,6,7][j])}));
 return bagItems.filter(it=>it.cat===cat).map(it=>({...it,count:itemCount4(it.id),art:itemIcon4(it.id)})).filter(it=>it.count)
}
function items26(){
 const list=stock26(),it=choose26(list),cat=types26[book26.cat];
 let op='';
 if(it&&it.id!=null){
  if(it.id>=12)op=folkButton(it).replace('folkUse_','c26_use_');
  else if(it.id<4)op=key26('use_'+it.id,'使用',false,!(it.id!==2&&state.hp<hpMax()||it.id<=2&&it.id!==1&&state.mp<mpMax()));
  else op='战斗中使用'
 }
 return lotus26(it?.art||'')+'<div class="read26">'+frame26(category26(cat)+'　·　数量',rows26(list,x=>'<span>'+x.name+'</span><b>'+x.count+'</b>'))+
 '<div class="glass26 prose26">'+(it?.story||tales26[it?.id]||it?.name||(cat==='recent'?'新购、采得与制成的物品会记在这里。':'可在云桥镇补给，或在野外采集。'))+'</div><div class="glass26 prose26">'+(it?.desc||'')+dose27(it)+'<div class="tools26">'+op+key26('loose','散件与信物')+'</div></div></div>'+rail26(types26.map((k,i)=>[i,category26(k)]))
}
function choices26(){
 const c=book26;
 return gear.map((g,i)=>i).filter(i=>gear[i][1]===c.cat&&(owned(i)||c.all&&(looseInfo(i)||relic[i].q<=gearQualityCap()))).sort((a,b)=>Number(owned(b))-Number(owned(a))||a-b)
}
function equip26(){
 const c=book26,h=c.h,ids=state.builds[h],list=choices26(),i=choose26(list),on=ids[c.cat]===i,g=looseInfo(i);
 const next=[...ids];next[c.cat]=i;
 const v=totals(ids),after=totals(next,h);
 const changes=v.map((n,j)=>n===after[j]?'':'<span class="'+(after[j]>n?'plus26':'minus26')+'">'+marks[j]+' '+n+'→'+after[j]+unit(j)+'</span>').filter(Boolean);
 return lotus26(gearIcon(i))+'<div class="read26">'+frame26(who26(),rows26(list,id=>'<span>'+plusName(id)+'</span><b>'+(ids[c.cat]===id?'已装备':owned(id)?value(id):looseInfo(id)?'寻访':'打造')+'</b>'))+
 '<div class="glass26 prose26">'+'<b>'+plusName(ids[c.cat])+(on?' · 穿戴中':' → '+plusName(i))+'</b><br>'+(owned(i)&&gifts28[i]||itemStory[i]||g?.[5]||suits[relic[i].s].name+'一脉，蕴有'+disciplines[relic[i].el]+'灵。')+'<br>'+statText(c.cat===5?1:c.cat,value(i))+'　'+side(i)+' '+(g?.[10]||'')+(g&&!owned(i)?'<br>散件与信物 · '+(g[6]?g[6]+' 铜钱':g[9]+' '+stock()[g[7]]+'/'+g[8]):'')+'</div>'+
 '<div class="glass26 tools26">'+key26('all',c.all?'只看持有':'全部图谱')+key26('detail','详情与强化')+key26('wear',on?'已装备':owned(i)?'装备':g?'寻访':'打造 · '+price(i)+' 星砂',false,on)+'</div></div>'+
 '<section class="glass26 base26"><div class="bust27">'+art26(h)+'</div><div><b>'+people[h]+'　'+state.lv+' 级</b><p>攻 '+v[0]+'　防 '+v[1]+'　身法 '+speedOf(h)+'</p><div>'+(changes.join('　')||'属性无变化')+'</div></div><div class="kit26">'+ids.map((id,j)=>key26('cat_'+j,gearIcon(id)+'<small>'+slots[j]+'</small> '+plusName(id),c.cat===j)).join('')+'</div></section>'+rail26(slots.map((n,j)=>[8+j,n]))
}
function spells26(){
 const {h,cat}=book26,list=cat?arts4[cat-1]:learnedSkills(h).exclusive,s=choose26(list);
 const known=state.arts4.known[h],tier=book26.row,have=!cat||known.includes(s.art4);
 const req=have?'已习得':tier&&!known.includes(s.art4-1)?'先悟上一阶':state.lv<artsLv4[tier]?artsLv4[tier]+' 级解锁':'';
 return circle26(h,true)+'<div class="read26">'+frame26(who26(),rows26(list,x=>'<span>'+glyph(x.icon)+x.name+'</span><b>'+(!cat||known.includes(x.art4)?'已习得':artsCost4[x.art4%4]+' 星砂')+'</b>'))+
 '<div class="glass26 prose26">'+spellInfo27(s)+'</div><div class="glass26 prose26">耗神 '+s.cost+'　·　'+(disciplines[s.el]||'无')+'系　　星砂 '+state.dust+'<div class="tools26">'+key26('demo','观招')+(req||(!inLab&&state.dust<artsCost4[tier]?'尚缺 '+(artsCost4[tier]-state.dust)+' 星砂':'')||key26('learn','领悟 · '+artsCost4[tier]+' 星砂'))+'</div></div></div>'+rail26([[15,'特技'],...disciplines.map((n,j)=>[16+j,n+'系'])])
}
function notes26(){
 const h=book26.h,a=trainee(h),grow=book26.page===4,l=stock(),s=tale(),q=current9();
 const lines=grow?[
  ['内修',title9(a)+'　·　修为 '+a.xp,'cult',gateOpen('grow')],
  ['经脉','已投入 '+a.veins.reduce((x,y)=>x+y,0)+' 点','veins',gateOpen('grow')],
  ['流派','已学 '+a.known.length+' 式','school',gateOpen('grow')],
  ['制药','行囊药材　·　已制 '+l.brewed+' 次','herbs'],
  ['锻造','前往装备图谱','make'],
  ['洞府','栖云小筑','house',gateOpen('house')]
 ]:[
  ['主线',q?.title||aims8[s.phase]||'云桥旧梦','log'],
  ['山河',names[state.area]+'　探索 '+percent(state.area)+'%','map'],
  ['委托','已交付 '+l.quests.filter(x=>x===2).length+' / 7','ledger'],
  ['万物志','装备收集 '+l.collection.length+' / '+gear.length,'book'],
  ['云桥镇','歇脚、采买与锻造','town',!street()],
  ['百事一览','旅途见闻与活动','drawer']
 ];
 return (grow?'<div class="feature26">'+art26(h)+'</div>':journal27())+'<div class="read26">'+frame26(grow?who26():'行旅见闻','<div class="rows26">'+lines.filter(([,,,ok=true])=>ok).map(([name,text,k])=>key26(k,'<strong>'+name+'</strong><span>'+text+'</span>')).join('')+'</div>')+'<div class="glass26 prose26">'+(grow?practice27(a):'野外采集 '+l.picked+' 次　·　胜战 '+l.fights+' 场')+'</div></div>'
}
function snapshot26(){
 try{
  const cv=canvasOf(240,135);cv.getContext('2d').drawImage($('field'),0,0,240,135);
  return cv.toDataURL('image/webp',.65)
 }catch{return ''}
}
function slot26(i){
 const a=readSlot(i),s=a?.data,photo=typeof a?.photo==='string'&&/^data:image\/webp;base64,[A-Za-z0-9+/=]+$/.test(a.photo)?a.photo:'';
 const text=s?(streetName26(s)+'　·　'+travel27(s)):'空白卷轴';
 return '<div class="save26"><b>卷 '+i+'</b><div>'+(s?(s.party||[s.hero]).slice(0,3).map(j=>'<img src="'+faces[j]+'" alt="'+people[j]+'">').join(''):'')+'</div><div>'+escape8(text)+'<small>'+(s?'等级 '+s.lv+'　历时 '+stamp26(s.elapsed||0)+'　'+new Date(a.time).toLocaleString():'尚未记录')+'</small></div>'+(photo?'<img class="snap26" src="'+photo+'">':'<small class="blank27">'+(s?'旧档无留影':'—')+'</small>')+key26('write_'+i,'保存')+key26('read_'+i,'读取',false,!s)+'</div>'
}
function streetName26(s){return s.story?.room>=0?places8[s.story.room]||'云桥镇':names[s.area]||'山野'}
function archives26(){
 return '<div class="scroll26">'+frame26((inLab?'测试档':'行旅留影')+'　·　存读记录',[1,2,3].map(slot26).join('')+
 '<div class="tools26">'+key26('undo','回退记录')+key26('bundle','合卷备份')+key26('export','导出当前')+key26('import','导入文件')+'</div>')+
 '<div class="tools26">'+key26('settings','系统设置')+key26('music','音律')+key26('help','操作帮助')+(inLab?'':key26('home','回到封面'))+'</div></div>'
}
function show26(){
 const c=book26;
 if(!joinedHeroes().includes(c.h))c.h=state.hero;
 menuOrigin=false;c.child=false;rememberLead();syncParty();
 const body=[team26,items26,equip26,spells26,notes26,notes26,archives26][c.page]();
 const title=[pages26[0],category26(types26[c.cat]),slots[c.cat],c.cat?disciplines[c.cat-1]+'系仙术':'特技','修行','行记','系统'][c.page];
 modal('sysMenu',pages26[c.page],'<div class="sky26 page'+c.page+'"><i class="rim27" aria-hidden="true">'+corner27+'</i><div class="mount26"></div><div class="mist26"></div><strong class="title26">'+title+'</strong>'+
 '<div class="cash26">'+key26('help',ico26(11,true)+'帮助')+'<b>铜钱 '+stock().cash+'</b><small>野外历时</small>'+stamp26(state.elapsed)+'<small>本次游玩</small><time id="clock26">'+stamp26(performance.now()/1000)+'</time></div>'+
 '<div class="body26">'+body+'</div><footer>'+pages26.map((n,j)=>key26('page_'+j,ico26(j,true)+'<span>'+n+'</span>',c.page===j)).join('')+key26('back',ico26(10,true)+'返回')+'</footer></div>');
 const selected=$('panel').querySelector('.rows26 [aria-pressed=true]');
 selected?.scrollIntoView({block:'nearest'});
 if(selected&&[1,2,3].includes(c.page))selected.focus({preventScroll:true});
}
function open26(page=0,direct=false){
 rows27.clear();Object.assign(book26,{page,h:state.hero,cat:0,row:0,all:false,direct});
 if(page===2)pickWorn26();
 show26()
}
function pickWorn26(){
 const c=book26;
 c.row=Math.max(0,choices26().indexOf(state.builds[c.h][c.cat]))
}
setInterval(()=>{
 const clock=$('clock26');
 if(clock)clock.textContent=stamp26(performance.now()/1000)
},1000);
function back26(){
 if(book26.page&&!book26.direct)return open26();
 menuOrigin=false;book26.child=false;closePanel()
}
function child26(fn){
 book26.child=true;menuOrigin=true;fn();
 if(mode==='field'||mode==='fight'||mode==='title15'){book26.child=false;menuOrigin=false}
}
function action26(key){
 if(!key.startsWith('c26_'))return false;
 const c=book26,[k,val]=key.slice(4).split('_'),n=Number(val),team=joinedHeroes(),h=c.h;
 if(!eco75)note(({back:330,page:660,row:495,cat:585,wear:880,use:740,demo:990})[k]||520,k==='row'?.055:.13,.025);
 if(k==='demo'){demo27();return true}
 if(c.page===1)rows27.set(c.cat,c.row);
 if(k==='back'){back26();return true}
 if(k==='page'){
  if(n===c.page)return true;
  Object.assign(c,{page:n,cat:0,row:n===1?rows27.get(0)||0:0,all:false,direct:false});
  if(n===2)pickWorn26();
  show26();return true
 }
 if(k==='help'){
  child26(()=>modal('help26','云海仙册','<p>底部切换七卷，右侧选择分类。↑↓ 选条目，←→ 切分类，Tab 移动，回车确认，Esc 逐级返回。</p><p>队列中点装备或仙术可查看指定队员。装备页点击下方部位，预览属性后再确认。强化与琢玉沿用领队操作。</p><p>行囊中显示持有物，食物与药品在探索时作用于领队。药材可直接制药。</p>'+btn('close','返回')));return true
 }
 if(k==='lead'){changeLead(n);c.h=n}
 if(k==='swap'||k==='join'){
  if(k==='swap'){const b=team.find(j=>!state.party.includes(j));if(b!=null&&n!==state.hero)state.party[state.party.indexOf(n)]=b}
  else state.party[Math.min(2,state.party.length)]=n;
  syncParty();save();hud()
 }
 if(k==='kit'||k==='magic'){c.h=n;c.page=k==='kit'?2:3;c.cat=c.row=0;c.all=false}
 if(k==='prev'||k==='next'){c.h=team[(team.indexOf(h)+(k==='next'?1:-1)+team.length)%team.length];c.row=0}
 if(k==='cat'||k==='el'){if(k==='el'){c.page=3;c.h=Number(key.split('_')[3]??h)}c.cat=n+(k==='el'?1:0);c.row=c.page===1?rows27.get(c.cat)||0:0}
 if(k==='row'){c.row=n;if(c.page===1)rows27.set(c.cat,n)}
 if(k==='all')c.all=!c.all;
 if(c.page===2&&['kit','prev','next','cat','all'].includes(k))pickWorn26();
 if(k==='wear'||k==='detail'){
  const id=choices26()[c.row];
  if(k==='detail'){
   if(h!==state.hero){flash('请先在队列中将这位同伴设为领队');return true}
   child26(()=>{bag(c.cat,id);$('pieceDetails').hidden=false});return true
  }
  if(owned(id))equipChange(()=>state.builds[h][c.cat]=id);
  else if(looseInfo(id)){child26(looseShelf);return true}
  else if(pay(price(id))){gainGear(id);save();chime()}else return true;
  c.row=choices26().indexOf(id)
 }
 if(k==='learn'){
  const id=(c.cat-1)*4+c.row;
  const msg=study26(h,id);show26();flash(msg);return true
 }
 if(k==='use'){
  if(n>=12)folkAction('folkUse_'+n);else lifeAction('useItem4_'+n);
  const result=$('toast').hidden?'':$('toast').textContent;
  if(mode==='field')return true;
  show26();if(result)flash(result);return true
 }
 if(k==='herbs'){c.page=1;c.cat=4;c.row=0}
 if(k==='make'){c.page=2;c.cat=0;c.all=true;pickWorn26()}
 if(k==='town'){menuOrigin=false;closePanel();town();return true}
 if(k==='home'){welcome15();return true}
 const child={cult:()=>cultivation(h),veins:()=>cultivation(h,1),school:()=>cultivation(h,2),house:()=>cottage11(),loose:looseShelf,
 log:()=>log8(),map:()=>street()?map8():worldMap(),ledger:()=>ledger(),book:()=>codexBook(),drawer:()=>drawer15(),settings:()=>settings(),music:()=>soundMenu12(),
 write:()=>lifeAction('write7_'+n),read:()=>lifeAction('read7_'+n),undo:()=>action24('undo24')};
 if(k==='bundle'){backup24();return true}
 if(k==='export'||k==='import'){lifeAction(k+'7');return true}
 if(child[k]){child26(child[k]);return true}
 show26();return true
}
