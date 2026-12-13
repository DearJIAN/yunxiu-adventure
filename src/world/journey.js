'use strict';

colors[21]="#ffdb72";colors[23]='#ffc08d';
// 秘境入口与地图标记
function realmMenu(){
 const cards=floors.map((f,k)=>{
  const i=k+3,on=unlocked(i),here=i===state.area;
  return '<button class="realmCard" '+(on?'':'disabled')+' data-do="'+(here?'close':'floor'+i)+'" style="background-image:linear-gradient(#03182591 0%,transparent 45%,#05151fe6 86%),var(--'+scenes[i]+')"><span>第'+('一二三四'[k])+'层</span><strong>'+names[i]+'</strong><em>'+sealNames[k]+'印</em><div>'+(here?'当前所在':on?hasSeal(i)?'灵印已得':'进入探索':'前层取印解锁')+'</div><small>探索 '+percent(i)+'%　·　'+['竹林','山洞','雪山','遗迹'][k]+'</small></button>'
 }).join('');
 modal('realm','四 象 秘 境','<p class="realmLead">寻得四印，唤醒双龙祭坛　·　灵印 '+[3,4,5,6].filter(hasSeal).length+' / 4</p><div class="realmCards">'+cards+'</div><div class="realmHelp">每层启动两座机关，穿过密道取印。留意草木间的金光，走近可以发现隐藏宝箱。<br>按 G 自动前往当前目标。绕到巡逻怪物背后接敌，可让队伍先出手。</div><div class="actions">'+(isFloor()?btn('homeRealm','返回'+names[state.anchor.area]):'')+btn('close','继续探索',true)+'</div>')
}
function journeyAction(k){
 if(k==='homeRealm'){leaveRealm();return true}
 if(k.startsWith('floor')){enterRealm(+k.slice(5));return true}
 if(k==='realm'){realmMenu();return true}
 if(k==='guide'||k==='unseen'){
  closePanel();
  if(k==='guide')trackNext();
  else{
   const z=zone(),choices=level().samples.filter((p,i)=>(!p.hidden||level().open)&&!z.seen.includes(i));
   if(choices.length){const q=choices.sort((a,b)=>dist(a,state.p)-dist(b,state.p))[0];track({...q,survey:true,id:-99});flash('引路 · 未探索区域')}
   else flash(percent(state.area)===100?'本境道路已全部探索':'启动机关，开启剩余密道')
  }
  return true
 }
 return false
}
function worldMap(){
 const timer=mobs.filter(m=>m.asleep&&m.type!==7).map(o=>Math.max(0,Math.ceil(zone().respawn[o.id]-state.elapsed)));
 modal('map',names[state.area]+'　·　探索 '+percent(state.area)+'%','<canvas id="map" width="1536" height="1024"></canvas><div class="legend"><span class="gold">◆ 追踪目标</span><span class="mint">机 机关　阵 传送</span><span>宝 藏宝　草 / 矿 采集</span><span style="color:#ff9884">妖 / 王 敌人</span></div><div class="hint6">'+(timer.length?'下次刷新 '+Math.min(...timer)+' 秒　·　':'')+'点击道路或标记前往　·　'+objective()+'</div><div class="actions">'+btn('realm','四象秘境')+btn('unseen','探索迷雾')+btn('guide','追踪目标',true)+'</div>');
 mapDraw(true);
 $('map').onclick=e=>{
  const r=e.target.getBoundingClientRect(),p={x:(e.clientX-r.left)*1536/r.width,y:(e.clientY-r.top)*1024/r.height};
  closePanel();destination(p,true)
 }
}
function zoomRadar(d){
 state.lens=clamp(state.lens+d,0,zSteps.length-1);radarAt=-1;save();flash('小地图 · '+['0.7','1','1.5','2.1'][state.lens]+'×',700)
}
$('larger').onclick=()=>zoomRadar(1);$('smaller').onclick=()=>zoomRadar(-1);
$('mini').onwheel=e=>{e.preventDefault();zoomRadar(e.deltaY<0?1:-1)};
$('realmBtn').onclick=realmMenu;$('guideBtn').onclick=trackNext;
Object.assign(colors,{13:'#ffe17a',14:'#c6b0ff',15:'#fff5aa',16:'#ffbe62',17:'#85ffea',18:'#fda789',19:'#91ff9a',20:'#a9d7ff'});
let fogStamp=-1,veilMap;
function fogTexture(){
 if(fogStamp===regionStamp&&veilMap)return veilMap;
 fogStamp=regionStamp;
 const cv=veilMap=canvasOf(768,512),c=cv.getContext('2d');
 c.fillStyle='#061e2af0';c.fillRect(0,0,768,512);c.globalCompositeOperation='destination-out';
 for(const id of zone().seen){
  const p=level().samples[id],x=p.x/2,y=p.y/2;
  const g=c.createRadialGradient(x,y,0,x,y,56);
  g.addColorStop(0,'black');g.addColorStop(.52,'#000d');g.addColorStop(1,'transparent');c.fillStyle=g;c.fillRect(x-56,y-56,112,112)
 }
 return cv
}
function discovered(o){
 return dist(o,state.p)<164||zone().seen.some(i=>dist(level().samples[i],o)<78)
}
function mapDraw(big=false){
 const cv=$(big?'map':'radar'),c=cv.getContext('2d'),w=cv.width,h=cv.height;
 c.clearRect(0,0,w,h);c.save();c.fillStyle='#0b302f';c.fillRect(0,0,w,h);
 const lens=zSteps[state.lens],scale=big?1:w/lens;
 if(!big){c.translate(w/2,h/2);c.scale(scale,scale);c.translate(-state.p.x,-state.p.y)}
 c.globalAlpha=big?.81:.51;c.drawImage(images[scenes[state.area]],0,0);c.globalAlpha=1;
 c.lineJoin=c.lineCap='round';
 for(const [color,size] of [['#081924cf',big?18:13/scale],['#ffe8a9',big?7:6/scale]]){
  c.beginPath();c.strokeStyle=color;c.lineWidth=size;
  level().lines.forEach(({a,b})=>{c.moveTo(a.x,a.y);c.lineTo(b.x,b.y)});c.stroke()
 }
 c.drawImage(fogTexture(),0,0,1536,1024);
 const goal=pursuit||goal8()||goalObject(),trackPath=path.length?path:big&&goal?route(state.p,goal):[];
 if(trackPath.length){
  c.save();c.beginPath();c.moveTo(state.p.x,state.p.y);for(const q of trackPath)c.lineTo(q.x,q.y);
  c.strokeStyle='#07252bcc';c.lineWidth=big?18:12/scale;c.stroke();c.setLineDash([14/scale,10/scale]);c.lineWidth=big?10:7/scale;c.strokeStyle='#4dffdc';c.stroke();c.restore()
 }
 c.textAlign='center';c.textBaseline='middle';
 for(const o of objects()){
  const {x,y,type:i}=o,col=colors[i],focus=goal?.id===o.id,known=discovered(o);
  if(!known&&!focus&&![9,10,12,13,15,17].includes(i))continue;
  const r=big?23:(enemy(o)?7:9)/scale;
  c.save();c.translate(x,y);
  if(focus){c.save();c.rotate(.785);c.fillStyle='#ffd677';c.shadowBlur=10;c.shadowColor='#ffd677';c.fillRect(-r*1.29,-r*1.29,r*2.58,r*2.58);c.restore()}
  if(big){
   ellipse(c,0,0,r,r,'#0a2429',col,3);c.fillStyle=col;c.font='bold 29px KaiTi,serif';c.fillText(enemy(o)?i===7?'王':'妖':({8:'宝',9:'灵',10:'门',11:'莲',12:'回',13:'机',14:'阵',15:'印',16:'宝',17:'境',18:'锁',19:'草',20:'矿',21:'缘',22:'伴',23:'影'})[i],0,1)
  }else ellipse(c,0,0,r,r,focus?'#0e646b':col,'#13282a',3/scale);
  c.restore()
 }
 if(!big&&goal&&dist(goal,state.p)>lens*.45){
  const a=Math.atan2(goal.y-state.p.y,goal.x-state.p.x);
  c.save();c.translate(state.p.x,state.p.y);c.rotate(a);c.translate(lens*.427,0);c.scale(1/scale,1/scale);
  c.beginPath();c.moveTo(15,0);c.lineTo(-10,-13);c.lineTo(-4,0);c.lineTo(-10,13);c.closePath();c.fillStyle='#ffe475';c.strokeStyle='#473519';c.lineWidth=3;c.fill();c.stroke();c.restore()
 }
 let {x,y}=state.p;ellipse(c,x,y,35,35,'#0ce7cc50','#e6fff2',3);
 c.translate(x,y);c.rotate(state.heading*Math.PI/4);if(!big)c.scale(.67/scale,.67/scale);c.beginPath();c.moveTo(0,-36);c.lineTo(22,22);c.lineTo(0,9);c.lineTo(-22,22);c.closePath();c.strokeStyle='#0d4945';c.lineWidth=8;c.stroke();c.fillStyle='#fff';c.fill();c.restore()
}

