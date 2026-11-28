/* Lõi dùng chung của khu 06-calendar-notes (EVN, DAY): dữ liệu mẫu, kho trạng thái localStorage (tcnp-cn), ngày giờ, công việc.
   Không phải màn hình (tên bắt đầu bằng _). Cần nạp SAU core.js. */
(function(){
'use strict';
var D=TCN.data,P=TCN.params;
var CN=window.CN={};
function T(vi,en,ja){return TCN.t({vi:vi,en:en,ja:ja})}
CN.T=T;
function esc(s){return String(s==null?'':s).replace(/&/g,'&amp;').replace(/"/g,'&quot;').replace(/</g,'&lt;')}
CN.esc=esc;
CN.al=function(vi,en,ja){return 'aria-label="'+esc(vi)+'" data-al-vi="'+esc(vi)+'" data-al-en="'+esc(en)+'" data-al-ja="'+esc(ja)+'"'};
CN.ph=function(vi,en,ja){return 'placeholder="'+esc(vi)+'" data-ph-vi="'+esc(vi)+'" data-ph-en="'+esc(en)+'" data-ph-ja="'+esc(ja)+'"'};
CN.i=function(vi,en,ja){return '<span data-vi="'+esc(vi)+'" data-en="'+esc(en)+'" data-ja="'+esc(ja)+'">'+esc(vi)+'</span>'};
function pad(n){return (n<10?'0':'')+n}

/* ---------- Kho trạng thái chung giữa các trang (localStorage, có try/catch) ---------- */
var KEY='tcnp-cn',S;
function blank(){return {tasks:{},added:[],hist:{},shift:0,daily:{},decisions:[],agenda:{},pend:0,moved:0,day:0,evnote:{},mtg:null}}
function load(){var s=null;try{s=JSON.parse(localStorage.getItem(KEY)||'null')}catch(e){}S=Object.assign(blank(),s||{})}
CN.s=function(){return S};
CN.save=function(){try{localStorage.setItem(KEY,JSON.stringify(S))}catch(e){}};
CN.reset=function(){S=blank();CN.save()};
load();
window.addEventListener('storage',function(e){if(e.key===KEY){load();window.dispatchEvent(new Event('cn:change'))}});
CN.offline=function(){return P.offline==='1'};
CN.bumpPending=function(n){if(CN.offline()){S.pend=(S.pend||0)+(n||1);CN.save()}};

/* ---------- Ngày giờ (ngày mẫu cố định: Thứ Hai 26/10/2026) ---------- */
var WD={vi:['Chủ nhật','Thứ Hai','Thứ Ba','Thứ Tư','Thứ Năm','Thứ Sáu','Thứ Bảy'],en:['Sun','Mon','Tue','Wed','Thu','Fri','Sat'],ja:['日','月','火','水','木','金','土']};
var WDS={vi:['CN','T2','T3','T4','T5','T6','T7'],en:['S','M','T','W','T','F','S'],ja:['日','月','火','水','木','金','土']};
var MON=['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
CN.now='09:12';
CN.date=function(off){return new Date(2026,9,26+off)};
CN.wd=function(off,short){var d=CN.date(off).getDay();return (short?WDS:WD)[P.lang][d]};
CN.dm=function(off){var d=CN.date(off);return P.lang==='ja'?(d.getMonth()+1)+'月'+d.getDate()+'日':P.lang==='en'?MON[d.getMonth()]+' '+d.getDate():d.getDate()+'/'+(d.getMonth()+1)};
CN.day=function(off){var d=CN.date(off),w=CN.wd(off);return P.lang==='ja'?(d.getMonth()+1)+'月'+d.getDate()+'日('+w+')':P.lang==='en'?w+', '+MON[d.getMonth()]+' '+d.getDate():w+', '+d.getDate()+'/'+(d.getMonth()+1)};
CN.dayLong=function(off){var d=CN.date(off),w=CN.wd(off);return P.lang==='ja'?d.getFullYear()+'年'+(d.getMonth()+1)+'月'+d.getDate()+'日'+w+'曜日':P.lang==='en'?w+', '+MON[d.getMonth()]+' '+d.getDate()+', '+d.getFullYear():w+', '+d.getDate()+'/'+(d.getMonth()+1)+'/'+d.getFullYear()};
CN.hhmm=function(){var d=new Date();return pad(d.getHours())+':'+pad(d.getMinutes())};
CN.dueLbl=function(off){
  if(off==null)return T('Không hạn','No due date','期限なし');
  if(off===0)return T('Hôm nay','Today','今日');if(off===1)return T('Ngày mai','Tomorrow','明日');if(off===-1)return T('Hôm qua','Yesterday','昨日');
  return CN.day(off);
};
CN.mins=function(m){return P.lang==='ja'?m+'分':m+(P.lang==='en'?' min':' phút')};
CN.nm=function(id){var n=TCN.user(id).name.split(' ')[0];return P.lang==='ja'?n+'さん':n};
CN.who=function(id,sz){var u=TCN.user(id);return '<span class="cn-who">'+TCN.avatar(u,sz||'xs')+'<span>'+esc(u.name.split(' ')[0])+'</span></span>'};

/* ---------- Ghi chú chứa công việc ---------- */
var NOTES={
  e1:{vi:'Họp kế hoạch quý 4',en:'Q4 planning meeting',ja:'第4四半期の計画会議',go:'SCR-EVN-NOTE'},
  e1prev:{vi:'Họp kế hoạch quý 4 · 19/10',en:'Q4 planning meeting · Oct 19',ja:'第4四半期の計画会議 · 10月19日',go:'SCR-EVN-PREVIOUS'},
  daily:{vi:'Ghi chú hằng ngày',en:'Daily note',ja:'デイリーノート',go:'SCR-DAY-DAILY'},
  n3:{vi:'顧客インタビューまとめ',en:'顧客インタビューまとめ',ja:'顧客インタビューまとめ',go:'SCR-EDIT-NOTE'},
  n5:{vi:'Danh sách việc tuần này',en:'This week’s to-dos',ja:'今週のやること',go:'SCR-EDIT-NOTE'}
};
CN.noteName=function(id){var n=NOTES[id];return n?T(n.vi,n.en,n.ja):''};
CN.noteGo=function(id){return (NOTES[id]||{}).go||'SCR-EDIT-NOTE'};

/* ---------- Công việc (seed + ghi đè của người dùng) ---------- */
var SEED=[
 {id:'p1',text:'Soạn hợp đồng khung với Kuma',who:'u2',due:-2,note:'e1prev'},
 {id:'p2',text:'Xin ảnh sản phẩm từ Hà',who:'u6',due:-1,note:'e1prev'},
 {id:'t1',text:'Gửi báo giá cho Kuma',who:'u1',due:0,note:'e1'},
 {id:'t2',text:'Chốt phạm vi bản 1.0',who:'u2',due:0,note:'e1'},
 {id:'t7',text:'Chốt số lượng khách tiệc cuối năm',who:'u6',due:0,note:'daily'},
 {id:'t8',text:'Gọi lại anh Nam bên nhà in',who:null,due:0,note:'daily'},
 {id:'t5',text:'Cập nhật slide demo cho khách',who:'u6',due:1,note:'e1'},
 {id:'t4',text:'議事録を共有する',who:'u3',due:1,note:'n3'},
 {id:'t3',text:'Đặt phòng họp tuần sau',who:'u6',due:1,note:'n5',done:true,by:'u6',at:'08:40'},
 {id:'t6',text:'日本語UIの文言を確認する',who:'u3',due:11,note:'e1'}
];
CN.SEED=SEED;
CN.tasks=function(){
  return SEED.concat(S.added).map(function(t){var o=S.tasks[t.id];return o?Object.assign({},t,o):t}).filter(function(t){return !t.del});
};
CN.task=function(id){return CN.tasks().filter(function(t){return t.id===id})[0]};
CN.tasksOn=function(off){return CN.tasks().filter(function(t){return t.due===off})};
CN.patch=function(id,o){var cur=S.tasks[id]||(S.tasks[id]={});for(var k in o)cur[k]=o[k];CN.save()};
CN.setDone=function(id,done,by){
  var at=CN.hhmm();CN.patch(id,{done:done,by:by||'u1',at:at});
  (S.hist[id]=S.hist[id]||[]).push({act:done?'done':'undone',by:by||'u1',at:at});CN.bumpPending(1);CN.save();return at;
};
CN.addTask=function(o){
  var id='tn'+Date.now().toString(36)+Math.floor(Math.random()*99);
  var t={id:id,text:o.text,who:o.who||null,due:o.due==null?null:o.due,note:o.note||'e1',made:CN.hhmm()};
  S.added.push(t);CN.bumpPending(1);CN.save();return t;
};
CN.stamp=function(t){
  if(!t.done||!t.by)return '';
  var n=CN.nm(t.by);return T(n+' đã hoàn thành lúc '+t.at,n+' completed at '+t.at,n+'が'+t.at+'に完了');
};
CN.unstamp=function(id){
  var h=S.hist[id]||[],l=h[h.length-1];if(!l||l.act!=='undone')return '';
  var n=CN.nm(l.by);return T(n+' đã bỏ dấu lúc '+l.at,n+' unchecked at '+l.at,n+'が'+l.at+'に完了を解除');
};

/* ---------- Sự kiện theo ngày ---------- */
var EV_TUE=[
 {id:'e6',title:'Review giao diện tiếng Nhật',start:'10:00',end:'11:00',color:2,loc:'Zoom',note:false,attendees:['u1','u3','u6']},
 {id:'e7',title:'Ăn trưa với đối tác Kuma',start:'12:00',end:'13:30',color:6,loc:'Nhà hàng Sakura',note:false,attendees:['u1','u2']}
];
var EV_WED=[{id:'e8',title:'Workshop 日本語 UI',start:'14:00',end:'16:00',color:3,loc:'Phòng Sen · 3F',note:true,attendees:['u1','u3','u4']}];
CN.events=function(off){
  var list=[];
  if(off===0)list=D.events.map(function(e){var o=Object.assign({},e);if(e.id==='e1'){o.series=true;if(S.shift){o.start='09:30';o.end='10:30';o.shifted=true}}return o});
  else if(off===1)list=EV_TUE.slice();else if(off===2)list=EV_WED.slice();
  else if(off%7===0&&off<0&&off>=-28&&off!==-14)list=[{id:'e1-'+off,title:'Họp kế hoạch quý 4',start:'09:00',end:'10:00',color:1,loc:'Phòng Sen · 3F',note:true,attendees:['u1','u2','u3'],series:true,past:true}];
  else if(off===7)list=[{id:'e1-7',title:'Họp kế hoạch quý 4',start:'09:00',end:'10:00',color:1,loc:'Phòng Sen · 3F',note:false,attendees:['u1','u2','u3'],series:true}];
  return list;
};
CN.evColor=function(e){return 'var(--c'+(e.color||1)+')'};

/* ---------- Chuỗi họp lặp ---------- */
CN.SERIES=[
 {off:-28,note:true,dec:2,done:4,total:4,sum:{vi:'Chốt 3 mục tiêu quý 4, chia việc cho 3 nhóm.',en:'Set three Q4 goals and split work across three groups.',ja:'Q4の目標を3つ決め、3チームに分担。'}},
 {off:-21,note:true,dec:1,done:3,total:4,sum:{vi:'Rà tiến độ thiết kế, hoãn bản demo sang tuần sau.',en:'Reviewed design progress; demo moved to next week.',ja:'デザイン進捗を確認し、デモは翌週に延期。'}},
 {off:-14,note:false,dec:0,done:0,total:0,sum:{vi:'Tuần nghỉ lễ, chưa có ghi chú.',en:'Holiday week, no note yet.',ja:'休暇週のためノートなし。'}},
 {off:-7,note:true,dec:3,done:3,total:5,sum:{vi:'Chốt ngân sách, hẹn khách Kuma, còn 2 việc dở.',en:'Budget agreed, Kuma meeting set, 2 tasks still open.',ja:'予算確定、Kuma社との面会を設定。未完了タスクが2件。'}},
 {off:0,note:true,live:true,dec:0,done:0,total:0,sum:{vi:'Đang diễn ra.',en:'In progress.',ja:'進行中。'}},
 {off:7,note:false,future:true,dec:0,done:0,total:0,sum:{vi:'Chưa diễn ra.',en:'Not held yet.',ja:'未開催。'}}
];
CN.prevTasks=function(){
  var base=[{id:'p3',text:'Chốt ngân sách quý 4',who:'u1',done:true,by:'u1',at:'17:20'},{id:'p4',text:'Gửi lịch họp cho Kuma',who:'u2',done:true,by:'u2',at:'16:05'},{id:'p5',text:'Cập nhật bảng tiến độ',who:'u3',done:true,by:'u3',at:'11:40'}];
  return base.concat(SEED.filter(function(t){return t.id==='p1'||t.id==='p2'}).map(function(t){var o=S.tasks[t.id];return o?Object.assign({},t,o):t}));
};
CN.PREV_DEC=[
 {vi:'Ngân sách quý 4 giữ nguyên 120 triệu.',en:'Q4 budget stays at 120M VND.',ja:'Q4予算は1.2億ドンのまま。'},
 {vi:'Hẹn gặp Kuma ngày 26/10 lúc 11:30.',en:'Meet Kuma on Oct 26 at 11:30.',ja:'10月26日11:30にKuma社と面会。'},
 {vi:'Bản beta chuyển sang 15/12.',en:'Beta moves to Dec 15.',ja:'ベータ版は12/15に延期。'}
];

/* ---------- Dựng dòng công việc dùng chung ---------- */
CN.chk=function(t){
  return '<button class="cn-chk'+(t.done?' on':'')+'" data-tid="'+t.id+'" data-role-min="editor" data-role-mode="lock" role="checkbox" aria-checked="'+(!!t.done)+'" '+CN.al('Hoàn thành: '+t.text,'Done: '+t.text,'完了: '+t.text)+'><span class="cn-box">'+TCN.icon('check','sm')+'</span></button>';
};
CN.dueChip=function(t){
  if(t.due==null)return '<span class="cn-due none">'+TCN.icon('clock','sm')+T('Không hạn','No date','期限なし')+'</span>';
  var over=t.due<0&&!t.done,time=t.time?' · '+t.time:'';
  return '<span class="cn-due'+(over?' over':'')+(t.due===0?' today':'')+'">'+TCN.icon('calendar','sm')+CN.dueLbl(t.due)+time+'</span>';
};
CN.taskLine=function(t,o){
  o=o||{};
  var who=t.who?CN.who(t.who):'<span class="cn-who un">'+TCN.icon('user','sm')+T('Chưa giao','Unassigned','未割り当て')+'</span>';
  var st=t.done?'<span class="cn-stamp">'+TCN.icon('check','sm')+CN.stamp(t)+'</span>':'';
  var src=o.src?'<span class="cn-src">'+TCN.icon('note','sm')+esc(CN.noteName(t.note))+'</span>':'';
  return '<div class="cn-task'+(t.done?' done':'')+(o.cls?' '+o.cls:'')+'" data-tid="'+t.id+'">'+CN.chk(t)+
    '<div class="cn-tmain"'+(o.hold?' data-hold="'+t.id+'"':'')+'><span class="cn-tx">'+esc(t.text)+'</span><div class="cn-tmeta">'+who+CN.dueChip(t)+src+st+(o.meta||'')+'</div>'+(o.after||'')+'</div>'+(o.tail||'')+'</div>';
};
/* bấm ô tick: ghi kho rồi gọi cb(id,done,undone). Ô bị khóa (viewer/commenter) đã bị core chặn trước đó. */
CN.onTick=function(root,cb){
  root.addEventListener('click',function(e){
    var b=e.target.closest('.cn-chk[data-tid]');if(!b||!root.contains(b))return;
    e.preventDefault();var id=b.getAttribute('data-tid'),t=CN.task(id);if(!t)return;
    var done=!t.done;CN.setDone(id,done,'u1');
    b.classList.add('pop');setTimeout(function(){b.classList.remove('pop')},500);
    var u=CN.task(id);
    TCN.toast(done?{vi:'Đã hoàn thành lúc '+u.at,en:'Completed at '+u.at,ja:u.at+'に完了しました'}:{vi:'Đã bỏ dấu hoàn thành',en:'Marked as not done',ja:'完了を解除しました'},{act:{vi:'Hoàn tác',en:'Undo',ja:'元に戻す'},fn:function(){CN.setDone(id,!done,'u1');if(cb)cb(id,!done,true)},ms:3800});
    if(cb)cb(id,done,false);
  });
};

/* ---------- Vuốt ngang trên hàng: .cn-sw > .cn-sw-bg + .cn-sw-front[data-id] ---------- */
CN.swipe=function(root,fn){
  var f=null,x0=0,y0=0,dx=0,lock=null,w=null;
  root.addEventListener('pointerdown',function(e){
    var fr=e.target.closest('.cn-sw-front');if(!fr||e.target.closest('.cn-chk'))return;
    f=fr;w=f.parentNode;x0=e.clientX;y0=e.clientY;dx=0;lock=null;
  });
  root.addEventListener('pointermove',function(e){
    if(!f)return;var mx=e.clientX-x0,my=e.clientY-y0;
    if(lock===null&&(Math.abs(mx)>8||Math.abs(my)>8))lock=Math.abs(mx)>Math.abs(my)?'x':'y';
    if(lock!=='x')return;dx=Math.max(-130,Math.min(130,mx));w.classList.add('drag');w.setAttribute('data-dir',dx>0?'r':'l');
    f.style.transform='translateX('+dx+'px)';try{f.setPointerCapture(e.pointerId)}catch(_){}
  });
  function end(){
    if(!f)return;var fr=f,did=Math.abs(dx)>72,dir=dx>0?'r':'l',id=fr.getAttribute('data-id');
    f=null;w.classList.remove('drag');fr.style.transform='';
    if(did){fr.setAttribute('data-swiped','1');setTimeout(function(){fr.removeAttribute('data-swiped')},300);fn(id,dir)}
    dx=0;
  }
  root.addEventListener('pointerup',end);root.addEventListener('pointercancel',end);
  root.addEventListener('click',function(e){if(e.target.closest('[data-swiped]')){e.stopPropagation();e.preventDefault()}},true);
};

/* ---------- Chương trình & quyết định mẫu của tờ họp hôm nay ---------- */
CN.AGENDA=[
 {id:'a1',m:10,vi:'Rà soát tiến độ bản beta',en:'Beta progress check',ja:'ベータ版の進捗確認'},
 {id:'a2',m:20,vi:'Chốt phạm vi bản 1.0',en:'Lock the 1.0 scope',ja:'1.0の範囲を確定'},
 {id:'a3',m:15,vi:'Bản địa hóa tiếng Nhật',en:'Japanese localization',ja:'日本語ローカライズ'},
 {id:'a4',m:15,vi:'Phân công và đặt hạn',en:'Assign owners and due dates',ja:'担当と期限の設定'}
];
CN.DEC_BASE=[
 {vi:'Ra bản beta trước 15/12.',en:'Ship the beta before Dec 15.',ja:'ベータ版を12/15までにリリース。'},
 {vi:'Giao diện tiếng Nhật do 田中 duyệt trước 6/11.',en:'Tanaka reviews the Japanese UI by Nov 6.',ja:'日本語UIは田中さんが11/6までに確認。'}
];
CN.decisions=function(){return CN.DEC_BASE.map(function(d){return {t:d,base:1}}).concat((S.decisions||[]).map(function(d){return {t:{vi:d.t,en:d.t,ja:d.t},src:d.src,at:d.at}}))};

/* ---------- Ghi chú hằng ngày (dùng chung cả không gian) ---------- */
var DSEED={0:{vi:'Mục tiêu hôm nay\n- Họp kế hoạch quý 4 lúc 09:00\n- Gửi báo giá cho Kuma trước 17:00\n\nGhi nhanh\nHà: tiệc cuối năm khoảng 24 người, hỏi dị ứng hải sản.',en:'Goals for today\n- Q4 planning at 09:00\n- Send Kuma the quote before 17:00\n\nQuick notes\nHà: year-end party for about 24 people, ask about seafood allergies.',ja:'今日の目標\n- 9:00 第4四半期の計画会議\n- 17:00までにKuma社へ見積もり送付\n\nメモ\nHà：忘年会は約24人、海鮮アレルギーを確認。'},
  1:{vi:'Chuẩn bị\n- Slide demo cho khách\n- 議事録を共有する (田中さん)',en:'Prep\n- Demo slides for the client\n- Share the minutes (Tanaka)',ja:'準備\n- 顧客向けデモスライド\n- 議事録を共有する（田中さん）'}};
CN.dailyText=function(off){var d=S.daily[String(off)];if(d!=null)return d;var s=DSEED[off];return s?TCN.t(s):null};

/* ---------- Tham số URL riêng ---------- */
CN.q=function(k,d){try{var v=new URLSearchParams(location.search).get(k);return v==null?d:v}catch(e){return d}};
CN.goDay=function(n,id){S.day=n;CN.save();TCN.go(id||'SCR-DAY-CANVAS','push',{day:n})};

CN.roleName=function(r){return T({owner:'Chủ sở hữu',admin:'Quản trị viên',editor:'Người chỉnh sửa',commenter:'Người bình luận',viewer:'Người xem'}[r],{owner:'Owner',admin:'Admin',editor:'Editor',commenter:'Commenter',viewer:'Viewer'}[r],{owner:'オーナー',admin:'管理者',editor:'編集者',commenter:'コメント可',viewer:'閲覧者'}[r])};
})();
