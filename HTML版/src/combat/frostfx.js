'use strict';
// 冰湖舞台与招式动画统一以战斗时钟计时，切换倍速不改变命中次数。
function iceStage10(b){
 const c=ctx,img=images.lake,z=b.drake,scale=Math.max(W/img.width,H/img.height),w=img.width*scale,h=img.height*scale;
 c.drawImage(img,(W-w)/2,(H-h)*.45,w,h);
 if(z.phase>=2){c.fillStyle=z.phase===3?'#41225469':'#5787ba55';c.fillRect(0,0,W,H)}
 const n=z.phase>=2?155:45,wind=z.phase>=2?310:19;
 c.save();c.strokeStyle='#e5fbffcc';c.lineCap='round';c.beginPath();
 for(let i=0;i<n;i++){
  const x=W-((i*179+b.clock*wind*(1+i%7/7))%W),y=(i*129+b.clock*(52+i%8*12))%H;
  c.moveTo(x,y);c.lineTo(x-wind*.037,y+3)
 }
 c.stroke();c.restore()
}
function glacierSprite10(u,x,y,h,opacity){
 const c=ctx,b=battle,z=b.drake,t=b.clock;
 c.save();c.globalAlpha=opacity;c.translate(x,y);
 if(u.crystal){
  const glow=.5+Math.sin(t*4+u.i)*.2;halo(0,-h*.52,h*.8,'#54f7ff92');
  c.translate(0,-h*.08*glow);c.scale(h,h);
  for(const [k,col] of [[-.18,'#2db7d4'],[.18,'#75dbff'],[0,'#e6ffff']]){
   c.save();c.rotate(k*2.1);c.scale(1,k?.72:1);
   const g=c.createLinearGradient(-.17,0,.17,0);g.addColorStop(0,'#204cb1');g.addColorStop(.48,col);g.addColorStop(.5,'#fff');g.addColorStop(.52,'#3377b9');g.addColorStop(1,col);
   c.beginPath();c.moveTo(0,-1);c.lineTo(.16,-.63);c.lineTo(.12,-.16);c.lineTo(0,0);c.lineTo(-.14,-.17);c.lineTo(-.17,-.65);c.closePath();c.fillStyle=g;c.fill();c.strokeStyle='#eaffff';c.lineWidth=.012;c.stroke();c.restore()
  }
 }else{
  const power=z.phase>=2,breath=Math.sin(t*2.35),rise=h*(.04*breath+(power?.035:0));
  if(power){
   halo(0,-h*.45,h*.76,z.phase===3?'#ff688aae':'#69d5ffee');
   for(let i=0;i<3;i++)ellipse(c,0,-h*.37,h*(.59+.045*i),h*.22,null,'#a0faffac',1+i*.4);
  }
  c.translate(0,-rise);c.rotate(.025*Math.sin(t*1.8));const size=h*(power?1.08:1);
  c.drawImage(images.dragon,-size*.5,-size,size,size);
  if(z.horn&&z.aim){const X=-size*.22,Y=-size*.86;ellipse(c,X,Y,h*.11,h*.11,null,'#ffe57a',2);ellipse(c,X,Y,h*.074,h*.074,null,'#fff6c9',1);halo(X,Y,h*.07,'#ffd47bde')}
  if(!z.horn){c.save();c.translate(-size*.23,-size*.84);c.rotate(-.5);c.strokeStyle='#613c59';c.lineWidth=2;c.beginPath();c.moveTo(-h*.035,0);c.lineTo(0,-h*.022);c.lineTo(0,h*.015);c.lineTo(h*.04,0);c.stroke();c.restore()}
  if(z.charge){const r=h*(.14+.04*Math.sin(t*5));halo(-h*.29,-h*.57,r*1.8,'#a734ffde');halo(-h*.29,-h*.57,r,'#fff');ring(-h*.29,-h*.57,r,'#fff')}
 }
 c.restore()
}
function duoIntro10(f){
 const c=ctx,t=f.time,a=windowFx(t,0,1.28,.2),s=f.s;if(!a)return;
 const col=spiritColors[s.el],h=Math.min(H*.52,W*.68),y=H*.46;
 c.save();c.globalAlpha=a;
 c.translate(0,y);c.beginPath();c.moveTo(0,-h*.36);c.lineTo(W,-h*.61);c.lineTo(W,h*.36);c.lineTo(0,h*.61);c.closePath();c.fillStyle='#061529';c.fill();c.strokeStyle='#f9d789';c.lineWidth=3;c.stroke();c.clip();
 for(let j=0;j<s.party.length;j++){
  const id=s.party[j],w=W*.54/s.party.length,left=j*w,slide=(1-phase(t,j*.065,.28+j*.065))*.35*W;
  c.save();c.translate(left-slide,0);c.beginPath();c.moveTo(-h*.15,h);c.lineTo(w-h*.15,h);c.lineTo(w+h*.15,-h);c.lineTo(h*.15,-h);c.closePath();c.clip();
  c.fillStyle=['#205153','#65295b','#193e73','#6f3021'][id];c.fillRect(-h*.2,-h,w+h*.4,h*2);
  const img=[images.outfits,images.lin,images.pair,images.pair][id],r=[[0,0,500,540],[0,0,479,520],[0,0,627,678],[627,0,627,678]][id];
  const size=Math.max(w*1.6,h*1.32);
  c.drawImage(img,...r,w*.5-size*.591,-size*.45,size,size*1.08);
  c.restore()
 }
 halo(W*.78,0,h*.9,col+'77');
 c.save();c.transform(1,-.075,-.15,1,W*.765,0);
 lettering(s.name,0,0,Math.min(W*.073,h*.237),'#ffedb2');
 lettering(s.party.map(i=>people[i]).join('  ·  '),0,h*.174,Math.min(W*.026,h*.069),col);c.restore();
 c.restore()
}
function arc10(x,y,w,t,col){
 const c=ctx;c.save();c.shadowBlur=15;c.shadowColor=col;c.lineWidth=2.7;c.strokeStyle='#fff';c.beginPath();
 for(let i=0;i<=22;i++)c.lineTo(x+w*Math.sin(Math.floor(t*21)+i*83)*(22-i)/22,y*i/22);c.stroke();c.restore()
}
function flourish10(f,pt,U){
 const c=ctx,s=f.s,id=s.duo,t=f.time-f.hit,a=windowFx(f.time,.98,f.len,.18);
 if(a<=0)return;
 c.save();c.globalAlpha=a;c.globalCompositeOperation='lighter';
 const X=W*.70,Y=H*.51;
 switch(id){
 case 0:
  for(const x of f.targets){const p=pt(x);magic(7,p.x,p.y-U*.48,U*1.8,U*1.9,a);if(t>0)for(let j=0;j<7;j++)magic(1,p.x+Math.sin(j*9)*U*.53,p.y-U*((t+j*.125)%1),U*.56,U*.77,a*.72,t+j)}
  break;
 case 1:
  for(let i=0;i<62;i++){
   const v=(t+2+i*.381)%1,x=W*(.26+(i*.31)% .74)+W*.16*(1-v),y=H*(v*1.12-.3);
   c.save();c.translate(x,y);c.rotate(.31);c.scale(U*.005,U*.005);
   c.fillStyle=i%3?'#9dfffa':'#ffffc1';c.beginPath();c.moveTo(-3,-40);c.lineTo(3,-40);c.lineTo(2,25);c.lineTo(0,39);c.lineTo(-2,25);c.fill();c.fillRect(-11,-31,22,3);c.restore()
  }break;
 case 2:
  for(let i=-2;i<3;i++){const p=pt(f.targets[0]);arc10(p.x+i*U*.19,p.y,U*.46,t+i,'#ae52ff')}
  break;
 case 3:
  for(let i=0;i<34;i++){
   const v=(t+2+.72*i)%1,x=W*(1.48-.79*v-i%7*.076),y=H*(1.12*v-.28),r=U*(.04+(i%3)*.021);
   const g=c.createLinearGradient(x,y,x+U,y-U);g.addColorStop(0,'#ffe6ab');g.addColorStop(1,'transparent');c.strokeStyle=g;c.lineWidth=r*.83;c.beginPath();c.moveTo(x,y);c.lineTo(x+U,y-U);c.stroke();halo(x,y,r*2,'#ffbe5b');ellipse(c,x,y,r,r,'#fff5c8')
  }break;
 case 4:
  for(const x of f.targets){
   const p=pt(x);
   for(let i=0;i<11;i++){c.save();c.translate(p.x,p.y);c.scale(1,.52);c.rotate(i*Math.PI*2/11+t);ellipse(c,0,-U*.44,U*.12,U*.41,'#58ffe846','#94ffe6',1.4);c.restore()}
   halo(p.x,p.y-U*.45,U*.77,'#3dffe487')
  }break;
 case 5:
  for(let j=0;j<42;j++){const v=j/42,y=Y+H*(.24-.78*v),w=W*(.034+.22*v);c.beginPath();c.ellipse(X+w*.27*Math.sin(v*9+t*5),y,w,w*.18,0,t*9+v*37,t*9+v*37+3);c.strokeStyle=j%2?'#affde8':'#69b8ff';c.lineWidth=j%4+1;c.stroke()}
  arc10(X,Y+U,W*.22,t,'#887aff');break;
 case 6:
  c.translate(X,Y);c.scale(1,.68);c.rotate(t*.87);const R=Math.min(W*.27,H*.36);
  for(let j=0;j<3;j++)ellipse(c,0,0,R*(.9+j*.08),R*(.9+j*.08),null,'#ffe6a8',2);
  for(let i=0;i<5;i++){
   const q=i*Math.PI*2/5,k=q+Math.PI*.8,x=R*Math.cos(q),y=R*Math.sin(q);
   c.strokeStyle=spiritColors[i];c.lineWidth=3;c.beginPath();c.moveTo(x,y);c.lineTo(R*Math.cos(k),R*Math.sin(k));c.stroke();halo(x,y,U*.52,spiritColors[i]);
   c.save();c.translate(x,y);c.rotate(-t*.87);c.scale(1,1.47);lettering(disciplines[i],0,0,U*.28,'#fff');c.restore()
  }
 }
 c.restore()
}
function marksFX10(b,pt,U){
 b.trails10=b.trails10.filter(q=>b.clock-q.at<.59);
 for(const q of b.trails10){
  const d=(b.clock-q.at),x=pt(q.x),color=['#bf98ff','#a4efff','#ffba63','#fa663d','#a2d28a','#aaddff'][q.id];
  bursts(x.x,x.y-U*.45,U,d,color);
  if(q.id===0||q.id===2){
   for(const v of b.foes)if(v!==q.x){
    const y=pt(v);
    ctx.save();ctx.globalAlpha=1-sat(d*1.7);ctx.shadowBlur=9;ctx.shadowColor=color;ctx.strokeStyle=color;ctx.lineWidth=3;ctx.beginPath();
    for(let i=0;i<=18;i++){
     const s=i/18;
     ctx.lineTo(x.x+(y.x-x.x)*s,x.y-U*.45+(y.y-x.y)*s+U*.15*Math.sin(i*8+d*35)*Math.sin(s*Math.PI))
    }
    ctx.stroke();ctx.restore()
   }
  }else if(q.id===5&&d<.48)arc10(x.x,x.y,U*.36,d,color)
 }
}
