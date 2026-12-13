'use strict';
// 名称、规则、敌方首位、人数、推荐等级、三星行动目标、通关留下的证词。
const trials13=[
 ['引灯','第一盏灯怕风。每位队员的首次攻击造成双倍伤害。',5,2,1,4,'“那孩子一边跑一边数灯，数到第九十九盏就停了。”'],
 ['拂火','炽羽反弹群攻。每击中一只，施术者损失自身精上限的 5%。',6,3,2,6,'“胆小么？不。她把最后一盏提起来了，要借一点火。”'],
 ['惜烛','每次耗神施术后再失去 8 神。普攻额外回 16 神。',4,4,3,8,'“借火的人总要留下一样东西。她掏了半天口袋。”'],
 ['长明','每名敌人第三次行动后自焚，各对全队造成 32% 上限伤害。',6,4,4,8,'“我说留个名字就成。她说名字有用，得留给别人。”'],
 ['照影使','左右灯侍每次行动给使者恢复 14% 精。它们还在时，使者所受直接伤害减七成。',7,3,6,16,'“那她拿什么来换？她留了一条路，一条回家的路。”'],
 ['暗流','每次我方行动后被潮水推迟三成。用防御借力，下一动只需一半时间。',4,2,2,5,'“倒悬海里的鱼从不翻身。翻过来就看见故乡了。”'],
 ['春汛','海水使敌我双方的水、雷术伤害加倍。防好寒息，别让队友被定住。',4,4,3,7,'“那孩子偏要游到最深的地方，问我水底是不是还有一座城。”'],
 ['潮音','连续用同一属性的仙术会被吸收，改换属性。普攻会清除回声。',5,3,4,9,'“城是有的。里头的人做梦时，会替岸上的人走另一条路。”'],
 ['双生','两只潮灵共命。第一只倒下后，若接下来两次我方行动未击败另一只，它就会复生。',6,2,5,10,'“她说有一天，要把两个自己带回去。一个认亲，一个认路。”'],
 ['海市蜃主','每次行动后换五行。顺克伤害翻倍，逆克只能造成四成。每第三次行动掀起大潮，防御可避。',7,1,7,13,'“那天来了两个人。她们都认得我，只有一个记得自己的名字。”']
];
const free13=i=>i%5===0||arc13().marks[i-1]>0;
const stars13=n=>'★'.repeat(n)+'☆'.repeat(3-n);
const enterTest13=(i,hard=false)=>{
 if(!trials13[i]||!free13(i)||hard&&!arc13().marks[i])return;
 const [,,type,size,n]=trials13[i];
 closePanel();beginFight({test13:i,hard13:hard,type,size,n:Math.max(n,state.lv)})
};
function prepare13(b){
 cycleBattle13(b);
 const i=b.o.test13;if(i==null)return;
 b.route13={id:i,count:0,last:-1,wake:0,dead:null};
 const n=b.o.n;
 for(const u of b.allies){u.hp=u.max;u.mp=u.cap}
 b.foes.forEach((x,j)=>{
  delete x.trait;delete x.badge;delete x.skill;
  if(x.king){x.name=trials13[i][0];x.guardian13=i;}
  if(i===4&&j)x.name=['','左灯侍','右灯侍'][j];
  if(i===8)x.name=j?'昼潮':'夜潮';
  const strength=[.8,1.12,1.64,2.9,1.27,1.25,2.13,2.3,2.17,2.65][i];
  x.hp=x.max=Math.round(strength*(x.king?360+100*n:66+41*n)*(j&&i!==8?.85:1));
  x.atk=Math.round((x.king?25:11)+n*(x.king?5.3:4.6));
  if(i===9)x.atk=Math.round(x.atk*1.48);if(i===4)x.atk=Math.round(x.atk*1.18);x.def=n;x.spd=(x.king?113:87)+n*1.7-j*3;x.next=period(x);
  if(i===9)x.el=2;
  if(b.o.hard13){x.hp=x.max=Math.round(x.max*1.7);x.atk=Math.round(x.atk*1.3);x.spd=Math.round(x.spd*1.1);x.next=period(x)}
 })
}
function damage13(b,u,x,f,amount){
 if(b.o.stars19)return damage19(u,x,f,amount);
 const r=b.route13;if(!r)return amount;
 const s=f.s;
 switch(r.id){
  case 0:if(!u.foe&&!u.struck13)return amount*2;break;
  case 4:if(x.king&&b.foes.slice(1).some(living))return amount*.3;break;
  case 6:if(s.el===0||s.el===2)return amount*2;break;
  case 7:if(!u.foe&&s.el>=0&&s.el===r.last){if(f.hits===1)pop(x,'吸收','#86ebea');return 0}break;
  case 9:if(x.foe){const k=factor(s.el,x.el);if(k>1)return amount*2;if(k<1)return amount*.4}
 }
 return amount
}
function wound13(x,fraction,why){
 if(!x.hp||state.god&&!x.foe)return;
 const n=Math.ceil(x.max*fraction),guarded=Math.min(x.shield,n);x.shield-=guarded;
 const amt=Math.min(x.hp,n-guarded);hurt10(x,amt);pop(x,why+(amt?' −'+amt:' 护盾'),'#ffbc94')
}
function after13(b,u,f){
 const r=b.route13;if(!r)return;
 const i=r.id,s=f.s,old=r.dead;
 if(!u.foe){
  r.count++;
  if(b.o.hard13&&r.count%6===0&&b.foes.some(living)){
   if(r.count===30)r.timeout=true;else b.allies.forEach(a=>wound13(a,.15,'残灯'))
  }
  if(!f.skip){
   if(s.power)u.struck13=true;
   if(i===1&&s.target==='all')wound13(u,.05*f.targets.length,'拂火');
   if(i===2){
    if(s.cost){u.mp=Math.max(0,u.mp-8);pop(u,'烛 −8','#cedaff')}
    if(s===normal)healUnit(u,0,16)
   }
   if(i===7&&s.power)r.last=s.el??-1;
  }
 }else if(u.hp){
  if(i===3&&u.turns>=3&&!f.skip){hurt10(u,u.hp);b.allies.filter(living).forEach(a=>wound13(a,.32,'灯灭'))}
  if(i===4&&!u.king&&!f.skip){const m=b.foes[0];if(m.hp){const add=Math.min(m.max-m.hp,Math.ceil(m.max*.14));m.hp+=add;if(add)pop(m,'续灯 +'+add,'#ffe197')}}
  if(i===9){u.el=(u.el+1)%5;pop(u,disciplines[u.el]+'潮',spiritColors[u.el])}
 }
 if(i===8&&b.foes.filter(living).length===1){
  if(!old){r.dead=b.foes.find(x=>!x.hp);r.wake=2}
  else if(!u.foe&&!--r.wake){
   old.hp=Math.ceil(old.max*.38);old.next=b.now+period(old);old.status={};old.shield=0;r.dead=null;pop(old,'还潮','#83ffe0')
  }
 }
}
function actionDelay13(b,u,f){
 if(!u.foe&&debug75('instant'))return .01;
 return period(u)*(b.route13?.id===5&&!u.foe?(f.s.guard?.5:1.3):1)
}
function status13(b){
 const r=b.route13;if(!r)return '';
 const i=r.id,desc=i===7?'回声 · '+(r.last>=0?disciplines[r.last]:'无'):i===8&&r.dead?'还潮剩 '+r.wake+' 动':i===3?'灯灭前 '+Math.min(...b.foes.filter(living).map(x=>Math.max(0,3-x.turns)),3)+' 动':i===9?'下波大潮 · '+(3-(b.foes[0].turns-(b.actor===b.foes[0]?1:0))%3):'战诀看规则';
 return '<div class="wave13">'+trials13[i][0]+'　'+desc+'　'+(b.o.hard13?'残灯 '+r.count+'/30　灼伤 '+(6-r.count%6):r.count+'/'+trials13[i][5]+' 动')+'</div>'
}
function result13(won,lost){
 if(battle.o.hard13)return hardDone13(battle,won,lost);
 const b=battle,r=b.route13,d=arc13(),i=r.id,q=trials13[i],n=Number(!b.stats.outs)+Number(r.count<=q[5])+1;
 const first=!d.marks[i],extra=Math.max(0,n-d.marks[i]),before=total13();
 let loot='';
 if(won){
  d.marks[i]=Math.max(d.marks[i],n);d.best[i]=Math.min(d.best[i]||9999,r.count);
  if(extra){const a=extra*35;state.dust+=a;loot='星砂 +'+a}
  if(first){stock().cash+=80;loot+='　铜钱 +80'}
  if(before<15&&total13()>=15){const id=suits[16].ids[2];gainGear(id);loot+='　九曜 · '+gear[id][0]}
  if(before<30&&total13()===30){gainGear(suits[17].ids[0]);loot+='　应龙 · '+gear[suits[17].ids[0]][0]}
  chime()
 }
 endBattle();
 modal('trialDone13',q[0]+' · '+(won?'破境':lost?'灯尽':'暂离'),(won?'<div class="starRow13">'+stars13(n)+'</div><p>'+q[6]+'</p><p class="gold">'+(loot||'本关星等奖励已领取')+'</p>':'<p>'+q[1]+'</p>')+'<p>本次出手 '+r.count+' 次　队员倒下 '+b.stats.outs+' 次　·　已还原精、神与丹药</p><div class="actions">'+btn('hub13','归潮录')+btn('floor13_'+i,'关卡详情')+btn('test13_'+i,'重试',!won)+(won&&i%5!==4?btn('floor13_'+(i+1),'下一关',true):won?btn('floor13_'+(i===4?5:0),'另一处秘境',true):'')+'</div>')
}
function stage13(b){
 const sea=b.route13.id>=5,img=images.tides,w=Math.max(W,H*1.62),h=H*.858;
 ctx.drawImage(img,0,sea?513:1,1536,510,(W-w)/2,0,w,h);
 ctx.drawImage(img,0,sea?1016:504,1536,6,(W-w)/2,h,w,H-h);
 ctx.fillStyle=sea?'#10344939':'#240f1527';ctx.fillRect(0,0,W,H);
 for(let i=0;i<38;i++){
  const a=(i*.618+b.clock*.016)%1,x=W*a,y=H*((i*.37+b.clock*(sea?.04:-.037)+800)%1);
  ctx.save();ctx.translate(x,y);ctx.rotate(i+b.clock*2);ctx.globalAlpha=.6+.33*Math.sin(i+b.clock*2.2);
  ellipse(ctx,0,0,3+i%3,1.6,sea?'#fff1fe':'#ffd17c');ctx.restore()
 }
}


