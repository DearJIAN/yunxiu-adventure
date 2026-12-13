'use strict';
const bounds19=[[5,38,452,418],[467,4,546,448],[1017,0,518,456],[0,480,516,526],[518,454,469,550],[987,475,548,528]];
function initStar19(b){
 if(!b.o.stars19)return;
 const r=climb19(),n=state.lv,stage=r.floor/8,scale=[1.02,1.9,3.25][r.rank]*(.84+.48*stage),d=spire19();
 b.herb19=r.herb;
 for(const u of b.allies){
  const [life,mana]=r.health[u.i];
  if(has19(0))u.atk*=1.2;
  if(has19(1))u.def*=1.28;
  if(has19(2))u.spd*=1.25;
  if(has19(5))u.v[5]+=28;
  if(has19(8))u.v[6]+=13;
  if(has19(9))u.max=Math.round(u.max*1.28);
  if(has19(12)){u.atk*=1.14;u.spd*=1.12}
  u.next=period(u)*(has19(10)?.55:1);
  u.hp=Math.max(1,Math.round(u.max*life/1000));u.mp=Math.min(u.cap,Math.round(u.cap*mana/1000)+(has19(16)?18:0));
  if(has19(4))shield(u,.22)
 }
 for(const x of b.foes){
  const i=x.star19=b.o.creatures[x.i],boss=x.king=!x.i&&b.o.stars19==='king';
  if(!d.bestiary.includes(i))d.bestiary.push(i);
  x.name=starMobs19[i][0];x.el=starMobs19[i][1];
  delete x.trait;delete x.skill;
  x.hp=x.max=Math.round((84+n*28)*scale*[.8,1,.93,1.23,1.26,1.4][i]*(boss?2.2:1));
  x.atk=Math.round((14+n*4)*(.91+stage*.55)*[1.05,1.83,2.65][r.rank]*[.65,.91,.87,1,1,1.3][i]);
  x.def=Math.round(n*scale);x.spd=[76,123,102,72,95,113][i]+n*2+r.rank*13;
  x.next=period(x);if(i===3)shield(x,.23)
 }
 b.log='第 '+(r.floor+1)+' 重 · '+floors19[r.floor]+'　'+starMobs19[b.foes[0].star19][2]
}
function damage19(u,x,f,a){
 if(u.foe)return a*(has19(15)?.85:1);
 if(has19(7)&&u.turns===1)a*=1.75;
 if(has19(13)&&x.hp*2<x.max)a*=1.48;
 if(has19(14)&&f.s.target==='foe')a*=1.27;
 return a
}
function intent19(u,turn){
 const i=u.star19,third=turn%3===0;
 const storm=third&&(i===2||i===5),bad=i===1&&turn%2===0?'poison':i===4&&third?'ice':'';
 return spell(starMobs19[i][3],u.el,0,'',storm?1.26:third?1.36:1,{target:storm?'all':'foe',heavy:third,hits:storm?3:1,bad,chance:bad?1:0})
}
function turn19(b,u,f){
 if(!b.o.stars19)return;
 const boss=b.foes[0];
 if(boss.star19===5&&living(boss)&&boss.hp*2<=boss.max&&!boss.fury19){
  boss.fury19=true;boss.atk*=1.32;boss.spd*=1.3;boss.next=b.now+(boss.next-b.now)/1.3;pop(boss,'蚀月','#ffd272',true)
 }
 if(!u.foe||f.skip||u.status.seal||!living(u))return;
 if(u.star19===3&&u.turns%3===0){shield(u,.15);pop(u,'重铸','#ffdeaa')}
 if(u.star19===0||u.star19===4&&u.turns%2===0){
  const pool=b.foes.filter(living);
  for(const x of u.star19===0?[weakest(pool)]:pool){
   const amt=Math.min(x.max-x.hp,Math.ceil(x.max*(u.star19===0?.09:.075)));
   if(amt){x.hp+=amt;pop(x,'+'+amt,'#a9ffcf')}
  }
 }
}
function doneStar19(win,lost=false){
 const r=climb19(),b=battle;
 if(!win){
  if(lost)r.pending='retry';
  endBattle();resume19();if(!lost)flash('已回到战前，丹药和体力已还原');return
 }
 const key=b.o.stars19,risk=key==='risk',gold=(risk?66:34)+(has19(11)?18:0);
 r.health=b.allies.map(x=>[Math.round(1000*x.hp/x.max),Math.round(1000*x.mp/x.cap)]);
 rest19(has19(17)?260:100,150);
 r.herb=b.herb19;r.path.push(key);r.gold+=gold;r.score+=(risk?130:key==='king'?180:80)*(r.rank+1);
 if(r.floor<8){r.pending='pick';makeOffer19(r,risk?4:3)}
 endBattle();
 if(r.floor===8)return up19();
 pick19();flash('战胜星灵 · 星铢 +'+gold)
}
function dome19(b){
 const src=images.sky19,w=Math.max(W,H*1.58),h=src.height/2;
 ctx.drawImage(src,0,climb19().floor>4?h+2:0,src.width,h-3,(W-w)/2,0,w,H);
 for(let j=0;j<55;j++){
  const t=(b.clock*.16+j*.326)%1,x=(W+j*137-t*W*.14)%W,y=H*(.5*t);
  ctx.strokeStyle='rgba(227,247,255,'+(.8*Math.sin(t*Math.PI))+')';ctx.lineWidth=1+j%2;
  ctx.beginPath();ctx.moveTo(x,y);ctx.lineTo(x+j%7,y-j%7*2);ctx.stroke()
 }
}
function spirit19(u,x,y,h,alpha,active,pose){
 const i=u.star19,k=battle.clock+u.i*2,t=active?Math.sin(Math.PI*battle.fx.time/battle.fx.len):0;
 const pulse=Math.sin(k*(i===0?5:2)),rect=bounds19[i],w=h*rect[2]/rect[3];
 stamp(images.guard19,rect,x-t*w*.22,y-h*(.5+pulse*(i===2?.085:.029)),w,h,alpha,pulse*.032+(pose===2?.076:0));
 if(active&&t>.02)magic([2,5,4,7,3,0][i],x-.34*w,y-.5*h,h*1.18,h*1.18,.48*t,k)
}
