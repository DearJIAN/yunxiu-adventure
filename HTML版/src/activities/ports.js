'use strict';
// 各岛专产的进价固定，卖价随潮汐、里程和偏好变化。出售时不计算同港套利。
const cargo16=['雪花盐','桃笺','灯油','云锦','赤砂','夜明珠'],price16=[12,16,22,24,30,42],fav16=[1,3,0,5,2,4];
const load16=()=>seaData16().cargo.reduce((v,n)=>v+n,0),hold16=()=>[4,7,10][seaData16().ship];
function sell16(i,j,day=seaData16().day){
 if(i===j)return price16[i];
 return price16[i]+Math.round(dist(bays16[i],bays16[j])*.014)+(fav16[i]===j?11:0)+(day*5+i*9+j*3)%8
}
const fig16=(n)=>'<i class="token16" style="background-position:'+n%3*50+'% '+(n>2?100:0)+'%" aria-hidden="true"></i>';
const scene16=i=>'<div class="isle16" style="background-position:'+i%2*100+'% '+Math.floor(i/2)*50+'%"></div>';
function port16(i){
 if(!Number.isInteger(i)||dock16()?.i!==i)return sea16();
 const s=seaData16(),q=bays16[i],beat=current16(),here=beat?.place===i;
 island16=i;
 if(i!==s.last){s.day++;s.last=i}
 if(!s.visits.includes(i)){s.visits.push(i);s.coins+=12;chime()}
 save();
 const next=here?btn('beat16',beat.name+'　›',true):beat?btn('follow16','下一站 · '+bays16[beat.place].name,true):btn('voyage16','回顾灯火',true);
 modal('port16',q.name,scene16(i)+'<div class="lead14"><span>第 '+(s.day+1)+' 潮　·　'+hulls16[s.ship]+'</span><span>'+s.coins+' 银贝　'+load16()+' / '+hold16()+' 舱</span></div><p>'+q.desc+'</p><div class="actions">'+btn('market16','港市 · '+cargo16[i])+btn('order16',s.marks.includes(i)?'船邮 · 已投':'船邮委托')+btn('sport17','垂钓')+btn('voyage16','航海志')+'</div><div class="actions">'+btn('sea16','登船离岸')+next+'</div>')
}
function market16(msg=''){
 const s=seaData16(),i=island16,capacity=hold16(),free=capacity-load16(),max=Math.min(free,Math.floor(s.coins/price16[i]));
 const rows=s.cargo.map((v,j)=>!v?'':'<li><div><b>'+cargo16[j]+' × '+v+'</b><small>单价 '+sell16(j,i)+'　·　'+(i===j?'原价退货':'每件赚 '+(sell16(j,i)-price16[j]))+'</small></div>'+btn('sell16_'+j,'出售 '+v+' 件')+'</li>').join('');
 modal('market16',bays16[i].name+' · 港市','<div class="lead14"><span>银贝 '+s.coins+'</span><span>货舱 '+load16()+' / '+capacity+'</span></div><div class="goods16"><strong>'+cargo16[i]+'</strong>　每件 '+price16[i]+' 银贝<p>'+bays16[fav16[i]].name+' 收购价高。现在启航，下一潮预计每件可卖 '+sell16(i,fav16[i],s.day+1)+' 银贝。</p>'+(max?btn('buy16_1','买一件')+(max>1?btn('buy16_'+max,'买 '+max+' 件',true):''):'<small>'+(free?'银贝不足，可以打捞漂流瓶。':'舱位已满。')+'</small>')+'</div><ul class="hold16">'+(rows||'<li>空舱 · 买入本地特产，运到异地出售。</li>')+'</ul><p class="sub">'+(msg||'累计获利 '+s.profit+' 银贝　·　船坞可换新船')+'</p><div class="actions">'+btn('port16','返回港口')+btn('aim16_'+fav16[i],'运往'+bays16[fav16[i]].name,true)+'</div>')
}
function trade16(buy,n){
 const s=seaData16(),i=island16;if(mode!=='market16'||dock16()?.i!==i||!Number.isInteger(n))return;
 if(buy){
  if(n<1||n>hold16()-load16()||n*price16[i]>s.coins)return;
  s.coins-=price16[i]*n;s.cargo[i]+=n;save();note(369,.27);market16('已装船 · '+cargo16[i]+' × '+n)
 }else{
  const v=s.cargo[n];if(!v)return;
  const total=sell16(n,i)*v,profit=total-price16[n]*v;
  s.coins+=total;s.profit+=profit;s.cargo[n]=0;save();chime();market16('收到 '+total+' 银贝，获利 '+profit+' 银贝')
 }
}
function shipyard16(){
 const s=seaData16();
 const cards=hulls16.map((name,i)=>{
  const owned=s.level>=i,cost=[0,230,640][i];
  return '<div class="'+(i===s.ship?'own16':'')+'">'+fig16(i)+'<b>'+name+'</b><small>船速 '+[155,202,253][i]+'　舱位 '+[4,7,10][i]+'</small>'+
   (i===s.ship?'<p>航行中</p>':owned?btn('equip16_'+i,'换乘'):i===s.level+1?btn('equip16_'+i,cost+' 银贝',s.coins>=cost):'<p>先造云帆客</p>')+'</div>'
 }).join('');
 modal('dockyard16','听潮船坞','<div class="lead14"><span>现有 '+s.coins+' 银贝</span><span>累计商利 '+s.profit+'</span></div><div class="hulls16">'+cards+'</div><p>打捞、跑商、投递船邮和完成航程都能获得银贝。新船永久保留，仓位足够就能自由换乘。</p>'+btn('sea16','返回海上',true))
}
function chooseHull16(i){
 const s=seaData16();if(mode!=='dockyard16'||![0,1,2].includes(i)||i>s.level+1)return;
 if(load16()>[4,7,10][i])return flash('当前货物太多，先出售一些');
 if(i>s.level){const cost=[0,230,640][i];if(s.coins<cost)return flash('银贝还差 '+(cost-s.coins));s.level=i;s.coins-=cost}
 s.ship=i;save();chime();shipyard16()
}
const mail16=[
 ['柜上给阿九','你从家里带走的那块磨刀石，怎么垫在灯座下了？算了，盐船这趟给你送块新的。'],
 ['纸坊给木轮匠','去年欠的花笺我裁好了。你说你没日没夜地修轮子，没空看花，就把纸贴在窗上吧。'],
 ['阿九回信','港外那盏灯照不亮，我拿灯油来换。还有，垫在灯座下的是上上回的那块。'],
 ['木轮匠给渊中人','赶在雪前织完了这匹布，铺在石阶上，满天的星都能被它接住。'],
 ['守祠人给阿九','把这包砂烧进灯罩里，从海上看到的就是枫红了。让出远门的人知道，家乡已入秋。'],
 ['无名回函','我在海底捡到一颗眼泪。请替我送还给祠堂里那只缺了右眼的石狮。']
];
function mailMenu16(){
 const i=island16,s=seaData16(),n=fav16[i],done=s.marks.includes(i);
 modal('order16','船邮 · '+mail16[i][0],'<div class="letter16"><p>'+mail16[i][1]+'</p><small>寄往 '+bays16[n].name+'</small></div><p>'+(done?'船邮已寄出，收信人向你道谢。':'带一件本地的'+cargo16[i]+'交给信使，随下一班船寄出。得 48 银贝、12 星砂。')+'</p><div class="actions">'+btn('port16','返回港口')+(!done?s.cargo[i]?btn('send16','交给信使',true):btn('market16','去买'+cargo16[i],true):btn('aim16_'+n,'探望收信人',true))+'</div>')
}
function send16(){
 const s=seaData16(),i=island16;if(mode!=='order16'||s.marks.includes(i)||!s.cargo[i])return;
 s.cargo[i]--;s.marks.push(i);state.dust+=12;s.coins+=48;save();mailMenu16();chime()
}