function hard13(i){
 if(!arc13().marks[i])return;
 const d=arc13(),n=d.expert[i];
 modal('tides13','残灯 · '+trials13[i][0],'<div class="scene13 banner13 art13_'+Math.floor(i/5)+'"><small>残灯已破 '+d.expert.filter(Boolean).length+' / 10</small><b>'+(n?'最佳 '+n+' 动':'孤灯未灭')+'</b></div><p>满状态入战。敌方精提升 70%，攻击提升 30%，身法提升 10%。我方每行动六次，全队受一次上限 15% 的灼伤，可用护盾抵挡。第 30 动结束前必须击败全部敌人。</p><p class="gold">'+(n?'此关首胜奖励已领取。可再挑战，刷新纪录。':'首次破关可得 '+gems11[i%5][0]+'宝石一颗，星砂 100。')+'</p><p>残灯单独计分，不影响归燕与结局。</p><div class="actions">'+btn('floor13_'+i,'普通关卡')+btn('hardGo13_'+i,'挑灯一试',true)+'</div>')
}
function hardDone13(b,won,lost){
 const r=b.route13,d=arc13(),i=r.id,prev=d.expert[i];
 if(won){
  if(!prev){state.dust+=100;estate().gems[i%5]++;chime()}
  d.expert[i]=Math.min(prev||999,r.count)
 }
 endBattle();
 modal('trialDone13',trials13[i][0]+' · '+(won?'挑灯成功':r.timeout?'灯火已尽':lost?'未破残灯':'暂离残灯'),'<div class="starRow13">'+d.expert.filter(Boolean).length+' / 10</div><p>'+(won?(!prev?'获得 '+gems11[i%5][0]+'宝石 × 1　星砂 +100':r.count<prev?'刷新纪录！':'最佳 '+prev+' 动'):'在第 6、12、18、24 动前展开护盾，再将合击留给最后一程。')+'</p><p>我方行动 '+r.count+' / 30　已还原战前状态</p><div class="actions">'+btn('hub13','归潮录')+btn('floor13_'+i,'普通关卡')+btn('hardGo13_'+i,'再试一次',true)+'</div>')
}


