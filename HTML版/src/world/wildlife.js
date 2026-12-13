'use strict';
// 两处栖息地对应每张地图。用公开路网的采样点选位置，避开机关、任务和采集物。
const species21=[
 ['团枫狸',0,0,'总把最红的一片叶子扎在尾巴尖，过冬前再把它埋起来。','尾巴一翘，正好露出它藏的那片红。'],
 ['衔翠鹤',1,2,'它们把渡口捡到的发带系在老桃树上。清早来树下，总能找到丢失的小东西。','金羽展开时，翠带在风里打了个结。'],
 ['秋实狸',0,1,'摘一粒果，往附近的树洞塞两粒。丹枫渡三成的果树都是它们种的。','果子落地了，小家伙还在半空。'],
 ['归帆鹤',1,0,'头班船靠岸前，它会绕过渡口三回。老船工只听翅膀声就能认出它。','晨雾里掠过一双比船帆还白的翅膀。'],
 ['钩月鸮',2,3,'一只角盛月光，一只角盛星光。到了白天，两边都得捂在翅膀底下睡觉。','它歪过头，像在听湖心落下一颗星。'],
 ['踏波鹿',4,2,'蹄子落下去，水波反倒从岸边漾向湖心。','湖边第一盏灯亮在它的双角间。'],
 ['竹心团子',3,1,'嚼竹叶一定从最嫩的一头开始，吃到一半才想起来给邻居留几片。','竹叶在嘴里打了个转，它也跟着点了点头。'],
 ['青荫狸',0,0,'竹笋刚冒头时，它就开始给竹子搬家。身旁那排小苗，是去年留下的。','它从一片雨后的竹叶上纵身跳开。'],
 ['碎晶鹿',4,3,'洞里起风时，鹿角会像风铃一样轻响。听声就知道哪一条岔路能走出去。','碎晶落下，映亮了它背上的斑点。'],
 ['回声鸮',2,1,'它从不和回声争辩。错一声，便耐心等石壁说完，自己再叫一遍。','你和石壁都安静了，它才转过头来。'],
 ['暖灯狐',5,2,'夜行的商队远远看见雪地上一团金光，便知道避风的山坳快到了。','它扬起尾巴，身后落下一小片暖光。'],
 ['雪岭鹤',1,0,'雪山的鹤爱捡鲜艳的布条，山民用它们认路，也用来约定春天见面的日子。','它背着早晨的第一缕阳光飞过去了。'],
 ['壁上团子',3,1,'没吃够竹叶就钻进壁画里。你在地宫捡到的竹叶，可能就是它的口粮。','壁画里的一抹绿，竟然也会动。'],
 ['守岁狐',5,3,'最后一户人家熄灯，它仍旧守在石门旁。岁岁如此，红巾都换过七次。','门缝透出一丝光，红巾在光里飘了起来。']
];
const crops21=[[36,30,438,431],[521,12,483,450],[1080,33,397,429],[49,550,388,446],[550,510,380,485],[1034,550,484,447]];
const photos21=()=>state.wildbook,known21=()=>photos21().best.filter(Boolean).length,gold21=()=>photos21().best.filter(v=>v?.score>=90).length;
const albumModes21=['album21','lens21','taken21','page21','fieldguide21','albumEnd21','depart21'];
const atWild21=()=>albumModes21.includes(mode);
let focus21=null,photo21=null,spread21=0;
function init21(s){
 const a=s.wildbook||{},safe=(v,l,h,b)=>Number.isFinite(v)?clamp(v,l,h):b;
 s.wildbook={count:Math.min(999999,lifeNum(a.count)),awards:surveyed(a.awards,4),best:species21.map((q,i)=>{
  const f=a.best?.[i];if(!Number.isInteger(f?.score)||f.score<1||f.score>100)return null;
  return {i,score:f.score,clock:safe(f.clock,0,1e5,0),x:safe(f.x,0,960,480),y:safe(f.y,0,600,300),zoom:safe(f.zoom,1,1.6,1),
   hour:Math.floor(safe(f.hour,0,3,0)),sky:Math.floor(safe(f.sky,0,4,0)),assist:!!f.assist}
 })}
}
const homes21=levels.map((l,a)=>{
 const avoid=[...l.things,...matSites[a],...lairs11.filter(o=>familiars[o.index][1]===a),point(l.start),point(l.end),...scenes9.filter(x=>x.area===a).map(x=>x.pos)];
 return [0,1].map(j=>{
  const i=a*2+j;
  let best=-1,p;
  for(const s of l.samples){
   if(s.hidden||s.y<100||s.y>950||s.x<60||s.x>1476)continue;
   const d=Math.min(...avoid.map(o=>dist(s,o))),want=dist(s,point(l.start));
   const value=Math.min(155,d)-Math.abs(want-(j?675:260))*.16;
   if(value>best){p=s;best=value}
  }
  if(!p)p=point(l.start);
  const v={type:23,id:-270-i,x:p.x,y:p.y,index:i};avoid.push(v);return v
 })
});
function trail21(){
 if(guide15)return [];
 return homes21[state.area].filter(s=>{const q=goal8();return !q||dist(s,q)>44})
}
function realAnimal21(o){
 const i=o.index,j=species21[i][1],at=t*1.3+i,flight=j===1||j===2,
 hop=Math.max(0,Math.sin(at*2.4)),lift=flight?23+9*Math.sin(at*2):hop**3*8,
 x=o.x+Math.sin(at)*13,y=o.y-lift,r=crops21[j],h=flight?59:55;
 shadow(x,o.y,18);if(pursuit===o||dist(o,state.p)<125)ring(o.x,o.y,25,'#ffd59b');
 ctx.save();ctx.translate(x,y);if(Math.cos(at)>.05)ctx.scale(-1,1);
 stamp(images.wild21,r,0,-h/2,h*r[2]/r[3],h,1,.06*Math.sin(at*2));ctx.restore();
 if(dist(o,state.p)<164||pursuit===o)tag('留影 · '+species21[i][0],x,y-h-13,'#ffe4a8')
}
function route21(i,wait=false){
 if(!species21[i])return;
 const a=i>>1;
 if(a>=4&&!unlocked(a)){realmMenu();flash('先取得前一处秘境的灵印');return}
 if(wait)changeHour8(species21[i][2]);else closePanel();
 if(street()){enter8(-1);closePanel()}
 if(state.area!==a){if(a>=3)enterRealm(a);else travel(a)}
 const o=homes21[a][i%2];track(o);flash('循迹 · '+species21[i][0]+'　抵达后自动取景')
}
function badge21(i){
 const n=species21[i][1];
 return '<i class="wildIcon21" style="background-position:'+n%3*50+'% '+(n>=3?100:0)+'%"></i>'
}
const rating21=score=>score>=90?'传神':score>=70?'生动':score>0?'初见':'待寻';
const mile21=[['初识山林',1,20],['半卷清欢',7,85],['万物有灵',14,160],['浮光一瞬',14,230]];
function album21(a=state.area){
 spread21=a;const list=photos21();
 const tabs=names.map((v,j)=>'<button data-do="album21_'+j+'" class="'+(a===j?'green21':'')+'">'+v+' '+list.best.slice(2*j,2*j+2).filter(Boolean).length+'/2</button>').join('');
 const rows=homes21[a].map(({index:i})=>{
  const f=list.best[i],q=species21[i];
  return '<section><button class="card21" data-do="'+(f?'page21_':'depart21_')+i+'">'+(f?'<canvas width="960" height="600" id="thumb21_'+i+'"></canvas>':badge21(i))+'</button><div><b>'+q[0]+'</b>　<small>'+(f?rating21(f.score)+' '+f.score+' 分':'宜在'+hours8[q[2]]+'拍摄')+'</small><p>'+q[3]+'</p></div><div class="actions">'+(f?btn('page21_'+i,'赏图'):'')+btn('depart21_'+i,'循迹',true)+'</div></section>'
 }).join('');
 const ready=mile21.filter((m,k)=>!list.awards.includes(k)&&(k===3?gold21():known21())>=m[1]).length;
 modal('album21','山野灵迹','<div class="lead14"><span>收录　'+known21()+'/14　传神　'+gold21()+'</span><span>'+hours8[light8()]+'　'+time8()+'　'+skies8[weather8()]+'</span></div><div class="regions21">'+tabs+'</div><div class="scrap21">'+rows+'</div><div class="actions">'+btn('fieldguide21','如何拍照')+btn('honor21','游赏奖励'+(ready?' · '+ready:'') ,!!ready)+btn('close','返回旅途')+'</div>');
 for(const {index:i} of homes21[a])if(list.best[i])paint21($('thumb21_'+i),list.best[i],false)
}
function depart21(i){
 const q=species21[i],a=i>>1,access=a<4||unlocked(a);
 modal('depart21',q[0]+' · '+names[a],'<div class="species21">'+badge21(i)+'<p>'+q[3]+'</p></div><p>'+(access?'现在是'+hours8[light8()]+'。'+(q[2]===light8()?'正适合拍摄。':'任何时辰均可拍照，'+hours8[q[2]]+'更容易得到高分。')+'沿途可能遇敌，战斗后可以回来继续循迹。':'需要先在前一处秘境取得灵印。')+'</p><div class="actions">'+btn('album21_'+a,'图册')+(access?(q[2]!==light8()?btn('wait21_'+i,'等到'+hours8[q[2]]+'出发'):'')+btn('seek21_'+i,'现在出发',true):btn('seek21_'+i,'查看秘境',true))+'</div>')
}
function laurels21(){
 const a=photos21(),rows=mile21.map(([name,n,dust],k)=>{
  const p=k===3?gold21():known21(),can=p>=n&&!a.awards.includes(k);
  return '<div class="line7"><div><b>'+name+'</b><small>'+(k===3?'传神':'收录')+' '+Math.min(n,p)+' / '+n+'　星砂 '+dust+'</small></div>'+(can?btn('award21_'+k,'领取',true):a.awards.includes(k)?'已领取':'待完成')+'</div>'
 }).join('');
 modal('albumEnd21','山野行赏','<div class="list7">'+rows+'</div><div class="actions">'+btn('album21_'+spread21,'回到图册')+'</div>')
}
function action21(key){
 const [k,n]=key.split('_'),i=+n;
 if(!k.endsWith('21'))return false;
 if(k==='album21')album21(Number.isInteger(i)?i:state.area);
 else if(k==='depart21')depart21(i);
 else if(k==='fieldguide21')manual(18);
 else if(k==='honor21')laurels21();
 else if(k==='lab21'&&inLab){const a=val75('species21');travel(a>>1);state.p=point(level().start);state.peace=true;grace=4;closePanel();track(homes21[a>>1][a%2])}
 else if(k==='award21'&&mode==='albumEnd21'){
  const m=mile21[i],a=photos21();if(!m||a.awards.includes(i)||(i===3?gold21():known21())<m[1])return true;
  a.awards.push(i);state.dust+=m[2];save();chime();laurels21()
 }
 else if(k==='page21')page21(photos21().best[i]);
 else if(mode==='depart21'&&['seek21','wait21'].includes(k))route21(i,k==='wait21');
 else if(mode==='taken21'&&k==='retry21')lens21(photo21.i);
 else if(k==='savePic21')export21();
 else if(mode==='lens21'){
  const f=focus21;
  if(k==='shutter21')shoot21();
  else if(k==='assist21'){f.assist=!f.assist;if(f.assist)follow21(f)}
  else if(k==='slow21')f.slow=!f.slow;
  else if(k==='zoom21')f.zoom=f.zoom===1?1.3:f.zoom===1.3?1.6:1;
  else return false;
  buttons21()
 }else return false;
 return true
}
function key21(e,c){
 if(c==='Digit7'&&!guide15&&!e.repeat&&mode==='field'){album21();return true}
 if(!atWild21())return false;
 if(c==='Escape'&&!e.repeat){if(mode==='album21'||mode==='lens21')closePanel();else album21(spread21);return true}
 if(mode!=='lens21')return false;
 const f=focus21;
 if(['ArrowLeft','ArrowRight','ArrowUp','ArrowDown'].includes(c)){
  e.preventDefault();f.assist=false;
  f.x=clamp(f.x+(c==='ArrowRight'?16:c==='ArrowLeft'?-16:0),40,920);
  f.y=clamp(f.y+(c==='ArrowDown'?16:c==='ArrowUp'?-16:0),36,564);buttons21();return true
 }
 const k={Space:'shutter21',KeyA:'assist21',KeyS:'slow21',KeyZ:'zoom21'}[c];
 if(!k)return false;e.preventDefault();if(!e.repeat)action21(k);return true
}
