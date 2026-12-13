'use strict';
let selected=0,ownedOnly=false,dragId=null,pending=null;
const owned=i=>state.owned.includes(i);
const side=i=>[...relic[i].fx,...added11(i)].map(([k,n])=>statText(k,n)).join('　');
const plusName=i=>gear[i][0]+(up(i)?' +'+up(i):'');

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
 const g=looseInfo(i);
 if(g)return '<p class="mint">'+(g[10]||'独立散件')+'</p><p>'+g[5]+'</p>';

 let s=relic[i].s,group=suits[s],n=counts(state.wear)[s],m=counts(preview(i))[s];
 return '<div class="collection"><b>'+group.name+'套装　'+n+' / 6</b><span>'+(n<6&&group.ids.every(owned)?'<button data-do="suit">穿戴整套</button>':m>n?'穿戴后 '+m+' 件':m===6?'六件齐备':'已穿戴 '+n+' 件')+'</span></div><div class="tiers">'+group.perks.map(([min,k,v])=>'<span class="'+(n>=min?'live':m>=min?'soon':'')+'">'+min+' 件<b>'+statText(k,v)+'</b></span>').join('')+'</div>'
}
function explain(i){
 const {s,el}=relic[i],j=gear[i][1],d=value(i)-bonus(j);
 return '<div class="focusItem">'+sigil(i)+'<div><strong style="color:'+quality(i)+'">'+plusName(i)+'</strong><div>'+disciplines[el]+'系 · '+slots[j]+'　'+(state.wear[j]===i?'已穿戴':owned(i)?'已收集':looseInfo(i)?'待寻访':'可打造')+'</div></div></div><div class="mainValue">'+statText(j===5?1:j,value(i))+'<span class="'+(d<0?'down':'mint')+'">'+(d?(d>0?'↑ ':'↓ ')+Math.abs(d)+unit(j===5?1:j):'')+'</span></div><div class="affixes">'+side(i)+'</div>'
}
function hideTip(){if($('gearTip'))$('gearTip').hidden=true}
function jadeStats(i){
 const now=totals(),next=totals(preview(i));
 return now.map((v,k)=>'<div><span>'+marks[k]+'</span><b>'+v+unit(k)+'</b><i>▸</i><b class="'+(next[k]>v?'mint':next[k]<v?'down':'')+'">'+next[k]+unit(k)+'</b></div>').join('')
}
function itemDetails(){
 let i=selected,on=i===state.wear[tab],max=up(i)===15;
 $('catalog').querySelectorAll('button').forEach(b=>b.setAttribute('aria-pressed',+b.dataset.gear===i));
 $('jadeStats').innerHTML=jadeStats(i);
 $('jadeStats').scrollTop=0;
 $('relicView').innerHTML=gearIcon(i)+'<strong>'+plusName(i)+'</strong><span>'+statText(tab===5?1:tab,value(i))+'　'+side(i)+(looseInfo(i)?.[10]?' · '+looseInfo(i)[10]:'')+'</span>'+
  '<div><button data-do="detailWard">详情</button><button id="don" data-do="'+(owned(i)?'don':'make')+'" '+(on?'disabled':'')+'>'+(on?'已装备':owned(i)?'装备':looseInfo(i)?'查看来历':'打造 · '+(inLab?'免费':price(i)+' 星砂'))+'</button></div>';
 const details=$('pieceDetails');
 details.hidden=true;
 details.innerHTML='<button data-do="detailWard">收起</button>'+explain(i)+'<p>'+(itemStory[i]||'')+'</p>'+setNotes(i)+
  '<div class="opRow">'+(owned(i)?'<button data-do="forge11_'+i+'">琢玉阁</button><button data-do="temper" '+(max?'disabled':'')+'>'+(max?'强化已满':'强化 · '+(inLab?'免费':upCost(i)+' 星砂'))+'</button>':looseInfo(i)?'行囊 · 散件中取得':'消耗星砂打造后可穿戴')+'</div>';
}
function bag(n=tab,pick){
 const same=mode==='bag'&&n===tab,scroll=same?$('catalog').scrollTop:0,oldTop=mode==='bag'?$('panel').scrollTop:0;
 hideTip();tab=n;selected=pick??state.wear[n];
 if(mode!=='bag'){
  endDrag();ownedOnly=owned(selected);
  modal('bag','人物装备','<div class="jadeWard"><aside><h3 id="jadeName"></h3><div id="jadeStats"></div><section id="inventory"></section><div id="jadeParty"></div></aside><section id="dais" data-drop="any"><div id="worn4"></div><div id="relicView"></div><section id="pieceDetails" hidden></section></section><footer id="jadeFoot"></footer></div>');
 }
 if(!owned(selected))ownedOnly=false;
 $('jadeName').textContent=people[state.hero]+'　Lv.'+state.lv;
 $('jadeParty').innerHTML=joinedHeroes().map(j=>'<button data-do="hero'+j+'" aria-pressed="'+(j===state.hero)+'" aria-label="'+people[j]+'"><img src="'+faces[j]+'" alt=""></button>').join('');
 $('worn4').innerHTML=[3,5,1,0,2,4].map(stampSlot).join('');
 const list=gear.map((g,i)=>i).filter(i=>gear[i][1]===tab&&(owned(i)||!ownedOnly&&(looseInfo(i)||relic[i].q<=gearQualityCap()))).sort((a,b)=>Number(owned(b))-Number(owned(a))||a-b);
 $('inventory').innerHTML='<header>'+slots[tab]+'<button data-do="filter">'+(ownedOnly?'查看图谱':'只看持有')+'</button></header><div id="catalog">'+list.map(i=>
  '<button data-do="pick'+i+'" draggable="'+owned(i)+'" data-gear="'+i+'">'+plusName(i)+'<small>'+(state.wear[tab]===i?'佩':owned(i)?'一':looseInfo(i)?'寻':'造')+'</small></button>').join('')+'</div>';
 $('jadeFoot').innerHTML='<span>精 '+state.hp+'/'+hpMax()+'　神 '+state.mp+'/'+mpMax()+'　星砂 '+(inLab?'∞':state.dust)+'</span>'+
  btn('sys_items','物品')+'<button data-do="heal" '+(!state.herb||state.hp===hpMax()&&state.mp===mpMax()?'disabled':'')+'>凝露丹 × '+state.herb+'</button>'+btn('mirror','镜像')+btn('dev',inLab?'测试管理':'开发者模式')+btn('close','返回');
 itemDetails();
 $('catalog').scrollTop=scroll;$('panel').scrollTop=oldTop;
 const row=$('catalog').querySelector('[aria-pressed=true]');
 if(row&&(row.offsetTop<scroll||row.offsetTop+row.offsetHeight>scroll+$('catalog').clientHeight))$('catalog').scrollTop=Math.max(0,row.offsetTop-2*row.offsetHeight);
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
  if(j==='any'||+j===gear[i][1])don(i);else flash('请拖到'+slots[gear[i][1]]+'位或右侧预览区')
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
 else if(k.startsWith('pick')){selected=+k.slice(4);itemDetails()}
 else if(k==='detailWard')$('pieceDetails').hidden=!$('pieceDetails').hidden;
 else if(k==='filter'){ownedOnly=!ownedOnly;bag()}
 else if(k==='suit'){
  let group=suits[relic[selected].s];
  if(group&&group.ids.every(owned)){equipChange(()=>state.wear=state.builds[state.hero]=group.ids.slice());bag(tab);flash(group.name+'套装 · 已穿戴六件')}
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
   if(pack.game!=='yunxiu'||pack.lab!==inLab||(!['settings','slots7'].includes(mode)&&!(mode==='sysMenu'&&book26.page===6)))return flash('请在对应的普通或开发者模式导入');
   if(pack.bundle===24)return browse24(pack);if(f.files[0].size>200000||pack.bundle!==undefined)throw Error();pending=check24(s);
   modal('restoreSave','载入存档','<p>'+people[s.hero]+'　Lv. '+s.lv+' · '+names[s.area]+'</p><p>将替换当前'+(inLab?'测试':'普通')+'进度。</p>'+btn('close','取消')+btn('applySave','确认载入',true))
  }catch{flash('文件无效，请选择本游戏导出的存档')}
 };f.click()
}


