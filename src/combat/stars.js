'use strict';
function print19(i,k,cost=''){
 const [name,desc,ico]=stars19[i];
 return '<button data-do="'+k+'_'+i+'">'+glyph(ico)+'<b>'+name+'</b><span>'+desc+'</span>'+cost+'</button>'
}
function pick19(){
 const r=climb19(),newRun=!r.path.length;
 if(!r.offered.length){makeOffer19(r,3);if(!r.offered.length)return up19()}
 modal('pick19',newRun?'向星而行':'星落如雨',skyStats19(r)+'<div class="ranks19 relics19">'+r.offered.map(i=>print19(i,'get19')).join('')+'</div><p class="sub">任选一枚，持续至本次登塔结束。'+(newRun?'首次选择决定起手，日后可自由组合。':'暂离会保留眼前的星印。')+'</p><div class="actions">'+(r.reroll?btn('roll19','另换一批 · 免费'):'')+btn('log19','查看星图')+btn('close','暂离')+'</div>')
}
function shop19(){
 const r=climb19(),g=r.offered.filter(i=>!r.stars.includes(i));
 modal('shop19','星市 · 浮灯集',skyStats19(r)+'<div class="ranks19 relics19">'+g.map(i=>print19(i,'buy19','<small>65 星铢</small>')).join('')+'</div><p class="sub">仅可使用本次登塔的星铢。现有 '+r.stars.length+' 枚星印。</p><div class="actions">'+(r.healed?'':btn('heal19','精神恢复 40% · 38 铢'))+(r.herb<9?btn('pill19','凝露丹 · 18 铢'):'')+btn('log19','查看星图')+btn('next19','离开星市',true)+'</div>')
}
function dream19(){
 const r=climb19();if(!r.offered.length){makeOffer19(r,2);save()}
 const labels=['撕去一角 · 每人付出当前精力的 25%','投入井里 · 付出 40 星铢'];
 modal('dream19','过客 · 五年后的信','<div class="banner19"><p>来信没有落款。纸上只有你的笔迹。</p><span>“若你走到一口枯井旁，别急着赶路。看一眼倒影，选你真正愿意付的代价。”</span></div>'+skyStats19(r)+'<div class="ranks19 relics19">'+r.offered.map((i,j)=>print19(i,'wish19','<small>'+labels[j]+'</small>')).join('')+'</div><div class="actions">'+btn('log19','查看星图')+btn('gift19','收好信 · 获得两枚丹药',true)+'</div>')
}
function retry19(){
 const r=climb19();
 modal('retry19','灯火将尽','<div class="banner19"><p>'+floors19[r.floor]+' · 第 '+(r.floor+1)+' 重</p><span>'+(r.grace?'还剩一盏命灯。点亮后回满精、神再战，保留星印。':'命灯已经燃尽。下一次，记得先击败会治疗的星灵。')+'</span></div><div class="actions">'+btn('stop19','结束登塔')+(r.grace?btn('revive19','点亮命灯',true):'')+'</div>')
}
function log19(tab=0){
 const d=spire19(),out=tab===1?starMobs19:stars19,list=tab===1?d.bestiary:d.gallery;
 const html=out.map(([name,desc,ico],i)=>{
 const active=!tab&&has19(i);
 return '<div class="'+(active?'worn19':list.includes(i)?'':'faint19')+'">'+(tab?logo19(i):glyph(ico))+'<span><b>'+name+'</b>　<small>'+(active?'已携带':list.includes(i)?'已收录':'未遇见')+'</small><br>'+(tab?ico:desc)+'</span></div>'
 }).join('');
 modal('log19','星图册 · '+list.length+' / '+out.length,'<div class="actions">'+btn('log19','星印',!tab)+btn('foes19','星灵',!!tab)+btn('spire19','返回星阙')+'</div><div class="atlas19">'+html+'</div>')
}
function info19(){
 modal('info19','指尖星河',mapLine19(climb19()||{floor:0})+'<p>按 9 进入星阙。携三人登塔，初始精、神充满，带三枚丹药。精、神与药品只在塔内延续，不会扣掉行囊里的药。</p><p>每三重有守星者。检查对手后再选路线。每胜一场恢复 10% 精力与 15% 神，战败可点亮一次命灯。主动撤退会回到战前。</p><p>每种难度每层首次通过得 5 / 10 / 15 星砂。登顶另有奖励。可暂离去强化装备，返塔仍由原三人出战。</p><div class="actions">'+btn('log19','星图册')+btn('spire19','返回星阙',true)+'</div>')
}
function action19(key){
 const [k,val]=key.split('_'),i=+val,r=climb19();
 if(k==='spire19')spireHome19();
 else if(k==='log19'||k==='foes19')log19(+(k==='foes19'));
 else if(k==='info19')info19();
 else if(k==='start19'&&mode==='spire19')start19(i);
 else if(k==='lab19'&&inLab){spire19().run=null;start19(0,553);Object.assign(climb19(),{floor:8,pending:'',stars:[0,6,1,10,9],gold:130});save();steps19()}
 else if(!r)return false;
 else if(k==='step19')chooseStep19(val);
 else if(k==='roll19'&&mode==='pick19'&&r.reroll){
  const old=r.offered;r.reroll=false;makeOffer19(r,old.length,old);if(!r.offered.length)r.offered=old;save();pick19()
 }
 else if(k==='get19'&&mode==='pick19'&&r.offered.includes(i)){
  receive19(i);if(r.path.length)up19();else{r.pending='';r.offered=[];r.reroll=true;save();steps19()}
 }
 else if(k==='wish19'&&mode==='dream19'&&r.offered.includes(i)){
  if(i===r.offered[0])r.health.forEach(h=>h[0]=Math.max(1,Math.round(h[0]*.75)));
  else{if(r.gold<40){flash('星铢不足');return true}r.gold-=40}
  receive19(i);up19()
 }
 else if(k==='gift19'&&mode==='dream19'){r.herb=Math.min(9,r.herb+2);up19()}
 else if(k==='next19'&&mode==='shop19')up19();
 else if(mode==='shop19'&&['pill19','heal19','buy19'].includes(k)){
  const cost={pill19:18,heal19:38,buy19:65}[k];
  if(cost>r.gold){flash('星铢不足，换一样试试');return true}
  if(k==='buy19'&&r.offered.includes(i)&&!has19(i))receive19(i);
  else if(k==='pill19'&&r.herb<9)r.herb++;
  else if(k==='heal19'&&!r.healed){rest19(400,400);r.healed=true}
  else return true;
  r.gold-=cost;save();shop19()
 }
 else if(k==='revive19'&&mode==='retry19'&&r.grace){r.grace=false;r.pending='';rest19(1000,1000);save();steps19()}
 else if(k==='leave19'&&mode==='steps19')modal('leave19','就此返程？','<p>本次的星印和星铢会消散。星图册、最高分与首次通关奖励保留。</p><div class="actions">'+btn('stop19','结束本次')+btn('spire19','继续登塔',true)+'</div>');
 else if(k==='stop19'&&['leave19','retry19'].includes(mode))end19(false);
 else return false;
 return true
}
function key19(e,c){
 if(mode==='field'&&!guide15&&!e.repeat&&c==='Digit9'){spireHome19();return true}
 if(inSky19()&&c==='Escape'&&!e.repeat&&['info19','log19','leave19'].includes(mode)){spireHome19();return true}
 return false
}
