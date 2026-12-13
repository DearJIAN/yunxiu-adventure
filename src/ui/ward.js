'use strict';
let selected=0,comparing=false,ownedOnly=false,dragId=null,pending=null;
const owned=i=>state.owned.includes(i);
const side=i=>[...relic[i].fx,...added11(i)].map(([k,n])=>statText(k,n)).join('　');
const plusName=i=>gear[i][0]+(up(i)?' +'+up(i):'');
const rank=i=>suits[relic[i].s].name;
function preview(i){
 let ids=[...state.wear];ids[gear[i][1]]=i;return ids
}
function sigil(i){
 return '<span class="sigil" style="--tone:'+quality(i)+'">'+icon(i)+(sealed11(i)?'<b class="locked11">◆</b>':'')+(up(i)?'<small>+'+up(i)+'</small>':'')+'</span>'
}
function stampSlot(j){
 let i=state.wear[j];
 return '<button class="socket pos'+j+(j===tab?' current':'')+'" data-do="tab'+j+'" data-drop="'+j+'" data-gear="'+i+'" aria-label="'+slots[j]+' '+gear[i][0]+'">'+sigil(i)+'<em>'+slots[j]+'</em><b>'+gear[i][0]+'</b></button>'
}
function setNotes(i){
 let s=relic[i].s,group=suits[s],n=counts(state.wear)[s],m=counts(preview(i))[s];
 return '<div class="collection"><b>'+group.name+'套装　'+n+' / 6</b><span>'+(n<6&&group.ids.every(owned)?'<button data-do="suit">穿戴整套</button>':m>n?'穿戴后 '+m+' 件':m===6?'六件齐备':'已穿戴 '+n+' 件')+'</span></div><div class="tiers">'+group.perks.map(([min,k,v])=>'<span class="'+(n>=min?'live':m>=min?'soon':'')+'">'+min+' 件<b>'+statText(k,v)+'</b></span>').join('')+'</div>'
}
function explain(i){
 const {s,el}=relic[i],j=gear[i][1],d=value(i)-bonus(j);
 return '<div class="focusItem">'+sigil(i)+'<div><strong style="color:'+quality(i)+'">'+plusName(i)+'</strong><div>'+disciplines[el]+'系 · '+slots[j]+'　'+(state.wear[j]===i?'已穿戴':owned(i)?'已收集':'可打造')+'</div></div></div><div class="mainValue">'+statText(j===5?1:j,value(i))+'<span class="'+(d<0?'down':'mint')+'">'+(d?(d>0?'↑ ':'↓ ')+Math.abs(d)+unit(j===5?1:j):'')+'</span></div><div class="affixes">'+side(i)+'</div>'
}
function hideTip(){if($('gearTip'))$('gearTip').hidden=true}
function moveTip(e){
 const el=$('gearTip');if(!el||el.hidden)return;
 el.style.left=Math.max(6,e.clientX+el.offsetWidth+34>innerWidth?e.clientX-el.offsetWidth-14:e.clientX+18)+'px';
 el.style.top=Math.max(6,Math.min(e.clientY-35,innerHeight-el.offsetHeight-10))+'px'
}
function hoverGear(e){
 if(e.pointerType==='touch'||dragId!=null||innerWidth<800)return;
 const i=+e.currentTarget.dataset.gear,j=gear[i][1];
 let el=$('gearTip');
 if(!el){el=document.createElement('aside');el.id='gearTip';document.body.append(el)}
 el.innerHTML=explain(i)+setNotes(i).replace('<button data-do="suit">穿戴整套</button>','已集齐')+'<p>'+(itemStory[i]||suits[relic[i].s].name+'一脉，以'+disciplines[relic[i].el]+'灵铸成。')+'</p><div class="hint">'+(state.wear[j]===i?'当前穿戴':owned(i)?'双击穿戴 · 拖至人物或对应部位':'打造消耗 '+price(i)+' 星砂')+'</div>';
 el.hidden=false;moveTip(e)
}
function bindHover(){
 $('panel').querySelectorAll('[data-gear]').forEach(b=>{b.onpointerenter=hoverGear;b.onpointerleave=hideTip;b.onpointermove=moveTip})
}
function compareRows(i){
 let now=totals(),next=totals(preview(i)),active=comparing&&i!==state.wear[tab];
 let before=counts(state.wear),after=counts(preview(i));
 let changes=suits.flatMap(({name,perks},s)=>perks.filter(([m])=>(before[s]>=m)!==(after[s]>=m)).map(([m])=>(before[s]>after[s]?'失去 ':'激活 ')+name+' '+m+'件'));
 return '<div class="statsTitle"><b>'+(active?'对比 · '+plusName(state.wear[tab]):'人物属性')+'</b><button data-do="compare" aria-pressed="'+comparing+'">'+(comparing?'结束比较':'一键比较')+'</button></div>'+
 (active?'<div class="changeLine">'+(changes.join('　')||'当前 → 穿戴后（含套装）')+'</div>':'')+
 '<div class="fourStats">'+now.map((v,k)=>'<div><span>'+marks[k]+'</span><b>'+v+unit(k)+(active&&next[k]!==v?'<i class="'+(next[k]>v?'mint':'down')+'">→'+next[k]+unit(k)+'</i>':'')+'</b></div>').join('')+'</div>'
}
function itemDetails(){
 let i=selected,on=i===state.wear[tab],max=up(i)===15;
 $('catalog').querySelectorAll('button').forEach(b=>b.setAttribute('aria-pressed',+b.dataset.gear===i));
 $('pieceDetails').innerHTML='<section>'+explain(i)+setNotes(i)+'</section><section>'+compareRows(i)+'</section><section class="forgeOps"><div>'+(owned(i)?max?'已达上限 +15 · 星辉':('强化 +'+up(i)+' → +'+(up(i)+1)+'　'+marks[tab===5?1:tab]+' '+value(i)+' → '+value(i,up(i)+1)):'打造后可穿戴和强化')+'</div><div class="opRow">'+(owned(i)?'<button class="secondary" data-do="forge11_'+i+'">琢玉阁</button><button data-do="temper" class="secondary" '+(max?'disabled':'')+'>'+(max?'强化已满':'强化 · '+(inLab?'免费':upCost(i)+'星砂'))+'</button><button id="don" data-do="don" class="primary" '+(on?'disabled':'')+'>'+(on?'已穿戴':'穿戴')+'</button>':'<button id="don" data-do="make" class="primary">打造 · '+(inLab?'免费':price(i)+' 星砂')+'</button>')+'</div></section>'
}
function bag(n=tab,pick){
 const same=mode==='bag'&&n===tab,scroll=same?$('catalog').scrollTop:0,oldTop=mode==='bag'?$('panel').scrollTop:0;
 hideTip();tab=n;selected=pick??state.wear[n];
 if(mode!=='bag'){
  endDrag();comparing=false;ownedOnly=false;
  modal('bag','人物装备','<div class="ward4"><header id="roster"></header><section id="inventory"></section><section id="dais" data-drop="any"><canvas id="figure" width="900" height="1100"></canvas><div id="worn4"></div><div id="skill4"></div></section><section id="pieceDetails"></section><footer id="belt4"></footer></div>');
 }
 $('roster').innerHTML='<strong>行 囊</strong>'+joinedHeroes().map(j=>'<button data-do="hero'+j+'" aria-pressed="'+(j===state.hero)+'"><img src="'+faces[j]+'" alt=""><span>'+people[j]+'<small>'+(j===state.hero?'领队 · Lv. '+state.lv:arts[j][0])+'</small></span></button>').join('')+'<button data-do="sys_items">物品行囊</button><button data-do="dev">'+(inLab?'测试管理':'开发者模式')+'</button>';
 $('worn4').innerHTML=[0,1,2,3,5,4].map(stampSlot).join('');
 $('skill4').innerHTML='<b>'+arts[state.hero][0]+'</b><span>'+arts[state.hero][1]+'</span>';
 let list=gear.map((g,i)=>i).filter(i=>gear[i][1]===tab&&(!ownedOnly||owned(i))&&(owned(i)||relic[i].q<=gearQualityCap())).sort((a,b)=>Number(owned(b))-Number(owned(a))||relic[b].q-relic[a].q||value(b)-value(a));
 $('inventory').innerHTML='<div class="rackhead"><b>装备库 <small>'+state.owned.length+' / '+gear.length+'</small></b><button data-do="filter" aria-pressed="'+ownedOnly+'">'+(ownedOnly?'✓ 仅已拥有':'全部装备 ▾')+'</button></div><div id="slotTabs">'+slots.map((x,j)=>'<button data-do="tab'+j+'" aria-pressed="'+(j===tab)+'">'+x+'</button>').join('')+'</div><div id="catalog">'+list.map(i=>{
  let on=state.wear[tab]===i,have=owned(i),d=value(i)-bonus(tab);
  return '<button class="gearRow" data-do="pick'+i+'" draggable="'+have+'" data-gear="'+i+'">'+sigil(i)+'<span><b style="color:'+quality(i)+'">'+gear[i][0]+'</b><small>'+statText(tab===5?1:tab,value(i))+' · '+rank(i)+'</small></span><em class="'+(on?'wearing':!have?'unmade':d<0?'down':'mint')+'">'+(on?'已穿戴':!have?'打造':d===0?'持平':(d>0?'↑ ':'↓ ')+Math.abs(d))+'</em></button>'
 }).join('')+'</div><div class="hint">双击穿戴　·　拖至人物换装</div>';
 $('belt4').innerHTML='<div class="life4">精 '+state.hp+' / '+hpMax()+'　神 '+state.mp+' / '+mpMax()+'</div><button data-do="heal" '+(state.herb&&(state.hp<hpMax()||state.mp<mpMax())?'':'disabled')+'>'+icon(7,'potion')+' 凝露丹 × '+state.herb+'</button><span class="dust"><i>✦</i> 星砂　'+(inLab?'∞':state.dust)+'</span>'+btn('mirror','挑战镜像')+btn('close','返回探索',true);
 itemDetails();drawModel();bindHover();
 $('catalog').scrollTop=scroll;$('panel').scrollTop=oldTop;
 {let row=$('catalog').querySelector('[aria-pressed=true]');if(row&&(row.offsetTop<scroll||row.offsetTop+row.offsetHeight>scroll+$('catalog').clientHeight))$('catalog').scrollTop=Math.max(0,row.offsetTop-2*row.offsetHeight)}
 const cat=$('catalog');cat.onscroll=hideTip;
 cat.ondblclick=e=>{let b=e.target.closest('[data-gear]');if(b)don(+b.dataset.gear)};
 cat.ondragstart=e=>{
  let b=e.target.closest('[data-gear]');if(!b||!owned(+b.dataset.gear)){e.preventDefault();return}
  hideTip();dragId=+b.dataset.gear;e.dataTransfer.setData('text/plain',String(dragId));e.dataTransfer.effectAllowed='copy';
  $('dais').classList.add('drag');$('dais').querySelector('[data-drop="'+tab+'"]').classList.add('target')
 };
 cat.ondragend=endDrag;
 $('dais').ondragover=e=>{if(dragId!=null){e.preventDefault();e.dataTransfer.dropEffect='copy'}};
 $('dais').ondrop=e=>{
  e.preventDefault();let i=dragId,j=e.target.closest('[data-drop]')?.dataset.drop;endDrag();
  if(i==null)return;
  if(j==='any'||+j===gear[i][1])don(i);else flash('请拖到'+slots[gear[i][1]]+'位或人物身上')
 }
}
function endDrag(){dragId=null;$('dais')?.classList.remove('drag');$('dais')?.querySelector('.target')?.classList.remove('target')}
function don(i){
 hideTip();if(!owned(i))return flash('请先打造这件装备');
 if(state.wear[gear[i][1]]===i)return;
 wear(i);bag(gear[i][1],i)
}
function wardAction(k){
 if(mode==='settings'&&k==='export'){downloadSave();return true}
 if(mode==='settings'&&k==='import'){uploadSave();return true}
 if(mode==='restoreSave'&&k==='applySave'&&pending){snap24('载入前',state);state=pending;pending=null;setupField();state.p=confine(state.p);state.hp=clamp(state.hp,1,hpMax());state.mp=clamp(state.mp,0,mpMax());save();closePanel();snap();grace=1.5;flash('存档已载入');return true}
 if(mode!=='bag')return false;
 if(k.startsWith('hero')){changeLead(+k.slice(4));bag()}
 else if(k.startsWith('tab'))bag(+k.slice(3));
 else if(k.startsWith('pick')){selected=+k.slice(4);comparing=selected!==state.wear[tab];itemDetails()}
 else if(k==='compare'){comparing=!comparing;if(comparing&&selected===state.wear[tab]){
  const next=Array.from($('catalog').children).find(b=>+b.dataset.gear!==selected);
  if(next){selected=+next.dataset.gear;$('catalog').scrollTop=Math.max(0,next.offsetTop-next.offsetHeight)}
  else flash('请先切换到全部装备')
 }itemDetails()}
 else if(k==='filter'){ownedOnly=!ownedOnly;bag()}
 else if(k==='suit'){
  let group=suits[relic[selected].s];
  if(group.ids.every(owned)){equipChange(()=>state.wear=state.builds[state.hero]=group.ids.slice());bag(tab);flash(group.name+'套装 · 已穿戴六件')}
 }
 else if(k==='make')craft(selected);
 else if(k==='temper')temper(selected);
 else if(k==='don')don(selected);
 else if(k==='mirror')mirror();
 else return false;return true
}
function downloadSave(){
 const blob=new Blob([JSON.stringify({game:'yunxiu',lab:inLab,data:state})],{type:'application/json'});
 const a=document.createElement('a');a.href=URL.createObjectURL(blob);a.download='云岫寻踪-'+(inLab?'测试':'普通')+'-'+Date.now()+'.json';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),5000)
}
function uploadSave(){
 let f=document.createElement('input');f.type='file';f.accept='.json';f.onchange=async()=>{
  if(!f.files[0])return;
  try{
   if(f.files[0].size>2000000)throw Error();
   const pack=JSON.parse(await f.files[0].text()),s=pack.data;
   if(pack.game!=='yunxiu'||pack.lab!==inLab||!['settings','slots7'].includes(mode))return flash('请在对应的普通或开发者模式导入');
   if(pack.bundle===24)return browse24(pack);if(f.files[0].size>200000||pack.bundle!==undefined)throw Error();pending=check24(s);
   modal('restoreSave','载入存档','<p>'+people[s.hero]+'　Lv. '+s.lv+' · '+names[s.area]+'</p><p>将替换当前'+(inLab?'测试':'普通')+'进度。</p>'+btn('close','取消')+btn('applySave','确认载入',true))
  }catch{flash('文件无效，请选择本游戏导出的存档')}
 };f.click()
}


