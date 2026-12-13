'use strict';
const foe16=['赤甲将','牵潮绸鱼','守渊鲸'];
const tips16=[
 '赤甲先举盾，两只蟹将第三次行动会猛击。先用雷术克水，再逐个击破。',
 '绸鱼每次游动会从全队各取 3 神，每三次行动让一人陷入封印。可用普攻回神，火术能克风。',
 '鲸群每三次行动引发一次全体潮汐。首领未破盾时，护卫会替它续盾。击倒护卫或抢先击碎护盾。'
];
function raid16(i){
 if(current16()?.part!=='fight'+i)return;
 closePanel();beginFight({sea16:i,n:state.lv,trial:true,type:5,size:[2,1,3][i]})
}
function initRaid16(b){
 const i=b.o.sea16;if(i==null)return;
 for(const x of b.allies){x.hp=x.max;x.mp=x.cap}
 for(const x of b.foes){
  const n=state.lv,kind=i===2&&x.i?x.i-1:i;
  x.sea16=kind;x.name=foe16[kind];x.el=[2,1,4][kind];x.king=!x.i&&i===2;
  delete x.trait;delete x.skill;
  x.hp=x.max=Math.round((x.i?86:[172,286,287][i])+n*(x.i?27:[53,88,93][i]));
  x.atk=(x.i?10:[16,21,22][i])+4*n;x.def=n;x.spd=[91,133,105][kind]+n*2;x.next=period(x);
  if(kind===0||kind===2)shield(x,kind===2?.17:.12)
 }
 b.log=tips16[i]
}
function plans16(u,turn){
 const i=u.sea16,third=turn%3===0;
 if(i===0)return spell(third?'潮钳碎甲':'横沙',2,0,'',third?1.72:1,third?{hits:2,heavy:true}:{});
 if(i===1)return spell(third?'千丝结':'风掠银河',1,0,'',third?1.34:1.07,third?{bad:'seal',chance:1}:{hits:2});
 return spell(third?'星沉海底':'鲸尾拍浪',4,0,'',third?1.33:1.11,third?{hits:3,target:'all',heavy:true}:{})
}
function wake16(b,u,f){
 const i=b.o.sea16;if(i==null||!u.foe||f.skip)return;
 const boss=b.foes[0];
 if(u.sea16===1)for(const x of b.allies.filter(living)){x.mp=Math.max(0,x.mp-3);pop(x,'汲神 −3','#aae9ff')}
 if(i===2&&u!==boss&&living(boss)&&boss.shield){shield(boss,.04);pop(boss,'护潮','#bffbff')}
}
function finish16(win,lost){
 const i=battle.o.sea16,s=seaData16();
 if(win&&current16()?.part==='fight'+i){
  if(!s.fans.includes(i)){s.fans.push(i);s.coins+=60;state.dust+=25}
  endBattle();progress16();flash('海潮平息 · 银贝 +74　星砂 +25');return
 }
 endBattle();port16(island16);flash(lost?'船靠回了岸，丹药和体力已经还原。':'已撤离，可随时再战')
}
function deck16(b){
 const src=images.deck16,w=Math.max(W,H*1.55),h=src.height/2;
 ctx.drawImage(src,0,b.o.sea16===2?h+1:0,src.width,h-1,(W-w)/2,0,w,H);
 for(let j=0;j<48;j++){
  const v=(j*.317+b.clock*.21)%1,x=((j*113+b.clock*28)%W),y=H*(.48-v*.49);
  ctx.fillStyle='rgba(217,254,255,'+Math.sin(v*Math.PI)*.65+')';ctx.beginPath();ctx.arc(x,y,1+j%3,0,7);ctx.fill()
 }
}
function beast16(u,x,y,h,alpha,active,pose){
 const i=u.sea16,d=active?Math.sin(Math.PI*battle.fx.time/battle.fx.len):0,k=battle.clock+u.i*2;
 const w=h*(i===2?1.36:i===0?1.05:1.23);
 const pulse=Math.sin(k*(i===0?4:2)),up=i===0?.011:.068;
 const source=[[6,558,480,376],[521,540,498,448],[1026,522,504,466]][i];
 stamp(images.ships16,source,x-d*w*.17,y-h*(.5+up*pulse),w,h*(i===0?.85:.98),alpha,pulse*.04+(pose===2?.07:0));
 if(active&&d>.02)magic([2,5,7][i],x-.33*w,y-.5*h,h*1.2,h*1.2,.48*d,k)
}
