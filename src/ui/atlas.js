'use strict';
// 进度从各系统的正式记录即时读取。长卷只记住玩家偏好的落点、置顶与称号。
const regions23=[
 ['云桥镇',19,43,'故人来信','主线、探案、春宴与同游'],
 ['演武台',20,16,'四人同道','试练心诀，切换招式与队伍'],
 ['星阙',51,13,'摘星有路','登塔远征、归潮与结局'],
 ['寒渊',85,17,'踏冰寻蛟','挑战守湖蛟龙，触发五灵连锁'],
 ['竹泉',83,45,'林间寻影','灵兽留影和迷宫探索'],
 ['六屿',85,80,'逐浪而行','海上来信与岛屿委托'],
 ['莲池',51,79,'听鱼饮水','垂钓、观鱼与赏乐'],
 ['小筑',15,78,'有人等你','灵宠、家园与装备']
];
const journey23=()=>state.album23;
const cards23=[
 [0,'问道长生','N',7,'序章与七章正传。点击主线追踪即可回到正在进行的一幕。',()=>[tale().phase+book9().step,42],()=>gotoStory15()],
 [0,'雨夜灯谜','X',15,'客栈中消失的唱本牵出三段往事。找齐现场物证，把矛盾的地方指出来。',()=>[countClues18(),18],()=>files18()],
 [0,'一盏人间','8',17,'查收七张春宴请帖。主线每一次重要抉择，都有故人记在心里。',()=>[joined20(),7],()=>home20()],
 [0,'四时同游','E',11,'陪每一位同伴出游。四段往事、八个机关和随选择改变的专属招式。',()=>[solved14(),4],()=>pavilion14()],
 [1,'十二心诀','6',19,'四人各有三式绝学。先在演武台施展心诀并获胜领悟，学了即可在战斗中使用。',()=>[learned22().open.length,12],()=>study22()],
 [1,'修行问道','U',6,'角色各有境界、经脉与流派。研习招式，把喜欢的搭配存成预设。',()=>[state.training.reduce((n,a)=>n+a.known.length,0),64],()=>growAction('grow9')],
 [1,'三人出战','T',3,'三人同时出战。选中候补可更换队员，在队伍中查看招式与合击谱。',()=>[resonance().uses.length,7],()=>teamPanel()],
 [2,'九重星阙','9',16,'每种难度各有九层，途中可离开。长卷记录三种难度各自到达的最高层之和。',()=>[spire19().record.reduce((a,b)=>a+b,0),27],()=>spireHome19()],
 [2,'七燕归潮','K',10,'两座秘境共十场试炼。通关后重入前尘，七封信里还藏着另一场团圆。',()=>[arc13().marks.filter(Boolean).length,10],()=>hall13()],
 [2,'四盏灯','K',10,'初周目先看完一段结局。重返前尘会留下不同的抉择与灯火。',()=>[arc13().ends.length,4],()=>archive13()],
 [3,'寒渊问战','R',8,'先以演练熟悉四幕变化。合击、破盾与追击时机，比一味抢攻更重要。',()=>[Math.min(resonance().victories,1),1],()=>frostHall10()],
 [3,'灵息连锁','R',8,'战斗中先施加状态，再用另一种仙术接力。到寒渊演练中练一手。',()=>[resonance().chain.length,6],()=>frostStart10(true)],
 [4,'山野灵迹','7',18,'七张地图，各有两处灵兽出没。循迹抵达后，点按灵兽移焦或开启自动跟焦。',()=>[known21(),14],()=>album21()],
 [4,'四境寻印','J',4,'从听竹涧出发，解开各层机关。取得上一境的印，才能进入下一处秘境。',()=>[[3,4,5,6].filter(hasSeal).length,4],()=>realmMenu()],
 [5,'潮生六屿','V',13,'出海前先看航海任务，航图上点港名便可乘风前往。每个港口都有人在等你。',()=>[seaData16().phase,story16.length],()=>sea16()],
 [6,'鱼跃星河','Z',14,'前往不同水域找齐十六种鱼。守住鱼线张力，喜欢的鱼可放入观鱼池。',()=>[known17(),16],()=>fishStart17('field')],
 [6,'栖云曲集','I',0,'听听二十八首原作旋律，单独调整乐曲、音效和环境声。',()=>null,()=>soundMenu12()],
 [7,'栖云小筑','F',9,'遇见六位小伙伴。喂食、同行历练，回家布置小筑，和故人一起喝茶。',()=>[estate().pets.filter(p=>p.caught).length,6],()=>cottage11()],
 [7,'行囊与装备','B',2,'收集并试穿装备，强化、镶嵌或比较套装。这里显示收集过的装备总数。',()=>[stock().collection.length,gear.length],()=>bag()],
 [0,'灯影拾年','5',22,'云桥纸影戏。对齐纸影，点亮十二幕，选择八段后记。',()=>[seen25(),12],()=>foyer25()]
];
// 与 cards23 同序的进度门。长卷保留全图作旅程预告，只拦「前往」。
const cardGates23=[null,'case','feast','seasons','manuals','grow','team','spire','tides','tides','frost','frost','album','realm','sail','fish',null,'house',null,'theatre'];
const titles23=[
 ['初过云桥','完成序章',()=>tale().phase>=7],
 ['知音','同游四段往事',()=>solved14()===4],
 ['雨巷提灯人','推开旧水门',()=>inquiry18().gate],
 ['无涯客','完成六屿航程',()=>seaData16().phase>=story16.length],
 ['观澜','钓齐十六种鱼',()=>known17()===16],
 ['摘星','登顶任一难度',()=>spire19().record.includes(9)],
 ['满堂春','春宴开席',()=>doors20().served],
 ['山林故友','十四张照片达到传神',()=>gold21()===14],
 ['桃李满庭','领悟十二式心诀',()=>learned22().open.length===12],
 ['一念千年','点亮四盏结局灯',()=>arc13().ends.length===4],
 ['掌灯人','听完八段戏后记',()=>tails25()===8]
];
const totals23=i=>cards23[i][5](),finished23=i=>{const v=totals23(i);return !!v&&v[0]>=v[1]};
const chips23=['主线进度','物证','请帖','同游','心诀','流派研习','合击记录','难度合计','试炼','结局','破蛟','连锁','留影','灵印','航程','鱼种','乐曲','灵宠','装备','灯幕'];
function init23(s){
 const a=s.album23||{},index=(n,m,base)=>Number.isInteger(n)&&n>=0&&n<m?n:base;
 s.album23={region:index(a.region,8,0),pin:index(a.pin,cards23.length,-1),title:index(a.title,titles23.length,-1),visited:surveyed(a.visited,8)}
}
const worn23=()=>titles23[journey23().title]?.[2]()?titles23[journey23().title][0]:'';
let selected23=0;
function progress23(i){
 const v=totals23(i);return v?chips23[i]+' '+v.join(' / '):titles12.length+' 首曲目'
}
const regionOpen23=j=>cards23.some((q,i)=>q[0]===j&&(!cardGates23[i]||gateOpen(cardGates23[i])));
// 旅程顺序：云桥镇启程，经竹泉、演武台、寒渊、星阙、六屿，归于莲池与小筑。
const route23=[0,4,1,3,2,5,6,7];
function world23(r=journey23().region,active=-1){
 const a=journey23();if(!regions23[r])r=0;
 a.region=r;if(!a.visited.includes(r))a.visited.push(r);
 const [label,x,y,heading,sub]=regions23[r],items=cards23.map((q,i)=>q[0]===r?i:-1).filter(i=>i>=0);
 selected23=items.includes(active)?active:items.includes(a.pin)?a.pin:items.find(i=>!finished23(i))??items[0];
 save();
 const route='<svg class="route23" viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true"><polyline points="'+route23.map(j=>regions23[j][1]+','+regions23[j][2]).join(' ')+'"/></svg>';
 const pins=regions23.map(([n,x,y],j)=>'<button class="poi23 '+(j===r?'active23':'')+(regionOpen23(j)?'':' locked23')+'" data-do="region23_'+j+'" style="left:'+x+'%;top:'+y+'%" aria-label="'+n+(regionOpen23(j)?'':'（随主线开启）')+'"><i>'+(j===r?'◆':a.visited.includes(j)?'✦':'◇')+'</i>'+n+(j===0&&book9().step<35?'<small>主线</small>':'')+'</button>').join('');
 const tabs=items.map(i=>'<button data-do="card23_'+i+'" class="'+(selected23===i?'sel23':'')+'"><span>'+(a.pin===i?'★ ':'')+cards23[i][1]+'</span><small>'+(cardGates23[i]&&!gateOpen(cardGates23[i])?'随主线开启':(finished23(i)?'✓ ':'')+progress23(i))+'</small></button>').join('');
 const q=cards23[selected23],v=q[5](),gate=cardGates23[selected23],locked=gate&&!gateOpen(gate);
 const copy=selected23===0?followLabel15():selected23===7&&climb19()?'续登 · 第 '+(climb19().floor+1)+' 重':q[1];
 const details='<div class="detail23"><small>'+heading+'　·　'+label+'</small><h3>'+copy+'</h3>'+(v&&!locked?'<div class="track23"><i style="width:'+Math.min(100,100*v[0]/v[1])+'%"></i></div>':'')+'<p>'+q[4]+(locked?'（'+gateTable[gate].hint+'）':'')+'</p><div class="actions">'+btn('pin23_'+selected23,selected23===a.pin?'取消置顶':'☆ 置顶')+(selected23===16?'':btn('show23_'+selected23,'图解'))+btn('go23_'+selected23,locked?'尚未开启':'前往 '+q[2],true)+'</div></div>';
 const head='<div class="lead14"><span>'+people[state.hero]+'　·　'+(worn23()||'云桥旅人')+'</span><span>第 '+arc13().cycle+' 周目　·　长卷 '+a.visited.length+' / 8</span></div>';
 modal('atlas23','山河长卷',head+'<div class="atlas23body"><div class="land23">'+route+pins+'</div><section class="aside23"><div class="subtabs23">'+tabs+'</div>'+details+'</section></div><div class="actions">'+btn('trophy23','江湖称号')+btn('list23','全部进度')+btn('suggest23','帮我推荐')+btn('close','返回旅途')+'</div>')
}
function list23(){
 const rows=cards23.map((q,i)=>'<button data-do="card23_'+i+'"><kbd>'+q[2]+'</kbd><span>'+q[1]+'<small>'+(cardGates23[i]&&!gateOpen(cardGates23[i])?'随主线开启':progress23(i))+'</small></span><b>'+(journey23().pin===i?'★':finished23(i)?'✓':'›')+'</b></button>').join('');
 modal('list23','行旅足迹','<div class="all23">'+rows+'</div><div class="actions">'+btn('atlas23','回到长卷')+btn('close','离开')+'</div>')
}
function trophy23(){
 const a=journey23(),cards=titles23.map(([name,desc,ok],i)=>'<button data-do="title23_'+i+'" '+(ok()?'':'disabled')+' class="'+(i===a.title&&ok()?'sel23':'')+'"><b>'+name+'</b><small>'+desc+'</small><span>'+(ok()?i===a.title?'已佩戴':'佩戴':'未获得')+'</span></button>').join('');
 modal('trophy23','江湖称号','<div class="titleCard23"><span>'+people[state.hero]+'</span><b>'+ (worn23()||'云桥旅人')+'</b></div><div class="titles23">'+cards+'</div><div class="actions">'+btn('title23_-1','卸下')+btn('atlas23','长卷',true)+'</div>')
}
function quick23(){
 const a=journey23(),i=a?.pin,c=cards23[i];
 const node=$('main15');if(!node)return;
 node.querySelector('strong').textContent=c?'置顶':'主线';
 $('quick15').textContent=c?c[1]+' · '+(i===0?followLabel15():progress23(i)):followLabel15();
 node.title=c?'点击进入'+c[1]+'，按 0 更改置顶':'主线行记 · N'
}
function go23(i){
 if(!cards23[i])return;
 if(cardGates23[i]&&!gateOpen(cardGates23[i]))return gateFlash(cardGates23[i]);
 closePanel();cards23[i][6]()
}
function action23(key){
 const [k,n]=key.split('_'),i=+n;if(!k.endsWith('23'))return false;
 const a=journey23();
 if(k==='atlas23')world23();
 else if(k==='region23')world23(i);
 else if(k==='list23')list23();
 else if(k==='trophy23')trophy23();
 else if(k==='title23'&&(i===-1||titles23[i]?.[2]())){a.title=i;save();chime();trophy23()}
 else if(k==='card23'&&cards23[i])world23(cards23[i][0],i);
 else if(k==='pin23'&&cards23[i]){
  a.pin=a.pin===i?-1:i;quick23();world23(cards23[i][0],i);flash(a.pin===i?'已置顶到探索界面':'已恢复主线入口')
 }
 else if(k==='go23')go23(i);
 else if(k==='show23'&&cards23[i]){const g=cardGates23[i];if(g&&!gateOpen(g))gateFlash(g);else manual(cards23[i][3])}
 else if(k==='suggest23'){
  const choices=[0,4,3,1,7,12,14,15,2,19,13,17,8,9,5,10,11,18,6].filter(i=>!finished23(i)&&i!==selected23);
  const q=choices.find(i=>!totals23(i)[0])??choices[0]??0;world23(cards23[q][0],q)
 }else return false;
 return true
}
function key23(e,c){
 if(e.repeat||guide15)return false;
 if(c==='Digit0'&&['atlas23','field','drawer15'].includes(mode)){if(mode==='atlas23')closePanel();else world23();return true}
 if(mode==='atlas23'&&['ArrowLeft','ArrowRight'].includes(c)){e.preventDefault();world23((journey23().region+(c==='ArrowLeft'?7:1))%8);return true}
 if(c==='Escape'&&['trophy23','list23'].includes(mode)){world23();return true}
 return false
}
