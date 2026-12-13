'use strict';
function scenic20(i,inner='',cls=''){
 return '<div class="art20 '+cls+'" style="--picture:var(--'+(i<4?'loom20':'wish20')+');--left:'+i%2*100+'%;--top:'+Math.floor(i%4/2)*100+'%">'+inner+'</div>'
}
function remembered20(i){
 const t=tales20[i],source=i===6?book9().ending:book9().decisions[vows13[i]];
 return book9().step>vows13[i]?t.reply[source]||t.reply[0]:'我们这儿，下雨天借伞不收钱。只是你还伞的时候，得讲一个路上的故事。'
}
function home20(){
 const cards=tales20.map((t,i)=>{
  const row=doors20().rows[i],paid=row.end>=0,open=can20(i);
  return '<button class="'+(open?'':'locked20')+'" data-do="'+(open?'place20_'+i:'until20_'+i)+'">'+scenic20(i)+'<span><b>'+t.name+'</b><small>'+(paid?'已赴约 · '+t.gift:open?cast8[t.who]+'　'+(row.solved?'待商量':row.seen===7?t.task:'待寻访'):'待完成「'+scenes9[vows13[i]].title+'」')+'</small></span></button>'
 }).join('');
 modal('home20','一盏人间','<div class="summer20"><span>云桥春宴　·　已邀 '+joined20()+' / 7</span><small>你在问道长生做过的抉择，故人都还记得。</small></div><div class="invites20">'+cards+'<button data-do="feast20">'+scenic20(7)+'<span><b>桃花入席</b><small>'+(joined20()===7?'赴宴 · 七人同席':'再请 '+(7-joined20())+' 位故人')+'</small></span></button></div><div class="actions">'+btn('book9',tale().phase<7?'去做序章':'查看主线')+btn('help20','图解')+btn('close','回到旅途',true)+'</div>')
}
function place20(i,m=-1){
 if(!Number.isInteger(i)||!tales20[i]||!can20(i))return home20();
 guest20=i;mark20=m;
 const t=visit20(),row=space20(),complete=row.end>=0;
 const pins=t.spots.map(([x,y,name],j)=>'<button aria-label="'+name+'" style="left:'+x+'%;top:'+y+'%" data-do="look20_'+j+'" class="point20 '+(row.seen&(1<<j)?'found20':'')+(j===m?' hot20':'')+'">'+(j+1)+'</button>').join('');
 const desc=m===-1?t.intro:'【'+t.spots[m][2]+'】'+t.spots[m][3];
 const actions=complete?btn('letter20','重读请帖',true):row.solved?btn('decision20','商量',true):row.seen===7?btn('frame20',t.task,true):'<span class="sub">寻访 '+(row.seen.toString(2).split('1').length-1)+' / 3</span>';
 modal('place20',t.name,scenic20(i,pins+'<strong>'+t.site+'</strong>','view20')+'<div class="words20"><p>'+desc+'</p></div><div class="speaker20">'+face8(t.who,false,true)+'<p>'+remembered20(i)+'</p></div><div class="actions">'+btn('home20','请帖簿')+actions+'</div>')
}
function decision20(){
 const r=space20(),q=visit20();if(!r.solved)return place20(guest20);if(r.end>=0)return letter20();
 modal('choose20','有一事请教',scenic20(guest20,'','stripe20')+'<div class="speaker20">'+face8(q.who,false,true)+'<p>'+q.voice+'</p></div><div class="actions">'+q.options.map(([a],j)=>btn('choose20_'+j,a)).join('')+'</div><p class="sub">写好请帖就不能改了。你的选择会出现在春宴上。</p>'+btn('home20','稍后再写'))
}
function letter20(){
 const q=visit20(),r=space20();if(r.end<0)return;
 const [choice,reply]=q.options[r.end];
 modal('letter20',q.gift,scenic20(guest20,'','stripe20')+'<div class="paper20"><small>'+cast8[q.who]+'　·　'+choice+'</small><p>'+reply+'</p><span>已赠星砂 18　铜钱 60　'+(r.help?'同伴相助':r.moves+' 步')+'</span></div><div class="actions">'+btn('home20','请帖簿')+(joined20()===7?btn('feast20','赴春宴',true):btn('book9','主线章节',true))+'</div>')
}
function banquet20(i=-1){
 if(joined20()<7){flash('七张请帖备齐便可开席');return}
 const a=doors20();table20=i;
 if(!a.served){a.served=true;state.dust+=155;stock().cash+=360;save();chime()}
 const endings=['桥头的灯一明一暗。大家把桌子抬到了桥头，陪守灯人一起守岁。','一阵风来，老渡口的两株柳树把影子投进汤碗。','七个人都从自家窗上拆了一截蓝线，合在一起，刚好够串起一桌的灯。','一双手捞葱，一双手添葱。婆婆扭头笑道，连面都要坨了，你们俩还没吵完！'];
 const title=i<0?'桃花入席':cast8[tales20[i].who]+'　·　'+tales20[i].gift;
 const text=i<0?endings[book9().ending]:tales20[i].options[a.rows[i].end][2];
 const row=tales20.map((q,j)=>'<button data-do="seat20_'+j+'" class="'+(j===i?'chosen20':'')+'">'+face8(q.who,false,true)+'</button>').join('');
 const petals=Array.from({length:15},(_,j)=>'<i style="left:'+j*6.4+'%;animation-delay:-'+j*1.33+'s;animation-duration:'+(6+j%4)+'s"></i>').join('');
 modal('feast20',title,'<div class="banquet20">'+petals+'<p>'+text+'</p></div><div class="guests20">'+row+'</div><p class="sub">点一位客人，听听他们的近况。首次开席赠星砂 155、铜钱 360。</p><div class="actions">'+btn('home20','请帖簿')+btn('seat20_'+(i===6?-1:i+1),i===6?'回到春宴':'下一席',true)+btn('close','告别')+'</div>')
}
function lanternAction20(key){
 const [k,val]=key.split('_');if(!k.endsWith('20'))return false;
 const n=+val,r=space20();
 if(k==='home20')home20();
 else if(k==='help20')manual(17);
 else if(k==='lab20'&&inLab){tale().phase=7;tale().recover=false;book9().step=scenes9.length;for(const j of vows13)book9().decisions[j]??=0;save();home20()}
 else if(k==='until20'&&mode==='home20')modal('ask20','故人尚未归来','<p>完成主线「'+scenes9[vows13[n]].name+' · '+scenes9[vows13[n]].title+'」的抉择后，这位故人就会出现在请帖簿。</p><div class="actions">'+btn('home20','请帖簿')+btn('book9','查看主线',true)+'</div>');
 else if(k==='place20')place20(n);
 else if(k==='look20'&&mode==='place20'&&visit20().spots[n]){r.seen|=1<<n;save();note(440+n*74,.18);place20(guest20,n)}
 else if(k==='frame20'){assist20=-1;frame20()}
 else if(k==='cell20'&&mode==='frame20')move20(n);
 else if(k==='reset20'&&mode==='frame20'&&!r.solved){r.grid=design20(guest20);r.moves=0;assist20=-1;save();frame20()}
 else if(k==='hint20'&&mode==='frame20'&&!r.solved){assist20=nudge20();frame20()}
 else if(k==='ask20'&&mode==='frame20')modal('skip20','请同伴帮忙？','<p>同伴会替你完成余下的机关，故事和奖励都保留。</p><div class="actions">'+btn('frame20','再试一会')+btn('skip20','请同伴代劳',true)+'</div>');
 else if(k==='skip20'&&mode==='skip20'&&r.seen===7){r.solved=r.help=true;save();decision20()}
 else if(k==='decision20')decision20();
 else if(k==='choose20'&&mode==='choose20'&&r.solved&&r.end===-1&&[0,1].includes(n)){
  r.end=n;state.dust+=18;stock().cash+=60;save();chime();letter20()
 }
 else if(k==='letter20')letter20();
 else if(k==='feast20')banquet20();
 else if(k==='seat20'&&mode==='feast20'&&n>=-1&&n<=6)banquet20(n);
 else return false;
 return true
}
function keys20(e,c){
 if(e.repeat)return false;
 if(c==='Digit8'&&mode==='field'&&!guide15){home20();return true}
 if(!atHome20())return false;
 if(c==='Escape'){
  if(mode==='home20')closePanel();
  else if(mode==='frame20'||mode==='choose20')place20(guest20);
  else if(mode==='skip20')frame20();
  else home20();
  return true
 }
 if(mode==='frame20'&&/^Digit[1-9]$/.test(c)){move20(+c.at(-1)-1);return true}
 if(mode==='place20'&&/^Digit[1-3]$/.test(c))return lanternAction20('look20_'+(+c.at(-1)-1));
 if(mode==='feast20'&&/^Digit[1-7]$/.test(c)){banquet20(+c.at(-1)-1);return true}
 return false
}
