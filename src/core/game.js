'use strict';
const $=id=>document.getElementById(id), ctx=$('field').getContext('2d'), images={};
const gear=[
 ['竹影剑',0,0],['素云袍',1,0],['青绳结',2,0],
 ['溪光剑',0,6],['流泉衣',1,4],['枫露佩',2,38],['赤霞剑',0,13],['栖霞袍',1,8],['月魄剑',0,20],['天心玉',2,76]
],slots=['佩剑','衣袍','挂饰'],attrs=['攻击','防御','精上限'];
const titles=['','','','','霜尾狐','青芽灵','赤羽鸾','玄霄麟','宝箱','灵台','山门','灵莲','归途'];
const legacyKey='yunxiu-adventure-v1',v4Key='yunxiu-adventure-v4',v5Key='yunxiu-adventure-v5',v6Key='yunxiu-adventure-v6',v7Key='yunxiu-adventure-v7',v75Key='yunxiu-adventure-v75',v8Key='yunxiu-adventure-v8',v9Key='yunxiu-adventure-v9',v10Key='yunxiu-adventure-v10',v11Key='yunxiu-adventure-v11',v12Key='yunxiu-adventure-v12',v13Key='yunxiu-adventure-v13',v14Key='yunxiu-adventure-v14',v15Key='yunxiu-adventure-v15',v16Key='yunxiu-adventure-v16',v17Key='yunxiu-adventure-v17',v18Key='yunxiu-adventure-v18',v19Key='yunxiu-adventure-v19',v20Key='yunxiu-adventure-v20',v21Key='yunxiu-adventure-v21',v22Key='yunxiu-adventure-v22',v23Key='yunxiu-adventure-v23',v24Key='yunxiu-adventure-v24',saveKey='yunxiu-adventure-v25';
function fresh(){return {area:0,p:point(levels[0].start),lv:1,xp:0,hp:120,mp:42,owned:[0,1,2],wear:[0,1,2],herb:3,done:[[],[],[]],won:false,progress:{v:1,legacy:false,seen:[]}}}
let saveOK=true, state=fresh(),musicOn=false;
try{const last=JSON.parse(localStorage.getItem(saveKey)??localStorage.getItem(v24Key)??localStorage.getItem(v23Key)??localStorage.getItem(v22Key)??localStorage.getItem(v21Key)??localStorage.getItem(v20Key)??localStorage.getItem(v19Key)??localStorage.getItem(v18Key)??localStorage.getItem(v17Key)??localStorage.getItem(v16Key)??localStorage.getItem(v15Key)??localStorage.getItem(v14Key)??localStorage.getItem(v13Key)??localStorage.getItem(v12Key)??localStorage.getItem(v11Key)??localStorage.getItem(v10Key)??localStorage.getItem(v9Key)??localStorage.getItem(v8Key)??localStorage.getItem(v75Key)??localStorage.getItem(v7Key)??localStorage.getItem(v6Key)??localStorage.getItem(v5Key)??localStorage.getItem(v4Key)??localStorage.getItem(legacyKey));if(last?.p&&levels[last.area])state=last;musicOn=localStorage.getItem('yunxiu-audio')==='1'}catch(e){saveOK=false}
let mode='field',battle=null,path=[],keys=new Set(),walking=false,walkTime=0,grace=0,t=0,nearby=null,cam={x:0,y:0},zoom=1,W=0,H=0,ratio=1,dirty=false,toastEnd=0,gameReady=false;
const level=()=>levels[state.area],done=o=>state.done[state.area].includes(o.id),left=()=>level().things.filter(o=>!done(o)),count=(test)=>levels.reduce((s,l,i)=>s+l.things.filter(o=>state.done[i].includes(o.id)&&test(o)).length,0);
const enemy=o=>o.type>=4&&o.type<=7,opened=()=>state.area>=3?floorOpen():state.area===2?state.won:!left().some(o=>o.type===9);
const bonus=i=>value(state.wear[i]),hpMax=()=>totals()[2],mpMax=()=>totals()[3],atk=()=>totals()[0],def=()=>totals()[1],
need=()=>45+25*(state.lv-1);
function restore(){state.loss=people.map(()=>[0,0]);state.hp=hpMax();state.mp=mpMax()}
function save(){if(guide15)return;rememberLead();state.life.collection=[...new Set([...state.life.collection,...state.owned])];try{localStorage.setItem(inLab?labKey:saveKey,JSON.stringify(state));dirty=false}catch(e){saveOK=false}}
function stop(){road8=[];aim8="";pursuit=null;path=[];keys.clear();walking=false}
function flash(message,duration=2300){$('toast').textContent=message;$('toast').hidden=false;toastEnd=performance.now()+duration}
function wear(i){
 if(!state.owned.includes(i))return;equipChange(()=>state.wear[gear[i][1]]=i)
}
function potion(){
 if(state.herb<=0||state.hp===hpMax()&&state.mp===mpMax())return false;
 state.herb--;state.hp=Math.min(hpMax(),state.hp+90);state.mp=Math.min(mpMax(),state.mp+24);chime();hud();return true
}
function objective(){
 if(state.area>=3)return questText();
 if(state.won)return '已通关 · 可继续探索';
 if(opened())return '前往北侧山门';
 if(state.area===2)return '击败玄霄麟';
 return '点亮两座灵台　'+(2-left().filter(o=>o.type===9).length)+' / 2'
}
function label(o){if(o.labPlaced)return '测试 · '+titles[o.type]+' Lv. '+o.level;if(o.type>=13||state.area>=3&&[10,12].includes(o.type))return wildLabel(o);return o.type===10?(opened()?(state.area===2?'天门':names[state.area+1]):'山门 · 封印中'):o.type===12?'返回'+names[state.area-1]:titles[o.type]}
function fade4(){
 let el=$('fade4');
 if(!el){el=document.createElement('div');el.id='fade4';document.body.append(el)}
 el.classList.add('on');setTimeout(()=>el.classList.remove('on'),60)
}
function travel(n,back=false){
 fade4();
 tale().room=-1;state.heading=back?4:0;state.area=n;setupField();state.p=point(back?level().end:level().start);if(back)state.p=confine({x:state.p.x-16,y:state.p.y+51});
 stop();restore();save();hud();snap();chime();flash(names[n]+'  ·  精神已回满');grace=1.4
}
function interact(o){
 if(!o||mode!=='field')return;
 if(inLab&&o.labPlaced){beginFight({...o,size:1,trial:true,lineup:[labFoe(o)]});return}
 stop();pursuit=null;if(enemy(o)){beginFight({...o,fog:weather8()===4&&o.type!==7,ambush:behind(o)});return}
 if(wildInteract(o))return;
 if(o.type===10){
  if(!opened())return flash(state.area===2?'玄霄麟尚在守门':'山门封印未解，请先点亮两座灵台');
  if(state.area===2)return finale();
  travel(state.area+1);return
 }
 if(o.type===12){travel(state.area-1,true);return}
 if(done(o))return;
 state.done[state.area].push(o.id);chime();
 if(o.type===9){restore();flash(opened()?'灵台共鸣 · 北侧山门已开启':'灵台已点亮 · 精神回满，还需一座')}
 if(o.type===11){state.herb+=2;flash('采集灵莲 · 获得凝露丹 × 2')}
 if(o.type===8){state.life.cash+=35;state.dust+=35;gainGear(o.n);if(extraDrops[o.n])gainGear(extraDrops[o.n]);state.herb++;loot(o.n)}
 hud();save()
}
function destination(p,fromMap=false){
 pursuit=null;
 let o=objects().filter(o=>!fromMap||discovered(o)||[9,10,12,13,15,17].includes(o.type)||goalObject()?.id===o.id).map(o=>({o,d:Math.min(dist(o,p),fromMap?Infinity:dist({x:o.x,y:o.y-heightOf(o)*.58},p))})).sort((a,b)=>a.d-b.d)[0];
 let target=o&&o.d<(fromMap?41:37)?{x:o.o.x,y:o.o.y}:confine(p);
 if(dist(target,p)>94&&!fromMap)return flash('请点选石路，或打开大地图寻路');
 if(o&&o.d<(fromMap?41:37)){grace=0;return track(o.o)}
 path=route(state.p,target);keys.clear()
}
function step(dt){
 if(mode!=='field')return;
 grace=Math.max(0,grace-dt);tick8(dt);if(street())return townStep8(dt);wildStep(dt);
 let x=+(keys.has('KeyD')||keys.has('ArrowRight'))-+(keys.has('KeyA')||keys.has('ArrowLeft')),y=+(keys.has('KeyS')||keys.has('ArrowDown'))-+(keys.has('KeyW')||keys.has('ArrowUp'));
 let speed=(keys.has('ShiftLeft')||keys.has('ShiftRight')?260:177)*dt*(1+bonus(4)/100)*state.pace/100,old=state.p;
 if(x||y){pursuit=null;path=[];let n=Math.ceil(speed/4)||1,d=Math.hypot(x,y)*n;for(let i=0;i<n;i++)state.p=confine({x:state.p.x+x*speed/d,y:state.p.y+y*speed/d})}
 else if(path.length){
  const q=path[0],d=dist(q,old);x=q.x-old.x;y=q.y-old.y;
  if(d<=speed){state.p={x:q.x,y:q.y};path.shift()}else state.p={x:old.x+x*speed/d,y:old.y+y*speed/d}
 }
 walking=dist(state.p,old)>.05;
 if(walking){
  dirty=true;walkTime+=dt;treasure11(dist(state.p,old));
  const heading=(Math.round(Math.atan2(state.p.x-old.x,old.y-state.p.y)*4/Math.PI)+8)%8;
  if(state.heading!==heading)radarAt=-1;
  state.heading=heading;tread12(state.p,dist(state.p,old));
 }
 if(guide15)return guideTick15(old);checkArrival(old)
}
let ac,beat=0,nextBeat=0;
function note(freq,len=.65,volume=.065,delay=0){
 if(!musicOn||!ac||ac.state!=='running')return;
 let osc=ac.createOscillator(),gain=ac.createGain(),start=ac.currentTime+delay;
 osc.frequency.value=freq;osc.type='sine';gain.gain.setValueAtTime(.0001,start);gain.gain.exponentialRampToValueAtTime(volume,start+.016);gain.gain.exponentialRampToValueAtTime(.0001,start+len);
 osc.connect(gain);gain.connect(fx12());osc.start(start);osc.stop(start+len+.02)
}
function chime(){[523,659,784,1046].forEach((n,i)=>note(n,.8,.06,i*.09))}
// 六个装备位；队伍共享背包、等级和进度，各自记录穿戴方案。
gear.push(['竹心冠',3,0],['冰魄冠',3,18],['丹凤冠',3,36],['轻竹履',4,0],['踏浪靴',4,12],['逐日靴',4,25],['青竹披',5,0],['云涛氅',5,3],['凤羽氅',5,6]);
slots.push('发冠','足履','披风');attrs.push('神上限','移速 %','防御');
const people=['沈听澜','林月棠','谢寒川','陆昭宁'],baseWear=[0,1,2,10,13,16],extraDrops=[null,null,null,11,14,17,12,15,18],facingText=['北','东北','东','东南','南','西南','西','西北'];
const labKey=saveKey+'-lab',activeKey=labKey+'-active';
let inLab=false,normalCopy,labCopy;
function migrate(s){return prepareParty(s)}
function loadParty(){
 state=migrate(state);
 try{
  let data=JSON.parse(localStorage.getItem(labKey)??localStorage.getItem(v24Key+"-lab")??localStorage.getItem(v23Key+"-lab")??localStorage.getItem(v22Key+"-lab")??localStorage.getItem(v21Key+"-lab")??localStorage.getItem(v20Key+"-lab")??localStorage.getItem(v19Key+"-lab")??localStorage.getItem(v18Key+"-lab")??localStorage.getItem(v17Key+"-lab")??localStorage.getItem(v16Key+"-lab")??localStorage.getItem(v15Key+"-lab")??localStorage.getItem(v14Key+"-lab")??localStorage.getItem(v13Key+"-lab")??localStorage.getItem(v12Key+"-lab")??localStorage.getItem(v11Key+"-lab")??localStorage.getItem(v10Key+"-lab")??localStorage.getItem(v9Key+"-lab")??localStorage.getItem(v8Key+"-lab")??localStorage.getItem(v75Key+"-lab")??localStorage.getItem(v7Key+"-lab")??localStorage.getItem(v6Key+"-lab")??localStorage.getItem(v5Key+"-lab")??localStorage.getItem(v4Key+"-lab")??localStorage.getItem(legacyKey+"-lab"));
  if(data?.p)labCopy=migrate(data);
  if(localStorage.getItem(activeKey)==='1'&&labCopy){normalCopy=state;state=labCopy;inLab=true}
 }catch{}
}
function changeLead(n){
 if(n===state.hero||!joinedHeroes().includes(n))return;
 rememberLead();
 state.party=[n,...state.party.filter(i=>i!==n)].slice(0,3);
 state.hero=n;state.wear=state.builds[n];[state.hp,state.mp]=vitals(n);
 save();hud();chime()
}
function switchLab(enable){
 if(enable===inLab)return;
 stop();save();
 if(enable){normalCopy=state;state=labCopy||structuredClone(state)}
 else{labCopy=state;state=normalCopy}
 inLab=enable;setupField();tab=0;save();snap();dirtyFrame=true;hud();grace=1.25;
 try{localStorage.setItem(activeKey,enable?'1':'0')}catch{}
}
function gainGear(i){if(!state.owned.includes(i)){state.owned.push(i);new11(i)}}
function boost(x){return state.plus?.[x]||0}
function labGearLibrary(){
 modal('lab','观星台 · 开发者控制台',`<p class="sub">按部位选择装备，单件领取或一次收齐。取得的装备进入独立测试档。</p>
 <section><h4>装备库　<span id="collection">${state.owned.length} / ${gear.length}</span></h4>
 <div id="vault">${slots.map((slot,j)=>'<div><b>'+slot+'</b>'+gear.map(([name,k],i)=>k!==j?'':'<button data-do="add'+i+'" aria-label="添加'+name+'" title="'+name+' · '+attrs[j]+' +'+gear[i][2]+'" '+(state.owned.includes(i)?'disabled':'')+'>'+icon(i)+'<small>'+name+'</small></button>').join('')+'</div>').join('')}</div>
 <div class="labActions">${btn('all','领取全部',true)}${btn('best','应龙全套 +15')}${btn('dress','换装与换人')}</div></section>
 <div class="labBottom">${btn('leaveLab','退出并恢复普通档')}${btn('close','继续测试',true)}</div>`)
}
function labAction(key){
 if(key==='dev'){labPanel();return true}
 if(!inLab||mode!=='lab')return false;
 if(key==='leaveLab'){switchLab(false);closePanel();flash('已回到普通存档')}
 else if(key==='dress'){bag(1)}
 else if(key==='best'){
  state.wear=state.builds[state.hero]=[...suits[17].ids];state.wear.forEach(i=>{gainGear(i);state.forge[i]=15});restore();save();hud();bag(1);flash('已领取并穿戴应龙六件 +15')
 }
 else if(key==='rest'){restore();save();hud();flash('精神已回满')}
 else if(key==='all'||/^add\d+$/.test(key)){
  const ids=key==='all'?gear.map((_,i)=>i):[+key.slice(3)];
  for(const i of ids){gainGear(i);$('vault').querySelector('[data-do="add'+i+'"]').disabled=true}
  $('collection').textContent=state.owned.length+' / '+gear.length;save();chime();
  flash(key==='all'?gear.length+' 件装备已全部收入行囊':'已添加 · '+gear[ids[0]][0])
 }else return false;
 return true
}



