'use strict';
// 七封归燕。每章一幅接线图，九片首尾相连。上一轮的抉择决定信件的开头。
const tales13=[
 [7,'伞骨','你背我回家那天，我一直睁着眼。我知道你数到八就急了，所以帮你在心里补上了两个数。','你往林子深处跑的那天，影子留下来陪我。它教我把湿衣服拧干，再把每根竹子都摸一遍。','后来我才知道，数到十，两个方向都能走出竹林。','别怕，我记住了。下一回，换我数给你听。'],
 [1,'名册','上次你把旧名册交给我。我用针线把它补了一夜，天亮才发现书脊里藏着一根绣花针。','上次你把旧名册揣在怀里，它受了潮。我替你一张张晾开，水渍里现出了一道针脚。','针脚从“沈”字出发，绕了半圈，又缝回“沈”字上。','娘的绣活向来整齐。这一针，她的手在抖。'],
 [8,'灯芯','你给我的那段记忆，我还存着。三岁的你坐在门槛上，举着空碗，等一个人回来。','你劝我熄灯那晚，我听见有人隔着风叫我。声音很轻，像一把小勺子敲在碗沿。','我把灯芯卷起来，里面是半张菜单。汤里少盐，葱要切得很细。','我总笑婆婆记性坏。她还记得我小时候爱吃什么。'],
 [9,'旧信','你在街上把那封信念完后，大家都走了。有个穿旧衣裳的女人，站在檐下替你把最后一段念了第二遍。','亲眷们读完信围着火盆说了一夜话。天快亮时，我看见一个女人把手拢在耳边，贴着窗户听。','她问我，信里的孩子长高了没。我往门框上比了一道，她笑着踮了踮脚尖。','下次记得告诉她，不必踮脚。我会弯下腰来。'],
 [3,'灯架','上次你请大伙儿一同守桥，我连夜打了七副灯架。第七副交出去时，有双手在桥下接住了它。','那回你执意一个人去，我就自作主张，拿废木料拼了七副灯架。第二天少了一副。','我年轻时给沈家打过同样的架子。那人嫌我钉得不牢，自己又缠了三圈线。','桥下也有一双这样的手。'],
 [9,'返照','你请她回来时，她答应了一声。河里的水流得太急，你没听到。','你点头让她离开的时候，她回头看了三次。最后一次，她的影子还留在桥面上。','两个世界的潮水涨到一样高，影子就会变成一个人。你肯为她留个位子吗？','客栈门前那张桌子，多坐一个人不碍事。'],
 [2,'家书','灯亮了一整夜。','那年的柳条很长。','你记得那只竹篮吗？你娘身上只剩半尺干布。她把布垫进了篮子里，把名字交给了我。','我一直想问你，婆婆。那天你说，等我回来就告诉我。你叫什么名字？']
];
const finalEcho13=['你留在桥上的第一晚，我端着两碗面，沿着石阶坐到天亮。','你松开桥索那天，我从水里捡起一只只有一只脚的燕子。','镇里家家都点着灯，可我那盏一直没熄。桌上的汤已经热了三遍。','天亮时我收拾碗筷，才发现那张桌子其实还坐得下一个人。'];
const follow13=(a,b)=>({'-3':0,'1':1,'3':2,'-1':3})[b-a];
const paths13=[
 [0,1,2,5,4,3,6,7,8],[6,3,0,1,4,7,8,5,2],[6,7,8,5,4,3,0,1,2],
 [0,3,6,7,4,1,2,5,8],[0,3,6,7,8,5,4,1,2],[6,7,4,3,0,1,2,5,8],[6,3,0,1,2,5,4,7,8]
];
function edges13(i,k,step=arc13().plates[i][k]){
 const path=paths13[i],j=path.indexOf(k);
 return [j?follow13(k,path[j-1]):3,j===8?1:follow13(k,path[j+1])].map(d=>(d+step+(7*k+5*i+1)%4)%4)
}
function trace13(i){
 const route=paths13[i],lit=[];
 let k=route[0],inlet=3;
 while(lit.length<9){
  const pair=edges13(i,k);
  if(!pair.includes(inlet)||lit.includes(k))break;
  lit.push(k);
  const out=pair.find(x=>x!==inlet);
  if(out===1&&k===route[8])return {lit,ok:lit.length===9};
  if(out===1&&k%3===2||out===3&&k%3===0)break;
  k+=[-3,1,3,-1][out];if(k<0||k>8)break;
  inlet=(out+2)%4
 }
 return {lit,ok:false}
}
function threadTile13(i,k,lit){
 const [a,b]=edges13(i,k),points=['50 0','100 50','50 100','0 50'];
 const d='M '+points[a]+(Math.abs(a-b)===2?' L ':' Q 50 50 ')+points[b],on=lit.includes(k),route=paths13[i];
 return '<button class="'+(on?'lit13':'')+'" aria-label="转动第 '+(k+1)+' 片" data-do="turn13_'+i+'_'+k+'"><svg viewBox="0 0 100 100" fill="none" stroke="currentColor" stroke-linecap="round"><path d="'+d+'" stroke-width="12" opacity=".14"/><path d="'+d+'" stroke-width="4"/><path d="M10 17V10H17 M83 90H90V83" opacity=".46"/></svg>'+(k===route[0]?'<i>入</i>':k===route[8]?'<i class="exit13">出</i>':'')+'</button>'
}
function puzzle13(i,k){
 if(!unlock13(i)||!tales13[i])return;
 if(arc13().birds.includes(i))return echo13(i);
 const turns=arc13().plates[i];
 if(k===-1){
  for(const id of paths13[i]){
   const a=edges13(i,id),b=edges13(i,id,(4-(7*id+5*i+1)%4)%4);
   if(a.every(x=>b.includes(x)))continue;
   turns[id]=(4-(7*id+5*i+1)%4)%4;break
  }
 }else if(k!=null)turns[k]=(turns[k]+1)%4;
 const {lit,ok}=trace13(i);
 if(ok){arc13().birds.push(i);state.dust+=45;save();chime();return echo13(i,true)}
 if(k!=null){note(277*2**(lit.length/12),.24);save()}
 modal('thread13','第'+numerals13[i]+'封 · '+tales13[i][1],'<div class="stitch13"><div class="tiles13">'+turns.map((_,j)=>threadTile13(i,j,lit)).join('')+'</div><div><small>归燕传书　'+(i+1)+' / 7</small><h3>'+chapters9[i][0]+'</h3><p>点一下顺时针转九十度。从「入」到「出」连成一条经过全部九片的线。</p><p class="gold">已接 '+lit.length+' / 9 片</p><div class="actions">'+btn('birds13','暂离')+btn('hint13_'+i,'校正一片')+'</div></div></div>')
}
function echo13(i,first=false){
 if(!arc13().birds.includes(i))return;
 const a=tales13[i],n=arc13().past[i],text=i===6?finalEcho13[n]:a[n===1?3:2];
 dialog8(a[0],[[1,text,true],[1,a[4]],[0,a[5],true]],()=>{birds13();if(first)flash('归燕 +1　星砂 +45')})
}
function birds13(){
 const d=arc13();
 modal('birds13','旧雨 · 七封归燕','<p>'+(d.cycle===1?'通关后开启下一周目，重回旧地。上一次你怎样回答，他们都还记得。':'本周目每进入一章，便可拆一封旧信。已经拆过的信可随时重读。')+'</p><div class="birdRow13">'+tales13.map((a,i)=>'<button data-do="bird13_'+i+'" '+(!unlock13(i)?'disabled':'')+' class="'+(d.birds.includes(i)?'read13':'')+'"><small>'+numerals13[i]+'</small><b>'+a[1]+'</b><small>'+(d.birds.includes(i)?'重读':unlock13(i)?'拆信':'待启')+'</small></button>').join('')+'</div><p class="gold">归燕 '+d.birds.length+'/7　·　破境 '+d.marks.filter(Boolean).length+'/10</p><p>二周目起，集齐归燕并通过两境十关，可在第三声钟响前另作一次选择。若已结局，可以从归潮录重返最后一幕。</p><div class="actions">'+btn('hub13','归潮录')+btn('book9','前往故事',true)+'</div>')
}
function pastLine13(q){
 if(arc13().cycle===1||!q.first)return [];
 const n=arc13().past[q.chapter];
 const lines=[
 ['这回轮到我来数。数到十，你得把那孩子的手抓牢。','这回别光顾着追影子。那孩子一直等你回头。'],
 ['名册给你之前，我想先看一眼书脊。','这回名册我替你收，免得它又受潮。'],
 ['你的记忆我留得很好。这次，让我也送你一段。','上一盏灯已经熄了。这一盏，为你点。'],
 ['你上回把这封信念给全镇听。这次，大声些，有人在檐下等。','这一次，把窗打开念吧。外面有人想听。'],
 ['我记得那晚桥上站满了人。','独自上桥的滋味，你已经尝过了。'],
 ['有人正在回来的路上。','有些告别是为了再见。'],
 ['你又回来了。灯上的油，我刚添过。','你又回来了。柳树比去年高了一头。','你又回来了。家家的窗子都还亮着。','你又回来了。面还在锅里。']
 ];
 return [[1,lines[q.chapter][n]||lines[q.chapter][0],false]]
}
function homecoming13(){
 dialog8(2,[[1,'你问我叫什么名字。我叫沈素衣。七百年前，她也叫沈素衣。'],[0,'竹篮漂过来那天，您在桥的这一头，她在另一头。'],[1,'一个我养你长大，一个我替你记住了回去的路。河水落下去，我们俩总有一个要走。',true],[0,'我捡了七只燕子。现在路在这里，谁都不用走。'],[1,'……那今晚吃什么？'],[0,'两碗汤面，一碗不要葱。再给我一副筷子。我坐中间。']],()=>finish9(3))
}