function check24(s){let ok=(v,max=1e6)=>Number.isInteger(v)&&v>=0&&v<=max;
   if(!ok(s.area,6)||!ok(s.hero,3)||!ok(s.lv,99)||!s.lv||!ok(s.heading,7)||![s.xp,s.hp,s.mp,s.herb,s.dust,s.pace].every(v=>ok(v,1e9))||!s.hp||s.pace<50||s.pace>300||![s.p.x,s.p.y].every(Number.isFinite)||s.p.x<0||s.p.x>1536||s.p.y<0||s.p.y>1024||!Array.isArray(s.done)||![3,7].includes(s.done.length)||s.done.some(a=>!Array.isArray(a)||a.some(i=>!ok(i)))||!Array.isArray(s.plus)||s.plus.length!==4||!s.plus.every(v=>ok(v))||!Array.isArray(s.owned)||s.owned.some(i=>!ok(i,gear.length-1))||!Array.isArray(s.builds)||s.builds.some(a=>!Array.isArray(a)||a.some(i=>!ok(i,gear.length-1)))||!s.forge||typeof s.forge!=='object'||Object.values(s.forge).some(v=>!ok(v,15)))throw Error();
   if(Array.isArray(s.forge)||!Number.isFinite(s.p.x+s.p.y)||Object.keys(s.forge).some(k=>!/^\d+$/.test(k)||+k>=gear.length))throw Error();
   return migrate(s)}
