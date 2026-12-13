'use strict';
// 首次进入显示山河卷。重载页面直接续行，主菜单始终可重新打开。
const hint15='yunxiu-intro25',hasRun15=()=>{try{return !!sessionStorage.getItem(hint15)}catch{return false}};
const hadSave15=Boolean(state.version);
let startSeen15=hadSave15,guide15=null,titleOrigin15=false;
const subtitle15=()=>street()?places8[tale().room]:names[state.area];
function enterWorld15(){
 titleOrigin15=false;startSeen15=true;
 try{sessionStorage.setItem(hint15,'1')}catch{}
 closePanel();dirtyFrame=true;grace=1.6;snap();
 if(!inLab&&!hadSave15&&!tale().phase&&!tale().history.length){
  dialog8(2,[
   [0,'……又是那个梦。桥断在水雾里，总有人唤我别回头。',true],
   [0,'天刚蒙蒙亮，先回云桥镇的临水客栈向沈婆婆报个平安吧。'],
   [1,'谷口新长了不少月露草，岩边也有青晶矿。若想先逛逛，按 C 随时回镇便是。']
  ],i=>{if(i===0)guide8('follow8');else flash('按 C 进云桥镇 · 按 N 查看行记')},['回临水客栈（开启序章）','先在听泉谷游历'])
 }
}
function welcome15(){
 if(inLab||guide15||battle)return;
 titleOrigin15=false;
 const seen=startSeen15||hasRun15(),s=tale(),place=subtitle15();
 const motes=Array.from({length:26},(_,i)=>'<i style="left:'+i*73%100+'%;top:'+i*47%100+'%;animation-delay:-'+i*.7+'s;animation-duration:'+(9+i%8)+'s"></i>').join('');
 const status=seen?(worn23()?worn23()+" · ":"")+people[state.hero]+'　Lv. '+state.lv+'　／　'+place+'　·　第 '+arc13().cycle+' 周目':'一人一伞　·　山川入梦';
 const entry=seen?'继续旅程':'启程入谷';
 modal('title15','云岫寻踪','<div class="sky15" aria-hidden="true">'+motes+'</div><main class="welcome15"><img src="'+assets.logo15+'" alt="云岫寻踪"><section><div class="caption15"><i></i>云 桥 旧 梦<i></i></div><p>'+status+'</p><button class="begin15 primary" data-do="continue15"><i>◇</i>'+entry+'<em>›</em></button><button class="entry15" data-do="teach15">初入江湖　·　实景教学</button><div class="under15"><button data-do="titleSlots15">存档</button><i>◇</i><button data-do="titleGuide15">手册</button><i>◇</i><button data-do="titleMusic15">曲集</button></div></section></main><div class="credit15">云岫寻踪　/　二十五卷　灯影拾年</div><button data-do="tune15" class="tune15" aria-pressed="'+musicOn+'">'+(musicOn?'♫　音律已开':'♪　开启音律')+'</button>')
}
function titleButton15(k){
 switch(k){
  case 'continue15':enterWorld15();break;
  case 'home15':welcome15();break;
  case 'titleSlots15':titleOrigin15=true;slotsMenu();break;
  case 'titleGuide15':titleOrigin15=true;manual();break;
  case 'titleMusic15':titleOrigin15=true;soundMenu12();break;
  case 'tune15':enable12(!musicOn);welcome15();break;
  case 'teach15':beginGuide15();break;
  case 'coachEquip15':equipGuide15();break;
  case 'finishGuide15':quitGuide15(false);break;
  case 'learnStory15':guide8('follow8');break;
  case 'more15':drawer15();break;
  case 'jump15':gotoStory15();break;
  default:return false
 }
 return true
}
function titleKeys15(e,c){
 if(mode==='title15'){
  if(['Enter','Space','Escape'].includes(c)){
   e.preventDefault();if(!e.repeat){if(c!=='Escape'&&e.target.closest('#panel button[data-do]:not(.close)'))e.target.click();else enterWorld15()}
  }else if(!e.repeat&&['KeyP','KeyH','KeyI','KeyN'].includes(c)){
   if(c==='KeyN'){enterWorld15();log8()}else titleButton15(({KeyP:'titleSlots15',KeyH:'titleGuide15',KeyI:'titleMusic15'})[c])
  }
  return true
 }
 if(guide15){
  if(c==='Escape'&&!(battle?.guide||battle?.list10||battle?.pending)){quitGuide15(false);return true}
  if(mode==='field'&&!moveCodes.includes(c)){if(!e.repeat&&['Space','KeyG','Enter'].includes(c)){e.preventDefault();guideMove15()}return true}
 }
 if(c==='KeyO'&&!e.repeat&&['field','drawer15'].includes(mode)){mode==='field'?drawer15():closePanel();return true}
 return false
}
const short15=[
 ['city','云桥镇','C',8],['how','操作手册','H',1],['journal','图鉴','L',15],['archives','存档','P',11],
 ['growBtn','修行','U',2],['story8','任务行记','N',7],['raid10','寒渊','R',13],['estate11','洞府','F',19],
 ['loop13','归潮','K',16],['listen13','曲集','I',23],['companions14','四时同游','E',21],['devBtn','开发者','F2',10]
];
const drawerGates15={journal:'journal',growBtn:'grow',raid10:'frost',estate11:'house',loop13:'tides',companions14:'seasons'};
function drawer15(){
 const links=short15.filter(([id])=>!drawerGates15[id]||gateOpen(drawerGates15[id])).map(([id,name,key,n])=>'<button data-do="nav15_'+id+'">'+stamp15(id)+'<span>'+name+'</span><kbd>'+key+'</kbd></button>').join('');
 const cards=[
  ['sail','<button class="sailEntry16" data-do="sea16"><strong>潮生六屿</strong>　远航 · V</button>'],
  ['fish','<button class="sailEntry16 second17" data-do="sport17"><strong>鱼跃星河</strong>　垂钓 · Z</button>'],
  ['case','<button class="sailEntry16 third18" data-do="files18"><strong>雨夜灯谜</strong>　探案 · X</button>'],
  ['spire','<button class="sailEntry16 fourth19" data-do="spire19"><strong>九重星阙</strong>　登塔 · 9</button>']
 ].filter(([g])=>gateOpen(g)).map(([,h])=>h).join('');
 const twins=[
  ['feast','<button class="post20" data-do="home20"><strong>一盏人间　·　8</strong><span>春宴请帖　'+joined20()+' / 7</span></button>'],
  ['album','<button class="post20 snapshot21" data-do="album21"><strong>山野灵迹　·　7</strong><span>留影　'+known21()+' / 14</span></button>']
 ].filter(([g])=>gateOpen(g)).map(([,h])=>h).join('');
 const theatre=gateOpen('theatre')?'<button class="travel23" data-do="foyer25"><strong>灯影拾年　·　5</strong><span>点灯 '+seen25()+' / 12　›</span></button>':'';
 const locked=Object.keys(gateTable).some(g=>!gateOpen(g));
 modal('drawer15','行囊百事','<div class="lead14"><span>'+subtitle15()+'　·　'+(inLab?'测试档':'第 '+arc13().cycle+' 周目')+'</span><span>铜钱 '+stock().cash+'　星砂 '+state.dust+'</span></div><button class="travel23" data-do="atlas23"><strong>山河长卷　·　0</strong><span>'+(worn23()||"全境进度 · 置顶目标")+'　›</span></button>'+(cards?'<div class="activities17">'+cards+'</div>':'')+(twins?'<div class="twins21">'+twins+'</div>':'')+theatre+'<div class="tiles15">'+links+'</div>'+(locked?'<p class="sub">更多玩法随主线推进开启</p>':'')+'<div class="actions">'+(inLab?'':btn('home15','回到封面'))+btn('close','返回旅途',true)+'</div>')
}
function followLabel15(){
 if(tale().phase<7)return tale().phase?aims8[tale().phase]:'到客栈开启序章';
 const q=current9();
 return q?q.name+' · '+q.title:'回顾终章'
}
function gotoStory15(){
 if(mode!=='field'||guide15)return;
 if(!tale().phase)return log8();
 if(tale().phase===7&&!current9())return finale9();
 guide8('follow8')
}
function compass15(){
 quick23();
 $('more15').classList.toggle('testing15',inLab);
 $('alert15').textContent=inLab?'测试档':'行囊百事';
 $('main15').classList.toggle('later15',tale().phase>0)
}
function nav15(k){
 if(k.startsWith('nav15_')){
  const id=k.slice(6);
  if(short15.some(a=>a[0]===id)){closePanel();$(id).click()}
  return true
 }
 return titleButton15(k)
}
$('more15').onclick=drawer15;$('main15').onclick=()=>{if(mode==='field'&&!guide15&&journey23()?.pin>=0)go23(journey23().pin);else gotoStory15()};
$('guide15').onclick=()=>manual();
$('quickTown15').onclick=()=>enter8();


