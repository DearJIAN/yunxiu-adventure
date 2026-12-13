'use strict';
const cast8=['沈听澜','林月棠','沈婆婆','顾伯','石九','阿锦','苏禾','阿满','谢寒川','陆昭宁'];
const aims8=['回临水客栈，听一场旧梦','下楼向沈婆婆问安','出城采两株月露草','回客栈把草药交给婆婆','去听竹涧寻找呼救的姑娘','取得青龙印，去星髓洞寻玉','把古玉带回镇务堂','玉佩之谜 · 序章已结'];
function initStory8(s){
 const a=s.story||{},room=Number.isInteger(a.room)?clamp(a.room,-1,8):-1;
 s.story={room,pos:room>=0?project8([a.pos?.x,a.pos?.y].every(Number.isFinite)?a.pos:{x:384,y:360},room):{x:765,y:424},
  recover:!!a.recover,hunting:!!a.hunting,paid:!!a.paid,day:lifeNum(a.day),phase:Math.min(lifeNum(a.phase),7),bond:Math.min(99,lifeNum(a.bond)),choice:!!a.choice,box:!!a.box,mist:!!a.mist,friend:!!a.friend,night:!!a.night,child:!!a.child,hunt:Math.min(3,lifeNum(a.hunt)),fog:!!a.fog,
  history:Array.isArray(a.history)?a.history.filter(x=>typeof x==='string'&&x.length<220).slice(-140):[]}
}
const escape8=s=>s.replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;');
function reward8(name,text,cash,dust){
 stock().cash+=cash;state.dust+=dust;save();chime();
 modal('gift8','行记 · '+name,'<div class="prize8">'+glyph(15)+'</div><p>'+text+'</p><h3 class="gold">铜钱 +'+cash+'　 星砂 +'+dust+'</h3><div class="actions">'+(tale().phase===7?btn('book9','查看章节'):btn('journal8','查看行记'))+btn('close','收下',true)+'</div>')
}
let chat8=null;
function dialog8(who,lines,finish,options=[]){
 clearWalk8();chat8={who,lines,finish,options,index:0,auto:false};lineShow8()
}
function face8(id,sad,focus){
 if(id>=8)return '<figure class="'+(focus?'on8':'')+'"><div style="background:url('+faces[id-6]+') center/cover"></div><figcaption>'+cast8[id]+'</figcaption></figure>';
 const i=id*2+Number(sad);
 return '<figure class="'+(focus?'on8':'')+'"><div style="background-position:'+i%4*100/3+'% '+Math.floor(i/4)*100/3+'%"></div><figcaption>'+cast8[id]+'</figcaption></figure>'
}
function lineShow8(){
 const d=chat8,[speaker,text,sad=false]=d.lines[d.index];d.text=text;d.elapsed=0;
 modal('chat8','云桥 · 人间事','<div class="duo8">'+face8(0,!speaker&&sad,!speaker)+face8(d.who,!!speaker&&sad,!!speaker)+'</div><section id="words8"><strong>'+cast8[speaker?d.who:0]+'</strong><p id="say8"></p></section><div class="actions">'+btn('auto8',d.auto?'停止自动':'自动播放')+btn('skip8','跳过对白')+btn('next8','继续　›',true)+'</div>');
 $('words8').onclick=next8;
}
function chatTick8(dt){
 if(mode!=='chat8'||!chat8||chat8.done)return;
 const d=chat8;d.elapsed+=dt;
 const str=d.text.slice(0,Math.floor(d.elapsed*cps24()));
 if($('say8').textContent!==str)$('say8').textContent=str;
 if(d.auto&&d.elapsed>d.text.length/cps24()+1.6)next8()
}
function next8(skip=false){
 const d=chat8;if(mode!=='chat8'||!d||d.done)return;
 if(skip!==true&&d.elapsed<d.text.length/cps24()){d.elapsed=d.text.length/cps24();return}
 d.index=skip===true?d.lines.length:d.index+1;
 if(d.index<d.lines.length)return lineShow8();
 d.done=true;
 if(!d.options.length)return choose8(0);
 $('say8').textContent=d.lines.at(-1)[1];
 $('panel').querySelector('.actions').innerHTML=d.options.map((s,i)=>btn('pick8_'+i,s,!i)).join('')
}
function choose8(i){
 const d=chat8;if(!d?.done)return;
 const h=tale().history;
 for(const [k,str] of d.lines)h.push(cast8[k?d.who:0]+'　'+str);
 if(d.options[i])h.push('抉择　'+d.options[i]);
 tale().history=h.slice(-140);chat8=null;closePanel();d.finish?.(i);save()
}
function speak8(n,r){
 const a=tale();
 if(n===2&&a.phase===1)return dialog8(n,[[1,'听澜，把窗推开。今早那只燕子又衔来一根蓝线。'],[0,'我昨夜梦见桥断了，有人站在水下，叫我别回头。',true],[1,'又是这个梦……先替婆婆跑一趟吧。去听泉谷采两株月露草，趁鲜回来。',true]],()=>{a.phase=2;flash('行记已更新 · N 追踪月露草')});
 if(n===2&&(a.phase===2||a.phase===3)&&stock().leaf>=2)return dialog8(n,[[1,'叶尖还挂着水。把草药分成两包，另一包给听竹涧的采药人。'],[0,'竹涧都封了三年了，谁还会去？',true],[1,'昨晚有人借了你娘的伞。她走时问我，七百年前的路还在不在。',true]],()=>{stock().leaf-=2;a.phase=4;reward8('伞上旧痕','听竹涧里传来一声短笛。按 N 接续追踪。',60,20)});
 if(n===3&&a.phase===6)return dialog8(n,[[1,'让我看清楚……玉背这行小字，是你母亲教我刻的。',true],[0,'可那块石碑已经立了七百年。',true],[1,a.choice?'你和月棠一同来的？也罢，钥匙交给两个人保管。':'你一个人藏着这样的秘密，未免太辛苦了。'],[1,'去北边看看吧。竹海里的灯，今夜会再亮一次。']],()=>{a.phase=7;reward8('第一章 · 竹海惊变',a.choice?'两人共守一诺。月棠送你一袋星砂。':'顾伯替你把古玉缝进了衣襟。',150,a.choice?100:60)});
 if(!r){
  if(n===7&&!a.child)return dialog8(7,[[1,'我家的风筝掉进桥底下了！',true],[0,'先别下水，我去找根竹竿。'],[1,'捞上来啦！给你这个。起雾时桥心会发光，可别告诉别人。']],()=>{a.child=true;reward8('纸鸢','阿满把最后一枚压岁钱也塞给了你。',12,15)});
  if(n===3&&!a.night&&night8())return dialog8(3,[[1,'夜里灯芯总是灭，你能给我两块青晶矿，镇住这阵风吗？',true]],()=>{if(stock().ore<2)return flash('夜巡委托 · 带两块青晶矿再来');stock().ore-=2;a.night=true;reward8('守夜人','桥上六盏河灯一一点亮。',110,25)});
  if(n===1&&a.phase>=5&&!a.friend)return dialog8(1,[[1,'桥下的水声和我家乡一样。你也听见那支曲子了吗？'],[0,'小时候娘在织机旁唱过。',true],[1,a.box?'原来你已找到那张图样。能陪我把河灯放进水里吗？':'旧宅里还有一张河灯图样。找到它，我们再来。']],()=>{if(!a.box)return;a.friend=true;a.bond+=2;reward8('月棠 · 灯影','一盏河灯漂向远山。林月棠好感 +2。',50,40)});
  if(n===4||n===6||n===5)return dialog8(n,[[1,voices[n-2]]],()=>shop(n-2));
  return dialog8(n,[[1,n===1?'竹林里还藏着一条老路，得有人记得它。':'水里有两个月亮，一个留给你。']])
 }
 return dialog8(n,[[1,voices[n-2],n===3],[0,['我想歇歇脚。','今晚还有什么差事？','让我看看刚出炉的成品。','今天可有新货？','我带了些新采的草药。'][n-2]]],()=>shop(n-2))
}
function goal8(){
 if(street())return;if(tale().phase===7)return plotMark9();
 if(tale().phase===4&&state.area===3)return {type:21,id:-81,x:764,y:604};
 if(tale().phase===5&&state.area===4)return {type:21,id:-82,x:774,y:666}
}
function sceneEvent8(){if(current9())return perform9();
 const a=tale();
 if(a.phase===4)return dialog8(1,[[1,'别过来！竹叶背后还有一只青芽灵。',true],[0,'靠着我，先把血止住。'],[1,'那把伞……你是沈家的人？',true]],()=>beginFight({type:5,n:1,size:2,rescue:true,guest:1}));
 if(a.phase===5)return dialog8(1,[[1,'看，洞口有一道新裂纹。你手里的伞柄，正好能抵进去。'],[0,'石缝里竟然有块玉，背面刻着……沈听澜。',true],[1,'这洞口七百年前就封死了。怎么可能？',true]],()=>{a.phase=6;reward8('七百年','古玉渐暖。回镇务堂向顾伯问个明白。',80,50)})
}
function rescue8(){
 const a=tale();a.phase=5;a.recover=true;syncParty();save();
 dialog8(1,[[1,'多谢。我叫林月棠。这一路我都在找一块刻着人名的玉。'],[0,'刚才的笛声，是你吹的？'],[1,'那是我娘留下的曲子。你愿意和我一起进星髓洞吗？',true]],i=>{a.recover=false;a.choice=i===0;a.bond+=i?1:3;joinCard(1,()=>reward8('竹下初逢','月棠好感 +'+(i?1:3)+'。启动两座机关，循密道取青龙印。',60,25))},['把梦告诉她，一起寻玉','暂时保密，替她探路'])
}
function log8(history=false){
 const s=tale(),row=(kind,name,info,key,action)=>'<div class="line7"><div><b>'+kind+' · '+name+'</b><small>'+info+'</small></div>'+(key?btn(key,action||'追踪'):'<span class="mint">已完成</span>')+'</div>';
 const page=(s.phase===7?row('问道长生',current9()?.name||'长歌已尽',current9()?.title||'查看结局','book9','章节')+row('序章','云桥旧梦','已结',null):row('主线','云桥旧梦',aims8[s.phase],s.phase<7?'follow8':'',s.phase?'追踪':'开始序章'))+
 row('春宴','一盏人间',joined20()+' / 7　·　云桥七席','home20','请帖簿')+
   row('同伴','四时同游',solved14()+' / 4　·　专属招式与往事','pavilion14','去同游')+
 row('支线','镇务堂',stock().quests.filter(x=>x===2).length+' / 7 已交付','board8','委托簿')+
 row('悬赏','山野除祟','战胜三队野怪　'+Math.min(3,s.hunt)+'/3',s.hunt>=3?'':'bounty8',s.hunting?'寻敌':'揭榜')+
 row('奇遇','纸鸢','白天去长街西侧找阿满',s.child?'':'child8')+
 row('夜巡','守夜人','入夜带两块青晶矿找顾伯',s.night?'':'night8')+
 row('人物','月棠 · 灯影','好感 '+s.bond+'　竹涧救人后带旧信在白天相见',s.friend?'':'friend8')+
 row('隐藏','织户旧信','在南街旧宅里找一只木匣',s.box?'':'box8')+
 row('隐藏','雾中拾珠','雾天去桥心寻找微光',s.mist?'':'mist8')+
 row('奇遇','雾中来客','大雾时野外妖群的首领会化作雾灵',s.fog?'':'fog8');
 modal('log8','行记 · '+(history?'对白回顾':'云桥旧梦'),'<div class="list7">'+(history?s.history.map(x=>'<p>'+escape8(x)+'</p>').join('')||'<p>还没有结束的对话记录。</p>':page)+'</div><div class="actions">'+btn(history?'journal8':'history8',history?'任务日志':'对白回顾')+btn('time8','候时')+btn('close','继续游历',true)+'</div>')
}
function look8(id){
 populate8();const q=sites8().find(o=>o.id===id);
 if(q)aimFor8(q);else flash('此刻未见踪影，点击时辰候时')
}
function guide8(k){
 const s=tale();closePanel();
 if(k==='follow8'){if(s.recover)return rescue8();
  if(!s.phase){enter8(3,{x:318,y:271});return dialog8(2,[[1,'听澜，醒醒。楼下的茶都凉啦！'],[0,'又是那座桥。水下的人，到底是谁？',true],[1,'用方向键走到门边，按空格出门。也可以直接点金色的地名。']],()=>{s.phase=1;flash('下楼找沈婆婆 · 按 N 查看行记')})}
  if(s.phase===3&&stock().leaf<2)s.phase=2;if(s.phase===1||s.phase===3||s.phase===6||s.phase===2&&stock().leaf>=2){
   const target=s.phase===6?4:1;
   if(s.room===target)return look8('npc'+person8[target]);
   if(s.room===3||s.room===2)return look8('back');
   enter8(0);return look8('door'+target)
  }
  if(street())enter8(-1);
  if(s.phase===2){if(state.area!==0)travel(0);return lifeAction('hunt19')}
  if(s.phase===7)return trace9();if(s.phase===4||s.phase===5){
   const area=s.phase===4||!hasSeal(3)?3:4;
   if(state.area!==area)enterRealm(area);
   return track(goal8()||goalObject())
  }
 }
 if(k==='board8'){shopIndex=1;return ledger()};
 if(['bounty8','fog8'].includes(k)){
  if(k==='bounty8')s.hunting=true;
  if(street())enter8(-1);save();
  if(k==='fog8'&&weather8()!==4)return waitMenu8();
  const enemy=mobs.find(x=>!x.asleep&&x.type!==7);return enemy?track(enemy):flash('等待妖群刷新或前往另一境')
 }
 if(k==='box8'&&s.room===8)return aimFor8({id:'box',x:151,y:288});
 enter8(0);
 if(k==='box8')return look8('door8');
 if(k==='mist8'&&weather8()!==4||k==='night8'&&!night8()||['friend8','child8'].includes(k)&&night8())return waitMenu8();
 look8(({child8:'npc7',night8:'npc3',friend8:'npc1',mist8:'mist'})[k])
}
function storyAction8(k){
 if(k==='storyJump8'&&mode==='lab'&&inLab){
 const p=val75('plot'),s=tale();s.phase=p;state.chronicle={step:0,decisions:{},ending:0};s.recover=false;s.choice=false;s.bond=p>=5?1:0;s.history=[];
 if(p===3)stock().leaf=Math.max(2,stock().leaf);
 closePanel();if(p===1)enter8(3);else if(p===3)enter8(1);else if(p===6)enter8(4);else travel(p===4?3:p===5?4:0);flash('已切换 · '+aims8[p]);return true
 }
 else if(k.startsWith('gps8_')){closePanel();if(tale().room!==0)enter8();look8('door'+k.slice(5))}else if(k==='exit8')enter8(-1);else if(k==='walk8')enter8();
 else if(k==='time8')waitMenu8();
 else if(k.startsWith('wait8_'))changeHour8(+k.at(-1));
 else if(k==='journal8'||k==='history8')log8(k==='history8');
 else if(k==='auto8'){chat8.auto=!chat8.auto;$('panel').querySelector('[data-do=auto8]').textContent=chat8.auto?'停止自动':'自动播放'}
 else if(k==='skip8'||k==='next8')next8(k==='skip8');
 else if(k.startsWith('pick8_'))choose8(+k.at(-1));
 else if(['follow8','board8','fog8','child8','night8','friend8','box8','mist8','bounty8'].includes(k))guide8(k);
 else return false;
 return true
}
$('story8').onclick=$('tasks8').onclick=()=>log8();
