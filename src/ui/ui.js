'use strict';
function hud(){
 checkUnlocks();
 compass15();
 const inside=street()&&!battle;
 $('hud').hidden=inside;$('street8').hidden=!inside;
 $('place8').textContent=places8[tale().room]||'云桥镇';$('touch8').hidden=true;
 $('back8').textContent=tale().room>0?'返回上一层':'操作手册';
 $('story8').innerHTML=(tale().phase?'任务行记':'云桥旧梦 · 行记')+' <small>N</small>';

 $('whoName').textContent=people[state.hero];
 if(faces[state.hero]&&$('portrait').dataset.who!=state.hero){$('portrait').src=faces[state.hero];$('portrait').dataset.who=state.hero}$('portrait').alt=people[state.hero];
 $('devBtn').textContent=inLab?'开发者 · 管理':'开发者模式';$('devBtn').classList.toggle('on',inLab);$('devBtn').hidden=!inLab;
 $('lv').textContent='Lv. '+state.lv;
 $('exp').textContent='EXP '+state.xp+' / '+need();
 for(let [id,v,max] of [['hp',state.hp,hpMax()],['mp',state.mp,mpMax()],['xp',state.xp,need()]]){
  $(id).style.width=v/max*100+'%';if(id!=='xp')$(id+'Text').textContent=v+' / '+max
 }
 $('mission').textContent=['溪谷寻灵','枫林解印','月下守门','壹 · 竹影寻踪','贰 · 洞天星河','叁 · 踏雪问道','肆 · 双龙镇印'][state.area];
 updateGuide();$('goal').textContent=objective();$('place').textContent=names[state.area];$('mute').style.display=musicOn?'none':'';
 $('explore').hidden=!!battle;$('fight').hidden=!battle;$('profile').hidden=!!battle;
 for(const [id,gate] of Object.entries(gateButtons))$(id).style.display=gateOpen(gate)?'':'none';
 $('tips').innerHTML='<kbd>W A S D</kbd> 移动　<kbd>空格</kbd> 互动　<kbd>B</kbd> 换装'+(gateOpen('team')?'　<kbd>Q</kbd> 换人　<kbd>T</kbd> 编队':'');
 $('action').hidden=true;nearby=null;radarAt=-1
}
function modal(type,title,html){
 hideTip();endDrag();stop();$("panel").onchange=null;$('toast').hidden=true;mode=type;$('veil').hidden=false;$('panel').className=type;
 $('panel').innerHTML='<button class="close" aria-label="关闭" data-do="close">×</button><h2>'+title+'</h2>'+html;
 $('panel').scrollTop=0
}
let menuOrigin=false;
function closePanel(){
 if(guide15?.step===2&&mode==='lesson15')return quitGuide15(false);
 if(mode==='title15'){titleOrigin15=false;startSeen15=true;try{sessionStorage.setItem(hint15,'1')}catch{}}
 if(titleOrigin15&&['manual','listen12','slots7'].includes(mode))return welcome15();
 titleOrigin15=false;
 if(menuOrigin&&mode!=='sysMenu'){menuOrigin=false;return systemMenu()}
 menuOrigin=false;
 if(mode==='field'||mode==='fight')return;hideTip();endDrag();$('panel').onchange=null;
 $('veil').hidden=true;mode='field';$('panel').innerHTML='';stop();hud()
}
const btn=(key,title,main=false)=>'<button type="button" data-do="'+key+'" class="'+(main?'primary':'secondary')+'">'+title+'</button>';
const itemTile=[0,4,8,1,5,9,2,6,3,10,7,11];
const itemStory=['青竹为鞘，初行山野时的随身佩剑。','白衣青缘，绣着山间竹叶。','一缕青丝编成的平安结。','剑身如一泓清溪，出鞘时水光随行。','银丝织出千层清浪，袖底凉风不散。','金枫凝露，封住了丹枫渡的一叶秋色。','剑鸣似凤啼，余焰将暮云染成赤金。','以赤羽缀肩，金线勾出浴火的凤凰。','孤月藏锋，弯刃映出一线流光。','玲珑玉中自有明月，照彻心神。'];
function icon(n,kind='items'){
 if(kind==='items')return gearIcon(n);
 if(kind==='potion')return itemIcon4(0);
 let idx=kind==='items'?itemTile[n]:n,cols=kind==='items'?4:3;
 return '<span aria-hidden="true" class="tile '+kind+'" style="background-position:'+idx%(cols)/(cols-1)*100+'% '+Math.floor(idx/cols)/(cols-2)*100+'%"></span>'
}
function loot(i){
 const [name,slot,n]=gear[i],delta=value(i)-bonus(slot),prior=state.wear[slot];
 modal('loot','宝箱开启','<div class="newDrop">'+icon(i)+'</div><h3>'+name+'　·　'+attrs[slot]+' +'+n+'</h3><p class="sub">'+itemStory[i]+'</p><div class="compare">'+icon(prior)+'当前　'+gear[prior][0]+'　<span class="mint">'+attrs[slot]+' '+(delta>=0?'+':'')+delta+'</span></div><div class="compare">'+icon(7,'potion')+'凝露丹 × 1　星砂 +35'+(extraDrops[i]?'　'+icon(extraDrops[i])+gear[extraDrops[i]][0]:'')+'</div><div class="actions">'+btn('close','收入行囊')+btn('equip'+i,'立即装备',true)+'</div>')
}
itemStory.push('清心如竹，凝神如露。','银梳齿细，梳背錾出三叠浪花。','一幅橘纱垂过眼眉，遮住西晒的日头。','竹编为底，轻踏无声。','水纹绕足，踏浪而行。','赭皮紧束，翻岭不磨足。','一袭青竹，剪得山间清风。','海上云涛，化作肩头霜白。','朱绒里衬，领口缝着一圈金线。');
// 旧装备按历史编号存放，新增物件按套装与部位查找。
[
 ['桨柄磨出两道手印，虎口那一处最深。','渡头的桐油一到夏天便有松香味。','过江交一片，归来交一片。背后刻着末班船的时辰。','笠沿垂着一只小葫芦，里面藏着火捻。','鞋底编得疏，踩进泥里也容易拔出来。','外层棕丝向下垂，雨水顺着蓑尖流进河里。'],
 ['赶集路上，皮兜里常装着给孩子捎的糖。','袖口换过七回，贴身的暗袋却从未拆过。','袋底缝着第一笔生意赚的铜钱。','帽檐缝了块软皮，恰好遮住西行时的斜阳。','两只靴子用了不同的皮，倒是一样跟脚。','囊中有十二道隔层，最窄的一道专放家书。'],
 ['锡环缺了一枚，走到石阶上仍能听见一声清响。','衣襟染过栀子，洗得越久，颜色越淡。','每过一处山寺，便请人替换一颗旧珠。','五瓣布叶展开，中间绣着一朵小莲。','鞋面没有绣字，鞋底倒纳着一对小脚印。','借宿人家各赠一方旧布，恰好拼成一肩山河。'],
 ['镜背嵌着红珊瑚，起雾时先浮出一圈珠光。','薄蚌片以丝线穿连，俯身时层层相叠。','梳齿顺着珊瑚的枝杈磨成，世间难寻第二把。','蚌壳微张，含着一滴月色。','踝边系的都是空心小贝，走起来极轻。','大小海珠顺肩垂落，潮声近时便碰得叮当响。']
].forEach((stories,n)=>stories.forEach((story,j)=>itemStory[suits[20+n].ids[j]]=story));
let tab=0;

