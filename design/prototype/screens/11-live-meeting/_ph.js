/* Phần ĐIỆN THOẠI của khu 11-live-meeting (TYPE, WATCH, MINUTES): lõi dùng chung. Không phải màn hình (tên bắt đầu bằng _).
   Nạp SAU core.js và live.js. Cung cấp window.PH: tiện ích i18n, làn, mạng giả lập, dữ liệu mẫu, thanh trạng thái, thẻ biên bản,
   bảng thu nhỏ vẽ lại từ trạng thái họp thật (PH.Board), mô phỏng đồng đội / người trình bày. */
(function(){
'use strict';
function cv(n){return getComputedStyle(document.documentElement).getPropertyValue(n).trim()}

var P=TCN.params,PH=window.PH={};
function esc(s){return String(s==null?'':s).replace(/&/g,'&amp;').replace(/"/g,'&quot;').replace(/</g,'&lt;')}
function T(vi,en,ja){return TCN.t({vi:vi,en:en,ja:ja})}
function pad(n){return n<10?'0'+n:''+n}
PH.esc=esc;PH.T=T;
PH.nl=function(s){return esc(s).replace(/\n/g,'<br>')};
PH.hm=function(t){var d=new Date(t);return pad(d.getHours())+':'+pad(d.getMinutes())};
PH.clock=function(sec){sec=Math.max(0,Math.floor(sec));var h=Math.floor(sec/3600),m=Math.floor(sec%3600/60),s=sec%60;return (h?h+':'+pad(m):m)+':'+pad(s)};
PH.first=function(id){var n=TCN.user(id).name.split(' ')[0];return P.lang==='ja'?n+'さん':n};
PH.reduce=function(){return P.motion==='1'||(window.matchMedia&&matchMedia('(prefers-reduced-motion:reduce)').matches)};
PH.store={get:function(k,d){try{var v=localStorage.getItem(k);return v==null?d:JSON.parse(v)}catch(e){return d}},set:function(k,v){try{localStorage.setItem(k,JSON.stringify(v))}catch(e){}}};

/* ---------- vai trò ---------- */
var RN={owner:['Chủ sở hữu','Owner','オーナー'],admin:['Quản trị viên','Admin','管理者'],editor:['Người chỉnh sửa','Editor','編集者'],commenter:['Người bình luận','Commenter','コメント可'],viewer:['Người xem','Viewer','閲覧者']};
PH.role=function(r){var a=RN[r]||RN.viewer;return T(a[0],a[1],a[2])};

/* ---------- làn nội dung (màu + icon + chữ, không chỉ màu) ---------- */
PH.LANES=[
 {id:'decision',icon:'flag',vi:'Quyết định',en:'Decision',ja:'決定事項',ph:['Gõ quyết định đã chốt…','Type the decision…','決まったことを入力…'],tpl:[['Chốt: ','Decided: ','決定: '],['Hoãn: ','Postpone: ','保留: '],['Đồng ý: ','Agreed: ','合意: ']],pre:/^\s*(chốt|quyết định|decided|decision|決定)\s*[:：]\s*/i},
 {id:'action',icon:'checklist',vi:'Công việc',en:'Task',ja:'タスク',ph:['Gõ công việc, dùng @ để giao…','Type a task, use @ to assign…','タスクを入力、@で担当を指定…'],tpl:[['Việc: ','Task: ','タスク: '],['Gửi ','Send ','送る: '],['Chuẩn bị ','Prepare ','準備: ']],pre:/^\s*(việc|công việc|task|todo|タスク)\s*[:：]\s*/i},
 {id:'note',icon:'note',vi:'Ghi chú',en:'Note',ja:'ノート',ph:['Gõ ghi chú nhanh…','Jot a quick note…','ノートをすばやく入力…'],tpl:[['Lưu ý: ','Note: ','注意: '],['Ý kiến: ','Idea: ','意見: ']],pre:/^\s*(ghi chú|lưu ý|note|ノート)\s*[:：]\s*/i},
 {id:'question',icon:'help',vi:'Câu hỏi',en:'Question',ja:'質問',ph:['Gõ câu hỏi cho cả nhóm…','Type a question for the team…','チームへの質問を入力…'],tpl:[['Hỏi: ','Ask: ','質問: '],['Ai ','Who ','誰が: ']],pre:/^\s*(hỏi|câu hỏi|question|ask|質問)\s*[:：]\s*/i}
];
PH.lane=function(id){return PH.LANES.filter(function(l){return l.id===id})[0]||PH.LANES[2]};
PH.laneName=function(id){var l=PH.lane(id);return T(l.vi,l.en,l.ja)};
PH.laneChip=function(id){var l=PH.lane(id);return '<span class="ph-lane l-'+l.id+'">'+TCN.icon(l.icon)+'<span>'+esc(PH.laneName(id))+'</span></span>'};
var DUES=[{v:'',vi:'Không hạn',en:'No due date',ja:'期限なし'},{v:'Hôm nay',vi:'Hôm nay',en:'Today',ja:'今日'},{v:'Ngày mai',vi:'Ngày mai',en:'Tomorrow',ja:'明日'},{v:'Tuần sau',vi:'Tuần sau',en:'Next week',ja:'来週'}];
PH.DUES=DUES;
PH.dueLbl=function(v){if(!v)return '';var d=DUES.filter(function(x){return x.v===v})[0];return d?T(d.vi,d.en,d.ja):String(v)};
PH.dueOpts=function(sel){return DUES.map(function(d){return '<button class="ph-opt'+((sel||'')===d.v?' on':'')+'" data-v="'+esc(d.v)+'">'+TCN.icon(d.v?'clock':'x')+'<span class="grow">'+esc(T(d.vi,d.en,d.ja))+'</span>'+((sel||'')===d.v?TCN.icon('check'):'')+'</button>'}).join('')};
PH.assigneeOpts=function(sel){var h='<button class="ph-opt'+(!sel?' on':'')+'" data-v="">'+TCN.icon('user')+'<span class="grow">'+esc(T('Chưa giao cho ai','Unassigned','担当者なし'))+'</span>'+(!sel?TCN.icon('check'):'')+'</button>';
  TCN.data.users.forEach(function(u){if(u.role==='viewer')return;h+='<button class="ph-opt'+(sel===u.id?' on':'')+'" data-v="'+u.id+'">'+TCN.avatar(u,'sm')+'<span class="grow">'+esc(u.name)+'</span>'+(sel===u.id?TCN.icon('check'):'')+'</button>'});return h};

/* ---------- chế độ tham gia + dòng người trong phòng ---------- */
PH.MODES={draw:{icon:'edit',vi:'Vẽ & ghi',en:'Draw & write',ja:'描いて書く'},type:{icon:'keyboard',vi:'Gõ nhanh',en:'Quick type',ja:'クイック入力'},watch:{icon:'eye',vi:'Chỉ xem',en:'View only',ja:'閲覧のみ'}};
PH.modeName=function(m){var x=PH.MODES[m]||PH.MODES.watch;return T(x.vi,x.en,x.ja)};
PH.personRow=function(L,uid,o){o=o||{};var p=(o.src||L.state()).participants[uid],u=TCN.user(uid);if(!p)return '';var hands=(o.src||L.state()).hands||[],hi=hands.indexOf(uid),spot=L.session().spotlight,pres=spot&&spot.u===uid;
  var st=p.drawing?'<span class="ph-pill"><i class="ph-dot" style="color:'+u.color+';width:7px;height:7px"></i>'+esc(T('đang vẽ','drawing','描画中'))+'</span>':p.typing?'<span class="ph-pill">'+esc(T('đang gõ','typing','入力中'))+' <span class="ph-dots"><i></i><i></i><i></i></span></span>':'';
  if(hi>=0)st+='<span class="ph-pill warn">✋ '+esc(T('giơ tay','hand up','挙手'))+(hands.length>1?' #'+(hi+1):'')+'</span>';
  if(pres)st+='<span class="ph-pill" style="background:var(--primary-soft);color:var(--primary)">'+TCN.icon('play')+esc(T('đang trình bày','presenting','発表中'))+'</span>';
  return '<div class="ph-pr'+(p.online?'':' off')+'">'+TCN.avatar(u,'sm')+'<div class="grow"><div class="nm ellipsis">'+esc(u.name)+(uid===L.me?' ('+esc(T('bạn','you','自分'))+')':'')+'</div><div class="sub">'+TCN.icon(PH.MODES[p.mode]?PH.MODES[p.mode].icon:'eye')+'<span>'+esc(PH.modeName(p.mode))+'</span><span>·</span>'+TCN.icon(p.device==='ipad'?'tablet':'phone')+'</div></div><div class="sts">'+st+'</div></div>'};

/* ---------- mạng giả lập (ghi đè được ở màn hình; tham số lab thắng khi lab đổi) ---------- */
var ov=null;
PH.isOff=function(){return ov!==null?ov:(P.offline==='1'||P.state==='offline')};
PH.setOff=function(v){ov=!!v;document.body.classList.toggle('ph-net-off',PH.isOff());window.dispatchEvent(new Event('ph:net'))};
window.addEventListener('tcn:params',function(){ov=null;document.body.classList.toggle('ph-net-off',PH.isOff())});

/* ---------- nguồn dữ liệu có thể "đóng băng" (ngoại tuyến: xem bản cũ) ---------- */
PH.mkSrc=function(L){var f=null,at=0;return{
  get:function(){return f||L.state()},
  freeze:function(t){var s=L.state();f={strokes:JSON.parse(JSON.stringify(s.strokes)),stickies:JSON.parse(JSON.stringify(s.stickies)),minutes:JSON.parse(JSON.stringify(s.minutes)),session:JSON.parse(JSON.stringify(s.session)),participants:JSON.parse(JSON.stringify(s.participants)),hands:s.hands.slice()};at=t||Date.now()},
  thaw:function(){f=null},
  frozen:function(){return !!f},
  at:function(){return at}}};

/* ---------- dữ liệu mẫu (ghi vào trạng thái họp chung, idempotent theo id) ---------- */
PH.seed=function(L){
  if(P.state==='empty')return;
  var s=L.state(),now=Date.now(),me=L.me;
  if(!s.minutes.length){
    if(now-s.session.started<180000)L.patchSession({started:now-6*60000});
    [{id:'sd-m1',u:'u2',lane:'note',text:'Mở đầu: rà lại phạm vi 1.0 theo ba nhóm Must, Should, Could',ago:5},
     {id:'sd-m2',u:'u3',lane:'decision',text:'Chốt: beta nội bộ trước 15/12, Should để sau beta',ago:4},
     {id:'sd-m3',u:'u6',lane:'question',text:'Bản Android có kịp mốc beta không?',ago:3},
     {id:'sd-m4',u:'u2',lane:'action',text:'Gửi sơ đồ phạm vi cho cả team',assignee:'u2',due:'Hôm nay',ago:2},
     {id:'sd-m5',u:'u3',lane:'action',text:'議事録を共有する',assignee:'u3',due:'Ngày mai',ago:1}
    ].forEach(function(x){var m={id:x.id,u:x.u,lane:x.lane,text:x.text,t:now-x.ago*60000};if(x.assignee)m.assignee=x.assignee;if(x.due)m.due=x.due;L.minute(m)});
  }
  if(!s.strokes.length){
    var c=TCN.user('u2').color,sh=TCNLive.shapes,ar=sh.arrow(480,215,700,215),t0=now-5*60000;
    [['sd-s1',sh.rect(180,150,300,130)],['sd-s2',sh.squiggle(210,215,230)],['sd-s3',ar.body],['sd-s4',ar.head],['sd-s5',sh.rect(700,150,300,130)],['sd-s6',sh.squiggle(730,215,220)]].forEach(function(x,i){
      L.addStroke({id:x[0],f:'f1',tool:'pen',color:c,w:5,pts:x[1],u:'u2',t:t0+i*1000})});
  }
  if(!s.stickies.length){L.sticky({id:'sd-n1',u:'u2',f:'f1',x:220,y:380,text:'Rủi ro: lệch giờ Hà Nội–Tokyo',color:cv('--note-1')});L.sticky({id:'sd-n2',u:'u3',f:'f1',x:560,y:400,text:'Cần UX xem lại tuần dọc',color:cv('--note-2')})}
  var who=[['u1','owner','ipad','draw'],['u2','admin','ipad','draw'],['u3','editor','phone','type'],['u6','editor','phone','type'],['u5','viewer','phone','watch']];
  who.forEach(function(b){if(b[0]===me||s.participants[b[0]])return;var c=TCNLive.connect(b[0],{role:b[1],device:b[2]});c.join(b[3])});
};
PH.join=function(L,mode){var p=L.part();if(!p||!p.online)L.join(mode);else if(p.mode!==mode)L.setMode(mode)};

/* ---------- đồng hồ, chương trình, thanh trạng thái ---------- */
PH.agendaInfo=function(L){var ss=L.session(),ag=ss.agenda||[],i=Math.min(Math.max(ss.agendaIdx||0,0),Math.max(ag.length-1,0)),cur=ag[i],t0=ss.agendaT||ss.started;return{i:i,n:ag.length,cur:cur,left:cur?cur.min*60-(Date.now()-t0)/1000:0,t0:t0}};
PH.agTitle=function(a){return a&&a.t?T(a.t.vi,a.t.en,a.t.ja):''};
PH.leftLbl=function(sec){var c=PH.clock(Math.abs(sec));return sec>=0?T('còn '+c,c+' left','残り'+c):T('quá '+c,c+' over','超過'+c)};
PH.elapsed=function(L){var ss=L.session(),end=ss.status==='ended'&&ss.ended?ss.ended:Date.now();return (end-ss.started)/1000};
PH.ended=function(L){return L.session().status==='ended'||P.state==='ended'};
PH.strip=function(el,L,o){
  o=o||{};var ended=PH.ended(L),ag=PH.agendaInfo(L),n=L.online().length,off=PH.isOff();
  var sp=off?'<button class="ph-sb" data-go="SCR-LIVE-OFFLINE" aria-label="'+esc(T('Trạng thái ngoại tuyến','Offline status','オフライン状況'))+'"><span class="sync-pill offline"><i class="d"></i>'+esc(T('Ngoại tuyến','Offline','オフライン'))+(o.pending?' · '+o.pending:'')+'</span></button>'
    :'<span class="sync-pill'+(o.syncing?' syncing':'')+'" role="status"><i class="d"></i><span class="sp-tx">'+esc(o.syncing?T('Đang gửi','Sending','送信中'):T('Đã đồng bộ','Synced','同期済み'))+'</span></span>';
  el.innerHTML='<span class="ph-live'+(ended?' end':'')+'"><i class="ph-dot"></i>'+esc(ended?T('Đã kết thúc','Ended','終了'):T('Trực tiếp','Live','ライブ'))+'</span><b class="ph-clock" data-clock>'+PH.clock(PH.elapsed(L))+'</b>'
   +'<button class="ph-sb ag" data-go="SCR-LIVE-MINUTES" aria-label="'+esc(T('Chương trình','Agenda','アジェンダ'))+'">'+TCN.icon('list','sm')+'<span class="tx">'+esc((ag.i+1)+'/'+ag.n+' · '+PH.agTitle(ag.cur))+'</span>'+(ended?'':'<small data-agleft>'+esc(PH.leftLbl(ag.left))+'</small>')+'</button>'
   +'<button class="ph-sb" data-go="SCR-LIVE-PEOPLE" aria-label="'+esc(T('Người trong phòng','People in the room','参加者'))+'">'+TCN.icon('users','sm')+'<b>'+n+'</b></button>'
   +'<span class="ph-sp">'+sp+'</span>';
};
PH.tickStrip=function(el,L){var c=el.querySelector('[data-clock]'),a=el.querySelector('[data-agleft]');if(c)c.textContent=PH.clock(PH.elapsed(L));if(a){var ag=PH.agendaInfo(L);a.textContent=PH.leftLbl(ag.left);a.classList.toggle('over',ag.left<0)}};
var ticks=[];PH.onTick=function(fn){ticks.push(fn)};
setInterval(function(){ticks.forEach(function(f){try{f()}catch(e){}})},1000);

/* ---------- thẻ mục biên bản ---------- */
PH.card=function(m,o){
  o=o||{};var l=PH.lane(m.lane),a=m.lane==='action',h,own=o.me&&m.u===o.me;
  h='<article class="ph-m l-'+l.id+(m.done?' done':'')+(o.fresh?' fresh':'')+(o.hold?' hold':'')+(o.pending?' pending':'')+'" data-id="'+esc(m.id)+'">';
  if(a){var ck='<span class="check round'+(m.done?' on':'')+'" data-lock="1">'+TCN.icon('check','sm')+'</span>';
    h+=(o.tick&&!o.pending)?'<button class="check-hit ph-m-tick" data-act="tick" role="checkbox" aria-checked="'+(m.done?'true':'false')+'" aria-label="'+esc(T('Đánh dấu hoàn thành','Mark as done','完了にする'))+'">'+ck+'</button>'
      :'<span class="check-hit ph-m-tick ro" role="img" aria-label="'+esc(m.done?T('Đã hoàn thành','Done','完了'):T('Chưa hoàn thành','Not done','未完了'))+'">'+ck+'</span>'}
  h+='<div class="ph-m-body"><div class="ph-m-top">'+PH.laneChip(l.id)+'<span class="ph-m-who">'+TCN.avatar(TCN.user(m.u),'xs')+'<span class="ellipsis">'+esc(PH.first(m.u))+(own?' ('+esc(T('bạn','you','自分'))+')':'')+'</span></span><span>'+PH.hm(m.t)+'</span>'+(m.edited?'<span>· '+esc(T('đã sửa','edited','編集済み'))+'</span>':'')+'</div>';
  h+='<p class="ph-m-tx">'+PH.nl(m.text)+'</p>';
  var meta='';
  if(a&&m.assignee)meta+='<span class="ph-pill">'+TCN.avatar(TCN.user(m.assignee),'xs')+esc(PH.first(m.assignee))+'</span>';
  if(a&&m.due)meta+='<span class="ph-pill'+(m.due==='Hôm nay'&&!m.done?' warn':'')+'">'+TCN.icon('clock')+esc(PH.dueLbl(m.due))+'</span>';
  if(o.pending||o.unsent)meta+='<span class="ph-pill pend">'+TCN.icon('cloud_off')+esc(T('Chưa gửi','Not sent yet','未送信'))+'</span>';
  if(meta)h+='<div class="ph-m-meta">'+meta+'</div>';
  if(m.done){var by=m.doneBy?PH.first(m.doneBy):'',tm=m.doneT?PH.hm(m.doneT):'';
    h+='<div class="ph-stamp">'+TCN.icon('check')+'<span>'+esc(by&&tm?T(by+' đã hoàn thành lúc '+tm,by+' completed at '+tm,by+'が'+tm+'に完了'):T('Đã hoàn thành','Completed','完了'))+'</span></div>'}
  h+='</div>';
  if(o.more)h+='<button class="icon-btn ph-m-more" data-act="more" aria-label="'+esc(T('Thao tác với mục này','Actions for this item','この項目の操作'))+'">'+TCN.icon('more_v')+'</button>';
  return h+'</article>';
};

/* ---------- bảng thu nhỏ vẽ lại từ trạng thái họp thật ---------- */
function cssv(n){return getComputedStyle(document.documentElement).getPropertyValue(n).trim()}
function rr(c,x,y,w,h,r){c.beginPath();c.moveTo(x+r,y);c.arcTo(x+w,y,x+w,y+h,r);c.arcTo(x+w,y+h,x,y+h,r);c.arcTo(x,y+h,x,y,r);c.arcTo(x,y,x+w,y,r);c.closePath()}
function dist(a,b){return Math.sqrt((a.x-b.x)*(a.x-b.x)+(a.y-b.y)*(a.y-b.y))}
var B=PH.Board=function(cv,o){o=o||{};this.cv=cv;this.o=o;this.ctx=cv.getContext('2d');this.cam={x:800,y:500,z:1};this.frame=o.frame||'f1';this.since=o.since||0;this.live={};this.trail=[];this.pbox=null;this.w=0;this.h=0;this.dpr=1;this.anim=null;this.raf=0;this.col={};this.getSrc=o.src||function(){return{strokes:[],stickies:[]}};this.nolive=false;
  var me=this;if(window.ResizeObserver){new ResizeObserver(function(){me.kick()}).observe(cv.parentNode||cv)}
  window.addEventListener('resize',function(){me.kick()});window.addEventListener('tcn:params',function(){me.kick()});
  if(o.interactive)this.bind()};
var BP=B.prototype;
BP.size=function(){var r=this.cv.getBoundingClientRect(),d=Math.min(window.devicePixelRatio||1,2),w=Math.round(r.width),h=Math.round(r.height);if(w<2||h<2)return false;
  if(w!==this.w||h!==this.h||d!==this.dpr){this.w=w;this.h=h;this.dpr=d;this.cv.width=Math.round(w*d);this.cv.height=Math.round(h*d)}
  this.col={surface:cssv('--surface'),line:cssv('--line'),ink3:cssv('--ink-3'),danger:cssv('--danger')};return true};
BP.base=function(){return Math.min(this.w/1600,this.h/1000)};
BP.scale=function(){return this.base()*this.cam.z};
BP.clamp=function(c){var s=this.base()*c.z,hw=this.w/2/s,hh=this.h/2/s;c.x=hw*2>=1600?800:Math.min(1600-hw,Math.max(hw,c.x));c.y=hh*2>=1000?500:Math.min(1000-hh,Math.max(hh,c.y));return c};
BP.camTo=function(t,ms){var c=this.cam;t={x:t.x==null?c.x:t.x,y:t.y==null?c.y:t.y,z:Math.max(1,Math.min(4,t.z==null?c.z:t.z))};
  if(!this.size()||!ms||PH.reduce()){this.cam=this.clamp(t);this.anim=null;this.kick();return}
  this.anim={f:{x:c.x,y:c.y,z:c.z},t:this.clamp(t),t0:performance.now(),d:ms};this.kick()};
BP.kick=function(){if(this.raf)return;var b=this;this.raf=requestAnimationFrame(function(t){b.raf=0;b.step(t)})};
BP.step=function(t){var again=false;
  if(this.anim){var a=this.anim,k=Math.max(0,Math.min(1,(t-a.t0)/a.d)),e=1-Math.pow(1-k,3);this.cam={x:a.f.x+(a.t.x-a.f.x)*e,y:a.f.y+(a.t.y-a.f.y)*e,z:a.f.z+(a.t.z-a.f.z)*e};if(k>=1)this.anim=null;else again=true}
  var now=Date.now();this.trail=this.trail.filter(function(p){return now-p.t<700});if(this.trail.length)again=true;
  this.draw();if(again)this.kick()};
BP.path=function(pts,color,w,tool,s){if(!pts||!pts.length)return;var c=this.ctx;c.save();c.lineCap='round';c.lineJoin='round';c.strokeStyle=color;
  c.lineWidth=Math.max((w||4)*(tool==='highlight'?5:1),1.5/s);c.globalAlpha=tool==='highlight'?.35:1;c.beginPath();c.moveTo(pts[0][0],pts[0][1]);if(pts.length===1)c.lineTo(pts[0][0]+.1,pts[0][1]);
  for(var i=1;i<pts.length-1;i++){c.quadraticCurveTo(pts[i][0],pts[i][1],(pts[i][0]+pts[i+1][0])/2,(pts[i][1]+pts[i+1][1])/2)}
  if(pts.length>1){var l=pts[pts.length-1];c.lineTo(l[0],l[1])}c.stroke();c.restore()};
BP.tag=function(x,y,text,color,s){var c=this.ctx,fs=Math.max(20,12/s);c.save();c.font='700 '+fs+'px system-ui,sans-serif';var w=c.measureText(text).width+fs*.9,h=fs*1.5;rr(c,x+fs*.4,y-h-fs*.3,w,h,h/2);c.fillStyle=color;c.fill();c.fillStyle='#fff';c.textBaseline='middle';c.fillText(text,x+fs*.85,y-h/2-fs*.3);c.restore()};
BP.sticky=function(st,s){var c=this.ctx,x=st.x,y=st.y,w=250,h=150,d=this.dpr;c.save();c.shadowColor=cv('--shadow');c.shadowBlur=8*d;c.shadowOffsetY=2*d;rr(c,x,y,w,h,10);c.fillStyle=st.color||cv('--note-1');c.fill();c.restore();
  c.save();c.fillStyle=cv('--pen-1');c.font='600 24px system-ui,"Hiragino Sans",sans-serif';c.textBaseline='top';
  var txt=String(st.text||''),lines=[],cur='',ls=-1;for(var i=0;i<txt.length&&lines.length<4;i++){var ch=txt.charAt(i);if(c.measureText(cur+ch).width>w-30){if(ls>0){lines.push(cur.slice(0,ls));cur=cur.slice(ls+1)+ch}else{lines.push(cur);cur=ch}ls=-1}else{cur+=ch}if(ch===' ')ls=cur.length-1}
  if(cur&&lines.length<4)lines.push(cur);lines.forEach(function(ln,i){c.fillText(ln,x+15,y+16+i*32)});c.restore();
  if(st.lock&&st.lock!==this.o.me&&Date.now()-st.lockT<8000){c.save();c.lineWidth=5;c.strokeStyle=TCN.user(st.lock).color;rr(c,x,y,w,h,10);c.stroke();c.restore();this.tag(x,y,PH.first(st.lock)+'…',TCN.user(st.lock).color,s)}};
BP.draw=function(){if(!this.size())return;var c=this.ctx,col=this.col,d=this.dpr,s=this.scale(),cm=this.cam,fid=this.frame,self=this;
  c.setTransform(1,0,0,1,0,0);c.clearRect(0,0,this.cv.width,this.cv.height);
  c.setTransform(d*s,0,0,d*s,d*(this.w/2-cm.x*s),d*(this.h/2-cm.y*s));
  rr(c,0,0,1600,1000,18);c.fillStyle=col.surface;c.fill();c.lineWidth=Math.max(2,1.2/s);c.strokeStyle=col.line;c.stroke();
  c.fillStyle=col.line;var r=Math.max(2.2,1.3/s);for(var x=80;x<1600;x+=80)for(var y=80;y<1000;y+=80){c.beginPath();c.arc(x,y,r,0,6.2832);c.fill()}
  var src=this.getSrc();
  (src.strokes||[]).forEach(function(st){if(st.f!==fid||(self.since&&st.t<self.since))return;self.path(st.pts,st.color,st.w,st.tool,s)});
  (src.stickies||[]).forEach(function(st){if(st.f===fid)self.sticky(st,s)});
  if(!this.nolive)Object.keys(this.live).forEach(function(k){var op=self.live[k];if(op.f!==fid||!op.pts||!op.pts.length)return;self.path(op.pts,op.color,op.w,op.tool,s);var l=op.pts[op.pts.length-1];self.tag(l[0],l[1],PH.first(op.u),TCN.user(op.u).color,s)});
  if(this.pbox){var pb=this.pbox;c.save();c.setLineDash([16/s,10/s]);c.lineWidth=Math.max(3,2/s);c.strokeStyle=pb.color;rr(c,pb.x-pb.w/2,pb.y-pb.h/2,pb.w,pb.h,16);c.stroke();c.restore();this.tag(pb.x-pb.w/2,pb.y-pb.h/2,pb.name,pb.color,s)}
  var now=Date.now();this.trail.forEach(function(p,i){var age=(now-p.t)/700,last=i===self.trail.length-1,rad=Math.max(11,6/s)*(last?1:.75*(1-age)+.2);c.save();c.globalAlpha=last?1:Math.max(0,.55*(1-age));c.fillStyle=col.danger;c.beginPath();c.arc(p.x,p.y,rad,0,6.2832);c.fill();if(last){c.lineWidth=Math.max(3,2/s);c.strokeStyle='#fff';c.stroke()}c.restore()})};
BP.bind=function(){var b=this,cv=this.cv,ptrs={},d0=0,z0=1,moved=0,pan=false;cv.parentNode.classList.add('cam');
  function ks(){return Object.keys(ptrs)}
  cv.addEventListener('pointerdown',function(e){try{cv.setPointerCapture(e.pointerId)}catch(_){}ptrs[e.pointerId]={x:e.clientX,y:e.clientY};moved=0;pan=false;if(ks().length===2){d0=dist(ptrs[ks()[0]],ptrs[ks()[1]]);z0=b.cam.z}});
  cv.addEventListener('pointermove',function(e){var p=ptrs[e.pointerId];if(!p)return;var k=ks();
    if(k.length===1){var dx=e.clientX-p.x,dy=e.clientY-p.y;p.x=e.clientX;p.y=e.clientY;moved+=Math.abs(dx)+Math.abs(dy);if(!pan&&moved<7)return;pan=true;var s=b.scale();b.anim=null;b.cam=b.clamp({x:b.cam.x-dx/s,y:b.cam.y-dy/s,z:b.cam.z});b.kick();if(b.o.onUser)b.o.onUser('pan')}
    else if(k.length===2&&d0){p.x=e.clientX;p.y=e.clientY;var nd=dist(ptrs[k[0]],ptrs[k[1]]);b.anim=null;b.cam=b.clamp({x:b.cam.x,y:b.cam.y,z:Math.max(1,Math.min(4,z0*nd/d0))});b.kick();if(b.o.onUser)b.o.onUser('zoom')}});
  function up(e){delete ptrs[e.pointerId];d0=0}
  cv.addEventListener('pointerup',up);cv.addEventListener('pointercancel',up);
  cv.addEventListener('wheel',function(e){e.preventDefault();b.anim=null;b.cam=b.clamp({x:b.cam.x,y:b.cam.y,z:Math.max(1,Math.min(4,b.cam.z*(e.deltaY<0?1.12:.89)))});b.kick();if(b.o.onUser)b.o.onUser('zoom')},{passive:false});
  cv.addEventListener('dblclick',function(){b.camTo({x:800,y:500,z:1},300);if(b.o.onUser)b.o.onUser('fit')})};
/* nối sự kiện họp → vẽ lại. o.frozen() / o.low() trả true thì bỏ qua cập nhật */
PH.wireBoard=function(L,b,o){o=o||{};function ok(){return !(o.frozen&&o.frozen())&&!(o.low&&o.low())}
  ['stroke','strokeDel','sticky','stickyDel','frame','reset','change'].forEach(function(ev){L.on(ev,function(){if(ok())b.kick()})});
  L.on('live',function(op){if(!ok()||b.nolive)return;if(op.end)delete b.live[op.id];else b.live[op.id]=op;b.kick();if(o.onLive)o.onLive(op)});
  L.on('laser',function(op){if(!ok()||b.nolive)return;if(op.off){b.trail=[]}else if(!op.f||op.f===b.frame){b.trail.push({x:op.x,y:op.y,t:Date.now()});if(b.trail.length>14)b.trail.shift()}b.kick();if(o.onLaser)o.onLaser(op)})};

/* ---------- mô phỏng đồng đội và người trình bày ---------- */
var simOn=false,simT=0,pres=null;
PH.sim={on:function(){return simOn},toggle:function(L){
  if(simOn){TCNLive.sim.stop();simOn=false;clearTimeout(simT)}
  else{TCNLive.sim.start({users:['u2','u3','u6','u5'].filter(function(u){return u!==L.me})});simOn=true;simT=setTimeout(function(){simOn=false;sync();window.dispatchEvent(new Event('ph:sim'))},26000)}
  sync();return simOn}};
PH.presenter={on:function(){return !!pres},id:function(L){var h=L.session().host;return h!==L.me?h:'u2'},
  toggle:function(L){if(pres){pres.stop();pres=null;sync();return false}
    var pid=PH.presenter.id(L),b=TCNLive.connect(pid,{role:pid==='u1'?'owner':'admin',device:'ipad'}),tm=[],live=true,iv=0;b._bot=true;b.join('draw');
    function at(ms,fn){tm.push(setTimeout(function(){if(live)fn()},ms))}
    function run(f,pts,dur){var t0=Date.now();clearInterval(iv);iv=setInterval(function(){if(!live){clearInterval(iv);return}var k=Math.min(1,(Date.now()-t0)/dur),seg=k*(pts.length-1),i=Math.min(pts.length-2,Math.floor(seg)),q=seg-i,p=pts[i],n=pts[i+1];b.laserTo(p[0]+(n[0]-p[0])*q,p[1]+(n[1]-p[1])*q,f);if(k>=1){clearInterval(iv);b.laserTo(0,0,f,true)}},60)}
    b.spotlight(true,'f1');
    at(600,function(){run('f1',[[300,215],[600,210],[860,215],[860,250],[600,430],[330,430],[320,230]],7000)});
    at(9000,function(){b.spotlight(true,'f2');run('f2',[[250,300],[700,300],[1100,300],[1100,600]],5000)});
    at(15500,function(){b.patchSession({agendaIdx:1,agendaT:Date.now()})});
    at(17000,function(){b.spotlight(true,'f1');run('f1',[[860,215],[560,420],[300,215]],4000)});
    at(25000,function(){PH.presenter.toggle(L)});
    pres={stop:function(){live=false;tm.forEach(clearTimeout);clearInterval(iv);try{b.laserTo(0,0,'f1',true);b.spotlight(false);b.leave();b.close()}catch(e){}}};sync();return true}};
function sync(){document.body.classList.toggle('ph-sim-on',simOn);document.body.classList.toggle('ph-pres-on',!!pres)}
/* nút thử trong menu: data-ph="sim|net|presenter|reset" ; xác nhận đặt lại: data-ph="reset-do" */
PH.bindTest=function(L,after){
  document.addEventListener('click',function(e){var t=e.target.closest('[data-ph]');if(!t)return;var k=t.getAttribute('data-ph');
    if(k==='sim'){TCN.close();var on=PH.sim.toggle(L);TCN.toast(on?{vi:'Đồng đội đang họp thử: vẽ, gõ, phản ứng trong 25 giây',en:'Teammates are simulated: drawing, typing and reacting for 25 seconds',ja:'チームメイトを再現中: 25秒間、描画・入力・リアクション'}:{vi:'Đã dừng mô phỏng',en:'Simulation stopped',ja:'シミュレーションを停止しました'})}
    else if(k==='net'){TCN.close();PH.setOff(!PH.isOff());TCN.toast(PH.isOff()?{vi:'Đã giả lập mất mạng',en:'Network loss simulated',ja:'オフラインを再現しました'}:{vi:'Đã có mạng lại',en:'Back online',ja:'オンラインに戻りました'})}
    else if(k==='presenter'){TCN.close();var p=PH.presenter.toggle(L);TCN.toast(p?{vi:'Người trình bày đang chỉ trên bảng',en:'A presenter is pointing on the board',ja:'発表者がボードを指しています'}:{vi:'Đã dừng người trình bày',en:'Presenter stopped',ja:'発表者を停止しました'})}
    else if(k==='reset-do'){TCN.close();L.reset();PH.seed(L);TCN.toast({vi:'Đã đặt lại cuộc họp mẫu',en:'Sample meeting reset',ja:'サンプル会議をリセットしました'})}
    if(after)after(k)});
  document.body.classList.toggle('ph-net-off',PH.isOff())};
})();
