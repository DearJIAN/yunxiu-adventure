'use strict';
const thumbnail18=(q,i,kind='')=>{
 const [x,y]=q.objects[i],w=clamp(x,13,87),h=clamp(y,16,84);
 return '<i class="crop18 '+kind+'" style="--art:var(--'+q.art+');background-position:'+((w-12.5)/75*100)+'% '+((h-15)/70*100)+'%"></i>'
};
function inspectRoom18(i=room18){
 if(!acts18[i]||i>0&&!inquiry18().cases[i-1].proved)return;
 room18=i;context18=null;selection18=[];
 const q=acts18[i],a=currentCase18(),d=inquiry18();
 const spots=q.objects.map(([x,y,w,h,name],j)=>'<button data-do="look18_'+j+'" aria-label="查看'+name+'" class="point18 '+(a.seen.includes(j)?'noted18':'')+'" style="left:'+x+'%;top:'+y+'%;width:'+w+'%;height:'+h+'%"><i>'+(a.seen.includes(j)?'✓':'◇')+'</i></button>').join('');
 const face=q.witness.map(([who],j)=>'<button class="ask18" data-do="ask18_'+j+'">'+portrait18(who)+'<span>'+actors18[who]+'<small>'+(a.told.includes(j)?'已核对':a.asks.includes(j)?'待出示物证':'询问')+'</small></span></button>').join('');
 const clues=q.objects.map((o,j)=>a.seen.includes(j)?'<button data-do="look18_'+j+'">'+thumbnail18(q,j)+'<small>'+o[4]+'</small></button>':'<i>◇</i>').join('');
 const next=a.proved?btn('result18','回看合证',true):a.told.length===2?btn('match18','两证合推',true):btn('hint18',light18?'隐藏光点':'同伴指点');
 modal('seek18',q.site,'<div class="caseGrid18"><section><div class="lead14"><span>第 '+(i+1)+' 幕 · '+q.title+'</span><span>物证 '+a.seen.length+' / 6</span></div><div class="desk18 '+(light18?'lit18':'')+'" id="desk18" style="--art:var(--'+q.art+')">'+spots+'</div><div class="pieces18">'+clues+'</div></section><aside><b>'+q.goal+'</b><p>'+q.line+'</p><div class="asks18">'+face+'</div><div class="actions">'+next+(a.told.length===2?btn('hint18',light18?'隐藏光点':'找物证'):'')+btn('files18','案卷')+'</div><small>在图上找线索，点人物听证词。光点可辅助查找。</small></aside></div>');
 $('desk18').onpointermove=e=>{
  if(e.pointerType==='touch')return;
  const p=e.currentTarget,r=p.getBoundingClientRect(),x=(e.clientX-r.left)/r.width,y=(e.clientY-r.top)/r.height;
  p.style.setProperty('--mx',100*x+'%');p.style.setProperty('--my',100*y+'%')
 };
 $('desk18').onclick=e=>{if(e.target===$('desk18'))flash('这里没有新线索，试试「同伴指点」。')}
}
function look18(i){
 const q=acts18[room18],o=q.objects[i],a=currentCase18();if(!o)return;
 const added=!a.seen.includes(i);
 if(added){a.seen.push(i);save();note(613,.35)}
 modal('piece18',o[4],thumbnail18(q,i,'detail18')+'<p>'+o[5]+'</p><p class="mint">'+(added?'记入卷宗':'已收录')+'　·　'+q.site+'　'+a.seen.length+' / 6</p><div class="actions">'+btn('room18_'+room18,'回到现场',true)+q.witness.map(([id],n)=>btn('ask18_'+n,'问'+actors18[id])).join('')+'</div>')
}
function ask18(i,msg=''){
 const q=acts18[room18],a=currentCase18(),[id,line,claim,solution,hint,reply]=q.witness[i],done=a.told.includes(i);
 context18=i;
 if(!a.asks.includes(i)){a.asks.push(i);save()}
 const matches=a.seen.map(k=>evidenceBtn18(q,k,'show18',false)).join('');
 modal('depose18',q.site+' · 问话','<div class="testify18">'+portrait18(id)+'<article><b>'+actors18[id]+'</b><p>'+line+'</p><blockquote>'+claim+'</blockquote></article></div>'+(done?'<p class="mint">对照'+q.objects[solution][4]+'，对方改了口。</p><p>'+reply+'</p>':'<p>'+(msg||'挑出一件与这句话矛盾的物证。')+'</p><div class="evidence18">'+matches+'</div>')+'<div class="actions">'+btn('room18_'+room18,'回现场')+(done?(a.told.length===2?btn('match18','合证',true):btn('ask18_'+(1-i),'问另一位',true)):btn('tip18','听同伴分析'))+'</div>')
}
const evidenceBtn18=(q,k,cmd,selected)=>'<button data-do="'+cmd+'_'+k+'" aria-pressed="'+selected+'" class="'+(selected?'chosen18':'')+'">'+thumbnail18(q,k)+'<span>'+q.objects[k][4]+'</span></button>';
function show18(i){
 const a=currentCase18(),n=context18;if(mode!=='depose18'||!a.seen.includes(i)||a.told.includes(n))return;
 const q=acts18[room18];
 if(q.witness[n][3]!==i)return ask18(n,'「'+q.objects[i][4]+'」还不能推翻这句话。'+q.objects[i][5]);
 a.told.push(n);save();chime();ask18(n)
}
function match18(msg=''){
 const a=currentCase18(),q=acts18[room18];
 if(a.told.length!==2)return;
 if(a.proved)return result18();
 const list=a.seen.map(k=>evidenceBtn18(q,k,'link18',selection18.includes(k))).join('');
 const picks=selection18.map(k=>'<span>'+q.objects[k][4]+'　'+q.objects[k][5]+'</span>').join('');
 modal('match18','合证 · '+q.title,'<p class="gold">'+q.question+'</p><div class="evidence18">'+list+'</div><div class="quote18">'+(picks||'任选两件，再点一次可以撤下。')+'</div>'+(msg?'<p class="mint">'+msg+'</p>':'')+'<div class="actions">'+btn('room18_'+room18,'回现场')+btn('tip18','指点')+btn('submit18','合证 · '+selection18.length+'/2',true)+'</div>')
}
function link18(i){
 if(mode!=='match18'||!currentCase18().seen.includes(i))return;
 if(selection18.includes(i))selection18=selection18.filter(v=>v!==i);
 else{if(selection18.length>=2)selection18.shift();selection18.push(i)}
 match18()
}
function submit18(){
 const a=currentCase18(),q=acts18[room18];
 if(mode!=='match18'||a.proved)return;
 if(selection18.length!==2)return match18('还要选满两件物证。');
 if(!q.proof.every(i=>selection18.includes(i)))return match18('这两件之间还缺一道联系。可以重新选，也可以回现场找更多证据。');
 a.proved=true;state.dust+=22;stock().cash+=120;save();chime();result18()
}
function result18(){
 const a=currentCase18(),q=acts18[room18];if(!a.proved)return;
 const next=room18===2?btn(inquiry18().gate?'resolve18':'sluice18','前往水门',true):btn('room18_'+(room18+1),'下一幕',true);
 modal('result18','卷宗 · '+q.title,'<div class="pair18">'+q.proof.map(i=>thumbnail18(q,i)).join('<b>＋</b>')+'</div><p>'+q.conclusion+'</p><div class="actions">'+btn('room18_'+room18,'重查')+btn('files18','案卷')+next+'</div>')
}
function tip18(){
 const q=acts18[room18],a=currentCase18();inquiry18().hints++;save();
 if(mode==='depose18')ask18(context18,'月棠轻声说，「'+q.witness[context18][4]+'」'+(a.seen.includes(q.witness[context18][3])?'物证已在手中。':'这件物证还没找到。'));
 else if(mode==='match18')match18(q.proof.every(i=>a.seen.includes(i))?['匣子能留下痕迹，纸上能写下托付。','轿子里缺少活人的位置，珠子却像指节。','水推什么转动？又是谁留下的图纸？'][room18]:'合证所需的物证尚未找齐，回现场打开光点看看。')
}
function memories18(){
 const d=inquiry18(),rows=acts18.map((q,i)=>'<button data-do="room18_'+i+'" '+(i&&!d.cases[i-1].proved?'disabled':'')+'><strong>'+q.site+'</strong><small>'+d.cases[i].seen.length+' / 6</small><span>'+(d.cases[i].proved?q.conclusion:'尚未合证')+'</span></button>').join('');
 modal('memories18','雨夜卷宗','<div class="recall18">'+rows+'</div><p class="mint">寻获 '+countClues18()+' 件物证，已听取 '+d.cases.reduce((v,a)=>v+a.asks.length,0)+' 份证词。</p><div class="actions">'+btn('files18','回到案卷')+d.ends.map(i=>btn('final18_'+i,tales18[i][0],true)).join('')+'</div>')
}

