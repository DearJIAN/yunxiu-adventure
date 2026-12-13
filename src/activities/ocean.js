'use strict';
// 海图原点在西北，岸线用椭圆约束。点击海面与自动靠港都通过同一套可视路径。
const bays16=[
 ['听潮港',165,782,182,102,349,840,'远帆迎着落日归来。鱼干架下，一根缆绳打了两个不会松开的结。'],
 ['桃书坞',195,179,147,94,245,300,'桃枝上藏着无数封家书。花落时，总能听见拆信的声音。'],
 ['照夜汀',654,549,204,140,879,584,'灯官以石为纸，每有一艘船平安归来，便在塔身上刻下一道。'],
 ['倒悬宫',810,140,233,113,779,289,'天河自山门倒挂，木轮把月光送上屋檐。海风在这里学会了唱歌。'],
 ['赤枫祠',1301,358,195,125,1254,525,'祠中供着一个盛灰的粗陶碗。来此的人会把离乡时捎上的一把土倒进去。'],
 ['眠星渊',1321,799,224,146,1075,807,'夜海如镜，鲸骨托起一座门。有人说那是星河落入大海留下的伤口。']
].map(([name,x,y,a,b,u,v,desc],i)=>({name,x,y,a,b,p:{x:u,y:v},i,desc}));
const hulls16=['小照红','云帆客','长河星渡'];
const bottles16=[[100,472],[384,631],[498,325],[435,93],[637,770],[839,938],[968,410],[1204,130],[1457,575],[1002,711],[551,952],[1017,293]].map(([x,y],i)=>({x,y,i}));
const seaData16=()=>state.seaway;
const wet16=(p)=>p.x>=20&&p.y>=35&&p.x<=1516&&p.y<=994&&!bays16.some(q=>((p.x-q.x)/q.a)**2+((p.y-q.y)/q.b)**2<1);
const dock16=(s=seaData16())=>bays16.find(q=>dist(s.p,q.p)<78);
function init16(s){
 const a=s.seaway||{},num=(n,max,base=0)=>Number.isInteger(n)?clamp(n,0,max):base;
 const set=(arr,n)=>Array.isArray(arr)?[...new Set(arr.filter(i=>Number.isInteger(i)&&i>=0&&i<n))]:[];
 const level=num(a.level,2),capacity=[4,7,10][level],cargo=[];
 for(let i=0;i<6;i++)cargo.push(Math.min(capacity-cargo.reduce((m,v)=>m+v,0),num(a.cargo?.[i],10)));
 s.seaway={p:Number.isFinite(a.p?.x)&&Number.isFinite(a.p?.y)&&wet16(a.p)?{x:a.p.x,y:a.p.y}:{...bays16[0].p},
  level,ship:num(a.ship,level,level),cargo,coins:num(a.coins,9999999,80),profit:num(a.profit,9999999),visits:set(a.visits,6),found:set(a.found,12),
  day:num(a.day,100000),last:num(a.last,5),phase:num(a.phase,story16.length),decisions:[0,1,2].map(i=>num(a.decisions?.[i],1)),
  best:num(a.best,3),marks:set(a.marks,6),fans:set(a.fans,3),east:a.east!==false}
}
function passage16(p,r){
 return bays16.every(q=>{
  const a=(p.x-q.x)/q.a,b=(p.y-q.y)/q.b,c=(r.x-p.x)/q.a,d=(r.y-p.y)/q.b,t=clamp(-(a*c+b*d)/(c*c+d*d||1),0,1);
  return (a+t*c)**2+(b+t*d)**2>=.999999
 })
}
let lattice16;
function seaLane16(start,finish){
 if(!wet16(finish))return [];
 if(passage16(start,finish))return [finish];
 if(!lattice16){
  const points=bays16.flatMap(q=>[q.p,...Array.from({length:16},(_,i)=>({x:q.x+1.065*q.a*Math.cos(i*Math.PI/8),y:q.y+1.065*q.b*Math.sin(i*Math.PI/8)}))]).filter(wet16);
  lattice16={points,graph:points.map(p=>points.map(r=>passage16(p,r)?dist(p,r):Infinity))}
 }
 const {points,graph}=lattice16,w=points.map(p=>passage16(p,start)?dist(p,start):Infinity),prev=[],seen=new Set();
 let best=Infinity,end=-1;
 for(;;){
  let a=-1,low=best;
  w.forEach((v,i)=>{if(v<low&&!seen.has(i)){low=v;a=i}});
  if(a===-1)break;
  seen.add(a);
  const p=points[a],val=low+dist(p,finish);if(val<best&&passage16(p,finish)){end=a;best=val}
  graph[a].forEach((length,j)=>{if(low+length<w[j]){prev[j]=a;w[j]=low+length}})
 }
 if(end<0)return [];
 const path=[finish];for(let i=end;i!=null;i=prev[i])path.unshift(points[i]);
 return path
}
let ship16=null,island16=0;
const atSea16=()=>['sea16','chart16','port16','market16','dockyard16','voyage16','talk16','turn16','trunk16','ending16','collect16','clue16','order16','report16'].includes(mode);
function sea16(){
 const s=seaData16();
 ship16={route:[],aim:null,trail:[],cam:null,zoom:1,saveAt:t,canvas:null,fast:false,next:0};
 modal('sea16','潮生六屿','<canvas id="wave16" aria-label="海图，点击水面航行"></canvas><div class="flags16">'+bays16.map(q=>'<button data-do="aim16_'+q.i+'" id="bay16_'+q.i+'">'+q.name+'</button>').join('')+'</div><div class="fore16"><button data-do="exit16">‹　返程</button><span>潮生六屿</span><button data-do="chart16">海图　M</button></div><button id="task16" data-do="voyage16"></button><aside id="wind16"><button data-do="zoom16">望远</button><button id="fast16" data-do="fast16">扬帆</button></aside><footer class="helm16"><button data-do="dockyard16">'+fig16(s.ship)+'<span>'+hulls16[s.ship]+'<small>'+s.coins+' 银贝</small></span></button><button data-do="collect16">拾遗</button><button class="take16" data-do="act16" id="act16">进港</button></footer>');
 const c=ship16.canvas=$('wave16');
 c.onpointerdown=ev=>{
  const a=ship16;if(!a.cam||mode!=='sea16')return;
  const p={x:a.cam.x+ev.clientX/a.scale,y:a.cam.y+ev.clientY/a.scale};
  const island=bays16.find(q=>((p.x-q.x)/q.a)**2+((p.y-q.y)/q.b)**2<1.2);
  if(island)return navigate16(island.p,island.i);
  const jar=bottles16.find(q=>!s.found.includes(q.i)&&dist(p,q)*a.scale<32);
  if(jar)return navigate16(jar,jar.i+10);
  navigate16(p)
 };
 paintSea16();save()
}
function navigate16(p,id=null){
 const a=ship16,s=seaData16();
 if(mode!=='sea16')return;
 const lane=seaLane16(s.p,p);if(!lane.length)return flash('浅滩难行，请点稍远一些的水面');
 a.route=lane;a.aim=id;keys.clear();note(624,.18);a.next=0
}
function stopShip16(){
 const a=ship16;a.route=[];a.aim=null;a.next=0;keys.clear();save()
}
function tide16(dt){
 if(mode!=='sea16'||!ship16)return;
 const a=ship16,s=seaData16(),p=s.p;
 let x=+(keys.has('KeyD')||keys.has('ArrowRight'))-+(keys.has('KeyA')||keys.has('ArrowLeft')),y=+(keys.has('KeyS')||keys.has('ArrowDown'))-+(keys.has('KeyW')||keys.has('ArrowUp'));
 const speed=dt*[155,202,253][s.ship]*(a.fast||keys.has('ShiftLeft')||keys.has('ShiftRight')?1.72:1);
 let moving=false;
 if(x||y){
  a.route=[];a.aim=null;const d=Math.hypot(x,y);x=x*speed/d;y=y*speed/d;
  for(const r of [{x:p.x+x,y:p.y+y},{x:p.x+x,y:p.y},{x:p.x,y:p.y+y}])if(wet16(r)&&passage16(p,r)&&dist(p,r)>.01){s.p=r;moving=true;break}
 }else if(a.route.length){
  const dest=a.route[0],d=dist(dest,p),u=Math.min(1,speed/(d||1));x=dest.x-p.x;
  s.p={x:p.x+u*x,y:p.y+u*(dest.y-p.y)};moving=true;if(d<=speed)a.route.shift();
  if(!a.route.length&&a.aim!=null){const i=a.aim;stopShip16();if(i<6)return port16(i);else return pick16(i-10)}
 }
 if(moving){
  if(Math.abs(x)>.05)s.east=x>0;
  if(!a.trail.length||dist(p,a.trail.at(-1))>7)a.trail.push({...p,time:t});
  if(t-a.saveAt>1.25){a.saveAt=t;save()}
 }
 a.trail=a.trail.filter(v=>t-v.time<1.15);
 paintSea16()
}
function anchor16(){
 const a=ship16,s=seaData16(),port=dock16();
 if(a.route.length)return stopShip16();
 const jar=bottles16.find(v=>!s.found.includes(v.i)&&dist(v,s.p)<66);
 if(jar)return pick16(jar.i);
 if(port)return port16(port.i);
 follow16()
}
function pilot16(e,c){
 if(c==='KeyV'&&mode==='field'&&!guide15&&!e.repeat){sea16();return true}
 if(!atSea16())return false;
 if(c==='Escape'){if(!e.repeat)back16();return true}
 if(mode!=='sea16')return false;
 if(moveCodes.includes(c)){keys.add(c);e.preventDefault();return true}
 const action={KeyV:back16,KeyN:routeBook16,KeyM:chart16,KeyG:follow16,Space:anchor16,Enter:anchor16,KeyB:shipyard16}[c];
 if(action){e.preventDefault();if(!e.repeat){if(['Space','Enter'].includes(c)&&e.target.closest('#panel button:focus-visible')&&e.target.dataset.do!=='act16')e.target.click();else action()}}
 return true
}

