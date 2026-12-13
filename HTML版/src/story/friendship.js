'use strict';
function seasonKey14(c){
 if(c==='KeyE'&&['field','pavilion14'].includes(mode)){mode==='field'?pavilion14():closePanel();return true}
 if(mode==='pastime14'&&round14?.h===2&&/^Digit[1-5]$/.test(c)){miniMove14('ding',+c.at(-1)-1);return true}
 if(c==='Escape'&&['visit14','seasonBook14'].includes(mode)){pavilion14();return true}
 if(c==='Escape'&&['scene14','pastime14'].includes(mode)){visit14(owner14());return true}
 return false
}
function seasonAction14(key){
 const [k,x,y,z]=key.split('_'),i=Number(x),j=Number(y),h=owner14();
 switch(k){
  case 'pavilion14':pavilion14();break;
  case 'visit14':visit14(i);break;
  case 'clue14':inspect14(h,i);break;
  case 'start14':episode14(h);break;
  case 'decide14':choose14(i);break;
  case 'continue14':forward14();break;
  case 'skip14':forward14(true);break;
  case 'back14':episode14(h,'replay');break;
  case 'branch14':episode14(h,'branch');break;
  case 'play14':minigame14(h,i);break;
  case 'mini14':miniMove14(x,j,+z);break;
  case 'skillBook14':skillBook14(state.hero);break;
  case 'gear14':skillBook14(i);break;
  case 'set14':if(season14(i).opened.includes(j)){season14(i).path=j;save();skillBook14(i);chime()}break;
  case 'fill14':
   if(inLab&&mode==='lab'){
    for(const a of state.seasons){a.step=7;a.clues=[0,1,2];a.opened=[0,1]}
    save();pavilion14();flash('测试档 · 四时招式已全开')
   }break;
  default:return false
 }
 return true
}
function enterSeason14(h){
 const q=seasons14[h];
 if(season14(h).step!==5)return;
 closePanel();beginFight({outing14:h,n:state.lv,size:[2,3,2,3][h],type:q.type})
}
function initDuel14(b){
 const h=b.o.outing14;
 b.arts14=[];
 if(h==null)return;
 const q=seasons14[h],leader=b.foes[0],n=state.lv;
 for(const u of b.allies){u.hp=u.max;u.mp=u.cap}
 b.foes.forEach((x,j)=>{
  delete x.trait;delete x.skill;
  x.hp=x.max=Math.round((j?72:186)+n*(j?29:68));
  x.atk=(j?10:19)+4*n;x.def=n;x.spd=(j?89:107)+n*2;x.next=period(x)
 });
 leader.local14=h;leader.name=q.boss;leader.el=q.el;
 leader.badge=['偷香客行动后夺走我方每人 3 神，普攻回神。','逐香蝶出手时散播蝶粉，治疗或净化可以应对。','山灵抵挡首轮攻势，护盾破后全力出手。','锁江客身旁的水灵每行动一次，就会为它补上薄盾。'][h];
 if(h===2)shield(leader,.27)
}
function seasonTurn14(b,u,f){
 if(!u.foe||f.skip||b.o.outing14==null)return;
 const h=b.o.outing14,leader=b.foes[0];
 if(leader===u&&h===0)for(const x of b.allies.filter(living)){x.mp=Math.max(x.mp-3,0);pop(x,'偷香 −3','#ffcca6')}
 if(leader===u&&h===1){const x=weakest(b.allies.filter(living));if(x){x.status.poison=2;pop(x,'蝶粉','#98ffaf')}}
 if(leader!==u&&leader.hp&&h===3)shield(leader,.08)
}
function settle14(won,lost){
 const h=battle.o.outing14,a=season14(h);
 if(won&&a.step===5)a.step++;
 endBattle();visit14(h,won?'云开雾散。听一听'+people[h]+'最后的心意。':lost?'这回没能过关。重试不会消耗丹药。':'战前状态已还原，随时都能再来。');
 if(won)chime()
}
const unique14=h=>h!=null&&h<4&&season14(h)?.step===7&&!battle?.o.demo?skills14[h][season14(h).path]:null;
function sideMove14(b,u,ready){
 const s=unique14(u.id);if(!s)return '';
 const reason=blocked(s,u);
 return '<button class="move14" data-ui="move14" title="'+s.name+' · '+s.desc+'" '+(!ready||reason?'disabled':'')+'><b>'+s.name+'</b> <small>'+(reason||'Z　'+s.cost+' 神')+'</small></button>'
}
function launch14(b){
 if(!onDuty(b)||b.guide||b.interlude||b.list10)return;
 const s=unique14(b.actor.id);if(s&&!blocked(s))cast(s)
}
function ai14(b,u,low){
 const s=unique14(u.id);if(!s||blocked(s))return false;
 const down=b.allies.some(x=>!x.hp),some=b.allies.some(x=>x.status.ice||x.status.poison||x.status.seal);
 if(s.heal&&!(down&&s.target==='revive'||low.hp<low.max*.48||some&&s.clean))return false;
 if(s.haste&&u.turns>1&&b.allies.every(x=>x.shield>0))return false;
 if(s.power&&b.foes.length===1&&s.target==='all'&&b.foes[0].hp<b.actor.atk)return false;
 if(s.power&&s.target!=='all')cast(s,b.foes.filter(living).sort((x,y)=>y.hp-x.hp)[0]);
 else cast(s);
 return !!b.fx
}
function field14(b){
 const h=b.o.outing14,src=images.courts14,w=Math.max(W,1.31*H);
 ctx.drawImage(src,768*(h%2)+1,Math.floor(h/2)*512+1,766,510,(W-w)/2,0,w,H);
 ctx.fillStyle='#0013222c';ctx.fillRect(0,0,W,H);
 const color=seasons14[h].color;
 for(let i=0;i<40;i++){
  const cycle=b.clock*(h===1?.67:.096),k=(cycle+i*.772)%1;
  ellipse(ctx,W*((i*.328+.04*Math.sin(i+k*4))%1),H*k,1.8,h===1?7:2.7,color+'ac')
 }
}
$('companions14').onclick=pavilion14;


const sprites14=[[20,10,582,570],[622,8,610,578],[25,586,573,642],[608,621,646,584]];
function animal14(u,x,y,size,alpha,acting,pose){
 const h=u.local14,r=sprites14[h],air=h===1,c=battle.clock;
 const d=acting?battle.fx.time/battle.fx.len:0,zoom=Math.sin(d*3.1416);
 const height=size*(air?1.1:1.06),width=r[2]/r[3]*height,base=y-height*.5;
 const a=Math.sin(c*(air?4:2.4))*(air?.065:.014);
 stamp(images.locals14,r,x-(u.king?.12:0)*zoom*width,base-height*(a+(air?.065:0)),width,height,alpha,a*.64+(pose===2?.09:0));
 if(acting&&zoom>.02)magic([2,6,7,4][h],x-width*.34,base,width*1.12,width*1.12,.46*zoom,c)
}
function companionIcon14(h){
 return '<i class="mobFace" style="background-image:var(--locals14);background-size:200% 200%;background-position:'+(h%2*100)+'% '+(Math.floor(h/2)*100)+'%"></i>'
}