const namesGate18=['青溪','金轮','朱门'];
function sluice18(msg=''){
 if(nextCase18()!==-1)return;
 if(inquiry18().gate)return resolve18();
 const doors=namesGate18.map((n,i)=>'<button data-do="bell18_'+i+'" style="left:'+([30,50.2,70.5][i])+'%" class="'+(bells18.includes(i)?'open18':'')+'"><span>'+n+'</span></button>').join('');
 modal('sluice18','水门夜破','<div class="gates18">'+doors+'</div><p>'+(msg||'依照桥图上留下的口诀，按顺序开启三道水门。')+'</p><div class="actions">'+btn('files18','返回')+btn('trace18','再看桥图')+btn('reset18','重置水门')+'</div>')
}
function bell18(i){
 if(mode!=='sluice18'||bells18.includes(i)||!namesGate18[i])return;
 if(bells18.length!==i){bells18=[];note(133,.38);return sluice18('水流倒涌，三门已合。重新对照桥图试试。')}
 bells18.push(i);note([392,493,659][i],.85);
 if(i<2)return sluice18(bells18.map(j=>namesGate18[j]).join('　→　')+'　·　闸已开');
 inquiry18().gate=true;save();chime();resolve18()
}
const tales18=[
 ['为他唱完','桥上灯灭了，幕布后的光却亮起来。红绡换上金凤纹的戏衣，把那只缺了手的影偶揽进掌中。','“爹，今夜我来替你唱最后一折。”','河下传来三声鼓。第一声，人群让开桥心。第二声，叶停舟领着孩子往岸上走。第三声，红绡收了丝线。台上的白狐第一次走出了那座桥。','此后每年的灯会，临水客栈都要空出一间房，摆好一杯白水和一杯茶。'],
 ['让灯火留在人间','红绡合起戏本，捧着它走到桥头。她请梁伯把父亲的图纸挂上了灯架，自己往旁边一站，教每个过路人认三扇水门。','“他教我拉那根线的时候总说，早晚要让你自己来。”','直到天亮，桥头的灯都没有熄。阿碧是头一个学会的，后来成了头一个在雨夜独自开闸的人。','影戏班的箱子里从此多了一套纸偶，掌柜、丫头、更夫、匠人、书生和一个戴白狐面具的女子。']
];
function resolve18(){
 const d=inquiry18();if(!d.gate)return;
 const extra=countClues18()===18?'你把玉坠、蓝粉和小孩系的绳结放在一起。叶停舟忽然低下头。“他用半件戏衣把我拉出来，又下水去找第二个人。等我醒来，他只剩这枚坠子。”':'水门旁只剩一截湿透的红绳。叶停舟举起灯，看了很久。';
 modal('resolve18','一盏灯的去处','<div class="testify18">'+portrait18(3)+'<article><b>红绡</b><p>爹留下的戏本里有这一页。你看，水门一开，桥上的人都活下来了。纸上的白狐却少了一只手。</p></article></div><p>'+extra+'</p><p>她把最后一根金线递给你。桥上的人还没有散。</p><div class="actions">'+btn('showEnd18_0','陪她唱完这出戏',true)+btn('showEnd18_1','把水图交给镇民')+'</div>')
}
function ending18(i,commit){
 const d=inquiry18();
 if(!d.gate||!tales18[i])return;
 let first=false;
 if(!d.ends.includes(i)){
  if(!commit||mode!=='resolve18')return;
  first=true;d.ends.push(i);state.dust+=45;stock().cash+=240;save();chime()
 }
 const story=tales18[i];
 modal('end18',story[0],'<div class="epilogue18" style="--art:var(--'+(i?'street18':'stage18')+')"></div><p>'+story.slice(1).join('</p><p>')+'</p>'+(first?'<small class="mint">卷宗已添一页　·　星砂 +45　铜钱 +240</small>':'')+'<div class="actions">'+btn('files18','返回案卷')+btn('memories18','卷宗')+btn('resolve18','重温抉择',true)+'</div>')
}
function back18(){
 if(!atCase18())return false;
 if(mode==='files18')return false;
 if(['depose18','match18','piece18'].includes(mode))inspectRoom18();else files18();
 return true
}
function key18(e,c){
 if(c==='KeyX'&&mode==='field'&&!e.repeat&&!guide15){files18();return true}
 if(!atCase18())return false;
 if(c==='Escape'&&!e.repeat)return back18();
 if(mode==='seek18'&&!e.repeat&&/^Digit[1-6]$/.test(c)){look18(+c.at(-1)-1);return true}
 return false
}
function action18(key){
 const [k,n]=key.split('_'),i=Number(n);
 switch(k){
  case 'files18':files18();break;
  case 'room18':inspectRoom18(i);break;
  case 'hint18':light18=!light18;$('desk18').classList.toggle('lit18',light18);document.querySelector('[data-do=hint18]').textContent=light18?'隐藏光点':'同伴指点';break;
  case 'look18':look18(i);break;
  case 'ask18':ask18(i);break;
  case 'tip18':tip18();break;
  case 'show18':show18(i);break;
  case 'match18':selection18=[];match18();break;
  case 'link18':link18(i);break;
  case 'submit18':submit18();break;
  case 'result18':result18();break;
  case 'sluice18':bells18=[];sluice18();break;
  case 'bell18':bell18(i);break;
  case 'trace18':sluice18(acts18[2].objects[5][5]);break;
  case 'reset18':bells18=[];sluice18();break;
  case 'resolve18':resolve18();break;
  case 'showEnd18':ending18(i,true);break;
  case 'final18':ending18(i,false);break;
  case 'memories18':memories18();break;
  case 'lab18':
   if(inLab&&mode==='lab'){for(const q of inquiry18().cases){q.seen=[0,1,2,3,4,5];q.told=q.asks=[0,1];q.proved=true}save();files18()}break;
  default:return false
 }
 return true
}
