'use strict';
// 《替我点一盏灯》在支线里独立推进，点击完成整段才提交下一步。
const story16=[
 [0,'一条没拴住的船',[
  [4,'清早，一艘红帆船自己靠了岸。绳尾打着两个活结，船舱里却只有一双湿漉漉的布鞋。'],
  [5,'别解那两个结。一个系着出海的人，一个系着在岸上等他的人。'],
  [0,'这船上……有人敲板。'],
  [4,'咚。咚。回声很轻，像是隔着一层冰。掀开舱板，下面蜷着个抱灯的小姑娘。'],
  [6,'你们能送我去桃书坞吗？我娘在那里给人写信。可是今天，连她也想不起我的名字了。']]],
 [1,'没有收信人的信',[
  [4,'一院的花笺在风里拍着手。案前的妇人双鬓斑白，正给一张空白的纸封口。'],
  [7,'收信人？我记不得了。只记得她小时候，一吃酸梅就皱鼻子。'],
  [6,'娘，我现在吃梅子已经不皱鼻子了。'],
  [1,'她看不见你。听澜，你看这封信，墨水还没干，字就不见了。'],
  [3,'拿来，海盐擦过的地方，总会留下白印。']]],
 [1,'字里藏灯',0],
 [1,'一瓣春天',[
  [7,'桃花开时，有人在这张桌子下给我绑了一截红线。说是以后不管走多远，一拽，我就知道她回来了。'],
  [6,'我想把红线拿走。等找回名字，再亲手交给她。可她要是睡醒了，摸不到线怎么办？']
 ],['把红线留在桌下','让她带上红线','你把线绕回老地方。妇人伸出手，轻轻攥住了另一头。','她把红线绕上小拇指，两圈，刚刚好。']],
 [2,'塔里没有影子',[
  [8,'哪来的小船？这里的灯灭了三年了，连虾兵都搬进了塔肚子。'],
  [2,'石上有三道新刻痕。昨夜有人来过？'],
  [8,'那是我自己刻的。夜夜想着，万一还有人看见灯，愿意回家呢？'],
  [4,'塔底一响，铁门往外鼓了一寸。两只赤甲将抬着灯罩，正往海里挪。']]],
 [2,'横行借火','fight0'],
 [2,'第一盏 · 归人',[
  [4,'蟹将撂下灯罩，慌慌张张把三只小蟹往背上揽。灯罩原来是它们的家。'],
  [3,'亏我还夸自己眼明手快。来，给你们找口更宽敞的陶瓮。'],
  [8,'灯借给你。要照出一个人的名字，三盏灯缺一不可。剩下两盏，一盏随水走，一盏在灰里。'],
  [6,'老爷爷，你刻的三道里面，有没有一道留给我的？'],
  [8,'有。你出发那晚，船头就绑着这一盏。']]],
 [3,'逆行的河',[
  [9,'把水车停一停吧！它这几日往天上送的水，一滴也没回来。'],
  [2,'水里夹着碎纸。这里有一笔桃书坞的字。'],
  [1,'别去拦那条鱼。它每回挣扎，尾巴就要被线割伤一处。让我来。']]],
 [3,'水轮倒转',1],
 [3,'千丝入海','fight1'],
 [3,'第二盏 · 旧游',[
  [4,'绸鱼吐出一盏琉璃灯，灯芯里睡着一尾小小的鱼。'],
  [6,'我以前放过一尾这样的鱼。它陪着我的船，一直游到天黑。'],
  [9,'它是跟着你学会逆水的。这些年它一直来这里，想把三年前的水送回去。'],
  [1,'它还在等你跟它说一句话。']
 ],['告诉它可以歇歇了','约它一起去远海','绸鱼在掌心打了个旋，潜回水底，那条河终于有了倒影。','一线银光钻入船尾。船慢下来时，它也会停一停。']],
 [4,'灰里的船票',[
  [4,'山火熄灭后的第七夜，祠堂里还有人煮茶。火钳夹着一张烧焦的船票。'],
  [10,'三年前，海眼吃掉了一艘渡船。最后一班，船上十七个人。只有十六个人回到港里。'],
  [6,'那天是我掌的舵。我记得，我把大家都带回去了。'],
  [0,'这张票的背面……写着第十七个人的名字。']]],
 [4,'余烬照字',2],
 [4,'第三盏 · 无名',[
  [10,'“十七，船工之女，阿汐。”字迹到这里，空了一行。'],
  [6,'阿汐。我叫阿汐。'],
  [4,'她念了两遍，灯火一盏接着一盏，朱红、月白、青碧。火光穿过她的手，照亮了脚下的砖。'],
  [2,'还有一行小字。谁替渡船撑过最后一程，谁就要留下来，直到下一人接过船篙。']]],
 [5,'门下有鲸',[
  [4,'海面上浮起十六张倒映的脸。每个人都年轻了三岁，只有阿汐与那晚一模一样。'],
  [11,'归还名字，交出灯。你等何人代她执篙？'],
  [0,'先把船靠岸。'],
  [11,'千百年来，没有人能把船停在此地。'],
  [3,'你看清楚。我们可不止一个人。']]],
 [5,'鲸背三更','fight2'],
 [5,'十七个名字',[
  [11,'灯亮之时，鲸群在这条海沟渡过冬天。若无人守灯，幼鲸再也见不到春潮。'],
  [2,'让一人守一辈子，和让十七个人每人守一晚，灯火有什么不同？'],
  [6,'你们愿意替我跑一趟吗？这回换我写信。']
 ],['十七户人家轮守','让船队把灯带在海上','你在信末添上自己的名字，给每一户留出按手印的位置。','你把灯芯分成十七缕，每一缕都够燃至下一个港湾。']],
 [1,'写错的第一个字',[
  [4,'桃书坞的门开了一道缝。妇人执笔的手抖得厉害，把“汐”写成了“夕”。'],
  [7,'年纪大啦，老是把你名字里的水忘了。'],
  [6,'娘。'],
  [7,'回来就好。你给我坐下，吃一颗梅子。'],
  [4,'阿汐咬下半颗酸梅。屋里的人都盯着她。她忍了又忍，终于还是皱起了鼻子。']]],
 [0,'一根绳的两头',[
  [5,'这回要打几个结？'],
  [0,'一个就够了。另一个……'],
  [4,'船离开栈桥的时候，岸上有人扯了一下绳子。你这才看清，红线的另一头系着整座小镇。']]]
].map(([place,name,part,choice])=>({place,name,part,choice}));
const current16=()=>story16[seaData16().phase];
const guest16=['旁白','老艄公','阿汐','写信人','灯官','木轮匠','守祠人','守渊鲸'];
const seaVoices16=['堂屋的窗纸换了一张，阳光照在红线上。','阿汐小指上的线绷紧了，海那头有人扯了扯。','归航时，一尾小鱼在船底穿梭，领着鱼群向北去。','绸鱼一路跃出海面，像有人在夜里缝上一条银线。','此后，镇上每过十七夜，就有一户人家提灯出门。','从那天起，每一艘出港的船都留着一盏照向海底的灯。'];
let page16=null;
function beat16(replay=null){
 const s=seaData16(),n=replay??s.phase,q=story16[n];
 if(!q||replay==null&&(mode!=='port16'||island16!==q.place||dock16()?.i!==q.place))return;
 if(typeof q.part==='number')return wheel16(q.part);
 if(typeof q.part==='string')return raid16(+q.part.at(-1));
 const lines=q.part.map(row=>row.slice());
 if(n===4)lines.unshift([4,seaVoices16[s.decisions[0]]]);
 if(n===11)lines.unshift([4,seaVoices16[2+s.decisions[1]]]);
 if(n===18)lines.unshift([4,seaVoices16[4+s.decisions[2]]]);
 page16={n,k:0,lines,replay:replay!=null,choice:q.choice};
 speak16()
}
function speak16(){
 const a=page16,q=story16[a.n],last=a.k===a.lines.length-1,[h,text]=a.lines[a.k];
 const who=h<4?people[h]:guest16[h-4],pic=h<4?'<img src="'+faces[h]+'">':h===11?fig16(5):h===4?'<i>◇</i>':'<i class="seaFace16" style="background-position:'+(h-5)%3*50+'% '+(h>7?100:0)+'%"></i>';
 const choose=a.choice&&last&&!a.reply;
 const nav=choose?a.choice.slice(0,2).map((v,i)=>btn('answer16_'+i,v,i===0)).join(''):btn('next16',last?'听罢':'继续　›',true);
 modal('talk16',q.name,scene16(q.place)+'<div class="speech16">'+pic+'<div><small>'+who+'　／　'+(a.k+1)+' · '+a.lines.length+'</small><p>'+text+'</p></div></div><div class="actions">'+(a.k&&!a.reply?btn('prev16','上句'):'')+(!last?btn('skip16','读到末句'):'')+nav+'</div>')
}
function answer16(i){
 const a=page16;if(mode!=='talk16'||!a?.choice||a.reply||a.k!==a.lines.length-1||![0,1].includes(i))return;
 a.reply=true;a.pick=i;a.k++;a.lines.push([4,a.choice[2+i]]);speak16()
}
function next16(skip=false){
 const a=page16;if(mode!=='talk16')return;
 if(a.k<a.lines.length-1){a.k=skip?a.lines.length-1:a.k+1;return speak16()}
 if(a.choice&&!a.reply)return;
 if(a.replay)return routeBook16();
 const s=seaData16();if(a.n!==s.phase)return;
 if(a.choice)s.decisions[[3,10,16].indexOf(a.n)]=a.pick;
 progress16()
}
function progress16(){
 const s=seaData16(),q=current16();if(!q||island16!==q.place)return;
 s.phase++;s.coins+=14;s.best=[7,11,14].filter(n=>s.phase>=n).length;
 if(!current16()){s.coins+=180;state.dust+=90}
 save();chime();if(!current16())return ending16();
 port16(island16);flash('航海志已记 · 银贝 +14',1450)
}
function ending16(){
 const d=seaData16().decisions;
 modal('ending16',d[2]?'万船星火':'十七夜灯',scene16(d[2]?5:0)+'<p>'+d.map((v,i)=>seaVoices16[2*i+v]).join('')+'</p><p class="mint">替我点一盏灯 · 全篇终　／　初次完成另获 180 银贝与 90 星砂</p>'+btn('sea16','再度扬帆')+btn('voyage16','回望航程',true))
}
function routeBook16(){
 const s=seaData16(),q=current16(),rows=story16.map((v,i)=>i>s.phase?'':typeof v.part==='object'&&i<s.phase?btn('read16_'+i,'✓　'+v.name):'<span>'+(s.phase===i?'◇　':'✓　')+v.name+'</span>').join('');
 modal('voyage16','航海志 · 替我点一盏灯','<div class="lead14"><span>行程 '+s.phase+' / '+story16.length+'</span><span>心灯 '+s.best+' / 3　·　船邮 '+s.marks.length+' / 6</span></div><p>'+(q?'去'+bays16[q.place].name+'，继续「'+q.name+'」。':'阿汐已归家，你可继续在六屿间自由行船。')+'点海面行船，点岛名靠岸。按住 Shift 加速，星光处有漂流瓶。点击读过的故事可重温，重温不更改选择。</p><div class="actions">'+btn('chart16','六屿海图')+btn('sea16','操船')+(q?btn('follow16','引航 · '+bays16[q.place].name,true):btn('ending16','看后记',true))+'</div><div class="list16">'+rows+'</div>')
}

