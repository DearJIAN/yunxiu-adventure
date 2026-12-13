'use strict';
// 归潮。旧版通关记录也能登记灯谱。前尘卷与当前存档交换，保留三卷手动备份。
const arc13=()=>state.tides,clear13=()=>tale().phase===7&&book9().step===scenes9.length;
const stages13=['百灯长廊','倒悬沧海'],wards13=['春灯','秋鼓','夜泉'];
const chapterStart13=chapters9.map((_,j)=>scenes9.findIndex(q=>q.chapter===j));
const vows13=scenes9.map((q,i)=>q.choice?i:-1).filter(i=>i>=0);
const numerals13='一二三四五六七八九十';
function init13(s){
 const a=s.tides||{},cnt=(n,cap)=>Math.min(lifeNum(n),cap);
 const d=s.tides={rewatch:a.rewatch===true,cycle:Math.max(1,cnt(a.cycle,999)),ends:surveyed(a.ends,4),birds:surveyed(a.birds,7),
  pact:cnt(a.pact,2),expert:Array.from({length:10},(_,i)=>cnt(a.expert?.[i],30)),past:vows13.map((k,j)=>cnt(a.past?.[j],2+(j===6?1:0))),marks:Array.from({length:10},(_,i)=>cnt(a.marks?.[i],3)),
  best:Array.from({length:10},(_,i)=>cnt(a.best?.[i],9999)),plates:Array.from({length:7},(_,i)=>Array.from({length:9},(_,j)=>cnt(a.plates?.[i]?.[j],3)))};
 if(s.story.phase===7&&s.chronicle.step===scenes9.length&&!d.ends.includes(s.chronicle.ending))d.ends.push(s.chronicle.ending)
}
const pastKey13=()=>(inLab?labKey:saveKey)+'-past';
function past13(){
 try{
  const old=JSON.parse(localStorage.getItem(pastKey13()));
  if(old?.tides&&old.p&&levels[old.area]&&Array.isArray(old.owned))return old
 }catch{}
 return null
}
function switch13(next){
 const key=inLab?labKey:saveKey;
 save();const now=state;
 let original;
 try{
  original=localStorage.getItem(pastKey13());
  const snap13=JSON.stringify(now);
  localStorage.setItem(pastKey13(),snap13);
  try{localStorage.setItem(key,JSON.stringify(next))}
  catch(err){if(original==null)localStorage.removeItem(pastKey13());else localStorage.setItem(pastKey13(),original);throw err}
 }catch(err){flash('未能保存前尘卷。请先导出进度，检查浏览器存储空间。');return false}
 state=next;closePanel();setupField();state.p=confine(state.p);snap();dirtyFrame=true;grace=2;tab=0;save();hud();return true
}
function nextCycle13(n){
 if(!clear13()||arc13().cycle>=999||![0,1,2].includes(n))return;
 const s=structuredClone(state),d=s.tides;
 d.cycle++;d.pact=n;d.birds=[];d.plates=[];
 d.past=vows13.map(i=>i===scenes9.length-1?book9().ending:book9().decisions[i]||0);
 Object.assign(s,{area:0,p:point(levels[0].start),heading:3,done:[],world:[],elapsed:0,cleared:false,won:false,anchor:null,story:{},chronicle:{},invites:{},loss:[]});
 s.life.quests=[];s.life.timers=[];s.workshop.hour=390;
 if(!switch13(migrate(s)))return;
 restore();save();hud();
 dialog8(2,[[1,'今晨我开门，台阶上放了一只湿漉漉的纸燕。'],[0,['我昨晚还在桥上守灯，刚要喊你多下碗面。','奇怪，渡口那两株柳树怎么不见了？','家家窗上的蓝线，怎么一夜之间全拆了？','昨夜我们明明还在同一张桌上吃饭。'][d.past[6]],true],[1,'你又在说梦话。来，把它拆开，里面有你的字。'],[0,'“别让第三声钟替你作主。集齐七只燕子，把路接回家。”']],()=>log8())
}
function return13(){
 const prev=past13();if(!prev)return flash('前尘卷未找到');
 if(switch13(migrate(prev))){hall13();flash('已交换两段旅程')}
}
const total13=()=>arc13().marks.reduce((s,n)=>s+n,0);
const unlock13=i=>arc13().cycle>1&&tale().phase===7&&book9().step>=chapterStart13[i];
const hidden13=()=>arc13().cycle>1&&arc13().birds.length===7&&arc13().marks.every(Boolean);
function archive13(){
 const d=arc13(),p=past13();
 const ends=endings9.map(([title,body],i)=>'<button class="endPage13" data-do="final13_'+i+'" '+(!d.ends.includes(i)?'disabled':'')+'><b>'+['灯','舟','城','家'][i]+'</b><span>'+(d.ends.includes(i)?title:'尚未点亮')+'</span></button>').join('');
 modal('archive13','往事 · 四盏灯','<div class="endGrid13">'+ends+'</div><p>当前为第 '+d.cycle+' 周目'+(d.cycle>1?'　·　'+wards13[d.pact]+'相伴':'')+'。留影记录已抵达的结局，点击灯笼可重读。</p><section class="box9"><h3>前尘卷</h3><p>'+(p?'第 '+p.tides.cycle+' 周目　Lv. '+p.lv+'　'+(p.chronicle.step===scenes9.length?'终章 · '+endings9[p.chronicle.ending][0]:'已过 '+p.chronicle.step+' 幕')+'。交换后，当前旅程会存入前尘卷，可以再次切回。':'开启下一周目时，自动封存当前旅程。')+'</p>'+(p?btn('askPast13','交换两段旅程'):'')+'</section><div class="actions">'+btn('hub13','返回')+btn('slots','手动备份')+(clear13()?btn('new13','再赴云桥',true):btn('book9','继续主线',true))+'</div>')
}
function new13(){
 if(!clear13())return hall13();
 modal('cycle13','再赴云桥 · 第 '+(arc13().cycle+1)+' 周目','<p>继承等级、修为、已学仙术、装备、钱物、灵兽、洞府、图鉴和挑战记录。剧情、支线、地图探索、委托和归燕重新开始。野外与剧情敌人会随等级增强。</p><p class="gold">当前进度会写入前尘卷'+(past13()?'，覆盖上一份前尘卷':'')+'。需要保留多份时，先按存档另存一卷。</p><div class="wardGrid13">'+wards13.map((name,i)=>'<button data-do="pact13_'+i+'"><b>'+name+'</b><small>'+['全队开场护盾 20%','全队首次行动提前 30%','每人行动前恢复 5 神'][i]+'</small></button>').join('')+'</div><div class="actions">'+btn('hub13','返回')+btn('slots','存档')+'</div>')
}
function decide13(i){
 if(!clear13()||!wards13[i])return;
 modal('pact13','携'+wards13[i]+'渡河','<p>将把当前旅程封入前尘卷'+(past13()?'，替换其中的旧记录':'')+'。新的旅程会从听泉谷重新开始。三卷手动存档不受影响。</p>'+btn('new13','重新选择',true)+btn('begin13_'+i,'确认启程'))
}
function cycleBattle13(b){
 const d=arc13(),o=b.o;
 if(d.cycle<2||o.trial||o.mirror||o.dragon||o.ascend!=null||o.demo||o.outing14!=null||o.test13!=null)return;
 const depth=Math.min(6,d.cycle-1);
 for(const x of b.foes){
  const n=Math.min(99,Math.max(x.n,Math.floor(state.lv*.82))+depth);
  x.hp=x.max=Math.round(Math.max(x.max,(x.king?430:70)+n*(x.king?130:44))*(1+.14*depth));
  x.atk=Math.max(x.atk,(x.king?26:12)+n*5)+depth*2;
  x.def=Math.max(x.def,n);x.spd=Math.max(x.spd,90+n*2)+depth*3;x.n=n;x.next=period(x)
 }
 for(const u of b.allies){
  if(!d.pact)shield(u,.2);else if(d.pact===1)u.next*=.7;else u.spring13=true
 }
}

