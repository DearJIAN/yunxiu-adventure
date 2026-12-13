'use strict';
// 进度门：玩法系统随主线推进逐个开启，判定只读序章 phase 与正传 step，不新增进度计数。
// phase 5 为听竹涧救下林月棠，phase 7 为序章已结；step 为正传已完成幕数（第 1 章 0–4，第 2 章 5–9，
// 第 3 章 10–14，第 4 章 15–19，第 5 章 20–25，第 6 章 26–30，第 7 章 31–34）。
// 老存档没有 progress 字段，首次加载标记 legacy 并全部开启，绝不回退已解锁内容。
// 开发者模式与实景教学不拦。云桥镇是序章发生地、曲集在封面即可打开，两者不设门。
const gateTable={
 team:{phase:5,name:'队伍与仙术',hint:'与林月棠同行后开启'},
 journal:{phase:7,name:'图鉴',hint:'完成序章后开启'},
 realm:{phase:7,name:'四象秘境',hint:'完成序章后开启'},
 grow:{phase:7,name:'修行',hint:'完成序章后开启'},
 book:{phase:7,name:'章节',hint:'完成序章后开启'},
 house:{step:10,name:'洞府',hint:'推进主线至《幽谷寻踪》后开启'},
 fish:{step:10,name:'垂钓',hint:'推进主线至《幽谷寻踪》后开启'},
 album:{step:10,name:'留影',hint:'推进主线至《幽谷寻踪》后开启'},
 frost:{step:15,name:'寒渊',hint:'谢寒川入队后开启'},
 manuals:{step:15,name:'十二心诀',hint:'谢寒川入队后开启'},
 tides:{step:20,name:'归潮',hint:'陆昭宁入队后开启'},
 sail:{step:20,name:'潮生六屿',hint:'陆昭宁入队后开启'},
 spire:{step:26,name:'九重星阙',hint:'推进主线至《五灵归墟》后开启'},
 case:{step:26,name:'雨夜灯谜',hint:'推进主线至《五灵归墟》后开启'},
 feast:{step:31,name:'一盏人间',hint:'推进主线至《天痕再现》后开启'},
 seasons:{step:31,name:'四时同游',hint:'推进主线至《天痕再现》后开启'},
 theatre:{step:31,name:'灯影拾年',hint:'推进主线至《天痕再现》后开启'}
};
// 面板按钮 data-do 到进度门的映射，供 ui.js 的统一分发拦截。
const gateActions={
 sea16:'sail',sport17:'fish',files18:'case',spire19:'spire',home20:'feast',album21:'album',foyer25:'theatre',team:'team',grow9:'grow',
 nav15_journal:'journal',nav15_growBtn:'grow',nav15_raid10:'frost',nav15_estate11:'house',nav15_loop13:'tides',nav15_companions14:'seasons'
};
// 探索界面快捷键到进度门的映射，供 main.js 在分发前拦截。战斗中的同名键（仙术、倍速、合击）不受影响。
const gateKeys={
 Digit5:'theatre',Digit6:'manuals',Digit7:'album',Digit8:'feast',Digit9:'spire',
 KeyE:'seasons',KeyK:'tides',KeyF:'house',KeyR:'frost',KeyU:'grow',KeyJ:'realm',
 KeyT:'team',KeyL:'journal',KeyY:'book',KeyX:'case',KeyZ:'fish',KeyV:'sail'
};
// HUD 按钮 id 到进度门的映射，未开启时隐藏按钮。
const gateButtons={
 partyBtn:'team',realmBtn:'realm',journal:'journal',growBtn:'grow',
 raid10:'frost',estate11:'house',loop13:'tides',companions14:'seasons'
};
function gateOpenFor(s,key){
 const g=gateTable[key];
 if(!g)return true;
 return g.phase?(s.story?.phase||0)>=g.phase:(s.chronicle?.step||0)>=g.step
}
function initProgress(s){
 const p=s.progress,legacy=p?p.legacy===true:true;
 // seen 记录已提示过的开启系统；旧档首次见到时把已开启的都记为已提示，不补发通知。
 const seen=Array.isArray(p?.seen)?p.seen.filter(k=>gateTable[k]):legacy?Object.keys(gateTable):Object.keys(gateTable).filter(k=>gateOpenFor(s,k));
 s.progress={v:1,legacy,seen};
 return s
}
function gateOpen(key){
 if(!gateTable[key]||inLab||guide15||state.progress?.legacy)return true;
 return gateOpenFor(state,key)
}
// 系统新开启时在探索界面提示一次；奖励弹窗等面板打开期间先排队，回到探索再提示。
let pendingUnlocks=[];
function checkUnlocks(){
 if(inLab||guide15||state.progress?.legacy)return;
 const seen=state.progress.seen||(state.progress.seen=[]);
 const fresh=Object.keys(gateTable).filter(k=>gateOpen(k)&&!seen.includes(k));
 if(fresh.length){seen.push(...fresh);pendingUnlocks.push(...fresh);save()}
 if(mode==='field'&&pendingUnlocks.length){
  const names=pendingUnlocks.map(k=>gateTable[k].name);pendingUnlocks=[];
  flash('新开启：'+names.join('、')+' · 按 O 查看百事',4200)
 }
}
// 操作手册章节与系统同门：未开启系统的章节不出现在手册里。
const lessonGates=[null,null,null,'team','realm',null,'grow','book','frost','house','tides','seasons',null,'sail','fish','case','spire','feast','album','manuals',null,null,'theatre'];
function lessonOpen(i){
 const g=lessonGates[i];
 return !g||gateOpen(g)
}
// 装备库剧透控制：未拥有的高品质装备随主线逐步显形，已拥有的永远可见。
function gearQualityCap(){
 if(inLab||guide15||state.progress?.legacy)return 5;
 if((state.story?.phase||0)<7)return 1;
 const step=state.chronicle?.step||0;
 return step<10?2:step<15?3:step<20?4:5
}
function gateFlash(key){
 const g=gateTable[key];
 if(g)flash(g.name+'尚未开启 · '+g.hint)
}
// 入队节奏：沈听澜独行开局，林月棠序章救下后同行，谢寒川、陆昭宁在各自章节结束后入队。
// 章节高潮战中伙伴先以客将助战（beginFight 的 guest），章后正式入队。
function joinedHeroes(s=state){
 if(inLab||guide15||s.progress?.legacy)return [0,1,2,3];
 const joined=[0];
 if((s.story?.phase||0)>=5)joined.push(1);
 if((s.chronicle?.step||0)>=15)joined.push(2);
 if((s.chronicle?.step||0)>=20)joined.push(3);
 return joined
}
// 出战队伍只含已入队伙伴，领队在首位，缺员时按入队顺序补齐至三人。
function syncParty(s=state){
 const joined=joinedHeroes(s);
 if(!joined.includes(s.hero)){s.hero=joined[0];s.wear=s.builds[s.hero]}
 s.party=[s.hero,...(Array.isArray(s.party)?s.party:[]),...joined].filter((h,i,a)=>joined.includes(h)&&a.indexOf(h)===i).slice(0,3);
 return s.party
}