// 百事图符采用统一的 32 格线稿，以轮廓区分功能。
const marks15={
city:'M4 24h24M7 24V13h18v11M3 12q7 1 13-8 6 9 13 8l-2 2H5ZM11 24v-7h10v7M16 4V2M3 28h26',
how:'M16 9Q11 5 3 6v19q8-2 13 2 5-4 13-2V6Q21 5 16 9v18M7 11l5 1m-5 4 5 1m8-5 5-1m-5 6 5-1',
journal:'M9 5h17v17a4 4 0 0 1-4 4H7M9 23V7a3 3 0 0 0-6 0v18a3 3 0 1 1 6 0M12 20l5-8 3 5 2-2 2 5ZM21 9h1',
archives:'M6 10V4h20v6M4 12h24v14H4ZM4 16h9v4h6v-4h9M10 8h12',
growBtn:'M16 4q-9 10 0 21 9-11 0-21ZM12 24Q5 21 4 11l6 3m10 10q7-3 8-13l-6 3M5 26q11 4 22 0',
story8:'M8 23H5V5h16v5M6 27h17v-6M11 11h5m-5 5h3m0 7 2-5L26 8l3 3L19 21Z',
raid10:'M16 3v26M5 10l22 12M5 22l22-12M12 6l4 4 4-4M12 26l4-4 4 4M6 16l5-3-1-6m12 18-1-6 5-3M6 16l5 3-1 6M22 7l-1 6 5 3',
estate11:'M3 14 16 4l13 10M6 12v14h20V12M12 26v-9h8v9M13 12h6M23 5v4',
loop13:'M3 25q3-3 6 0t6 0 6 0 6 0M3 20q4 2 7-6a10 10 0 0 1 18-3q-9-4-10 3t10 5M15 18q0-4 2-6M6 8l3 1 2-3',
listen13:'M12 22V8l15-4v15M12 12l15-4M12 22c0-5-9-3-9 2s9 3 9-2M27 19c0-5-9-3-9 2s9 3 9-2',
companions14:'M16 25Q-1 9 14 10 19-3 22 11 35 12 24 20 24 32 16 25M16 17l-6 6-6 1m12-7 2-4m-2 4 5 1M5 8l4-4M4 13l2 3',
devBtn:'M4 6h24v20H4ZM9 12l5 4-5 4m8 0h6'
};
function stamp15(id){
 return '<svg class="stamp15" viewBox="0 0 32 32" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round" stroke-linecap="round" aria-hidden="true"><path d="'+marks15[id]+'"/></svg>'
}
