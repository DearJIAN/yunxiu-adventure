'use strict';
const skies8=['晴','雨','雪','雷暴','雾'],hours8=['清晨','正午','黄昏','夜晚'],night8=()=>workshop().hour<300||workshop().hour>=1140;
const weather8=()=>inLab?workshop().sky:state.area===5&&!street()?2:[0,1,0,4,3,0,2,1][(Math.floor(workshop().hour/180)+6+tale().day)%8];
const time8=()=>[Math.floor(workshop().hour/60),workshop().hour%60].map(v=>String(v).padStart(2,'0')).join(':');
const light8=()=>night8()?3:workshop().hour<540?0:workshop().hour>=990?2:1;
let tracks8=[],lastPrint8=-2,lastBird8=-20,rumble8=-20;
function tick8(dt){
 const w=workshop(),s=tale();
 skyClock+=dt*(inLab?w.rate:2);
 if(skyClock>=1){w.hour+=Math.floor(skyClock);if(w.hour>=1440){w.hour%=1440;s.day++}skyClock%=1;dirty=true}
 const title=hours8[light8()]+' '+time8()+' · '+skies8[weather8()];
 for(const id of ['day8','hour8'])if($(id).textContent!==title)$(id).textContent=title;
 if(s.room>0)return;
 if(!light8()&&t-lastBird8>8){lastBird8=t;[1680,2020,1940].forEach((v,i)=>wave12(v,v*1.13,.15,.014,.11*i,'sine',2))}
 if(weather8()===3&&t-rumble8>8){rumble8=t;wave12(70,38,2,.15,0,'sine',2);hiss12(142,1.3,2.2,.6,.22,2)}
 if(weather8()===1&&t-rumble8>3.2){rumble8=t;hiss12(900,1.6,3,.05,.5,2)}
 if(weather8()===2&&t-rumble8>5){rumble8=t;hiss12(320,.8,2.6,.04,.8,2)}
}
function changeHour8(i){
 const h=[390,720,1050,1230][i];if(h<=workshop().hour)tale().day++;workshop().hour=h;skyClock=0;tracks8=[];save();closePanel();flash('已到'+hours8[i]+' · '+skies8[weather8()]);chime()
}
function waitMenu8(){
 modal('time8','听风候时','<p class="gold">第 '+(tale().day+1)+' 日　·　'+time8()+'　'+skies8[weather8()]+'</p><p>清晨听鸟鸣，黄昏看归雁。顾伯入夜巡桥，浓雾里藏着一颗明珠。</p><div class="actions">'+hours8.map((s,i)=>btn('wait8_'+i,s+' '+['06:30','12:00','17:30','20:30'][i])).join('')+'</div><p class="sub">选择下一次时辰。雨天采草额外获得一株、水系威力 +15%；雪天水系 +10%、火系 −10%；雷暴时雷伤提升 35%。</p>')
}
function ambience8(room,p){
 const c=ctx,l=light8();c.save();
 if(room>0){if(l===3){c.fillStyle='#42244136';c.fillRect(0,0,768,512)}c.restore();return}
 if(l!==1){c.fillStyle=['#baf4ff24','','#f070323d','#06113b91'][l];c.fillRect(0,0,1536,1024)}
 if(weather8()===2){
  c.fillStyle='#eafaff35';c.fillRect(0,0,1536,1024);for(let a of tracks8)if(t-a.time<3)ellipse(c,a.x,a.y,3,6,'#2f3e5b6e')
 }
 if(l===3&&room===0)for(const [x,y] of [[118,144],[286,138],[423,139],[210,235],[340,233],[690,171],[852,167],[660,285],[895,285],[687,454],[858,453],[648,662],[889,662],[648,913],[907,910],[1043,756],[1468,751],[150,760],[329,744],[516,796],[589,789],[1218,182],[1121,211],[1336,217]]){
  halo(x,y,66+Math.sin(t*4+x)*4,'#ff9e35be');ellipse(c,x,y,6,9,'#ffe084')
 }
 if(l===2&&room===0)for(let i=0;i<12;i++){let a=(t*.3+i*.082)%1;ellipse(c,1373+a*51,75-a*77,6+15*a,9+a*9,'#fff6e426')}
 if(l===1){
  c.fillStyle='#092b4b18';for(let i=0;i<28;i++){const x=(i*239)%1536;ellipse(c,x+11*Math.sin(t+i),room===0?340+i%4*27:i*187%1024,45,15,'#112b4412')}
 }
 if(l===0||l===3)for(let i=0;i<55;i++){let x=p.x+487*Math.sin(i*64+t*.19),y=p.y+239*Math.cos(i*78+t*.25);halo(x,y,7,l===3?'#efff7ec8':'#fff9');ellipse(c,x,y,1.4,1.8,'#fff8bf')}
 c.restore()
}
function climate8(){
 const c=ctx,l=light8(),k=weather8();c.save();
 if(l===0)for(let i=0;i<5;i++){c.save();c.translate((t*25+377*i)%(W+400)-200,H*.68+35*Math.sin(i+t*.33));c.scale(1,.25);halo(0,0,330,'#e5faff55');c.restore()}
 if(l===2)for(let i=0;i<6;i++){let x=(t*60+22*i)%(W+180)-155,y=H*.23+Math.abs(i-3)*15+Math.cos(t+i)*5;c.beginPath();c.moveTo(x-7,y+5*Math.sin(t*8+i));c.lineTo(x,y+2);c.lineTo(x+7,y+5*Math.sin(t*8+i));c.strokeStyle='#28212a';c.lineWidth=1.8;c.stroke()}
 if(k===4){
  let x=W/2,y=H*.56;if(!street()){x=(state.p.x-cam.x)*zoom;y=(state.p.y-cam.y)*zoom}
  let g=c.createRadialGradient(x,y,55,x,y,Math.max(W,H)*.41+60);g.addColorStop(0,'#d8eff000');g.addColorStop(1,'#deeeeeeb');c.fillStyle=g;c.fillRect(0,0,W,H)
 }else if(k){
  c.fillStyle=k===3&&t-rumble8<.13?'#ffffff77':'#10284636';c.fillRect(0,0,W,H);
  const snow=k===2;c.beginPath();c.strokeStyle=snow?'#fff':'#d8eeff9c';c.lineWidth=snow?3:1.3;c.lineCap='round';
  for(let i=0;i<(eco75?80:205);i++){let x=(W+i*97.51+Math.sin(t+i)*17)%W,y=(i*41+t*(snow?47:600)*(1+i%5*.22))%H;c.moveTo(x,y);c.lineTo(x+(snow?0:6),y-(snow?1:19))}c.stroke();
  if(!snow)for(let i=0;i<35;i++){const v=(i*.138+t*2)%1;c.globalAlpha=1-v;ellipse(c,(i*173)%W,(.35+i*67%65/100)*H,9*v,3*v,null,'#d7f7ff99')}
 }
 c.restore()
}
$('hour8').onclick=waitMenu8;

