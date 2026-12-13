'use strict';
// 切换窗口前先写入进度。战斗失败、读档、解谜中止均从事件触发前重试。
const scenes9=chapters9.flatMap(([name,lead,steps],chapter)=>steps.map(([title,area,who,...data],j)=>{
 let lines=data.filter(x=>typeof x==='string'),[x,y]=data.filter(x=>typeof x==='number');
 const event=data.find(x=>typeof x==='object'),choice=Array.isArray(event)&&typeof event[0]==='string'?event:null;
 let pos;
 if(area>=0){
  const other={0:[[576,253]],1:[[358,279],[1110,235]],2:[[448,731],[1136,254],[1036,543]],6:[[297,452],[160,123],[385,193],[599,84],[720,291]]};
  if(!x)[x,y]=other[area][y];
  const k=[0,1,2].includes(area)?1:2;pos={x:x*k,y:y*k}
 }
 return {title,area,who,lines,chapter,name,lead,first:j===0,final:j===steps.length-1,choice,pos,foe:event?.type?event:null,puzzle:event?.riddle||(Array.isArray(event)&&!choice?event:null)}
}));
const endings9=[
 ['灯下人','第三声钟没有响。镇上的人回头看时，桥头多了一个提灯的年轻人。每到清晨，他会隔着河，向临水客栈要一碗加葱的面。婆婆总会盛两碗。'],
 ['一水归舟','最后一根索落进水里，七百年的雨停了。次年春天，听澜和月棠在旧渡口种下两株柳树。孩子们在树上挂满了纸燕子，每一只都只有一只脚。'],
 ['万家长明','第一盏灯从桥头亮起。阿满、月棠、寒川和昭宁依次举灯，满镇的人都来了。桥索散成一缕缕蓝线，系在每一户的窗前。两岸之间，终于有人走完了这条路。'],
 ['一桌春天','钟声敲过三下。月棠推开客栈的门，门口挂着七只湿漉漉的燕子。两位老妇人为了汤面到底该不该放葱，已经拌了半天嘴。听澜低着头，把两只碗里飘着的葱花都夹到了自己碗里。']
];
const book9=()=>state.chronicle,current9=()=>tale().phase===7?scenes9[book9().step]:null;
function initBook9(s){
 const a=s.chronicle||{};s.chronicle={step:Math.min(lifeNum(a.step),scenes9.length),decisions:{},ending:Math.min(3,lifeNum(a.ending))};
 scenes9.forEach((x,i)=>{if(x.choice&&[0,1,2,3].includes(a.decisions?.[i]))s.chronicle.decisions[i]=a.decisions[i]})
}
function plotMark9(){
 const q=current9();if(!q||q.area!==state.area||street())return;
 return {...confine(q.pos),type:21,id:-91}
}
const secret9=()=>tale().friend&&tale().child&&tale().night&&tale().bond>=5&&Object.values(book9().decisions).filter(x=>x===0).length>=4;
function showBook9(){
 const q=current9(),a=book9();
 if(tale().phase<7)return log8();
 if(!q)return finale9();
 const cards=chapters9.map(([name,lead],i)=>{
  const all=scenes9.filter(v=>v.chapter===i),done=all.filter(v=>scenes9.indexOf(v)<a.step);
  return '<button class="chapter9 '+(q.chapter===i?'sel9':'')+'" style="background-image:linear-gradient(0deg,#021a24 0%,transparent 125%),var(--'+scenes[[3,4,5,6,1,0,2][i]]+')" '+(i>q.chapter?'disabled':'')+' data-do="recap9_'+i+'"><small>'+['壹','贰','叁','肆','伍','陆','终'][i]+'　'+done.length+' / '+all.length+'</small>'+name+'</button>'
 }).join('');
 const locked=q.area>=4&&!unlocked(q.area),hint=locked?'先取得'+sealNames[q.area-4]+'印':q.area<0?places8[-q.area]+' · '+cast8[q.who]:names[q.area]+(q.foe?' · 遭遇战 Lv.'+q.foe.n:q.puzzle?' · 灵印谜题':' · 寻访');
 modal('book9','问道长生 · '+q.name,'<div class="chapters9">'+cards+'</div><p>'+q.lead+'</p><div class="box9"><h3 class="gold">'+q.title+'</h3><p>'+hint+'</p>'+btn('trace9',locked?'寻印':'前往',true)+'</div><div class="actions">'+btn('journal8','任务日志')+btn('history8','对白回顾')+btn('home20','春宴 '+joined20()+'/7')+btn('close','继续游历')+'</div>')
}
function recap9(n){
 const a=book9();
 const rows=scenes9.map((q,i)=>q.chapter!==n||i>=a.step?'':'<div class="line7"><div><b>'+q.title+'</b><small>'+q.lines.at(-1)+(q.choice?'<br>抉择 · '+(q.choice[a.decisions[i]]||(a.decisions[i]===3?'把七只燕子放回河上':'万家同守')):'')+'</small></div></div>').join('');
 modal('log8',chapters9[n][0],'<div class="list7">'+(rows||'<p>此章尚未完成第一幕。</p>')+'</div>'+btn('book9','返回章节',true))
}
function trace9(){
 const q=current9();if(!q)return showBook9();closePanel();
 if(q.area<0){enter8(-q.area);return perform9()}
 if(street())enter8(-1);
 let dest=q.area;
 if(dest>=4&&!unlocked(dest)){
  dest=3;while(dest<q.area&&hasSeal(dest))dest++;
  if(state.area!==dest)enterRealm(dest);
  return track(goalObject())
 }
 if(dest!==state.area){if(dest>=3)enterRealm(dest);else travel(dest)}
 track(plotMark9());flash('寻访 · '+q.title,1150)
}
function perform9(){
 const q=current9();if(!q)return;
 const lines=q.lines.map((s,i)=>[i%2===0?1:0,s,i===0||s.endsWith('？')]);
 let options=q.choice?[...q.choice]:[];
 if(book9().step===scenes9.length-1&&secret9())options.push('解开蓝线，请万家共守');
 const launch=book9().step===scenes9.length-1&&hidden13()?options.push('把七只燕子放回河上')-1:-1;
 dialog8(q.who,[...pastLine13(q),...lines],i=>{
  if(i===launch)return homecoming13();
  // 雪魄、守桥者两战中，谢寒川、陆昭宁先以客将助战，章后正式入队。
  if(q.foe)return beginFight({...q.foe,chapter9:true,mirror:false,guest:book9().step===13?2:book9().step===18?3:undefined});
  if(q.puzzle){pattern9=[];return puzzle9()}
  finish9(i)
 },options)
}
let pattern9=[];
function puzzle9(){
 const q=current9(),r=q.puzzle;
 modal('puzzle9',q.title,'<p>'+q.lines.join(' ')+'</p><div class="actions">'+disciplines.map((v,i)=>btn('seal9_'+i,v)).join('')+'</div><h3>'+r.map((_,j)=>pattern9[j]!=null?elText(pattern9[j]):'◇').join('　')+'</h3>'+btn('clear9','重置')+btn('close','稍后再试'))
}
function finish9(i=0){
 const b=book9(),q=current9();if(!q)return;
 if(q.choice){b.decisions[b.step]=i;if(!i)tale().bond++}
 b.step++;if(!arc13().rewatch){gain9(q.final?90:35);state.herb+=q.final?3:1}delete arc13().rewatch;
 if(b.step===scenes9.length){b.ending=i;if(!arc13().ends.includes(i))arc13().ends.push(i);save();return finale9()}
 const next=current9(),joined=b.step===15?'谢寒川加入队伍。':b.step===20?'陆昭宁加入队伍，可在队伍中编队。':'';
 syncParty();
 const showReward=()=>{reward8(q.final?q.name+' · 章结':q.title,'下一幕　'+next.name+' · '+next.title+'　　修为 +'+(q.final?90:35),q.final?200:45,q.final?70:15);if(q.choice)$('panel').insertAdjacentHTML('beforeend',btn('place20_'+q.chapter,'拜访'+cast8[tales20[q.chapter].who]+' · 春宴请帖'))};
 if(b.step===15)joinCard(2,showReward);else if(b.step===20)joinCard(3,showReward);else showReward()
}
function finale9(){
 const [title,body]=endings9[book9().ending];chime();
 modal('book9','终章 · '+title,'<div class="end9"><p>'+body+'</p></div><p class="gold">沈听澜与月棠的旅程 · '+scenes9.length+' 幕　好感 '+tale().bond+'</p><div class="actions">'+btn('history8','回顾')+btn('home20','赴春宴')+btn('journal8','支线')+btn('hub13','归潮录 · 二周目')+btn('close','继续游历',true)+'</div>')
}
function chronicleAction(k){
 if(k==='book9')showBook9();
 else if(k==='trace9')trace9();
 else if(k.startsWith('recap9_'))recap9(+k.at(-1));
 else if(mode==='puzzle9'&&k==='clear9'){pattern9=[];puzzle9()}
 else if(mode==='puzzle9'&&k.startsWith('seal9_')){
  const sequence=current9().puzzle,i=+k.at(-1);
  if(sequence[pattern9.length]!==i){pattern9=[];puzzle9();flash('顺序有误，留意碑文中的暗示');return true}
  pattern9.push(i);note(350+i*74);if(pattern9.length===sequence.length)finish9();else puzzle9()
 }else if(k==='jump9'&&inLab&&mode==='lab'){
  const n=val75('scene9');tale().phase=7;tale().recover=false;book9().step=n;book9().decisions={};
  for(let j=3;j<current9().area;j++)if(!hasSeal(j))state.done[j].push(4);
  save();showBook9()
 }else return false;
 return true
}
