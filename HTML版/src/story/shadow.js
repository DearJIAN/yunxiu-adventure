'use strict';
// 灯影拾年 · 纸影戏。每折三幕，幕间与每步对位都会记录。
const scripts25=[
 ['燕衔书','沈婆婆','我替人写了一辈子家信。轮到自己，只会写一个「安」。',[
 '燕子落在纸窗上，翅尖戳破一个小洞。婆婆说，小时候她也在这个洞里看过戏。',
 '洞后藏着一封信。信上没写地名，只画了两尾鱼和一只歪歪斜斜的小船。',
 '沈婆婆把信摊在灯下。水痕慢慢洇出一行字。「娘，明年春天，替我去看河。」'],
 '这封信如今该交给谁？',[
 ['交还婆婆','她把纸船叠好，摆在枕边。第二天一早，你看见她拎着两双鞋，沿小路去河滩了。'],
 ['托燕子带去河边','燕子用信纸补了檐下的小窝。春汛的时候，婆婆来听雏燕叫。她说，这趟我算是到了。']]],
 ['水上灯','石九','看准了。每一只船头都得比船尾高一分，才顶得住回头浪。',[
 '小石九把攒了半月的铜钱换成一盏鱼灯。他要跟哥哥比一比，谁的灯先出桥洞。',
 '桥洞里挤了七八盏，缠成一团。哥哥卷起裤脚跳下河，石九在岸上急得直跺脚。',
 '哥哥捞起一只湿狐狸。鱼灯早漂远了，它嘴里还死死咬着那根牵灯的绳子。'],
 '要在戏台上留住哪盏灯？',[
 ['照一照桥下','石九终于看清楚了，桥下的水才没过哥哥的脚背。「这小子，叫我白担心了三十年。」'],
 ['跟着鱼灯走','最后一束光漂到下游，照亮了一张接灯的小脸。散场时，人群里有人举起一副旧灯骨。']]],
 ['春风裁','林月棠','我娘剪纸从来不用样稿。她说只要剪去纸上多余的风。',[
 '月棠从旧药箱里找出一只风筝，左翼缝着药方。右边空着，只剩一排细密的针眼。',
 '一群小燕子掠过屋脊。月棠把纸举高，针眼漏下的光，在墙上缀成一枝刚开的梅。',
 '她循着亮点，认出了母亲的笔迹。「三钱薄荷，两片姜。给不肯喝药的小姑娘，加一勺糖。」'],
 '把空白的右翼补成什么？',[
 ['补一枝梅','风筝飞起来，墙上的梅花也跟着开。月棠拿出银针，一点一点把今年的花期绣了进去。'],
 ['写下新的药方','她在末尾多添了一句。「要是大夫也怕苦，记得分她半勺。」屋里一下子笑开了。']]],
 ['空戏台','顾伯','台下少一位客人，戏就得多唱一遍。总有一天，他会寻着声来。',[
 '灯都熄了，顾伯还坐在板凳上。怀里抱着一只木匣，摇起来，沙沙地响。',
 '匣子里是几十年攒下的碎纸。燕尾、船桨、鱼鳍、狐狸耳朵，拼起来恰好又是一台戏。',
 '帘后传来鼓声。原来这些年，每场散后都有一群孩子，蹲在那里等着捡剩下的故事。'],
 '最后一声鼓，该由谁来敲？',[
 ['让孩子们来','七八只手一齐落下，鼓槌滚到顾伯脚下。那把空了很多年的椅子，今天坐了三个人。'],
 ['请顾伯收场','老人的手停在半空。你替他托住鼓槌。咚。那只木匣里，还有一声小小的回响。']]]
];
const shapes25=[
 ['春燕','M-68 -46 Q-19 -43 10 -13 Q22 -35 39 -21 L58 -25 L40 -14 Q37 5 19 11 Q13 50 -34 58 Q-20 32 -24 16 L-67 31 L-43 5 L-69 0 L-24 -7 Q-42 -17 -68 -46Z','M-44 -33 Q-13 -24 -5 -10 M-15 41 Q-2 28 3 11 M29 -16l2 0'],
 ['渡船','M-75 19 L-41 28 L-37 16 L-17 16 L-17 -56 L-10 -56 L-10 -47 L24 -38 L-10 -30 L-10 16 L55 16 L64 1 L76 0 Q65 35 36 47 H-41 Q-61 41 -75 19Z M-24 -45 L-24 9 L-62 9 Q-43 -23 -24 -45Z M-3 -23 Q25 -21 46 10 H-3Z','M-49 33L38 33L51 26 M-34 -15L-34 1 M7 -12L25 4'],
 ['锦鲤','M-68 -45 Q-37 -31 -31 -10 Q-12 -30 5 -29 L-2 -49 Q33 -45 32 -26 Q58 -19 72 -4 L60 2 L71 6 Q42 36 12 26 L-18 45 L-11 20 L-30 8 Q-38 24 -61 34 L-50 0Z','M44 -9l3 0 M30 -18Q13 3 31 16 M-11 -4q8 9 14 0 q8 9 14 0 M-42 -10L-55 -27 M-41 5L-49 15'],
 ['小狐','M-28 31 Q-77 34 -64 -38 Q-57 -14 -38 -9 Q-21 -3 -22 14 L-15 -1 L1 -13 L-2 -49 L22 -35 L47 -53 L43 -22 L66 -11 L34 2 L26 25 L39 45 L24 45 L7 27 L-10 47 L-34 47Z','M-52 -7Q-52 10 -36 17 M-6 5L6 15L19 5 M28 -21L35 -18'],
 ['纸鸢','M-63 -13 L-2 -61 L60 -22 L8 23 Q11 38 28 31 L27 22 L43 28 L52 16 L61 39 L44 36 L32 50 L31 38 Q12 47 1 28Z','M-50 -14L46 -21 M-2 -51L4 14 M-36 -22L-11 -41 M12 -35L32 -25'],
 ['梅枝','M-64 47 L-35 3 L-45 -24 L-31 -8 L-4 -32 L-22 -7 L10 -11 L43 -40 L32 -15 L68 -20 L34 -7 L5 24 L13 0 L-26 10 L-45 50Z M-44 -25 C-76 -21 -70 -46 -53 -42 C-54 -62 -31 -61 -34 -40 C-10 -46 -20 -21 -44 -25Z M34 22 C8 7 41 -2 40 12 C48 -10 70 12 52 20 C75 40 45 43 43 31 C30 50 8 31 34 22Z','M-47 -38l5 1 M39 21l6 2 M-49 38L-32 12']
];
const scenes25=[[0,5,4],[2,1,2],[1,0,5],[3,2,1],[1,2,3],[2,3,0],[5,4,2],[0,5,4],[4,0,5],[1,3,4],[0,1,2],[5,4,3]];
const shadow25=()=>state.theatre,seen25=()=>shadow25().plays.reduce((n,p)=>n+p.scene,0);
const tails25=()=>shadow25().plays.reduce((n,p)=>n+(p.ends&1)+(p.ends>>1),0);
function init25(s){
 const h=s.theatre||{},small=(v,m,d=0)=>Number.isInteger(v)&&v>=0&&v<=m?v:d;
 s.theatre={plays:scripts25.map((q,i)=>{
  let a=h.plays?.[i]||{},scene=small(a.scene,3),bits=scene===3?small(a.ends,3):0;
  return {scene,ends:bits,poses:Array.from({length:3},(_,j)=>small(a.poses?.[j],7,-1)),hints:small(a.hints,9)}
 })}
}
let drama25=0,pick25=0,frame25=0,echo25=false,poses25=[];
const colors25=[['#ffedb2','#e49056','#722e35'],['#e6f1cb','#76bab2','#234658'],['#fff1c8','#efafaf','#754058'],['#fbda85','#bd735c','#462643']];
const target25=(n,j)=>((n*3+j*2+(n>>1))%4)+(n>0&&((n+j)%3===0)?4:0);
const seed25=(n,j)=>n===0?[1,3,2][j]:(target25(n,j)+[1,5,3][(n+j)%3])%8;
function figure25(i,pose,fill,trim){
 const [,d,line]=shapes25[i];
 return '<g transform="rotate('+pose%4*90+') scale('+(pose>=4?-1:1)+' 1)"><path d="'+d+'" fill="'+fill+'" stroke="'+trim+'" stroke-width="2"/><path d="'+line+'" fill="none" stroke="'+trim+'" stroke-width="4" stroke-linecap="round"/></g>'
}
function stage25(n,positions,done=false){
 const [paper,edge,ink]=colors25[Math.floor(n/3)],shapes=scenes25[n];
 let out='<svg class="screen25" viewBox="0 0 840 304" xmlns="http://www.w3.org/2000/svg" aria-hidden="true"><defs><radialGradient id="lamp25"><stop stop-color="'+paper+'"/><stop offset="1" stop-color="'+edge+'"/></radialGradient></defs><rect width="840" height="304" fill="url(#lamp25)"/><circle cx="420" cy="140" r="114" fill="'+paper+'" opacity=".55"/>';
 for(let j=0;j<3;j++){
  let line='M0 304 ',y=225+j*28;
  for(let x=0;x<=840;x+=12)line+='L'+x+' '+(y+17*Math.sin(x*.017+n+j)+12*Math.sin(x*.046+j)+7*Math.cos(x*.063))+' ';
  out+='<path d="'+line+' L840 304Z" fill="'+ink+'" opacity="'+[.13,.23,.5][j]+'"/>'
 }
 for(let j=0;j<2;j++)out+='<g fill="'+ink+'" transform="translate('+(j?840:0)+' 0)scale('+(j?-1:1)+' 1)"><path d="M0 0H308Q160 40 39 46Q57 110 25 167L47 304H0Z"/><path d="M61 25v49m-11 5q11 -18 22 0v22q-11 15 -22 0zM60 106v29" stroke="'+ink+'" stroke-width="3"/></g>';
 for(let j=0;j<28;j++)out+='<circle class="glint25" cx="'+(38+j*149%773)+'" cy="'+(33+j*53%229)+'" r="'+(1+j%3)+'" fill="'+paper+'" style="animation-delay:-'+j*.34+'s"/>';
 shapes.forEach((shape,j)=>{
  const pose=positions[j],target=target25(n,j),right=pose===target,x=188+j*232;
  out+='<g transform="translate('+x+' '+(j===1?132:157)+')">';
  if(!done)out+='<circle r="93" fill="'+paper+'" fill-opacity=".35" stroke="'+ink+'" stroke-width="'+(j===pick25?4:1)+'" '+(j===pick25?'':'stroke-dasharray="6 5"')+'/>'+
    '<g opacity=".48">'+figure25(shape,target,ink,ink)+'</g>';
  out+='<g class="'+(done?'dance25':'')+'" style="animation-delay:-'+j*1.12+'s" opacity="'+(right?1:.74)+'">'+figure25(shape,pose,right?ink:'#bb3929',paper)+'</g>';
  if(!done)out+='<text x="0" y="119" font-size="23" font-weight="bold" text-anchor="middle" fill="'+ink+'">'+(right?'✓ ':'')+(j+1)+' · '+shapes25[shape][0]+'</text>';
  out+='</g>'
 });
 return out+'<rect x="9" y="9" width="822" height="286" fill="none" stroke="'+paper+'" stroke-width="2"/></svg>'
}