function sentinel13(u,x,y,size,alpha,acting){
 const sea=u.guardian13===9,tm=battle.clock,shot=acting?sat(battle.fx.time/battle.fx.len):0;
 const lunge=Math.sin(Math.PI*shot),beat=tm*(sea?2.2:3.5);
 const h=size*1.09,w=h*(sea?.98:.905),dx=x-lunge*size*.17,dy=y-h*.57+Math.sin(beat)*size*.048;
 ctx.save();ctx.globalAlpha=alpha;
 const tint=sea?'#bfeeff':'#ffb541';
 for(let j=0;j<11;j++){
  const p=(tm*.46+j*.618)%1;
  ctx.globalAlpha=alpha*.7*Math.sin(Math.PI*p);const a=tm*(sea?-.67:.86)+j*2.4;
  ellipse(ctx,dx+Math.cos(a)*(.42+p*.2)*w,dy+Math.sin(a)*h*.4,1+p*2.1,1+p*2.1,tint);
 }
 ctx.restore();
 stamp(images.guardians,sea?[773,134,760,796]:[0,90,762,842],dx,dy,w,h,alpha,Math.cos(beat)*.033-.14*lunge);
 if(acting)magic(sea?7:1,dx-w*.36,dy-h*.08,w*1.22,w*1.22,.6*lunge,tm)
}

