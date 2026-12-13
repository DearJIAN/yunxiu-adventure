'use strict';
// 水面、游鱼和投喂均以可见区归一化坐标运算，旋转屏幕后仍保持相对位置。
function school17(ids){
 return ids.map((id,i)=>({id,x:.24+.5*((i*.62+.14)%1),y:.37+i*.42/Math.max(ids.length-1,1),vx:i%2?.079:-.069,vy:0,dir:i%2?1:-1,home:.37+i*.42/Math.max(ids.length-1,1),phase:1.7*i+.15*id}))
}
function tank17(){
 const f=fisher17();
 water17={angle:false,team:school17(f.pond),time:0,drops:[],food:[]};
 modal('tank17','观鱼池','<canvas id="seaGlass17" aria-label="点水中撒下鱼食"></canvas><div class="fishTop17">'+btn('return17','‹　返回')+'<span>'+biomes17[f.biome]+'</span>'+btn('store17','布置')+'</div><div class="tankFoot17">'+btn('pier17','去垂钓')+btn('feed17',f.pond.length?'投食':'还没有留影，去垂钓吧',true)+btn('hide17','隐去界面')+'</div>');
 const c=water17.canvas=$('seaGlass17');
 c.onpointerdown=e=>{if($('panel').classList.contains('quiet17')){$('panel').classList.remove('quiet17');return}feed17(e.clientX/innerWidth,e.clientY/innerHeight)};
 drawWater17()
}
function feed17(x=.5,y=.46){
 const a=water17;if(mode!=='tank17')return;
 if(!a.team.length)return pier17();
 for(let j=0;j<6;j++)a.food.push({x:clamp(x+(Math.random()-.5)*.15,.1,.9),y:clamp(y-Math.random()*.15,.15,.81),time:a.time,drift:(Math.random()-.5)*.042});
 a.food=a.food.slice(-30);a.drops.push({x,y,time:a.time});note(490,.28)
}
function store17(){
 const f=fisher17(),owned=breeds17.filter(q=>f.best[q.id]);
 const themes=biomes17.map((name,i)=>'<button data-do="theme17_'+i+'" class="'+(f.biome===i?'focus17':'')+'" '+(i>=biomeCount17()?'disabled':'')+'>'+name+(i>=biomeCount17()?'<small>'+[0,6,9,16][i]+' 种解锁</small>':'')+'</button>').join('');
 const cards=owned.map(q=>'<button data-do="add17_'+q.id+'" class="'+(f.pond.includes(q.id)?'focus17':'')+'">'+fishIcon17(q.id)+'<small>'+q.name+'</small></button>').join('');
 modal('store17','布置观鱼池','<div class="tabs17">'+themes+'</div><p>点留影可放入或移出，已选 '+f.pond.length+' / 6</p><div class="swatches17 wrap17">'+cards+'</div>'+btn('tank17','回观鱼池',true))
}
function chooseFish17(i){
 const f=fisher17();if(!f.best[i])return;
 if(f.pond.includes(i))f.pond=f.pond.filter(j=>j!==i);
 else if(f.pond.length<6)f.pond.push(i);else return flash('池内已有六种，请先移出一种');
 save();note(542,.2);if(mode==='detail17')detail17(i);else store17()
}
function waterTick17(dt){
 const a=water17;if(!a||!['angle17','tank17'].includes(mode))return;
 a.time+=dt;
 if(a.angle){anglerTick17(dt);if(mode!=='angle17')return}
 for(const v of a.food){v.y+=dt*.056;v.x+=v.drift*dt}
 a.food=a.food.filter(v=>v.y<.92&&a.time-v.time<7);
 a.drops=a.drops.filter(v=>a.time-v.time<1.15);
 for(const [i,p] of a.team.entries()){
  const h=a.time+p.phase,selected=a.angle&&i===a.sel&&a.phase!=='ready',dive=selected&&a.phase==='reel';
  let x,y;
  if(selected){
   const z=a.floater;
   x=z.x+Math.cos(h*6)*.02;y=z.y;
   if(dive){x+=.075*Math.sin(a.clock*4.5);y=lerpFish17(z.y,.29,a.progress)+.019*Math.sin(a.clock*7)}
  }else if(a.food.length){
   let v=a.food[(p.id+i)%a.food.length];x=v.x;y=v.y;
   if(Math.hypot(x-p.x,y-p.y)<.047){a.food.splice(a.food.indexOf(v),1);a.drops.push({x:v.x,y:v.y,time:a.time})}
  }else{
   x=p.x+p.dir*.4;y=(a.angle?p.home:.25+i*.59/Math.max(1,a.team.length-1))+Math.sin(h*.75)*(a.angle?.026:.091)
  }
  const m=selected?6:a.food.length?1.05:.23;
  p.vx+=(clamp((x-p.x)*m,-.44,.44)-p.vx)*(1-Math.exp(-dt*(dive?12:3)));
  p.vy+=(clamp((y-p.y)*m*1.65,-.38,.38)-p.vy)*(1-Math.exp(-dt*4));
  if(p.x<.13)p.dir=1;else if(p.x>.87)p.dir=-1;else if(Math.abs(p.vx)>.04)p.dir=Math.sign(p.vx);
  p.x=clamp(p.x+p.vx*dt,.1,.9);p.y=clamp(p.y+p.vy*dt,.135,.88);
 }
 drawWater17()
}
const lerpFish17=(a,b,q)=>a+(b-a)*q;
function drawWater17(){
 const a=water17,c=a.canvas,k=c.getContext('2d'),w=innerWidth,h=innerHeight,r=Math.min(devicePixelRatio,1.8),u=Math.min(w,h),f=fisher17();
 if(c.width!==Math.round(w*r)||c.height!==Math.round(h*r)){c.width=Math.round(w*r);c.height=Math.round(h*r)}
 k.setTransform(r,0,0,r,0,0);
 if(a.angle){
  const wide=Math.max(w,1.32*h);k.drawImage(images.water17,(w-wide)/2,0,wide,h)
 }else{
  const l=images.pool17.width/2,b=f.biome;
  k.drawImage(images.pool17,b%2*l+1,Math.floor(b/2)*l+1,l-2,l-2,0,0,w,h)
 }
 const top=a.angle?.245:0;
 for(let i=0;i<52;i++){
  const x=(i*.618%1)*w+Math.sin(a.time*1.4+i)*8,y=h*(1-(i*.227+a.time*(.045+i%4*.018))%1*(1-top));
  k.strokeStyle='rgba(220,251,255,'+(.22+.18*Math.sin(i+2*a.time))+')';k.lineWidth=1.15;
  k.beginPath();k.arc(x,y,(i%4+1)*u/810+.5,0,7);k.stroke()
 }
 for(const v of a.drops){
  const age=a.time-v.time;k.strokeStyle='rgba(242,252,255,'+Math.max(0,.76-age*.65)+')';k.lineWidth=1.9;
  k.beginPath();k.ellipse(v.x*w,v.y*h,(.016+.123*age)*u,(.009+.04*age)*u,0,0,7);k.stroke()
 }
 for(const v of a.food){
  k.fillStyle='#ffce75';k.beginPath();k.arc(v.x*w,v.y*h,3.6,0,7);k.fill()
 }
 if(a.angle&&a.floater){
  const p=a.phase==='reel'?a.team[a.sel]:a.floater,x=p.x*w,y=p.y*h,over=a.tension>.72;
  k.strokeStyle=over?'#ffad80':'#fff9d1';k.lineWidth=1.4;k.beginPath();k.moveTo(w*.24,h*.174);k.quadraticCurveTo(w*.37,h*(.12+.13*(1-a.tension)),x,y);k.stroke();
  k.fillStyle='#ff744e';k.beginPath();k.ellipse(x,y,5,10,0,0,7);k.fill();k.stroke()
 }
 for(const [i,p] of a.team.entries()){
  const q=breeds17[p.id],size=clamp((.125+q.rarity*.026)*u,65+q.rarity*11,210),x=p.x*w,y=p.y*h;
  const col=p.id%4,row=Math.floor(p.id/4),src=images.fish17,cell=src.width/4;
  if(a.angle&&a.sel===i){
   const hot=a.phase==='bite',b=size*.64+Math.sin(a.time*5)*5;
   k.save();k.shadowBlur=13;k.shadowColor='#ffd962';k.strokeStyle=hot?'#fff491':'#ffe5aacc';k.lineWidth=hot?4:1.8;
   k.beginPath();k.ellipse(x,y,b,b*.72,0,0,7);k.stroke();
   if(hot){k.font='bold 30px Georgia';k.fillStyle='white';k.fillText('!',x-5,y-b*.77)}k.restore()
  }
  k.save();k.translate(x,y);k.rotate(.052*Math.sin(3.2*a.time+p.phase)+p.dir*p.vy*.65);k.scale(-p.dir,1);
  k.drawImage(src,col*cell+2,row*cell+2,cell-4,cell-4,-size*.5,-size*.5,size,size);k.restore()
 }
}
function action17(key){
 const [cmd,x]=key.split('_'),i=Number(x),f=fisher17();
 switch(cmd){
  case 'sport17':fishStart17(mode==='port16'?'port':'field');break;
  case 'return17':back17();break;
  case 'pier17':pier17();break;
  case 'lake17':visitLake17(i);break;
  case 'cast17':angling17();break;
  case 'fish17':angling17(i);break;
  case 'easy17':f.relax=true;angling17(i);break;
  case 'switch17':change17();break;
  case 'relax17':
   f.relax=!f.relax;save();
   if(mode==='angle17'){water17.assist=f.relax;document.querySelector('[data-do=relax17]').textContent='协助'+(f.relax?' 开':' 关');updateAngler17()}else pier17();
   break;
  case 'guide17':atlas17();break;
  case 'tier17':atlas17(i);break;
  case 'orders17':orders17();break;
  case 'mail17':send17(i);break;
  case 'mailAll17':
   if(mode==='orders17'){
    const fresh=breeds17.filter(q=>f.best[q.id]&&!f.mail.includes(q.id));
    const sum=fresh.reduce((total,q)=>total+10+q.rarity*8,0);
    f.mail.push(...fresh.map(q=>q.id));state.dust+=sum;save();chime();orders17();flash('寄出 '+fresh.length+' 份　·　星砂 +'+sum)
   }break;
  case 'detail17':detail17(i);break;
  case 'add17':chooseFish17(i);break;
  case 'tank17':if(mode==='house11')origin17='house';tank17();break;
  case 'theme17':if(i>=0&&i<biomeCount17()){f.biome=i;save();store17()}break;
  case 'store17':store17();break;
  case 'feed17':feed17();break;
  case 'hide17':$('panel').classList.add('quiet17');break;
  case 'lab17':
   if(inLab&&mode==='lab'){
    f.best=breeds17.map(q=>q.size*10);f.count=f.best.map(()=>1);f.pond=[8,10,12,13,14,15];
    f.biome=3;save();origin17='field';tank17()
   }break;
  default:return false
 }
 return true
}