function foyer25(){
 const posters=scripts25.map(([title,who,s],i)=>{
  const p=shadow25().plays[i],n=i*3;
  return '<button data-do="play25_'+i+'"><svg viewBox="-85 -70 170 140" aria-hidden="true">'+figure25([0,2,4,3][i],0,colors25[i][0],colors25[i][2])+'</svg><span><small>第 '+('一二三四'[i])+' 折　·　'+who+'</small><b>'+title+'</b><em>'+s+'</em><small>灯幕 '+p.scene+'/3　后记 '+((p.ends&1)+(p.ends>>1))+'/2　›</small></span></button>'
 }).join('');
 modal('foyer25','灯影拾年','<div class="lead14"><span>云桥镇　／　梨园小戏</span><span>点灯 '+seen25()+' / 12　后记 '+tails25()+' / 8</span></div><div class="posters25">'+posters+'</div><div class="actions">'+btn('guide25','如何摆影')+(tails25()===8?btn('curtain25','散场后',true):'')+btn('close','返回旅途')+'</div>')
}
function open25(i,replay=false){
 drama25=i;const p=shadow25().plays[i];echo25=replay;
 if(!replay&&p.scene===3)return fork25();
 begin25(replay?0:p.scene)
}
function begin25(j){
 frame25=drama25*3+j;
 const p=shadow25().plays[drama25];
 poses25=[0,1,2].map(k=>echo25||p.poses[k]<0?seed25(frame25,k):p.poses[k]);
 pick25=Math.max(0,poses25.findIndex((v,k)=>v!==target25(frame25,k)));paint25()
}
function synced25(){return poses25.every((v,i)=>v===target25(frame25,i))}
function paint25(){
 const [title,who,,lines]=scripts25[drama25],done=synced25(),line=lines[frame25%3],p=shadow25().plays[drama25];
 const knobs=poses25.map((v,j)=>'<button aria-pressed="'+(pick25===j)+'" data-do="select25_'+j+'">'+(v===target25(frame25,j)?'✓ ':'')+(j+1)+' '+shapes25[scenes25[frame25][j]][0]+'</button>').join('');
 const info=done?'灯影已合　·　'+who:'点选纸影，旋转或翻面，让朱红纸影盖住深色底影。';
 modal('show25',title+'　·　第'+('一二三'[frame25%3])+'幕','<div class="curtain25">'+stage25(frame25,poses25,done)+(!done?[0,1,2].map(j=>'<button aria-label="选择第'+(j+1)+'枚纸影" style="left:'+(8+j*28)+'%" data-do="select25_'+j+'"></button>').join(''):'')+'</div>'+
 '<p class="caption25" aria-live="polite">'+(done?'<b>'+who+'</b>　'+line:info)+'</p>'+
 (done?'<div class="actions">'+btn('foyer25','暂歇')+btn('next25',frame25%3===2?'走到幕前　›':'点亮下一幕　›',true)+'</div>':
 '<div class="row25">'+knobs+'</div><div class="row25">'+btn('left25','↶ 左转')+btn('right25','右转 ↷')+btn('flip25','翻面 F')+btn('hint25','帮摆一枚')+'</div><div class="actions">'+btn('foyer25','返回戏台')+btn('reset25','重摆本幕')+'</div><small class="hint25">1 / 2 / 3 选影　·　← → 旋转　·　F 翻面　·　摆好按回车</small>'))
}
function motion25(key){
 if(synced25())return;
 const i=pick25,v=poses25[i];
 if(key==='reset25'){poses25=[0,1,2].map(j=>seed25(frame25,j));pick25=0}
 else if(key==='flip25')poses25[i]=v^4;
 else if(key==='hint25'){
  if(v===target25(frame25,i))pick25=poses25.findIndex((a,j)=>a!==target25(frame25,j));
  poses25[pick25]=target25(frame25,pick25);
  if(!echo25){const p=shadow25().plays[drama25];p.hints=Math.min(9,p.hints+1)}
 }else poses25[i]=(v&4)+((v+(key==='left25'?3:1))%4);
 if(!echo25){shadow25().plays[drama25].poses=poses25.slice();save()}
 let matched=poses25[pick25]===target25(frame25,pick25);
 if(matched&&!synced25())pick25=poses25.findIndex((a,j)=>a!==target25(frame25,j));
 const tone=matched?659:392;wave12(tone,tone,.22,.038);
 if(synced25()){wave12(784,784,.42,.04,.12);wave12(988,988,.56,.03,.25)}
 paint25()
}
function next25(){
 if(!synced25()||mode!=='show25')return;
 const j=frame25%3,p=shadow25().plays[drama25];
 if(!echo25&&p.scene===j){p.scene++;p.poses=[-1,-1,-1];state.dust+=8;save();flash('点灯 · 星砂 +8')}
 if(j===2)fork25();else begin25(j+1)
}
function paper25(i){
 const n=i*3+2;return stage25(n,[0,1,2].map(k=>target25(n,k)),true)
}
function fork25(){
 const p=shadow25().plays[drama25],[title,who,,,prompt,ends]=scripts25[drama25];
 modal('fork25',title+' · 留白',paper25(drama25)+'<p class="caption25"><b>'+who+'</b>　'+prompt+'</p><div class="row25">'+ends.map(([name],i)=>btn('ending25_'+i,(p.ends&(1<<i)?'已读 · ':'')+name,!p.ends)).join('')+'</div><div class="actions">'+btn('replay25','重演本折')+btn('foyer25','回到戏台')+'</div>')
}
function ending25(i){
 let p=shadow25().plays[drama25];
 if(p.scene!==3)return;
 if(!(p.ends&(1<<i))){p.ends|=1<<i;state.dust+=15;save();chime()}
 const [title,s]=scripts25[drama25][5][i];
 modal('last25',title,paper25(drama25)+'<p class="caption25">'+s+'</p><div class="actions">'+btn('fork25','再选一次')+btn('foyer25','回到戏台',true)+(tails25()===8?btn('curtain25','听散场曲',true):'')+'</div>')
}
function curtain25(){
 if(tails25()!==8)return;
 modal('curtainCall25','散场后 · 第五折',paper25(0)+'<p class="caption25">天蒙蒙亮了。拆下灯幕，才看见墙上贴着一行小字。<br>「今日演戏的几个人，请把自己的名字写在背面。」<br>你翻过这张纸，背面密密麻麻，全是云桥镇几代人的名字。最后一行，刚好容得下你。</p><div class="actions">'+btn('wear25','佩戴「掌灯人」',true)+btn('foyer25','回到戏台')+'</div>')
}
function action25(k){
 const [a,v]=k.split('_'),i=+v;
 if(a==='foyer25')foyer25();
 else if(a==='play25')open25(i);
 else if(a==='guide25')manual(22);
 else if(a==='select25'){pick25=i;paint25()}
 else if(['left25','right25','flip25','reset25','hint25'].includes(a))motion25(a);
 else if(a==='next25')next25();
 else if(a==='ending25')ending25(i);
 else if(a==='replay25')open25(drama25,true);
 else if(a==='fork25')fork25();
 else if(a==='curtain25')curtain25();
 else if(a==='wear25'&&tails25()===8){journey23().title=10;save();foyer25();flash('已佩戴 · 掌灯人')}
 else return false;
 return true
}
function key25(e,c){
 if(guide15)return false;
 if(mode==='field'&&c==='Digit5'){if(!e.repeat)foyer25();return true}
 if(['show25','last25','fork25','curtainCall25'].includes(mode)&&c==='Escape'){foyer25();return true}
 if(mode!=='show25')return false;
 const k={Digit1:'select25_0',Digit2:'select25_1',Digit3:'select25_2',ArrowLeft:'left25',ArrowRight:'right25',KeyF:'flip25',Enter:'next25'}[c];
 if(k){e.preventDefault();if(!e.repeat)action25(k);return true}
 return false
}
