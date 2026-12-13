'use strict';
// 同游中的四种互动。可退出重试，失败不扣背包材料。读写进度只发生在小局完成时。
function minigame14(h,n){
 const a=season14(h);
 if(a.step!==7&&a.step!==1+2*n)return;
 outing14={h};round14={h,n,tries:0,picks:[],moves:[],bank:0,lock:false,clock:0,view:false,orders:0,guide:false,beat:-1};
 pastime14()
}
const miniButton14=(k,name,active=false,extra='')=>'<button data-do="mini14_'+k+'" class="'+(active?'on14':'')+'" '+extra+'>'+name+'</button>';
function pastime14(message=''){
 const r=round14,{h,n}=r,q=seasons14[h];
 const game=[cook14,herbs14,echoBell14,cross14][h](r);
 modal('pastime14',q.task+' · '+(n?'再试':'初试'),'<div class="lead14"><span>'+q.site+'　·　'+people[h]+'</span><span>'+(n?'贰':'壹')+'　/　贰</span></div>'+game+'<p class="help14" aria-live="polite">'+(message||r.hint)+'</p><div class="actions">'+btn('visit14_'+h,'暂离')+btn('play14_'+n,'重来')+btn('mini14_help',r.guide?'下一步提示':'看提示')+'</div>')
}
function miniWin14(){
 const {h,n,tries,guide}=round14,a=season14(h),q=seasons14[h];
 const progressed=a.step===1+n*2;
 if(progressed){a.step++;stock().cash+=35}
 const stars=guide?1:tries>0?2:3;
 a.best=Math.max(a.best,stars);save();chime();round14=null;
 modal('done14',q.task+' · 事成','<div class="starRow13">'+stars13(stars)+'</div><p>'+[['加了一勺清汤。第一回开张，锅底都见了光。','阿满把两双筷子并在一起，郑重其事地道了一声谢。'],['两只秤盘齐平了。一阵清香从纸背冒出来。','最后一阵香气散开时，竹匾上落满了金色的蝶粉。'],['石阶下的雾松开了一道缝。','远处也传来了一串钟声。这一回，没有多，也没有少。'],['灯交到最后一位客人手中。','水面上浮起一小片红枫，渡口传来一声脆响。']][h][n]+'</p><p class="sub">'+(progressed?'同行经历已更新　·　铜钱 +35':'本次为重玩　·　奖励已领')+'　最高 '+a.best+' 星</p>'+btn('visit14_'+h,'返回'+q.site,true))
}
// 记住客人的三件偏好。两轮菜单不同，每次重做只重做当前碗。
const orders14=[
 [[4,1,2,1,'石九刚下工。碗要鲜，面得耐嚼，葱花得给足。'],[6,0,1,0,'苏禾怕烫，偏爱清汤，面别煮太久，不放葱。']],
 [[2,1,0,1,'婆婆牙口不好，要软面。她喜欢鲜汤，还要一撮葱。'],[7,0,2,0,'阿满要走远路，带一碗清汤硬面，不要葱。'],[1,1,1,0,'月棠带了糖桂花，想搭一碗鲜汤面，软硬适中，免葱。']]
];
const cookLabels14=[['清汤','鲜汤'],['软面','适中','硬面'],['免葱','葱花']];
function cook14(r){
 const list=orders14[r.n],o=list[r.orders];
 r.hint='听客人点单。依次选汤底、口感和配菜，再端面。';
 const items=cookLabels14.map((row,j)=>'<div class="row14"><b>'+['汤底','口感','配菜'][j]+'</b>'+row.map((v,i)=>miniButton14('add_'+j+'_'+i,v,r.picks[j]===i)).join('')+'</div>').join('');
 return '<div class="strip14 bg14_0"><span>'+cast8[o[0]]+'　·　第 '+(r.orders+1)+' / '+list.length+' 碗</span><b>'+o[4]+'</b></div><div class="recipe14"><div><div class="bowl14 soup'+(r.picks[0]??0)+'"><i>'+(r.picks[1]!=null?'∿∿∿':'')+'</i><em>'+(r.picks[2]?'✳  ✳  ✳':'')+'</em></div></div><div>'+items+'</div></div>'+btn('mini14_serve','端面',true)
}
function cookMove14(r,k,i,j){
 const list=orders14[r.n],o=list[r.orders];
 if(k==='help'){
  r.guide=true;const t=o.slice(1,4).findIndex((n,a)=>r.picks[a]!==n);
  return pastime14(t<0?'这碗正合心意，可以端面了。':'试试「'+cookLabels14[t][o[1+t]]+'」。')
 }
 if(k==='add'){r.picks[i]=j;note(364+47*i+19*j,.2);return pastime14()}
 if(k!=='serve')return;
 if(![0,1,2].every(t=>r.picks[t]!=null))return pastime14('还差一味。选齐三行再端。');
 const wrong=o.slice(1,4).findIndex((n,t)=>r.picks[t]!==n);
 if(wrong>=0){r.tries++;return pastime14(['汤底不对，再听一听。','面条软硬不对，再换一次。','客人对葱花有话要说。'][wrong])}
 r.orders++;r.picks=[];if(r.orders===list.length)return miniWin14();
 chime();pastime14('上一碗收了个空碗回来。下一位！')
}
// 香料与斤两均为架空游戏道具。每种只能取一次。
const scents14=[['月屑',1,'#61cab7'],['雪芽',2,'#cee7ef'],['霞珀',3,'#f69c6f'],['石露',4,'#77c6f9'],['眠星',6,'#eab7ff'],['晚桂',7,'#fad374']];
function herbs14(r){
 const goal=r.n?12:7,count=r.n?3:2,amount=r.picks.reduce((n,k)=>n+scents14[k][1],0);
 r.hint='点选香料放上秤，再点一下取下。每种限用一份。';
 return '<div class="strip14 bg14_1"><span>旧木秤　·　香笺</span><b>取 '+count+' 味共 '+goal+' 钱，'+(r.n?'要有晚桂，不用雪芽。':'须有霞珀。')+'</b></div><div class="balance14" style="--tilt:'+clamp((amount-goal)*2,-13,13)+'deg"><i><em>'+goal+' 钱</em><em>'+amount+' 钱</em></i></div><div class="herbs14">'+scents14.map(([n,v,c],i)=>miniButton14('herb_'+i,'<i style="--gem:'+c+'"></i><b>'+n+'</b><small>'+v+' 钱</small>',r.picks.includes(i))).join('')+'</div>'+btn('mini14_weigh','合香',true)
}
function weighMove14(r,k,i){
 const solution=r.n?[0,3,5]:[2,3];
 const valid=pieces=>pieces.length===(r.n?3:2)&&pieces.reduce((n,t)=>n+scents14[t][1],0)===(r.n?12:7)&&(r.n?pieces.includes(5)&&!pieces.includes(1):pieces.includes(2));
 if(k==='herb'){
  if(r.picks.includes(i))r.picks.splice(r.picks.indexOf(i),1);
  else if(r.picks.length>=(r.n?3:2))return pastime14('秤盘已满，先取下一味。');
  else r.picks.push(i);
  note(288+48*i,.19);return pastime14()
 }
 if(k==='help'){
  r.guide=true;
  const missing=solution.find(n=>!r.picks.includes(n)),wrong=r.picks.find(n=>!solution.includes(n));
  return pastime14(valid(r.picks)?'两边一般重，可以合香。':wrong!=null?'取下「'+scents14[wrong][0]+'」。':'再放入「'+scents14[missing][0]+'」。')
 }
 if(k!=='weigh')return;
 if(valid(r.picks))return miniWin14();r.tries++;pastime14('再看香笺。斤两、味数和指定的香料都要相符。')
}


