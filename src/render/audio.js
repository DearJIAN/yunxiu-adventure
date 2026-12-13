'use strict';
// 三路混音。主题曲跟随场景交叉淡化，只在第一次播放时解码。
const titles12=['泉上桃花','过丹枫','月下信','竹间借伞','滴水藏声','留灯照雪','地宫两岸','云桥小集','剑起风动','千钧鼓','逆鳞潮','小筑闲听','万户同灯','火翅照长街','潮落天开','碗里一枝春','半笺晴雨','第一百级雪','一船枫叶','帆过春潮','三更灯市','鲸歌入梦','纸窗听雨','灯下影成双','水门夜破','天有九重','故人缝雨','桃花入席'];
const labels12=[...names,'云桥镇','遭遇战','镇守','寒渊','栖云小筑','落幕','百灯长廊','倒悬沧海','河口面摊','青箬药圃','照雪旧亭','枫桥渡口','潮生六屿','六屿港市','海兽战','临水客栈','灯市与影戏','旧水门','九重星阙','一盏人间','云桥春宴'];
const lead12=['竹笛','琵琶','二胡','竹笛','古筝','二胡','二胡','琵琶','琵琶','二胡','竹笛','古筝','二胡','琵琶','二胡','琵琶','古筝','竹笛','二胡','竹笛','古筝','二胡','古筝','琵琶','二胡','竹笛','古筝','琵琶'];
const buses12=['乐曲','音效','环境'];
let mix12=[58,67,52],audio12=null,scoreError12='',preview12=-1;
try{const a=JSON.parse(localStorage.getItem('yunxiu-mixer12'));mix12=mix12.map((v,i)=>Number.isFinite(a?.[i])?clamp(a[i],0,100):v)}catch{}
const noise12=()=>{
 const b=ac.createBuffer(1,ac.sampleRate*3,ac.sampleRate),v=b.getChannelData(0);
 for(let i=0;i<v.length;i++)v[i]=Math.random()*2-1;return b
};
function initAudio12(){
 const master=ac.createDynamicsCompressor();master.threshold.value=-14;master.knee.value=10;master.ratio.value=5;master.attack.value=.006;master.release.value=.23;master.connect(ac.destination);
 const buses=mix12.map((v,i)=>{const k=ac.createGain();k.gain.value=v/100;k.connect(master);return k});
 audio12={master,buses,loading:-1,current:null,decoded:new Map(),pending:new Map(),noise:noise12(),layers:[],stamp:-1,beat:-1};
 for(const [freq,q,hz] of [[4800,.84,.51],[390,.61,.12],[1290,.51,.31],[211,.85,1.92]]){
  const src=ac.createBufferSource(),filter=ac.createBiquadFilter(),lfo=ac.createOscillator(),scale=ac.createGain(),out=ac.createGain();
  src.buffer=audio12.noise;src.loop=true;filter.type='bandpass';filter.frequency.value=freq;filter.Q.value=q;
  lfo.frequency.value=hz;scale.gain.value=freq*.18;lfo.connect(scale).connect(filter.frequency);lfo.start();
  out.gain.value=0;src.connect(filter).connect(out).connect(buses[2]);src.start(0,Math.random()*2);audio12.layers.push(out)
 }
}
function soundStart(){
 if(!musicOn||!window.AudioContext)return;
 if(!ac){ac=new AudioContext();initAudio12()}
 if(ac.state==='suspended'&&!document.hidden)ac.resume()
}
function fx12(i=1){return audio12.buses[i]}
function wave12(hz,end,len,level,delay=0,kind='sine',bus=1){
 if(!musicOn||!audio12||ac.state!=='running')return;
 const src=ac.createOscillator(),gain=ac.createGain(),at=ac.currentTime+delay;
 src.type=kind;src.frequency.setValueAtTime(hz,at);src.frequency.exponentialRampToValueAtTime(end,at+len);
 gain.gain.setValueAtTime(.00001,at);gain.gain.exponentialRampToValueAtTime(level,at+.009);gain.gain.exponentialRampToValueAtTime(.00001,at+len);
 src.connect(gain).connect(fx12(bus));src.start(at);src.stop(at+len+.01)
}
function hiss12(hz,bw,len,vol,delay=0,bus=1){
 if(!musicOn||!audio12||ac.state!=='running')return;
 const src=ac.createBufferSource(),g=ac.createGain(),f=ac.createBiquadFilter(),at=ac.currentTime+delay;
 src.buffer=audio12.noise;f.type='bandpass';f.frequency.value=hz;f.Q.value=bw;
 g.gain.setValueAtTime(.0001,at);g.gain.linearRampToValueAtTime(vol,at+.011);g.gain.exponentialRampToValueAtTime(.0001,at+len);
 src.connect(f).connect(g).connect(fx12(bus));src.start(at,Math.random()*.65);src.stop(at+len+.01)
}
function spellSound12(s){
 if(!musicOn||!audio12)return;
 const e=s.el,n=s.name.split('').reduce((a,c)=>a+c.charCodeAt(0),0);
 const shift=2**((n%9-4)/12),rate=battle?.speed||1;
 if(e<0){hiss12(1230,1.1,.2,.17);return}
 const v=[271,940,587,215,109][e]*shift;
 if(e===0){for(let k=0;k<3;k++){wave12(v*3,73,.28,.126,k*.084/rate,'triangle');hiss12(3400,.5,.19,.21,k*.084/rate)}}
 if(e===1){hiss12(2100,2.1,.71,.23);wave12(v,v*2,.63,.045)}
 if(e===2){for(let k=0;k<4;k++)wave12(v*2**(k/5),v*2**(k/5+.4),.38,.075,k*.053/rate);hiss12(4700,.53,.46,.088)}
 if(e===3){wave12(v,57,.56,.165);hiss12(480,1.2,.67,.54);hiss12(3600,.9,.28,.13,.08)}
 if(e===4){wave12(v*1.22,v*.42,.7,.18);hiss12(310,.4,.62,.62)}
 if(!s.power)wave12(658*shift,988*shift,.8,.075,.13)
}
function footprintSound12(ground,side){
 if(ground==='雪'){hiss12(2350,.59,.24,.087);hiss12(811,.85,.21,.16,.034)}
 else if(ground==='木'){wave12(side?159:177,93,.19,.075);hiss12(620,1.1,.13,.121)}
 else{wave12(side?492:447,162,.082,.034);hiss12(1442,.89,.112,.14);hiss12(3107,.41,.123,.038,.06)}
 if(['雨','雷'].includes(ground))hiss12(3900,.6,.27,.095,.04)
}
const sceneMusic12=()=>mode==='curtainCall25'?26:mode==='foyer25'?20:['last25','show25','fork25'].includes(mode)?[2,18,16,23][drama25]:mode==='atlas23'?12:academy22()?13:mode==='study22'?25:atWild21()?mode==='lens21'?state.area:16:atHome20()?mode==='feast20'?27:26:inSky19()?25:battle?.o.stars19?21:atCase18()?['sluice18','resolve18','end18'].includes(mode)?24:room18&&mode!=='files18'?23:22:atWater17()?mode==='tank17'?16:18:battle?.o.sea16!=null?21:mode==='sea16'?19:atSea16()?20:mode==='title15'?12:mode==='listen12'&&preview12>=0?preview12:
 ['visit14','scene14','pastime14','done14','souvenir14'].includes(mode)?15+owner14():
 battle?battle.route13?battle.route13.id<5?13:14:battle.drake?10:battle.boss||battle.o.ascend!=null?9:8:
 mode==='book9'&&book9().step===35?12:
 ['house11','pets11','letters11','forge11','wash11','smelt11'].includes(mode)?11:street()||["town","shop","ledger","confirmSale","talk"].includes(mode)?7:state.area;
