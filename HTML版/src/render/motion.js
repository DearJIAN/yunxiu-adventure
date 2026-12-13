'use strict';
const mageRects12=[[16,4,305,368,212],[380,65,397,302,623],[830,20,407,343,1072],[14,372,334,362,202],[374,424,464,325,604],[854,443,395,308,1065],[11,733,359,490,217],[389,850,373,373,596],[779,844,462,358,998]];
const gait12={face:0,last:-1,time:0};
function turning12(){
 const g=gait12,dir=state.heading;
 if(g.last!==state.hero||Math.abs(g.time-t)>.35){g.face=dir;g.last=state.hero;g.time=t}
 if(g.face!==dir&&t-g.time>.031){g.face=(g.face+((dir-g.face+8)%8>4?7:1))%8;g.time=t}
 return g.face
}
const emberRects12=[[12,1,323,373,217],[413,74,360,298,622],[821,26,417,344,1076],[1,377,344,379,199],[377,452,439,306,596],[850,457,391,310,1067],[12,757,353,466,216],[377,855,386,369,609],[787,859,444,341,1000]];
const walkingFast12=()=>walking&&(keys.has('ShiftLeft')||keys.has('ShiftRight'));
const prints12=[],ripples12=[];
let stride12=0,foot12=false,roomStamp12='',lastRoom12=-5;
function tread12(p,d){
 const r=tale().room,id=r<0?'field'+state.area:'town'+r;
 if(roomStamp12!==id){roomStamp12=id;prints12.length=0;ripples12.length=0;stride12=0}
 if(!walking||d<.02||d>100)return;
 stride12+=d;if(stride12<(walkingFast12()?49:39))return;
 stride12=0;foot12=!foot12;
 const a=state.heading*Math.PI/4,shift=foot12?5:-5;
 const ground=r>0||r===0&&p.y>461&&p.y<753?'木':weather8()===2||r<0&&state.area===5?'雪':[1,3].includes(weather8())?'雨':'石';
 footprintSound12(ground,foot12);
 prints12.push({x:p.x+shift*Math.cos(a),y:p.y+shift*Math.sin(a),a,at:t,ground,id});
 if(prints12.length>34)prints12.shift();
 if(ground==='雨')ripples12.push({x:p.x,y:p.y,at:t,id});
 if(ripples12.length>12)ripples12.shift()
}
function printLayer12(){
 const c=ctx,r=tale().room,id=r<0?'field'+state.area:'town'+r;c.save();
 for(const p of prints12){
  const age=t-p.at,snow=p.ground==='雪',rain=p.ground==='雨';
  if(id!==p.id||age>(snow?6:rain?1.5:.52))continue;
  c.save();c.translate(p.x,p.y);c.rotate(p.a);
  if(snow||rain){
   c.globalAlpha=.62*(1-sat(age/(snow?6:1.5)));ellipse(c,0,-2,3.6,5,snow?'#465e85':'#183b4d',snow?'#ecffff88':null);ellipse(c,0,4.7,2.8,2.4,'#31466c')
  }else if(!eco75&&p.ground!=='木'){
   c.globalAlpha=.39*(1-sat(age/.52));for(let i=-2;i<=2;i++)ellipse(c,i*age*14,age*23-2*Math.cos(i),1.2+age*2,1.3,'#f3dfad')
  }
  c.restore()
 }
 for(const p of ripples12){
  const age=t-p.at;if(id!==p.id||age>.74)continue;c.globalAlpha=.67*(1-age/.74);
  ellipse(c,p.x,p.y,4+38*age,2+14*age,null,'#d7faff',1.2);
  for(let i=0;i<9;i++){const x=Math.sin(i*2.4)*37*age,y=age*age*123-age*(47+i*4);if(y<0)ellipse(c,p.x+x,p.y+y,1.3,2.7,'#d7faff')}
 }
 c.restore()
}
function cape12(c,h,hero,gait,run){
 if(eco75||gait===0||gait===4)return;
 const gust=Math.sin(t*3.2),swing=walking?Math.sin(walkTime*11):Math.sin(t*2),span=run?.76:walking?.58:.43;
 c.save();c.scale(h,h);
 for(let j=0;j<2;j++){
  const y=-.64+.044*j,k=span*(j?.81:1);
  c.beginPath();c.moveTo(-.06,y);
  for(let n=0;n<=20;n++){const x=n/20;c.lineTo(-.05-k*x,y+(.19-(run?.12:0))*x+.065*x*Math.sin(4*x+t*4.1+j*1.8)+x*gust*.048)}
  c.lineTo(-.05-k*.91,y+.19+.052*swing);
  for(let n=20;n>=0;n--){const x=n/20;c.lineTo(-.05-k*x,y+.034+(.19-(run?.12:0))*x+.065*x*Math.sin(4*x+t*4.1+j*1.8)+x*gust*.048)}
  c.closePath();c.fillStyle=j?['#74142a','#d6699c','#3d659c','#9e2020'][hero]:['#e0423c','#f2a7c9','#c1d8ff','#ee5835'][hero];c.fill();c.lineWidth=.006;c.strokeStyle='#ffe7a6aa';c.stroke()
 }
 c.restore()
}
function fallen12(u,pos,age){
 if(age<.28)return;
 const c=ctx,k=sat((age-.28)/.32),h=pos.h*.84;shadow(pos.x,pos.y,h*.32);
 stamp(images.salute,[u.id*443+2,476,440,405],pos.x,pos.y-h*(.39+.06*k),h,h*.92,.82*k);
 if(u.status.seal)ring(pos.x,pos.y,h*.23,'#b3c8fb')
}
function salute12(b){
 const dead=!b.allies.some(living);
 return '<div class="cheer12 '+(dead?'rest12':'')+'">'+b.allies.map((a,j)=>'<i aria-label="'+a.name+'" style="--shift:'+j*.105+'s;background-position:'+a.id*100/3+'% '+(dead?'100':'0')+'%"></i>').join('')+'</div>'
}
function flash12(f,x,y,h){
 if(f.skip||f.s!==normal||battle.actor.foe)return;
 const actor=battle.actor.id,u=f.time-f.hit,d=windowFx(u,-.25,.29,.17);
 if(!d)return;
 const c=ctx;c.save();c.translate(x,y-h*.54);c.scale(h,h);c.globalAlpha=d;c.globalCompositeOperation='lighter';
 const color=['#8cffca','#ffa8dc','#97deff','#ffb348'][actor];
 c.strokeStyle=color;c.lineWidth=.014;
 for(let j=0;j<6;j++){
  c.save();c.rotate(.7-u*4-.07*j);
  if(actor===3)ellipse(c,.03,0,.58-j*.04,.58-j*.04,null,color,.01);
  else if(actor===2){c.beginPath();c.moveTo(-.08,0);c.quadraticCurveTo(.45,-.56,.79,.06);c.quadraticCurveTo(.31,.17,-.08,0);c.stroke()}
  else if(actor===1)ellipse(c,.37,0,.23,.056,'#ffc3d358',color,.009);
  else{c.beginPath();c.arc(0,0,.62-j*.035,-1.15,.82);c.stroke()}
  c.restore()
 }
 c.restore()
}