// 三轮机关，按下对应格会翻面一组相邻格。起始阵列由合法步生成，提示搜索最短解。
const grid16=[
 [0,1,2,4,5,8],[0,2,3,4,6,7,8],[0,1,3,5,7,8]
];
let lock16=null;
function tapMask16(h,i){
 let bits=0;
 for(let k=0;k<9;k++){
  const x=Math.abs(i%3-k%3),y=Math.abs(Math.floor(i/3)-Math.floor(k/3));
  if(i===k||(h===0?x+y===1:h===1?x*y===1:!x||!y))bits|=1<<k
 }
 return bits
}
function solution16(h,a){
 let best=null;
 for(let m=0;m<512;m++){
  let b=a,ls=[];
  for(let j=0;j<9;j++)if((m>>j)&1){b^=tapMask16(h,j);ls.push(j)}
  if(!b&&(!best||ls.length<best.length))best=ls
 }
 return best||[]
}
function wheel16(h){
 lock16={h,mask:grid16[h].reduce((a,i)=>a^tapMask16(h,i),0),moves:[],hint:-1};
 showLock16()
}
function showLock16(){
 const r=lock16,h=r.h;
 const board=Array.from({length:9},(_,i)=>'<button class="'+((r.mask>>i)&1?'':'bright16 ')+(r.hint===i?'hint16':'')+'" data-do="turn16_'+i+'" aria-label="第'+(i+1)+'格" aria-pressed="'+!((r.mask>>i)&1)+'">'+['花','水','火'][h]+'</button>').join('');
 modal('turn16',current16().name,'<div class="lock16"><div class="board16 form'+h+'">'+board+'</div><div><strong>点亮全部九格</strong><p>按一格会同时切换本格和'+['上下左右的邻格。','四角斜对的邻格。','整行、整列的格子。'][h]+'</p><small>已走 '+r.moves.length+' 步　·　金色为亮</small><div class="actions">'+btn('undo16','撤销')+btn('show16','指点一步',true)+'</div></div></div>')
}
function turn16(i){
 const r=lock16;if(mode!=='turn16'||!r||!Number.isInteger(i)||i<0||i>=9)return;
 r.moves.push(i);r.mask^=tapMask16(r.h,i);r.hint=-1;note(330*Math.pow(2,i/12),.24);
 if(!r.mask){lock16=null;progress16();return}
 showLock16()
}
const finds16=[
 ['旧渔网','我捞起的第一网是水草，第二网是一只鞋。到了第三网，我捞起了你。'],
 ['旧账','灯油三壶，胭脂二钱。掌柜的说，敢赊账，就得平安回来还。'],
 ['阿九的愿望','等我当了灯官，要让所有半夜靠岸的人都喝上热汤。'],
 ['花笺','姑娘写信不肯留名字，偏在每一页压上一朵只有我家院里才开的桃花。'],
 ['绳结图','画的是一大一小两只手。小手在教大手打一个更牢固的结。'],
 ['没寄出的诗','我在灯下缝船帆，缝到天亮，针脚弯成一串雁。'],
 ['一张空票','十六个人都付了船钱。掌舵的小姑娘说，她是来帮忙的。'],
 ['木轮小样','齿轮往回转三圈，水能倒着流。再多转三圈，爹是不是就回来了？'],
 ['红枫','在岛上看，它是火。出了海再回头看，它是一棵树。'],
 ['回音','长音是问路，短音是回答。两声很轻的，意思是别怕。'],
 ['破掉的陶碗','碗底写着「家乡」。装得下半捧土，装得下六座岛。'],
 ['无字谱','瓶内只有一点海水。把瓶口贴到耳边，十七个声音同时哼起一支旧歌。']
];
function pick16(i){
 const s=seaData16();if(!bottles16[i]||s.found.includes(i)||dist(bottles16[i],s.p)>70)return;
 s.found.push(i);s.coins+=26;state.dust+=s.found.length===12?64:4;save();chime();readFind16(i,true)
}
function readFind16(i,first=false){
 const s=seaData16();if(!s.found.includes(i))return;
 modal('trunk16','拾遗 · '+finds16[i][0],'<div class="letter16"><p>'+finds16[i][1]+'</p><small>海上来信　'+(i+1)+' ／ 12</small></div>'+(first?'<p class="mint">打捞得 26 银贝、'+(s.found.length===12?'64 星砂　·　十二封已集齐':'4 星砂')+'</p>':'')+btn('collect16','拾遗册')+btn('sea16','回到海上',true))
}
function collect16(){
 const s=seaData16();
 modal('collect16','海上拾遗','<div class="lead14"><span>已集齐 '+s.found.length+' / 12</span><span>船邮 '+s.marks.length+' / 6</span></div><p>海面金星处藏着信笺，点星星可驶近打捞。海图上也有标记。</p><div class="list16">'+finds16.map(([n],i)=>s.found.includes(i)?btn('find16_'+i,n):'<span>未拾 · '+(i+1)+'</span>').join('')+'</div><div class="actions">'+btn('sea16','继续航行')+btn('chart16','看海图')+(s.found.length<12?btn('locate16','追踪最近一封',true):'')+'</div>')
}
function action16(key){
 const [k,n]=key.split('_'),i=Number(n),s=seaData16();
 switch(k){
  case 'jump16':
   if(inLab&&mode==='lab'){
    s.phase=clamp(Number($('wvoy16').value)||0,0,18);s.best=[7,11,14].filter(n=>s.phase>=n).length;
    const id=current16().place;s.p={...bays16[id].p};port16(id)
   }break;
  case 'shipLab16':if(inLab&&mode==='lab'){s.coins=2000;s.level=s.ship=2;save();shipyard16()}break;
  case 'sea16':sea16();break;
  case 'exit16':back16();break;
  case 'follow16':follow16();break;
  case 'port16':port16(island16);break;
  case 'aim16':if(mode!=='sea16')sea16();navigate16(bays16[i].p,i);break;
  case 'zoom16':ship16.zoom=ship16.zoom===1?1.48:1;$('zoom16').textContent=ship16.zoom===1?'望远':'复原';break;
  case 'fast16':ship16.fast=!ship16.fast;break;
  case 'chart16':chart16();break;
  case 'act16':anchor16();break;
  case 'voyage16':routeBook16();break;
  case 'order16':mailMenu16();break;
  case 'send16':send16();break;
  case 'beat16':beat16();break;
  case 'read16':if(i<s.phase&&Array.isArray(story16[i]?.part))beat16(i);break;
  case 'next16':next16();break;
  case 'skip16':next16(true);break;
  case 'prev16':page16.k=Math.max(0,page16.k-1);speak16();break;
  case 'answer16':answer16(i);break;
  case 'market16':market16();break;
  case 'buy16':trade16(true,i);break;
  case 'sell16':trade16(false,i);break;
  case 'dockyard16':shipyard16();break;
  case 'equip16':chooseHull16(i);break;
  case 'turn16':turn16(i);break;
  case 'show16':lock16.hint=solution16(lock16.h,lock16.mask)[0];showLock16();break;
  case 'undo16':if(lock16.moves.length){lock16.hint=-1;lock16.mask^=tapMask16(lock16.h,lock16.moves.pop());showLock16()}break;
  case 'ending16':if(!current16())ending16();break;
  case 'collect16':collect16();break;
  case 'find16':readFind16(i);break;
  case 'locate16':{const p=bottles16.filter(q=>!s.found.includes(q.i)).sort((a,b)=>dist(a,s.p)-dist(b,s.p))[0];sea16();if(p)navigate16(p,p.i+10);break}
  default:return false
 }
 return true
}

