'use strict';
// 档案及阅读偏好与角色成长分开保存，回退历史不递归写入存档。
const recall24=new Map(),unsaved24=new Set(),key24=()=>(inLab?labKey:saveKey)+'-history24';
const bookName24=i=>['当前进度','手卷一','手卷二','手卷三','上个周目'][i];
let tray24=[],origin24='',prefs24=[1,2,0,0];
try{
 let old=JSON.parse(localStorage.getItem('yunxiu-reading24'));
 if(Array.isArray(old)&&old.length===4&&old.every((v,i)=>Number.isInteger(v)&&v>=0&&v<[4,3,2,2][i]))prefs24=old
}catch{}
const cps24=()=>[14,24,46,1e7][prefs24[0]],shake24=()=>[0,.35,1][prefs24[1]];
function apply24(){
 document.documentElement.dataset.words24=prefs24[2]?'large':'normal';
 document.documentElement.dataset.calm24=prefs24[3]?'yes':'no'
}
apply24();
function history24(){
 let key=key24();
 if(unsaved24.has(key))return recall24.get(key)||[];
 try{let h=JSON.parse(localStorage.getItem(key));return Array.isArray(h)?h.slice(0,4):[]}catch{return recall24.get(key)||[]}
}
function snap24(tag,data){
 let key=key24(),rows=[{tag,time:Date.now(),data:structuredClone(data)},...history24()].slice(0,4);
 recall24.set(key,rows);
 try{localStorage.setItem(key,JSON.stringify(rows));unsaved24.delete(key)}
 catch{unsaved24.add(key)}
}
function backup24(){
 save();
 const records=[{slot:0,time:Date.now(),data:state}];
 for(let i=1;i<=3;i++){let entry=readSlot(i);if(entry?.data)records.push({...entry,slot:i})}
 const old=past13();if(old)records.push({slot:4,time:0,data:old});
 const file=new Blob([JSON.stringify({game:'yunxiu',lab:inLab,bundle:24,records})],{type:'application/json'});
 if(file.size>2e6)return flash('合卷过大，请分卷导出');
 const a=document.createElement('a');a.href=URL.createObjectURL(file);a.download='云岫寻踪-'+(inLab?'测试':'普通')+'合卷-'+Date.now()+'.json';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),5000);flash('已打包 '+records.length+' 份记录 · 可在导入文件中逐卷读取')
}
function browse24(pack){
 const r=pack.records;
 if(!Array.isArray(r)||!r.length||r.length>5||new Set(r.map(a=>a.slot)).size!==r.length)throw Error();
 const all=r.map(a=>{
  if(!Number.isInteger(a.slot)||a.slot<0||a.slot>4||!Number.isSafeInteger(a.time)||a.time<0||a.time>864e13)throw Error();
  return {tag:bookName24(a.slot),time:a.time,data:check24(a.data)}
 });
 origin24='合卷备份';tray24=all;list24()
}
function showUndo24(){
 origin24='回退记录';tray24=[];
 for(let a of history24()){
  try{tray24.push({tag:String(a.tag).slice(0,22),time:+a.time,data:check24(structuredClone(a.data))})}catch{}
 }
 list24()
}
function list24(){
 const undo=origin24==='回退记录';
 modal('archive24',(inLab?'试境':'云桥')+' · '+origin24,'<div class="frieze24"><strong>'+(undo?'旧日留痕':'展开合卷')+'</strong><span>'+(undo?'最近四次变更前的行迹。只保留在本机。':'仅载入你选中的一卷，保留其余手动存档。')+'</span></div>'+
 (unsaved24.has(key24())?'<p>浏览器存储空间不足，回退记录只在本页有效。</p>':'')+
 (tray24.map(({tag,time,data:s},i)=>'<div class="folio24"><img src="'+faces[s.hero]+'"><div><b>'+escape8(tag)+'</b>　'+people[s.hero]+' · Lv.'+s.lv+'<small>'+names[s.area]+'　'+(time?new Date(time).toLocaleString():'周目留存')+'</small></div>'+btn('read24_'+i,'查阅')+'</div>').join('')||'<p class="blank24">尚无旧卷<br><small>读档、导入、覆盖手卷或重新开始时，旧进度会在此留存。</small></p>')+
 '<div class="actions">'+btn('slots','回到存档')+'</div>')
}
function choose24(i){
 const a=tray24[i];if(!a)return;
 pending=structuredClone(a.data);
 modal('restoreSave','重返 · '+escape8(a.tag),'<div class="pair24">'+[state,pending].map((s,j)=>'<section><img src="'+faces[s.hero]+'"><small>'+(j?'即将载入':'当前进度')+'</small><b>'+people[s.hero]+' · Lv.'+s.lv+'</b>'+names[s.area]+'<small>星砂 '+s.dust+' · 第 '+s.tides.cycle+' 周目</small></section>').join('')+'</div><p>确认后将替换自动进度，手卷保持原样。</p>'+btn('back24','返回查阅')+btn('applySave','确认载入',true))
}

function comfort24(){
 const groups=[['对白速度',['慢读','标准','快读','即显']],['战斗镜头',['固定','轻微','原幅']],['对白字号',['原始','放大']],['界面动效',['流畅','精简']]];
 modal('comfort24','行旅 · 舒适设置','<div class="frieze24"><strong>听雨亭</strong><span>在这里试读对白。偏好跟随当前浏览器。</span></div><div class="options24">'+groups.map(([title,items],i)=>'<div><b>'+title+'</b><div class="radio24">'+items.map((s,j)=>'<button data-do="pref24_'+i+'_'+j+'" aria-pressed="'+(prefs24[i]===j)+'">'+s+'</button>').join('')+'</div></div>').join('')+'</div><div class="sample24" id="sample24"></div><div class="actions">'+btn('reset24','恢复默认')+btn('settings24','返回设置')+btn('close','完成',true)+'</div>');
 const el=$('sample24'),line='雨声渐小，石阶上的水洼里，泊着一轮圆月。',start=performance.now();
 function step(t){
  if(!el.isConnected)return;
  const n=prefs24[0]===3?line.length:1+Math.floor((t-start)*cps24()/1000);el.textContent=line.slice(0,n);
  if(n<line.length)requestAnimationFrame(step)
 }
 step(start)
}
function action24(k){
 if(k==='bundle24')backup24();
 else if(k==='undo24')showUndo24();
 else if(k==='back24'){pending=null;list24()}
 else if(k.startsWith('read24_'))choose24(+k.split('_')[1]);
 else if(k==='settings24')settings();
 else if(k==='comfort24')comfort24();
 else if(k==='reset24'||k.startsWith('pref24_')){
  const [,a,b]=k.split('_');if(k==='reset24')prefs24=[1,2,0,0];else prefs24[+a]=+b;
  apply24();comfort24();try{localStorage.setItem('yunxiu-reading24',JSON.stringify(prefs24))}catch{flash('偏好只在本次生效')}
 }else return false;
 return true
}
