'use strict';
// 测试档只存差异。每次换档从只读快照重建装备表，避免同页切换污染普通档。
const templates75=structuredClone({gear,relic}), realms75='炼气 筑基 金丹 元婴 化神 炼虚 合体 大乘 渡劫 飞升'.split(' ');
const legal75=n=>String(n??'').replace(/[^\u3400-\u9fffA-Za-z0-9 ·_-]/g,'').trim().slice(0,14);
function init75(s){
 const a=s.workshop||{},number=(v,m,d=0)=>Number.isInteger(v)?clamp(v,0,m):d;
 const w=s.workshop={rank:number(a.rank,9),points:number(a.points,9999),hour:number(a.hour,1439,390),rate:number(a.rate,60,2),sky:number(a.sky,4),gear:{}};
 initLabTools(a,w);
 for(let k of ['allSkills','instant','monitor','nav','collide','triggers'])w[k]=a[k]===true;
 for(let i=0;i<gear.length;i++){
  const b=a.gear?.[i];if(!b||!legal75(b.name))continue;
  w.gear[i]={name:legal75(b.name),q:number(b.q,5),s:number(b.s,suits.length-1),value:number(b.value,9999),fx:Array.isArray(b.fx)?b.fx.slice(0,3).map(x=>[number(x?.[0],12),number(x?.[1],999)]):[]}
 }
}
function bind75(){
 for(let i=0;i<gear.length;i++){
  const [name,j,v]=templates75.gear[i],r=templates75.relic[i],b=inLab&&state.workshop.gear[i];
  gear[i]=[b?b.name:name,j,b?b.value:v];
  relic[i]=b?{...r,q:b.q,s:r.loose?-1:b.s,fx:b.fx,color:r.loose?r.color:suits[b.s].color,el:r.loose?r.el:suits[b.s].el}:r
 }

}
const workshop=()=>state.workshop, debug75=k=>inLab&&workshop()[k];
const toolTabs=['人物与物资','定制装备','试战沙盘','地图与任务','画面诊断','装备库'];
const field75=(id,title,value,max=999999,min=0)=>'<label>'+title+'<input required id="w'+id+'" type="number" min="'+min+'" max="'+max+'" value="'+value+'"></label>';
const pick75=(id,title,labels,v)=>'<label>'+title+'<select id="w'+id+'">'+labels.map((x,i)=>'<option value="'+i+'" '+(i===v?'selected':'')+'>'+x+'</option>').join('')+'</select></label>';
const flag75=(k,name)=>'<label><input type="checkbox" data-live="'+k+'" '+((['peace','mana','god'].includes(k)?state:workshop())[k]?'checked':'')+'>'+name+'</label>';
const row75=(...items)=>'<div class="fields75">'+items.join('')+'</div>';
let tool75=0,edit75=0;
const val75=id=>Number($('w'+id).value);
const tabs75=n=>'<div class="tools75">'+toolTabs.map((x,i)=>btn('tool'+i,x,i===n)).join('')+'</div>';
function labPanel(n=tool75){
 if(!inLab){switchLab(true);n=0;edit75=state.wear[0]}
 tool75=n;
 if(n===5){labGearLibrary();$('panel').querySelector('h2').insertAdjacentHTML('afterend',tabs75(n));return}
 const w=workshop(),l=stock(),a=edit75,r=relic[a],bo=gear[a],v=totals(),last=stats75;
 let html='',submit='应用更改';
 if(n===0){
  w.rank=major9(trainee());w.points=trainee().points;html='<div class="person75"><img src="'+faces[state.hero]+'"><div>'+people[state.hero]+'　·　'+realms75[w.rank]+'　Lv. '+state.lv+'<small>攻击 '+v[0]+'　防御 '+v[1]+'　精 '+v[2]+'　神 '+v[3]+'</small></div>'+btn('dress','换装与换人')+'</div>'+
  row75(field75('lv','队伍等级',state.lv,99,1),field75('xp','当前等级经验',state.xp,99999),pick75('rank','境界',realms75,w.rank),field75('points','技能点',w.points,9999),
  ...state.plus.map((x,i)=>field75('plus'+i,'附加'+marks[i],x)),field75('cash','铜钱',l.cash,1e9),field75('dust','星砂',state.dust,1e9),field75('leaf','月露草',l.leaf,1e9),field75('ore','青晶矿',l.ore,1e9),field75('herb','凝露丹',state.herb,1e9),field75('pace','步速 %',state.pace,300,50))+
  '<div class="labCheats">'+flag75('god','无敌')+flag75('mana','无限神')+flag75('peace','免遇敌')+btn('rest','回满精神')+'</div><p class="sub">等级由队伍共享。应用后全队回满精和神，经验最多保留到当前等级升级前一刻。</p>'
 }
 if(n===1){
  html='<div class="person75">'+icon(a)+pick75('gear','选择模板',gear.map(([x,j],i)=>(i+1)+' · '+slots[j]+' / '+x),a)+btn('factory75','还原模板')+'</div>'+
  row75('<label>装备名<input id="wname" required maxlength="14" value="'+bo[0]+'"></label>',pick75('q','品质',ranks,r.q),pick75('set','套装',r.loose?['独立散件']:suits.map(s=>s.name),r.loose?0:r.s),field75('up','强化',up(a),15),field75('value','基础'+attrs[bo[1]],bo[2],9999),pick75('recipient','穿戴角色',people,state.hero))+
  '<h4>额外词条　·　数值为零时忽略</h4>'+row75(...[0,1,2].flatMap(i=>[pick75('key'+i,'属性 '+(i+1),marks,r.fx[i]?.[0]??5),field75('fx'+i,'加成',r.fx[i]?.[1]??0,999)]))+'<p class="sub">以现有编号为模板，定制结果存入测试档。可以只加入共享行囊，或同时给指定角色穿戴。</p>';submit='保存到行囊'
 }
 if(n===2){
  html=trialPanel()
 }
 if(n===3){
  html=row75(btn('lab17','水族全开 · 观鱼池'),btn('lab18','查完三幕 · 水门'),btn('lab19','登临第九重')+btn('lab20','七席全开'))+row75(pick75('species21','出没地点',species21.map((a,i)=>names[i>>1]+' · '+a[0]),0),btn('lab21','和平循迹'),btn('lab22','心诀全满'))+row75(pick75('voy16','潮生六屿',story16.map(a=>a.name),Math.min(seaData16().phase,18)),btn('jump16','海上试演'),btn('shipLab16','开启全部船只'))+row75(btn('pastLab13','通关并预览周目'),btn('trialLab13','试炼全开 · 一星'),btn('fill14','同游招式全开'))+row75(pick75('scene9','问道长生',scenes9.map(q=>q.name+' · '+q.title),Math.min(book9().step,scenes9.length-1)),btn('jump9','跳转章节'))+row75(pick75('plot','云桥旧梦',aims8,tale().phase),btn('storyJump8','切换剧情节点'))+row75(pick75('area','场景',names,state.area),field75('x','横坐标',Math.round(state.p.x),1536),field75('y','纵坐标',Math.round(state.p.y),1024),btn('jump75','传送至坐标'))+'<p class="sub">不可走的落点会就近吸附至道路。点选预览图设置坐标。</p><canvas id="atlas75" width="768" height="512"></canvas>'+
  row75(pick75('qst','委托',commissions().map(x=>x[0]),0),pick75('phase','进度',['未接取','进行中','已交付'],l.quests[0]),btn('reset75','重置委托'),btn('chapter75','跳至本章'))+'<p class="sub">跳章会结清此前主线并前往选中章节。重置只更改接取状态，保留累计战绩。</p>';submit='应用委托状态'
 }
 if(n===4){
  html='<div class="person75">'+glyph(16)+'<div>最近采样　'+last.fps+' FPS　·　'+last.ms+' ms / 帧<small>地图对象 '+objects().length+'　·　路段 '+level().lines.length+'　·　画布 '+$('field').width+' × '+$('field').height+'</small></div></div><div class="labCheats">'+flag75('monitor','实时统计')+flag75('collide','碰撞范围')+flag75('triggers','互动区域')+flag75('nav','寻路网络')+'</div>'+
  row75(field75('hour','小时',Math.floor(w.hour/60),23),field75('minute','分钟',w.hour%60,59),field75('rate','分钟 / 秒',w.rate,60),pick75('sky','天象',['晴','雨','雪','雷暴','雾'],w.sky))+'<p class="sub">时间倍率为零可定格。时辰与天象会在野外预览，雷暴增强雷伤。</p>'
 }
 modal('lab','观星台 · 开发者控制台',tabs75(n)+'<form id="form75">'+html+'<div class="actions">'+btn('slots','测试档备份与恢复')+(n===2?'':'<button class="primary" type="submit">'+submit+'</button>')+(n===1?'<button class="secondary" type="submit" value="equip">保存并穿戴</button>':'')+'</div></form><div class="labBottom">'+btn('leaveLab','退出并恢复普通档')+'<span>独立测试档</span>'+btn('close','继续测试')+'</div>');
 if(n===3){
  const c=$('atlas75'),draw=()=>{const d=c.getContext('2d');d.drawImage(images[scenes[val75('area')]],0,0,768,512);ellipse(d,val75('x')/2,val75('y')/2,10,10,'#fff5aa','#0f3439',4)};
  c.onclick=e=>{ $('wx').value=Math.round(e.offsetX/c.clientWidth*1536);$('wy').value=Math.round(e.offsetY/c.clientHeight*1024);draw()};
  $('warea').onchange=()=>{[$('wx').value,$('wy').value]=levels[val75('area')].start;draw()};$('wx').oninput=$('wy').oninput=draw;draw()
 }
 $('panel').onchange=e=>{
  const el=e.target,k=el.dataset.live;
  if(k){(['god','mana','peace'].includes(k)?state:w)[k]=el.checked;save()}
  if(el.id==='wgear'){edit75=val75('gear');labPanel()}
  if(el.id==='wqst')$('wphase').value=l.quests[val75('qst')]
 };
 $('form75').onsubmit=e=>{
  e.preventDefault();
  if(n===0){
   for(const k of ['lv','xp','pace','herb','dust'])state[k]=val75(k);
   for(const k of ['cash','leaf','ore'])l[k]=val75(k);
   w.rank=val75('rank');w.points=val75('points');trainee().stage=3*w.rank+trainee().stage%3;trainee().points=w.points;state.plus=state.plus.map((_,i)=>val75('plus'+i));
   state.xp=Math.min(need()-1,state.xp);restore()
  }
  if(n===1){
   const name=legal75($('wname').value);if(!name)return flash('请填写中文、字母或数字名称');
   w.gear[a]={name,q:val75('q'),s:val75('set'),value:val75('value'),fx:[0,1,2].map(i=>[val75('key'+i),val75('fx'+i)]).filter(x=>x[1])};
   bind75();gainGear(a);state.forge[a]=val75('up');
   if(e.submitter?.value==='equip')state.builds[val75('recipient')][bo[1]]=a;
   restore()
  }
  if(n===2)return startLabTrial();
  if(n===3)l.quests[val75('qst')]=val75('phase');
  if(n===4){w.hour=val75('hour')*60+val75('minute');w.rate=val75('rate');w.sky=val75('sky');dirtyFrame=true}
  save();hud();labPanel();flash('已应用至独立测试档')
 }
}
function workshopAction(key){
 if(!inLab||mode!=='lab')return false;
 if(/^tool[0-5]$/.test(key)){labPanel(+key[4]);return true}
 if(tool75===2&&trialAction(key))return true;
 if(key==='jump75'){
  if(!$('form75').reportValidity())return true;
  const target={x:val75('x'),y:val75('y')},area=val75('area');closePanel();travel(area);state.p=confine(target);snap();save();hud();flash(names[area]+' · '+Math.round(state.p.x)+' , '+Math.round(state.p.y));return true
 }
 if(key==='factory75'){delete workshop().gear[edit75];delete state.forge[edit75];bind75();restore()}
 else if(key==='reset75')stock().quests[val75('qst')]=0;
 else if(key==='chapter75'){
  const j=val75('qst');if(j>2){flash('请先选择前三项主线之一');return true}
  for(let i=0;i<j;i++){stock().quests[i]=2;for(const o of levels[i].things)if(o.type===9&&!state.done[i].includes(o.id))state.done[i].push(o.id)}
  stock().quests[j]=1;closePanel();travel(j);return true
 }else return false;
 save();hud();labPanel();return true
}