async function trackBuffer12(i){
 const a=audio12;
 if(a.decoded.has(i))return a.decoded.get(i);
 if(!a.pending.has(i)){
  const decoded=fetch(scores12[i]).then(response=>{
   if(response.status!==200)throw new Error('曲目读取失败：'+response.status);
   return response.arrayBuffer()
  }).then(bytes=>ac.decodeAudioData(bytes));
  a.pending.set(i,decoded.then(buf=>{
   if(a.decoded.size>=2)a.decoded.delete(a.decoded.keys().next().value);
   a.decoded.set(i,buf);return buf
  }).finally(()=>a.pending.delete(i)))
 }
 return await a.pending.get(i)
}
async function switchTheme12(i){
 const a=audio12;
 a.loading=i;
 try{
  const buffer=await trackBuffer12(i);
  if(sceneMusic12()!==i||!musicOn||a.current?.id===i)return;
  const prev=a.current,at=ac.currentTime,duration=prev?1.26:.46;
  const src=ac.createBufferSource(),g=ac.createGain();
  src.buffer=buffer;src.loop=true;
  g.gain.setValueAtTime(0,at);g.gain.linearRampToValueAtTime(.71,at+duration);
  src.connect(g).connect(fx12(0));src.start(at);
  a.current={src,g,id:i,start:at};scoreError12='';
  if(prev){
   const node=prev.g.gain,volume=node.value;node.cancelScheduledValues(at);node.setValueAtTime(volume,at);node.linearRampToValueAtTime(0,at+duration);prev.src.stop(at+duration+.03)
  }
 }catch(e){scoreError12='曲目解码失败';a.failure=ac.currentTime+8;console.error(e)}
 finally{if(a.loading===i)a.loading=-1}
}
function ambient12(){
 const a=audio12,now=ac.currentTime;if(now-a.stamp<.21)return;a.stamp=now;
 const r=tale().room,season=['visit14','scene14','pastime14','done14','souvenir14'].includes(mode),open=!season&&!battle&&mode!=='listen12'&&r<=0,weather=weather8(),p=street()?tale().pos:state.p;
 const distWater=r===0?Math.abs(p.y-592):Math.min(700,...cascades[state.area].map(([x,y])=>Math.hypot(p.x-2*x,p.y-2*y)));
 const rain=weather===1||weather===3;
 const v=[atCase18()?.062:open&&rain?(weather===3?.116:.075):0,open?(weather===2||state.area===5?.18:.037):battle?.drake ? .12 : 0,atWater17()?.17:atSea16()?.12:open?Math.max(0,.138-distWater*.00024):0,(r===5&&!battle)?.135:0];
 if(['house11','letters11','pets11','forge11'].includes(mode))v.splice(0,4,0,.026,.044,0);
 if(mode==='listen12'||mode==='title15')v.fill(0);
 if(season){const h=owner14();v[0]=h===1?.08:0;v[1]=h===2?.08:0;v[2]=h===3?.11:h===0?.06:0;v[3]=0}
 a.layers.forEach((q,i)=>q.gain.setTargetAtTime(v[i],now,.32));
 if(open&&rain&&Math.random()<.58)wave12(1310,479,.112,.023,.08,'sine',2);
 if(!season&&mode!=='listen12'&&r===5&&!battle&&Math.sin(t*5)<-.53&&now-(a.hammer??-1)>.89){wave12(860,795,.41,.067,0,'sine',2);wave12(2630,2200,.38,.082,0,'sine',2);a.hammer=now}
}
function music(){
 if(!musicOn||!ac||document.hidden||ac.state!=='running')return;
 const a=audio12,id=sceneMusic12();lastTune=id;
 if(a.current?.id!==id&&a.loading===-1&&!(a.failure>ac.currentTime))switchTheme12(id);
 ambient12();
 if(mode==='listen12'&&$('playTime12')){
  const curr=a.current,at=curr?(ac.currentTime-curr.start)%curr.src.buffer.duration:0;
  $('playTime12').textContent=scoreError12||(curr?.id!==id?'正在调弦…':titles12[id]+'　'+clock12(at)+' / '+clock12(curr.src.buffer.duration));
  $('meter12').value=curr?at/curr.src.buffer.duration:0
 }
}
const clock12=v=>Math.floor(v/60)+'∶'+String(Math.floor(v%60)).padStart(2,'0');
function enable12(value){
 musicOn=value;
 try{localStorage.setItem('yunxiu-audio',value?'1':'0')}catch{}
 if(value){soundStart();music()}else if(ac)ac.suspend();
 hud()
}
function soundMenu12(index){
 preview12=index??(mode==='listen12'?preview12:sceneMusic12());
 const list=titles12.map((name,i)=>'<button data-do="theme12_'+i+'" class="'+(i===preview12?'playing12':'')+'"><b>'+String(i+1).padStart(2,'0')+'</b><span>'+name+'<small>'+labels12[i]+' · '+lead12[i]+'</small></span></button>').join('');
 const gain=buses12.map((name,i)=>'<label>'+name+'<input data-mix="'+i+'" aria-label="'+name+'" type="range" min="0" max="100" value="'+mix12[i]+'"><output>'+mix12[i]+'</output></label>').join('');
 modal('listen12','栖云曲集','<div class="sound12"><section class="now12"><div class="record12 '+(musicOn?'spin12':'')+'"></div><h3>'+titles12[preview12]+'</h3><meter id="meter12" value="0" max="1"></meter><p id="playTime12">'+(musicOn?'正在调弦…':'点击曲目试听')+'</p>'+btn('listenToggle12',musicOn?'静音':'开启声音',true)+'</section><div class="songs12">'+list+'</div></div><div class="mix12">'+gain+'</div><p class="sub">音色由程序合成。离开曲集后自动回到当前场景。按 I 打开或关闭。</p>'+btn('close','返回游戏'));
 $('panel').querySelectorAll('[data-mix]').forEach(sl=>sl.oninput=()=>{
  const i=+sl.dataset.mix;mix12[i]=Number(sl.value);sl.nextElementSibling.textContent=sl.value;
  if(audio12)audio12.buses[i].gain.setTargetAtTime(+sl.value/100,ac.currentTime,.045);
  try{localStorage.setItem('yunxiu-mixer12',JSON.stringify(mix12))}catch{}
 })
}
function action12(k){
 if(k==='listen12')soundMenu12();
 else if(k==='listenToggle12'){enable12(!musicOn);soundMenu12()}
 else if(k.startsWith('theme12_')){const i=+k.split('_')[1];preview12=i;enable12(true);soundMenu12(i)}
 else return false;
 return true
}
document.addEventListener('visibilitychange',()=>{if(ac&&musicOn)document.hidden?ac.suspend():ac.resume()})


