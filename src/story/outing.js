'use strict';
const clues14=[
 [[16,31,'挑起的灯','开门前先把灯点上。最早的那班渡船能看见。'],[82,43,'拱桥','阿满说，桥下的回声比人晚敲半拍。'],[15,79,'两双筷子','一双新，一双旧。旧的那双，末端磨得又圆又亮。']],
 [[26,40,'水车','竹筒里灌着山泉。灌满一次，细细的竹签就往前挪一格。'],[68,44,'旧竹匾','匾下写着一个月字，笔画歪歪扭扭。是月棠小时候刻的。'],[86,22,'瓦当','正好能避开檐下的雨。师父常在这里站着等她。']],
 [[16,38,'山钟','钟沿有个小小的缺口，恰好能伸进一根手指。'],[82,25,'长阶尽处','亭外石阶共一百零八级。下山时，师父只让他数到一百。'],[47,59,'石灯','灯座下面藏着一粒碎糖，早被蚂蚁搬空，只剩一张红纸。']],
 [[14,32,'风灯','灯上挂着一个小铃铛。绳结换过七八次了。'],[52,44,'对岸','碎金尽头有家铺子，门前搁了许多小板凳。'],[84,61,'空座','榫眼里卡了半截蓝布。上面的线，和昭宁衣角的很像。']]
];
const solved14=()=>state.seasons.filter(a=>a.step===7).length;
let outing14=null,round14=null;
const owner14=()=>outing14?.h??0;
function sparks14(h){
 return '<div class="weather14 s14_'+h+'">'+Array.from({length:18},(_,i)=>'<i style="left:'+i*53%99+'%;animation-duration:'+(h===1?.8+i%5*.08:5+i%5)+'s;animation-delay:-'+(i*.954)+'s"></i>').join('')+'</div>'
}
function pavilion14(){
 outing14=round14=null;
 const cards=seasons14.map((q,h)=>{
  const a=season14(h),p=a.step;
  return '<button data-do="visit14_'+h+'" class="season14 bg14_'+h+'" style="--accent:'+q.color+'"><small>'+q.season+'　/　'+q.site+'</small><span class="hero14"><img src="'+faces[h]+'"></span><div><b>'+q.name+'</b><span>'+people[h]+'　·　'+(p===7?'回访':acts14[p])+'</span></div><i><em style="width:'+p*100/7+'%"></em></i></button>'
 }).join('');
 modal('pavilion14','四时同游','<div class="lead14"><span>同行故事　'+solved14()+'/4</span><span>心得　'+state.seasons.reduce((n,s)=>n+s.opened.length,0)+'/8</span></div><div class="seasons14">'+cards+'</div><p class="sub">选择同伴进入短篇。沿途寻找三件旧物，结伴学会新招。</p><div class="actions">'+btn('skillBook14','同游招式')+btn('journal8','行记')+btn('close','回到旅途',true)+'</div>')
}
function panel14(h,inner,caption='',mode='visit14'){
 const q=seasons14[h],a=season14(h);
 modal(mode,q.name,'<div class="lead14"><span>'+q.season+'　/　'+q.site+'　·　'+people[h]+'</span><span>旧物 '+a.clues.length+'/3　经历 '+a.step+'/7</span></div><div class="art14 bg14_'+h+'" style="--accent:'+q.color+'">'+sparks14(h)+inner+'</div>'+caption)
}
function visit14(h,text=''){
 const q=seasons14[h],a=season14(h),done=a.step===7;
 round14=null;outing14={h};
 const pins=clues14[h].map(([x,y,name],n)=>'<button class="pin14 '+(a.clues.includes(n)?'known14':'')+'" style="top:'+y+'%;left:'+x+'%" data-do="clue14_'+n+'" aria-label="'+name+'"><span>'+['壹','贰','叁'][n]+'</span></button>').join('');
 const line=done?q.epilogue[a.last]:[q.brief,'来试试'+q.task+'。做错了可以重来。','一桩旧事有了新的眉目。','再试一次。这回要多想一步。','天色忽变，有客自远方来。','守在这里的'+q.boss+'已经现身。战斗后恢复精、神与药品。','接下来的选择会决定先学哪一招。'][a.step];
 const extra=done?'<div class="actions">'+btn('back14','旧事重温')+btn('play14_0',q.task+' · 初试')+btn('play14_1',q.task+' · 再试')+btn('gear14_'+h,'配置招式')+'</div>':'';
 const outside=done&&a.clues.length<3&&a.opened.length===1?'<small>找齐画面中三件旧物，可重选故事的最后一幕。</small>':'';
 const step=done?a.clues.length===3?btn('branch14','重选心意',true):'':btn('start14',acts14[a.step]+'　›',true);
 panel14(h,pins+'<div class="stamp14">'+(done?'留念 · '+q.reward:'其'+numerals13[a.step]+' · '+acts14[a.step])+'</div>','<p class="message14" aria-live="polite">'+(text||line)+'</p>'+outside+'<div class="actions">'+btn('pavilion14','同游录')+step+'</div>'+extra)
}
function inspect14(h,i){
 const a=season14(h),q=clues14[h][i];
 if(!a.clues.includes(i)){a.clues.push(i);save();note(495+i*84,.35)}
 visit14(h,'<b class="gold">'+q[2]+'</b>　'+q[3])
}
function episode14(h,kind='normal'){
 const a=season14(h),q=seasons14[h],p=a.step;
 if(kind==='normal'&&(p===1||p===3))return minigame14(h,p===3?1:0);
 if(kind==='normal'&&p===5)return enterSeason14(h);
 if(p===7&&kind==='normal')return visit14(h);
 const choice=kind==='branch'||p===6;
 if(kind==='branch'&&a.clues.length<3)return;
 const lines=kind==='replay'?[...q.opening,...q.middle,...q.reveal,...q.reply[a.last]]:choice?[[role14[h],'我想好要怎么做了。']]:p===0?q.opening:p===2?q.middle:q.reveal;
 outing14={h,kind,lines,idx:0,choice};speak14()
}
function speak14(){
 const {h,lines,idx,choice,reply}=outing14,q=seasons14[h],[who,words]=lines[idx];
 const buttons=choice?q.choice.map((s,i)=>btn('decide14_'+i,s+'<small>领悟「'+skills14[h][i].name+'」</small>')).join(''):btn('continue14',idx===lines.length-1?'收起':'继续　›',true);
 const portrait=who>=8||who===0||who===1?'<img src="'+faces[who===0?0:who===1?1:who-6]+'">':'<i style="background-position:'+((who*2)%4)*100/3+'% '+Math.floor(who/2)*100/3+'%"></i>';
 const frame='<div class="voice14"><div class="speaker14">'+portrait+'</div><div><b>'+cast8[who]+'</b><p>'+words+'</p></div></div>';
 panel14(h,frame,'<div class="reply14 actions">'+(choice?'':btn('skip14','跳过'))+buttons+'</div>','scene14')
}
function choose14(i){
 const a=outing14;if(!a.choice||![0,1].includes(i))return;
 a.idx=0;a.lines=seasons14[a.h].reply[i];a.reply=i;a.choice=false;speak14()
}
function forward14(skip=false){
 const d=outing14;if(!d||d.choice)return;
 if(!skip&&++d.idx<d.lines.length)return speak14();
 const a=season14(d.h),q=seasons14[d.h];
 if(d.kind==='replay')return visit14(d.h);
 const h=d.h;
 if(d.reply!=null){
  const fresh=a.step!==7,newSkill=!a.opened.includes(d.reply);
  a.last=a.path=d.reply;
  if(newSkill)a.opened.push(d.reply);
  if(fresh){state.dust+=80;stock().cash+=120;gain9(55)}
  a.step=7;save();chime();
  const s=skills14[h][a.path];
  modal('souvenir14',q.reward,'<div class="keepsake14 bg14_'+h+'"><span>'+q.epilogue[d.reply]+'</span></div><h3 class="gold">'+(newSkill?'习得':'启用')+' · '+s.name+'</h3><p>'+s.desc+'　消耗 '+s.cost+' 神</p><p class="sub">'+(fresh?'铜钱 +120　星砂 +80　修为 +55<br>':'')+'同伴出手时按 Z 使用，每人每战一次。</p><div class="actions">'+btn('visit14_'+h,'回到'+q.site)+btn('pavilion14','继续同游',true)+'</div>');return
 }
 a.step++;save();visit14(h)
}
function skillBook14(h=0){
 const a=season14(h),q=seasons14[h];
 const nav=people.map((p,j)=>'<button class="'+(h===j?'on14':'')+'" data-do="gear14_'+j+'"><img src="'+faces[j]+'">'+p+'</button>').join('');
 const rows=skills14[h].map((s,i)=>{
  const locked=!a.opened.includes(i);
  const action=locked?btn('visit14_'+h,'去同游'):a.path===i?'<b class="mint">使用中</b>':btn('set14_'+h+'_'+i,'启用',true);
  return '<div class="line7"><div><b>'+elText(s.el)+'　'+s.name+'　'+s.cost+' 神</b><small>'+s.desc+'<br>'+q.choice[i]+'</small></div>'+action+'</div>'
 }).join('');
 modal('seasonBook14','同游招式','<div class="cast14">'+nav+'</div>'+rows+'<p class="sub">每位同伴额外携带一招，每战一次，快捷键 Z。完成故事获得第一招，找齐三件旧物后重选心意可以领悟另一招。</p>'+btn('pavilion14','返回',true))
}