const stats75={fps:0,ms:0,last:0,count:0,total:0};
let skyClock=0;
function overlay75(){
 if(!inLab)return;
 const w=workshop(),c=ctx;
 c.save();
 if(!battle){
  c.scale(zoom,zoom);c.translate(-cam.x,-cam.y);
  if(w.nav||w.collide)for(const {a,b,r} of level().lines){
   c.lineCap='round';c.beginPath();c.moveTo(a.x,a.y);c.lineTo(b.x,b.y);
   if(w.collide){c.strokeStyle='#46ffb835';c.lineWidth=2*r;c.stroke()}
   if(w.nav){c.strokeStyle='#79ffe8';c.lineWidth=2;c.stroke();ellipse(c,a.x,a.y,4,4,'#fff')}
  }
  if(w.triggers)for(const o of objects()){ellipse(c,o.x,o.y,69,69,null,'#ffe375',1.5);if(enemy(o))ellipse(c,o.x,o.y,o.type===7?53:39,o.type===7?53:39,'#ff003033','#ff8c82',2)}
 }
 c.restore()
}
function sample75(now,cost){
 const s=stats75;s.count++;s.total+=cost;
 if(now-s.last<600)return;
 s.ms=(s.total/s.count).toFixed(1);s.fps=Math.round(1000*s.count/(now-s.last));s.count=s.total=0;s.last=now;
 $('perf75').textContent=s.fps+' FPS   ·   '+s.ms+' ms   ·   '+(battle?battle.units:objects()).length+' 对象   ·   '+[Math.floor(workshop().hour/60),workshop().hour%60].map(n=>String(n).padStart(2,'0')).join(':')
}
let eco75=false;
try{eco75=localStorage.getItem('eco75')==='1'}catch{}
function setEco75(){eco75=!eco75;try{localStorage.setItem('eco75',+eco75)}catch{}resize();settings()}