function settings(){
 modal('settings','云岫寻踪','<div class="sub">灯影拾年 25.0　·　'+(saveOK?'探索进度自动保存在本机浏览器':'浏览器存储不可用，本次进度仅在当前页保留')+'</div><div class="actions">'+btn('comfort24','舒适设置',true)+btn('slots','存档与回退')+'</div><div class="help"><p><b>音律</b>　I 试听场景曲，调节乐曲、音效和环境声。右上角音符可一键静音。</p><p><b>栖云</b>　F 回洞府。点灵兽谱追踪灵兽，备一枚凝露丹。B 选装备，琢玉阁可洗练与觉醒。</p><p><b>寒渊</b>　R 进入蛟龙挑战。合击按 V，战诀内查看弱点与连锁。演练不消耗正式进度。</p><p><b>问道</b>　序章后按 Y 查看章节。按 U 管理境界、经脉及流派。新式领悟后需配置进六个出战位。突破大境前请先将该角色编入队伍。</p><p><b>云桥</b>　C 入镇，N 开始序章或追踪委托。点击地名行走进门，空格交谈。点时辰候时。</p><p><b>探路</b>　WASD 或方向键移动，Shift 加速。点击道路自动行走，靠近目标按空格互动，也可直接走到目标上。</p><p><b>秘境</b>　J 进出四层秘境，G 寻路，M 查看地图与迷雾，＋/− 缩放雷达。点亮两座机关，进入密道取印。绕后接敌可抢先行动。</p><p><b>寻灵</b>　在听泉谷和丹枫渡各点亮两座灵台，从北侧山门进入下一境。在望月台击败玄霄麟。</p><p><b>修行</b>　按 T 编队，身法越高出手越快。点选敌人后施术，单体治疗先选技能再点队友。点亮灵台、升级和返回入口都能回满状态。</p><p><b>装备</b>　点击选中，双击穿戴，或拖至对应部位。星砂可用于打造和强化，战胜幻境镜像可反复赚取。套装以穿在同一人身上的件数为准。</p><p><b>标准手柄</b>　左摇杆移动，RB 加速，A 互动，B 返回，X 行记，Y 城镇。战斗中方向键出前四式，LB / RT 出五六式，A 普攻，X 自动，Y 倍速，RB 换目标。</p><p><b>快捷键</b>　M 地图　B 装备　Q 换人　F2 开发者　Esc 返回　T 队伍　1–6 仙术　空格普攻　A 自动　X 倍速</p></div><div class="actions">'+btn('listen12','栖云曲集 · I')+btn('eco75',eco75?'省电 · 30 帧':'画质 · 流畅')+btn('manual','操作手册')+(inLab?'':btn('teach15','实景教学')+btn('home15','回到封面'))+btn('slots','存档管理')+btn('team','队伍与仙术')+btn('dev','开发者模式')+btn('camp','回本境入口')+btn('export','导出存档')+btn('import','导入存档')+btn('reset','重新开始')+btn('close','继续探索',true)+'</div>')
}
function systemMenu(view=state.hero){
 menuOrigin=false;rememberLead();syncParty();
 const joined=joinedHeroes(),i=joined.includes(view)?view:state.hero;
 const place=street()?(places8[tale().room]||'云桥镇'):names[state.area];
 const [hp,mp]=vitals(i),build=state.builds[i],v=totals(build);
 const active=state.party.includes(i),lead=state.hero===i;
 const action=(key,label)=>'<button data-do="'+key+'">'+label+'</button>';
 const nav=[['sys_team','队伍'],['sys_items','物品'],['sysBag_'+i,'装备'],['sysArts_'+i,'仙术'],
  ['sys_grow','修行',gateOpen('grow')],['sys_log','行记'],['sys_map','地图'],['sys_slots','存档']]
  .filter(([,,show=true])=>show).map(([key,label])=>action(key,label)).join('');
 const more=[['sys_town','云桥镇',!street()],['sys_house','洞府',gateOpen('house')],['sys_music','曲集'],
  ['sys_drawer','百事一览'],['sys_settings','设置'],['sys_home','回到封面',!inLab]]
  .filter(([,,show=true])=>show).map(([key,label])=>action(key,label)).join('');
 const party=joined.map(j=>'<button data-do="sysView_'+j+'" aria-pressed="'+(i===j)+'"><img src="'+faces[j]+'" alt="">'+people[j]+'</button>').join('');
 const ops=(lead?'':action('sysLead_'+i,'领队'))+(!active?action('sysSwapIn_'+i,'出战'):!lead&&joined.length>state.party.length?action('sysSwap_'+i,'换下'):'');
 const gearRows=build.map((id,j)=>'<button data-do="sysWear'+i+'_'+j+'">'+gearIcon(id)+'<span><small>'+slots[j]+'</small>'+plusName(id)+'</span></button>').join('');
 const art=['outfits','lin','pair','pair'][i];
 modal('sysMenu','人物',
  '<div role="navigation" aria-label="旅途菜单" class="mistNav">'+nav+'<details><summary>更多</summary><div>'+more+'</div></details></div>'+
  '<section class="mistBody"><div class="mistArt"><img alt="'+people[i]+'" class="pose'+i+'" src="'+assets[art]+'"></div>'+
  '<div class="mistInfo"><header><strong>'+people[i]+'</strong><span>'+roles[i]+' · '+disciplines[affinity[i]]+'　'+(lead?'领队':active?'出战':'候补')+'</span><b>等级 '+state.lv+'</b></header>'+
  bar4('精',hp,v[2],'#e89379')+bar4('神',mp,v[3],'#71cfd0')+bar4('经验',state.xp,need(),'#e4c488')+
  '<div class="mistStats">攻击 <b>'+v[0]+'</b>防御 <b>'+v[1]+'</b>身法 <b>'+speedOf(i)+'</b></div>'+
  '<div class="mistKit">'+gearRows+'</div></div>'+
  '<div class="mistParty">'+(joined.length>1?party+ops:'')+'</div></section>'+
  '<footer class="mistFoot"><span>'+place+'　'+time8()+' · '+skies8[weather8()]+'</span><span>铜钱 '+stock().cash+'　星砂 '+state.dust+'　凝露丹 '+state.herb+'</span>'+action('close','返回旅途')+'</footer>')
}
function sysAction(key){
 if(key.startsWith('sysView_')){systemMenu(+key.slice(8));return true}
 if(key.startsWith('sysWear')){
  const [id,slot]=key.slice(7).split('_').map(Number);
  menuOrigin=true;changeLead(id);bag(slot);return true
 }
 if(key==='sys_team'){menuOrigin=true;teamPanel();return true}
 if(key==='sys_items'){menuOrigin=true;itemBag();return true}
 if(key==='sys_bag'){menuOrigin=true;bag();return true}
 if(key==='sys_arts'){menuOrigin=true;artsWheel4(state.hero);return true}
 if(key==='sys_grow'){menuOrigin=true;growAction('grow9');return true}
 if(key==='sys_log'){menuOrigin=true;log8();return true}
 if(key==='sys_map'){menuOrigin=true;street()?map8():worldMap();return true}
 if(key==='sys_town'){closePanel();town();return true}
 if(key==='sys_house'){menuOrigin=true;cottage11();return true}
 if(key==='sys_music'){menuOrigin=true;soundMenu12();return true}
 if(key==='sys_settings'){menuOrigin=true;settings();return true}
 if(key==='sys_slots'){menuOrigin=true;slotsMenu();return true}
 if(key==='sys_drawer'){menuOrigin=true;drawer15();return true}
 if(key==='sys_home'){welcome15();return true}
 if(key.startsWith('sysLead_')){changeLead(+key.slice(8));systemMenu();return true}
 if(key.startsWith('sysBag_')){menuOrigin=true;changeLead(+key.slice(7));bag();return true}
 if(key.startsWith('sysArts_')){menuOrigin=true;artsWheel4(+key.slice(8));return true}
 if(key.startsWith('sysSwap_')){const id=+key.slice(8),bench=joinedHeroes().find(j=>!state.party.includes(j));if(bench!=null){state.party[state.party.indexOf(id)]=bench;syncParty();save();systemMenu()}return true}
 if(key.startsWith('sysSwapIn_')){const id=+key.slice(10);if(state.party.length<3)state.party.push(id);else state.party[state.party.length-1]=id;syncParty();save();systemMenu();return true}
 return false
}
function finale(){
 modal('end','三境归晴','<p class="gold">玄霄麟俯首，天门重开。<br>'+people[state.hero]+'回望来路，山下已是万家灯火。</p><div class="info"><b>等级 '+state.lv+'</b><b>遭遇 '+count(o=>o.type>=4&&o.type<=7)+' / '+levels.flatMap(l=>l.things).filter(enemy).length+'</b><b>寻宝 '+count(o=>o.type===8)+' / 7</b></div><p class="sub">已保存通关进度。可从南侧归途返回，继续探索。</p><div class="actions">'+btn('reset','再游三境')+btn('close','继续探索',true)+'</div>')
}
$('veil').onclick=e=>{
 const key=e.target.closest('button')?.dataset.do;
 if(mode==='chat8'&&(!key||key==='close'))return;
 if(e.target===$('veil')||key==='close')return back18()||back17()||back16()||closePanel();
 if(!key)return;
 if(gateActions[key]&&!gateOpen(gateActions[key]))return gateFlash(gateActions[key]);
 if(key.startsWith('study22_')&&!gateOpen('manuals'))return gateFlash('manuals');
 if(key==='practice7')titleOrigin15=false;
 if(key==='eco75')return setEco75();
 if(sysAction(key)||action25(key)||action24(key)||action23(key)||action22(key)||action21(key)||lanternAction20(key)||action19(key)||action18(key)||action17(key)||action16(key)||nav15(key)||seasonAction14(key)||tidesAction13(key)||action12(key)||estateAction11(key)||action10(key)||chronicleAction(key)||growAction(key)||storyAction8(key)||workshopAction(key)||lifeAction(key)||journeyAction(key)||partyAction(key)||labAction(key)||wardAction(key))return;

 if(key.startsWith('equip')){wear(+key.slice(5));closePanel()}
 if(key==='heal'&&potion()){save();hud();bag(tab,selected);flash('已服用凝露丹')}
 if(key==='camp'){closePanel();travel(state.area)}
 if(key==='reset')modal('reset','重新开始','<p>将清除'+(inLab?'开发者存档':'普通存档')+'，从听泉谷重新出发。</p><div class="actions">'+btn('close','取消')+btn('confirm','确认重新开始',true)+'</div>');
 if(key==='confirm'){snap24('重新开始前',state);state=migrate(fresh());tab=0;closePanel();travel(0)}
 if(key==='finish')finale()
}
$('profile').onclick=$('sysBtn15').onclick=()=>systemMenu();
$('bagBtn').onclick=()=>bag();
$('quest').onclick=$('mini').onclick=$('mapBtn').onclick=()=>worldMap();
$('settings').onclick=settings;$('action').onclick=()=>interact(nearby);
$('sound').onclick=()=>{enable12(!musicOn);
 if(musicOn)chime();flash('音律已'+(musicOn?'开启':'关闭')+' · 按 I 打开曲集')}
$('devBtn').onclick=()=>labPanel();
$('menuTown15').onclick=()=>drawer15();
