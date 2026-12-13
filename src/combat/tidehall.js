'use strict';
function hall13(){
 const a=arc13(),p=clear13();
 const panels=stages13.map((t,j)=>{
  const marks=a.marks.slice(j*5,j*5+5),ct=marks.filter(Boolean).length;
  return '<button data-do="floor13_'+(j*5+Math.min(4,ct))+'" class="scene13 art13_'+j+'"><small>秘境 '+(j?'贰':'壹')+'　/　'+ct+' 关已破</small><b>'+t+'</b><span>'+marks.map(n=>'<i class="'+(n?'done13':'')+'">'+(n||'◇')+'</i>').join('')+'</span></button>'
 }).join('');
 modal('tides13','归潮录','<div class="kicker13"><span>第 '+a.cycle+' 周目　·　'+(a.cycle===1?'初渡':wards13[a.pact])+'</span><span>试炼星数　'+total13()+' / 30</span></div><div class="scenes13">'+panels+'</div><div class="twins13"><button data-do="birds13"><b>七封归燕</b><small>'+(a.cycle===1?'二周目开启':'已拆 '+a.birds.length+' / 7')+'</small></button><button data-do="archive13"><b>往事灯谱</b><small>结局 '+a.ends.length+' / 4　·　前尘卷</small></button></div><p class="sub">'+(p?'此程已达「'+endings9[book9().ending][0]+'」。可以继续游历，或封存这一程。':a.cycle===1?'两处秘境随时可战。通关七章后，可带着同伴重游云桥。':hidden13()?'七燕回巢，十境皆明。钟响前有新的路可选。':'每到新的一章，记得来拆一封旧信。')+'</p><div class="actions">'+btn('prizes13','星等奖励')+(p&&hidden13()?btn('rewind13','重返钟前'):'')+(p?btn('new13','开启下一周目',true):btn('book9','寻访主线',true))+btn('close','返回')+'</div>')
}
function floor13(i){
 const q=trials13[i],d=arc13(),j=Math.floor(i/5),n=i%5;
 const tabs=trials13.slice(5*j,5*j+5).map(([title],k)=>{
  const f=k+j*5;
  return '<button class="'+(f===i?'selected13':'')+'" data-do="floor13_'+f+'"><b>'+title+'</b><small>'+(free13(f)?stars13(d.marks[f]):'未开启')+'</small></button>'
 }).join('');
 modal('tides13',stages13[j],'<div class="scene13 banner13 art13_'+j+'"><small>第'+numerals13[n]+'关　/　'+q[3]+' 敌　Lv. '+Math.max(state.lv,q[4])+'</small><b>'+q[0]+'</b><span>'+(d.marks[i]?q[6]:'')+'</span></div><div class="floorTabs13">'+tabs+'</div><div class="brief13"><strong>战局</strong><span>'+q[1]+'</span><strong>摘星</strong><span>击败全部敌人　·　无人倒下　·　我方 '+q[5]+' 动内胜利</span></div><p class="sub">'+(d.best[i]?'最佳 '+d.best[i]+' 动。':'')+(free13(i)?'全队满状态入场，离开后恢复战前精、神与凝露丹。':'需先通过上一关。')+'</p><div class="actions">'+btn('hub13','返回')+btn('floor13_'+(j?0:5),stages13[1-j])+(d.marks[i]?btn('hard13_'+i,d.expert[i]?'残灯 · '+d.expert[i]+' 动':'残灯挑战'):'')+(free13(i)?btn('test13_'+i,d.marks[i]?'再次挑战':'入境',true):'')+'</div>')
}
function prizes13(){
 const t=total13();
 modal('archive13','试炼 · 星等奖励','<div class="starRow13">★ '+t+' / 30</div><p>残灯已破 '+arc13().expert.filter(Boolean).length+'/10。每关首次通过获得铜钱 80，每多获一颗星额外得到星砂 35。创下最佳成绩后记录保留，可随时重试。条件分别计星。</p>'+[15,30].map((n,i)=>'<div class="box9"><b class="gold">'+n+' 星　'+gear[suits[16+i].ids[i?0:2]][0]+'</b><p>'+(t>=n?'已发放':'再得 '+(n-t)+' 星')+'　·　已有同名装备时不会重复入袋</p></div>').join('')+'<div class="actions">'+btn('hub13','返回归潮录',true)+'</div>')
}
function tidesAction13(key){
 const [k,id,index]=key.split('_'),i=Number(id);
 switch(k){
  case 'hub13':hall13();break;
  case 'floor13':floor13(i);break;
  case 'hard13':hard13(i);break;
  case 'hardGo13':enterTest13(i,true);break;
  case 'test13':enterTest13(i);break;
  case 'archive13':archive13();break;
  case 'prizes13':prizes13();break;
  case 'final13':if(arc13().ends.includes(i))modal('archive13',endings9[i][0],'<div class="end9"><p>'+endings9[i][1]+'</p></div>'+btn('archive13','往事灯谱'));break;
  case 'new13':new13();break;
  case 'pact13':decide13(i);break;
  case 'begin13':if(mode==='pact13')nextCycle13(i);break;
  case 'askPast13':modal('swap13','交换前尘卷','<p>当前旅程会收进前尘卷，卷中的旅程将成为当前自动进度。可以再次交换。</p>'+btn('archive13','取消',true)+btn('restore13','确认交换'));break;
  case 'restore13':if(mode==='swap13')return13();break;
  case 'birds13':birds13();break;
  case 'bird13':puzzle13(i);break;
  case 'turn13':puzzle13(i,+index);break;
  case 'hint13':puzzle13(i,-1);break;
  case 'rewind13':if(clear13()&&hidden13())modal('rewind13','重返第三声钟前','<p>重新选择最后的回答。保留往事灯谱，当前旅程会改写结局。需要保留时请先存入手动卷。</p>'+btn('hub13','取消',true)+btn('replay13','重返钟前'));break;
  case 'replay13':if(mode==='rewind13'&&clear13()&&hidden13()){book9().step--;arc13().rewatch=true;delete book9().decisions[book9().step];save();trace9()}break;
  case 'trialLab13':
   if(inLab&&mode==='lab'){arc13().marks.fill(1);save();hall13()}break;
  case 'pastLab13':
   if(inLab&&mode==='lab'){
    tale().phase=7;tale().recover=false;book9().step=scenes9.length;book9().ending=0;
    if(!arc13().ends.includes(0))arc13().ends.push(0);save();new13()
   }break;
  default:return false
 }
 return true
}
$('loop13').onclick=hall13;
$('listen13').onclick=()=>action12('listen12');

