'use strict';
const decor11=[
 ['听风案','品茶时获额外修为',0],['清心蒲团','静修额外获得 15 修为',0],
 ['迎客松','收获时多一株月露草',85],['照夜灯','炼丹时少消耗一株月露草',95],
 ['归去琴','静修时为同住者增加修为',125],['万山屏','每场胜利多积一缕灵气',140]
];
const placed11=i=>estate().slots.includes(i);
function decorArt11(i){
 return '<i class="prop11 kind'+i+'" style="background-position:'+i%3*50+'% '+(i>2?100:0)+'%"></i>'
}
const scenes11=['归舍','药圃','丹房','静修','布置','同住','藏珍'];
let facet11=0,socket11=0;
function indoors11(h){
 const guests=h.visitors.map((i,j)=>'<button title="'+people[i]+'" class="tenant11 at'+j+'" data-do="tea11_'+i+'"><img src="'+avatarFrame(0,true,i,state.builds[i]).cv.toDataURL()+'"><b>'+people[i]+'</b></button>').join('');
 const family=h.pets.map((p,i)=>p.caught?'<button class="pals11 p'+i+'" data-do="pet11_'+i+'">'+petIcon11(i)+'</button>':'').join('');
 const stuff=h.slots.map((i,j)=>'<button class="rest11 s'+j+(facet11===4&&j===socket11?' chosen11':'')+'" data-do="spot11_'+j+'" aria-label="布置'+(j+1)+'">'+(i<0?'<b>＋</b>':decorArt11(i))+'</button>').join('');
 const altar=h.altar.map(i=>'<button data-do="forge11_'+i+'">'+sigil(i)+'</button>').join('');
 const crop=h.pots.filter(v=>v===3).length;
 return '<div class="room11"><div class="sun11"></div><div class="wall11">'+altar+'</div>'+stuff+guests+family+
 '<button class="label11 a11" data-do="home11_1">药圃　'+crop+'/3</button><button class="label11 b11" data-do="home11_2">炼丹炉</button><button class="label11 c11" data-do="home11_6">藏珍阁</button><button class="label11 d11" data-do="home11_3">静修 · '+h.focus+'</button></div>'
}
function cottage11(n=0){
 facet11=n;const h=estate(),l=stock(),r=h.slots,leaf=placed11(3)?1:2,p=h.follows;
 const tabs=scenes11.map((s,j)=>'<button data-do="home11_'+j+'" class="'+(j===n?'in11':'')+'">'+s+'</button>').join('');
 let panel='';
 const hint=s=>'<p class="sub">'+s+'</p>';
 if(n===0)panel='<div class="foot11"><div><b class="gold">'+(p<0?'松下无人，只有泉声。':familiars[p][0]+'在窗边等你。')+'</b>'+hint('灵兽 '+h.pets.filter(a=>a.caught).length+'/6　同住 '+h.visitors.length+'/2　神器 '+h.altar.length+'/3　灵气 '+h.focus+'/6')+'</div><div class="actions">'+btn('pet11_'+Math.max(0,p),'灵兽谱',true)+btn('forge11_'+state.wear[0],'琢玉阁')+btn('tank17','观鱼池')+btn('close','离开')+'</div></div>';
 if(n===1)panel='<div class="actions">'+h.pots.map((x,j)=>control('plant11_'+j,['播种 · 5 钱','萌芽 · 1/3','含苞 · 2/3','收获月露草'][x],x===1||x===2||(!x&&l.cash<5))).join('')+control('water11','引灵浇灌 · 1 灵气',!h.focus||h.pots.every(x=>x===0||x===3))+'</div>'+hint('正式战每胜一次，灵草长一阶段。浇灌可让所有幼苗提前长一阶段。成熟可得 '+(placed11(2)?4:3)+' 株。');
 if(n===2)panel='<div class="actions">'+control('pill11','凝露丹 × 2 · 月露草 '+leaf,l.leaf<leaf)+control('panacea11','全队恢复 · 月露草 3',l.leaf<3)+control('nectar11','灵兽丹 · 草 2 矿 1',l.leaf<2||!l.ore||p<0||h.pets[p].xp>=270)+'</div>'+hint('凝露丹可在战斗中使用或喂养灵兽。灵兽丹炼成即喂给同行灵兽，成长 +45。');
 if(n===3)panel='<div class="actions">'+joinedHeroes().map(i=>control('sit11_'+i,people[i]+' · 静修',h.focus<1)).join('')+'</div>'+hint('每次消耗一缕灵气，获得 '+(placed11(1)?50:35)+' 修为。正式战斗胜利积攒灵气，最多存六缕。已静修 '+h.practice+' 次。');
 if(n===4)panel='<div class="decos11">'+decor11.map(([name,desc,cost],i)=>'<button class="'+(r[socket11]===i?'in11':'')+'" data-do="prop11_'+i+'">'+decorArt11(i)+'<b>'+name+'</b><small>'+(h.decor.includes(i)?r[socket11]===i?'收起':placed11(i)?'移到此处':'放置':cost+' 钱购置')+'</small></button>').join('')+'</div>'+hint('点击室内三个位置，再选器物。当前为'+['左席','中席','右席'][socket11]+'。'+(r[socket11]!==-1?decor11[r[socket11]][1]+'。':'')+'购买后自动摆放，替换的家具会收回。');
 if(n===5)panel='<div class="actions">'+joinedHeroes().map(i=>control('invite11_'+i,people[i]+(h.visitors.includes(i)?' · 送别':' · 邀请'),!h.visitors.includes(i)&&h.visitors.length>=2)).join('')+'</div>'+hint('至多两人同住。点屋内同伴读茶笺。首读或小坐花一缕灵气，增加修为和同队好感。');
 if(n===6){
  const list=state.owned.filter(i=>piece11(i).star);
  panel=list.length?'<div class="actions">'+list.map(i=>control('altar11_'+i,plusName(i)+(h.altar.includes(i)?' · 取回':' · 陈列'),!h.altar.includes(i)&&h.altar.length>=3)).join('')+'</div>'+hint('可同时陈列三件觉醒神器。陈列不影响穿戴。'):hint('尚无觉醒神器。先用龙鳞觉醒飞霜剑或橙、红装备，便能放入藏珍阁。')+btn('hall10','前往寒渊')+btn('forge11_'+state.wear[0],'查看装备')
 }
 modal('house11','栖云小筑','<div class="tabs11">'+tabs+'</div>'+indoors11(h)+'<div class="console11">'+panel+'</div>'+wallet())
}
function sprout11(){estate().pots=estate().pots.map(v=>v?Math.min(v+1,3):0)}
function benefit11(){
 const h=estate();h.focus=Math.min(6,h.focus+(placed11(5)?2:1));sprout11();
 if(h.follows>=0){const p=h.pets[h.follows];p.xp=Math.min(270,p.xp+10)}
}
function estateAction11(key){
 if(!/11(?:_|$)/.test(key))return false;
 const [k,val]=key.split('_'),i=Number(val),h=estate(),l=stock();let msg='';
 if(k==='house11'){cottage11();return true}
 if(k==='home11'&&scenes11[i]){cottage11(i);return true}
 if(cupsAction11(k,i)||petAction11(k,i)||craftAction11(k,i))return true;
 if(mode!=='house11')return false;
 if(k==='spot11'){socket11=i;cottage11(4);return true}
 if(k==='prop11'){
  if(!h.decor.includes(i)){
   if(!payment(decor11[i][2]))return flash('铜钱不足'),true;
   h.decor.push(i)
  }
  const curr=h.slots[socket11],prev=h.slots.indexOf(i);
  if(prev>=0)h.slots[prev]=-1;
  if(curr!==i)h.slots[socket11]=i;
  msg=curr===i?'已收起 '+decor11[i][0]:decor11[i][1]
 }else if(k==='plant11'){
  if(h.pots[i]===0&&payment(5)){h.pots[i]=1;msg='灵草已种下'}
  else if(h.pots[i]===3){
   const amount=placed11(2)?4:3;h.pots[i]=0;h.harvest++;l.leaf+=amount;msg='月露草 +'+amount
  }
 }else if(k==='water11'&&h.focus&&h.pots.some(x=>x===1||x===2)){h.focus--;sprout11();msg='灵草长了一阶段'}
 else if(k==='pill11'&&payment(0,placed11(3)?1:2)){l.brewed++;state.herb+=2;msg='凝露丹 +2'}
 else if(k==='panacea11'&&payment(0,3)){l.brewed++;restore();msg='全队精、神已满'}
 else if(k==='nectar11'&&h.follows>=0&&h.pets[h.follows].xp<270&&payment(0,2,1)){
  const p=h.pets[h.follows];p.xp=Math.min(270,p.xp+45);l.brewed++;msg='灵兽丹已炼成并喂服'
 }else if(k==='sit11'&&h.focus>0){h.focus--;h.practice++;const n=placed11(1)?50:35;trainee(i).xp+=n;
  if(placed11(4))for(const j of h.visitors)if(j!==i)trainee(j).xp+=10;
  msg=people[i]+' 静修 · 修为 +'+n
 }else if(k==='invite11'){
  if(h.visitors.includes(i))h.visitors=h.visitors.filter(x=>x!==i);
  else if(h.visitors.length<2)h.visitors.push(i);
  msg=people[i]+(h.visitors.includes(i)?' 搬进了小筑':' 回到了镇上')
 }else if(k==='altar11'&&piece11(i)?.star){
  if(h.altar.includes(i))h.altar=h.altar.filter(j=>j!==i);else if(h.altar.length<3)h.altar.push(i)
 }else return false;
 save();hud();cottage11(facet11);chime();if(msg)flash(msg);return true
}
$('estate11').onclick=()=>cottage11()