function paintSea16(){
 const a=ship16,c=a.canvas,s=seaData16(),p=s.p,k=c.getContext('2d'),w=innerWidth,h=innerHeight,dpr=Math.min(devicePixelRatio,1.75),u=a.scale=Math.max(w/1536,h/1024)*a.zoom;
 if(c.width!==Math.round(w*dpr)||c.height!==Math.round(h*dpr)){c.width=Math.round(w*dpr);c.height=Math.round(h*dpr)}
 const cam=a.cam={x:clamp(p.x-w/u/2,0,Math.max(0,1536-w/u)),y:clamp(p.y-h/u/2,0,Math.max(0,1024-h/u))};
 k.setTransform(u*dpr,0,0,u*dpr,-cam.x*u*dpr,-cam.y*u*dpr);
 k.drawImage(images.ocean16,0,0,1536,1024);
 // 水面上慢慢漂移的细波和倒影，航行轨迹沿真实舵向展开。
 for(let i=0;i<186;i++){
  const x=(i*331+Math.sin(t*.8+i)*9+1550)%1536,y=(i*713+Math.sin(i+t)*3+1024)%1024;
  if(!wet16({x,y}))continue;
  k.strokeStyle='rgba(201,251,255,'+(.17+.17*Math.sin(t*2+i*3.1))+')';k.lineWidth=1.6;k.beginPath();k.ellipse(x,y,4+i%12,1.9,.03*i,.1,2.2);k.stroke()
 }
 for(const [j,q] of a.trail.entries()){
  const f=(t-q.time)/1.15;
  k.strokeStyle='rgba(231,254,255,'+(.53-f*.44)+')';k.lineWidth=2.5-f;
  k.beginPath();k.ellipse(q.x,q.y,12+f*31,3+f*10,0,0,Math.PI);k.stroke()
 }
 if(a.route.length){
  k.save();k.lineCap='round';k.lineWidth=3/u;k.strokeStyle='#ffe89a';k.shadowColor='#60451e';k.shadowBlur=3;k.setLineDash([5/u,10/u]);k.lineDashOffset=-t*34;
  k.beginPath();k.moveTo(p.x,p.y);for(const q of a.route)k.lineTo(q.x,q.y);k.stroke();k.restore()
 }
 for(const q of bays16){
  const el=$('bay16_'+q.i),x=(q.x-cam.x)*u,y=(q.y-cam.y)*u;
  el.hidden=x<-12||x>w+12||y<0||y>h;
  const top=w>h?Math.max(55,h*.093):x<w*.55?Math.max(128,h*.15):75;
  el.style.left=clamp(x,50,w-50)+'px';el.style.top=clamp(y,top,h-99)+'px';
  el.classList.toggle('goal16',current16()?.place===q.i);
  el.classList.toggle('known16',s.visits.includes(q.i));
  k.save();k.translate(q.p.x,q.p.y);k.strokeStyle='#ffec9a';k.lineWidth=2/u;k.beginPath();k.ellipse(0,0,24+2*Math.sin(t*2),10,0,0,7);k.stroke();k.restore()
 }
 for(const q of bottles16)if(!s.found.includes(q.i)){
  k.save();k.translate(q.x,q.y+Math.sin(t*2+q.i)*4);k.scale(1/u,1/u);
  k.fillStyle='#103e4abf';k.strokeStyle='#fbe3a4';k.lineWidth=1.5;
  k.beginPath();k.arc(0,0,14,0,7);k.fill();k.stroke();
  k.shadowColor='#ffdd6c';k.shadowBlur=8;k.fillStyle='#fff2bd';k.beginPath();
  for(let j=0;j<8;j++){const r=j%2?3:9;k.lineTo(r*Math.cos(j*Math.PI/4),r*Math.sin(j*Math.PI/4))}k.closePath();k.fill();k.restore()
 }
 k.save();k.translate(p.x,p.y+Math.cos(t*2.7)*1.8);k.fillStyle='#03364d88';k.beginPath();k.ellipse(0,0,48,9,0,0,7);k.fill();k.scale(s.east?1:-1,1);k.rotate(.035*Math.sin(t*1.87));
 const size=(105+s.ship*13)*clamp(1/u,.78,1.39);
 k.drawImage(images.ships16,s.ship*512,0,512,500,-size*.5,-size*.86,size,size*.98);k.restore();
 if(t<a.next)return;a.next=t+.16;
 const task=current16(),jar=bottles16.find(v=>!s.found.includes(v.i)&&dist(p,v)<66),bay=dock16();
 $('task16').innerHTML='<small>潮生六屿　N　·　第 '+(s.day+1)+' 潮</small><strong>'+(task?task.name+'　› '+bays16[task.place].name:'鲸歌已歇 · 自由航行')+'</strong>';
 $('act16').textContent=a.route.length?'停船':jar?'打捞':bay?'进'+bay.name:'追踪　G';
 $('fast16').textContent=a.fast?'收帆':'扬帆'
}
function chart16(){
 const s=seaData16();
 modal('chart16','六屿航图','<div class="chartBox16">'+bays16.map(q=>'<button style="left:'+q.x/15.36+'%;top:'+q.y/10.24+'%" class="'+(current16()?.place===q.i?'goal16':'')+'" data-do="aim16_'+q.i+'">'+q.name+'</button>').join('')+
 bottles16.filter(q=>!s.found.includes(q.i)).map(q=>'<b style="left:'+q.x/15.36+'%;top:'+q.y/10.24+'%">✦</b>').join('')+
 '<i style="left:'+s.p.x/15.36+'%;top:'+s.p.y/10.24+'%"></i></div><div class="sub">选择港口自动航行　·　已靠岸 '+s.visits.length+' / 6　·　拾遗 '+s.found.length+' / 12</div><div class="actions">'+btn('sea16','继续操船')+btn('follow16','追踪航程',true)+'</div>')
}
function follow16(){
 const q=current16(),s=seaData16();
 if(!q){
  const missing=bottles16.filter(x=>!s.found.includes(x.i)).sort((a,b)=>dist(a,s.p)-dist(b,s.p))[0];
  if(!missing)return routeBook16();
  if(mode!=='sea16')sea16();
  return navigate16(missing,10+missing.i)
 }
 if(dock16()?.i===q.place)return port16(q.place);
 if(mode!=='sea16')sea16();
 navigate16(bays16[q.place].p,q.place)
}
function back16(){
 if(!atSea16())return false;
 if(mode==='sea16'){stopShip16();ship16=null;closePanel();snap();dirtyFrame=true;grace=2}
 else if(['market16','turn16','talk16','order16','report16','ending16'].includes(mode))port16(island16);
 else if(mode==='trunk16')collect16();
 else sea16();
 return true
}