function check24(s){let ok=(v,max=1e6)=>Number.isInteger(v)&&v>=0&&v<=max;
   if(!ok(s.area,6)||!ok(s.hero,3)||!ok(s.lv,99)||!s.lv||!ok(s.heading,7)||![s.xp,s.hp,s.mp,s.herb,s.dust,s.pace].every(v=>ok(v,1e9))||!s.hp||s.pace<50||s.pace>300||![s.p.x,s.p.y].every(Number.isFinite)||s.p.x<0||s.p.x>1536||s.p.y<0||s.p.y>1024||!Array.isArray(s.done)||![3,7].includes(s.done.length)||s.done.some(a=>!Array.isArray(a)||a.some(i=>!ok(i)))||!Array.isArray(s.plus)||s.plus.length!==4||!s.plus.every(v=>ok(v))||!Array.isArray(s.owned)||s.owned.some(i=>!ok(i,gear.length-1))||!Array.isArray(s.builds)||s.builds.some(a=>!Array.isArray(a)||a.some(i=>!ok(i,gear.length-1)))||!s.forge||typeof s.forge!=='object'||Object.values(s.forge).some(v=>!ok(v,15)))throw Error();
   if(Array.isArray(s.forge)||!Number.isFinite(s.p.x+s.p.y)||Object.keys(s.forge).some(k=>!/^\d+$/.test(k)||+k>=gear.length))throw Error();
   return migrate(s)}