// 五音以声音、钟的摆动和文字共同提示，整段可反复听。
const bells14=['宫','商','角','徵','羽'],songs14=[[0,2,1,3],[4,1,2,0,3,1,4]],hz14=[293.66,329.63,369.99,440,493.88];
function ding14(i){
 const f=hz14[i];note(f,1.3,.079);note(f*2.01,.78,.036);note(f*3.02,.54,.018)
}
function echoBell14(r){
 const song=songs14[r.n];
 r.hint='点击听钟，记住亮起的顺序后依次点钟。静音也可以玩。';
 return '<div class="strip14 bg14_2"><span>雪亭　·　山谷回响</span><b>按顺序回应 '+song.length+' 声。'+(r.guide?song.map(i=>bells14[i]).join(' · '):'可重复听钟。')+'</b></div><div class="bells14">'+bells14.map((v,i)=>miniButton14('ding_'+i,'<i>'+v+'</i><small>'+(i+1)+'</small>',false,'id="bell14_'+i+'"')).join('')+'</div><p class="steps14" id="song14" aria-live="polite">'+song.map((v,i)=>i<r.picks.length?bells14[v]:'◇').join('　')+'</p>'+btn('mini14_listen','听钟',true)
}
function tickBell14(dt){
 const r=round14;
 if(mode!=='pastime14'||!r?.lock||r.h!==2)return;
 r.clock+=dt;const beat=Math.floor(r.clock/.8),song=songs14[r.n];
 if(beat===r.beat)return;
 if(r.beat>=0)$('bell14_'+song[r.beat])?.classList.remove('ring14');
 if(beat>=song.length){r.lock=false;r.beat=-1;return pastime14('轮到你了。点钟或按数字 1–5 回应。')}
 r.beat=beat;
 const i=song[beat];ding14(i);$('bell14_'+i).classList.add('ring14');
 $('song14').textContent='第 '+(beat+1)+' 声　·　'+bells14[i]+'　'+(i+1)
}
function chimeMove14(r,k,i){
 const song=songs14[r.n];
 if(k==='listen'){r.clock=0;r.beat=-1;r.lock=true;r.picks=[];return pastime14('听山谷回声……')}
 if(k==='help'){r.guide=true;r.lock=false;return pastime14('钟谱已显示。可以边看边敲。')}
 if(k!=='ding'||r.lock||!bells14[i])return;
 ding14(i);
 if(i!==song[r.picks.length]){r.tries++;return pastime14('这一声不对。保留前面的节拍，再敲一次。')}
 r.picks.push(i);
 if(r.picks.length===song.length)return miniWin14();
 pastime14('已应 '+r.picks.length+' 声。')
}
// 每回合从持灯一岸带走一至两位。按慢者计时，动态搜索剩余时间内的最短方案。
const riders14=['阿满','昭宁','阿锦','顾伯'],times14=[[1,2,4],[1,2,5,10]],budgets14=[7,17];
function ferries14(n,bank){
 const time=times14[n],side=bank&16?1:0;
 const ids=time.map((_,i)=>i).filter(i=>((bank>>i)&1)===side);
 const out=[];
 for(const i of ids){
  out.push([bank^16^(1<<i),time[i],[i]]);
  for(const j of ids)if(j>i)out.push([bank^16^(1<<i)^(1<<j),time[j],[i,j]])
 }
 return out
}
function solveFerry14(n,bank){
 const finish=16+(1<<times14[n].length)-1,best=new Map(),queue=[[0,bank,[]]];
 while(queue.length){
  queue.sort((a,b)=>a[0]-b[0]);const [t,z,steps]=queue.shift();
  if(best.has(z))continue;best.set(z,t);
  if(z===finish)return {t,steps};
  for(const [to,dt,riders] of ferries14(n,z))if(!best.has(to))queue.push([t+dt,to,[...steps,riders]])
 }
 return null
}
function cross14(r){
 const side=+(r.bank>=16),time=times14[r.n],left=budgets14[r.n]-r.clock;
 r.hint='点有灯一岸的一至两人。船速按较慢者算，返程也要有人带灯。';
 const bank=id=>'<div><b>'+(id?'对岸':'渡口')+(side===id?' · 有灯':'')+'</b>'+time.map((v,i)=>((r.bank>>i)&1)!==id?'':miniButton14('person_'+i,riders14[i]+'　'+v+' 刻',r.picks.includes(i),side===id?'':'disabled')).join('')+'</div>';
 return '<div class="strip14 bg14_3"><span>剩 '+left+' / '+budgets14[r.n]+' 刻</span><b>在天黑前把所有人送到对岸。</b></div><div class="ferry14">'+bank(0)+'<div class="stream14"><i class="'+(side?'right14':'')+'">灯</i><small>'+(side?'‹ 返航':'过河 ›')+'</small></div>'+bank(1)+'</div><div class="actions">'+(r.moves.length?btn('mini14_undo','退一步'):'')+btn('mini14_sail',(side?'返回':'开船')+(r.picks.length?' · '+Math.max(...r.picks.map(i=>time[i]))+' 刻':''),true)+'</div>'
}
function sailMove14(r,k,i){
 const left=budgets14[r.n]-r.clock;
 if(k==='help'){
  r.guide=true;
  const plan=solveFerry14(r.n,r.bank);
  return pastime14(!plan||plan.t>left?'余下时间不足。退一步看看。':'让 '+plan.steps[0].map(i=>riders14[i]).join('和')+' 带灯'+(r.bank>=16?'返回':'过河')+'。')
 }
 if(k==='person'){
  const idx=r.picks.indexOf(i);
  if(idx>=0)r.picks.splice(idx,1);
  else if(r.picks.length<2)r.picks.push(i);
  else return pastime14('小船只坐得下两人。');
  note(237+i*45,.29);return pastime14()
 }
 if(k==='undo'&&r.moves.length){[r.bank,r.clock]=r.moves.pop();r.picks=[];return pastime14()}
 if(k!=='sail')return;
 const choice=ferries14(r.n,r.bank).find(a=>a[2].length===r.picks.length&&a[2].every(x=>r.picks.includes(x)));
 if(!choice)return pastime14('请先选一位或两位带灯的人。');
 if(choice[1]>left){r.tries++;return pastime14('天色已晚。请退一步，重新安排座次。')}
 r.moves.push([r.bank,r.clock]);r.bank=choice[0];r.picks=[];r.clock+=choice[1];
 note(261,.48);note(392,.44,.06,.16);
 if(r.bank===16+(1<<times14[r.n].length)-1)return miniWin14();
 const can=solveFerry14(r.n,r.bank);
 if(!can||r.clock+can.t>budgets14[r.n]){r.tries++;return pastime14('这条路线赶不上了，点「退一步」试试另一种走法。')}
 pastime14()
}
function miniMove14(k,i,j){
 const r=round14;if(mode!=='pastime14'||!r)return;
 [cookMove14,weighMove14,chimeMove14,sailMove14][r.h](r,k,i,j)
}

