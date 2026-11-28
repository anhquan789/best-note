/* _bd.board.js — logic của SCR-LIVE-BOARD: canvas Pointer Events, ghi chú dán, khung, người tham gia, biên bản ngăn bên. */
(function(){
'use strict';
var P=TCN.params,t=BD.t,$=TCN.$,$$=TCN.$$,esc=BD.esc,W=BD.W,H=BD.H;
var ROLES=['viewer','commenter','editor','admin','owner'];
function rk(r){return ROLES.indexOf(r)}
function now(){return Date.now()}

/* ---------- danh tính & kịch bản thử (?state=) ---------- */
var demo=P.state||'default',me=P.me||'u1',role=P.role||'owner',demoNote=false;
if(demo==='viewer')role='viewer';
if((demo==='locked'||demo==='spotlight')&&(me==='u1'||rk(role)>=rk('admin'))){me='u3';role='editor';demoNote=true}
var L=TCNLive.connect(me,{role:role,device:TCNLive.deviceKind(P.dev)});
function S(){return L.state()}
function isOff(){return P.offline==='1'||demo==='offline'}
L.join(L.allowedModes().indexOf('draw')>=0?'draw':'watch');
var DK='bd-demo',prevDemo=BD.storeGet(DK,'');
if(demo==='locked'){L.patchSession({boardLocked:true});BD.storeSet(DK,'locked')}
else if(demo==='spotlight'){var af0=S().frames[Math.min(S().session.agendaIdx,S().frames.length-1)];if(!S().session.spotlight)L.patchSession({spotlight:{u:'u1',f:af0.id,t:now()}});BD.storeSet(DK,'spotlight')}
else{if(prevDemo==='locked')L.patchSession({boardLocked:false});if(prevDemo==='spotlight')L.patchSession({spotlight:null});BD.storeSet(DK,'')}

/* ---------- trạng thái giao diện ---------- */
var tool=BD.storeGet('bd-tool','pen'),inkColor=BD.storeGet('bd-ink-'+me,L.user().color),penW=+BD.storeGet('bd-w','5')||5,noteIdx=+BD.storeGet('bd-note','0')||0;
if(['pen','highlight','eraser','select','sticky','hand'].indexOf(tool)<0)tool='pen';
var penOnly=BD.storeGet('bd-penonly','0')==='1',penAutoDone=false,lastPen=0;
var curF=null,follow=true,followSpot=true,lastAgenda=-1,lastSpotKey='';
var sideOpen=false,minFilter='all',addLane='note',assignee='',simOn=false,pending=0,firstStroke=false,undoHinted=false,lassoHinted=false;
var hist=[],redoS=[];
var sel=null,editing=null,remote={},pens={},seenMin=null;
BD.storeSet('live-pending','0');
document.body.setAttribute('data-hand',BD.storeGet('bd-hand','left'));

function frames(){return S().frames}
function agendaFrame(){var s=S(),f=s.frames[Math.min(s.session.agendaIdx,s.frames.length-1)];return f&&f.id}
function frameIdx(id){var a=frames();for(var i=0;i<a.length;i++)if(a[i].id===id)return i;return -1}
curF=agendaFrame();
if(demo==='empty'){var emp=frames().filter(function(f){return !S().strokes.some(function(s){return s.f===f.id})&&!S().stickies.some(function(s){return s.f===f.id})})[0];if(!emp){emp=L.addFrame(P.lang==='ja'?'新しいフレーム':P.lang==='en'?'New frame':'Khung mới')}curF=emp.id;follow=false}
if(demo==='spotlight'&&S().session.spotlight&&S().session.spotlight.f)curF=S().session.spotlight.f;
lastAgenda=S().session.agendaIdx;

/* ---------- quyền & lý do khóa (giải thích rõ) ---------- */
function reason(){if(rk(role)<rk('editor'))return 'role';if(L.mode()!=='draw')return 'mode';if(S().session.boardLocked&&!L.isCoHost())return 'locked';return null}
function canDraw(){return L.canDraw()}
function reasonText(r){
  var s=S().session;
  if(r==='role')return t('Vai trò '+BD.roleName(role)+' chỉ xem được: bạn xem bảng và biên bản trực tiếp, thả phản ứng, giơ tay.','The '+BD.roleName(role)+' role can only watch: you can follow the board and minutes, react and raise a hand.',BD.roleName(role)+'の権限では閲覧のみです。ボードと議事録の閲覧、リアクション、挙手ができます。');
  if(r==='mode')return t('Bạn đang ở chế độ '+BD.modeName(L.mode())+'. Chuyển sang Vẽ & ghi để dùng bút và ghi chú dán.','You are in '+BD.modeName(L.mode())+' mode. Switch to Draw & note to use the pen and sticky notes.','現在は「'+BD.modeName(L.mode())+'」モードです。ペンと付箋を使うには「描画とメモ」に切り替えてください。');
  var sp=s.spotlight,who=BD.callName(sp?sp.u:s.host);
  return sp?t(who+' đang trình bày — bảng đang khóa, bạn chỉ xem được.',who+' is presenting — the board is locked, view only.',who+'さんが発表中のためボードはロックされています。閲覧のみです。'):t('Người điều phối đã khóa bảng. Bạn vẫn xem được; công cụ vẽ tạm khóa.','The host has locked the board. You can still view; drawing tools are paused.','ホストがボードをロックしました。閲覧はできますが、描画ツールは一時停止中です。');
}
function toastReason(){var r=reason();if(r)TCN.toast(reasonText(r))}

/* ---------- khung nhìn: zoom / pan ---------- */
var vp=$('#bdVp'),cv=$('#bdCv'),ctx=cv.getContext('2d'),world=$('#bdWorld'),over=$('#bdOver');
var view={z:.5,tx:0,ty:0},dpr=1,vw=0,vh=0,zoomed=false,animV=null;
function fitZ(){return Math.max(.05,Math.min((vw-24)/W,(vh-24)/H))}
function clampView(){var z=view.z;view.tx=W*z<=vw?(vw-W*z)/2:Math.min(48,Math.max(vw-W*z-48,view.tx));view.ty=H*z<=vh?(vh-H*z)/2:Math.min(48,Math.max(vh-H*z-48,view.ty))}
function applyView(){
  clampView();var tr='translate('+view.tx+'px,'+view.ty+'px) scale('+view.z+')';world.style.transform=tr;over.style.transform=tr;over.style.setProperty('--inv',1/view.z);world.style.setProperty('--inv',1/view.z);
  var zl=$('#bdZoomLbl');if(zl)zl.textContent=Math.round(view.z/fitZ()*100)+'%';
  posFloat();paint();
}
function setZoom(z,cx,cy){var mn=fitZ()*.7,mx=Math.max(2.5,fitZ()*6);z=Math.max(mn,Math.min(mx,z));var k=z/view.z;cx=cx==null?vw/2:cx;cy=cy==null?vh/2:cy;view.tx=cx-(cx-view.tx)*k;view.ty=cy-(cy-view.ty)*k;view.z=z;zoomed=true;applyView()}
function fit(anim){
  var z=fitZ(),to={z:z,tx:(vw-W*z)/2,ty:(vh-H*z)/2};zoomed=false;
  if(!anim||BD.reduced()){view.z=to.z;view.tx=to.tx;view.ty=to.ty;applyView();return}
  var from={z:view.z,tx:view.tx,ty:view.ty},t0=performance.now();cancelAnimationFrame(animV);
  (function st(n){var k=Math.min(1,(n-t0)/260),e=1-Math.pow(1-k,3);view.z=from.z+(to.z-from.z)*e;view.tx=from.tx+(to.tx-from.tx)*e;view.ty=from.ty+(to.ty-from.ty)*e;applyView();if(k<1)animV=requestAnimationFrame(st)})(t0);
}
function resize(){
  var r=vp.getBoundingClientRect();vw=r.width;vh=r.height;if(!vw||!vh)return;dpr=Math.min(window.devicePixelRatio||1,2.5);
  cv.width=Math.round(vw*dpr);cv.height=Math.round(vh*dpr);cv.style.width=vw+'px';cv.style.height=vh+'px';
  if(!zoomed){var z=fitZ();view.z=z;view.tx=(vw-W*z)/2;view.ty=(vh-H*z)/2}
  applyView();measure();
}
function measure(){var tl=$('#bdTools'),st=$('#bdStage');if(!tl)return;var comp=document.body.getAttribute('data-size')==='compact';st.style.setProperty('--bd-railw',tl.offsetWidth+'px');st.style.setProperty('--bd-barh',(tl.offsetHeight+(comp?56:0))+'px')}

/* ---------- vẽ canvas ---------- */
var raf=0,live=null,lasso=null,eraserAt=null,selOff={dx:0,dy:0};
function paint(){if(raf)return;raf=requestAnimationFrame(function(){raf=0;doPaint()})}
function doPaint(){
  if(!vw)return;ctx.setTransform(1,0,0,1,0,0);ctx.clearRect(0,0,cv.width,cv.height);
  ctx.setTransform(dpr*view.z,0,0,dpr*view.z,dpr*view.tx,dpr*view.ty);
  var st=S().strokes,selS=sel?sel.s:[];
  for(var i=0;i<st.length;i++){var s=st[i];if(s.f!==curF)continue;var inSel=selS.indexOf(s.id)>=0;if(inSel)BD.drawStroke(ctx,s,{halo:true,dx:selOff.dx,dy:selOff.dy});BD.drawStroke(ctx,s,inSel?{dx:selOff.dx,dy:selOff.dy}:null)}
  for(var k in remote){var r=remote[k];if(r.f===curF&&r.pts.length)BD.drawStroke(ctx,r)}
  if(live&&live.f===curF)BD.drawStroke(ctx,live);
  if(lasso&&lasso.length>1){ctx.save();ctx.lineWidth=2.2/view.z;ctx.setLineDash([8/view.z,6/view.z]);ctx.strokeStyle=BD.cssVar('--primary');ctx.fillStyle=BD.cssVar('--primary');ctx.globalAlpha=.9;ctx.beginPath();ctx.moveTo(lasso[0][0],lasso[0][1]);for(var j=1;j<lasso.length;j++)ctx.lineTo(lasso[j][0],lasso[j][1]);ctx.stroke();ctx.globalAlpha=.08;ctx.closePath();ctx.fill();ctx.restore()}
  if(eraserAt){ctx.save();ctx.lineWidth=2/view.z;ctx.strokeStyle=BD.cssVar('--ink-2');ctx.globalAlpha=.8;ctx.beginPath();ctx.arc(eraserAt.x,eraserAt.y,eraserR(),0,6.2832);ctx.stroke();ctx.restore()}
}
function eraserR(){return Math.max(10/view.z,penW*1.2)}

/* ---------- ghi chú dán (DOM, nằm dưới lớp mực) ---------- */
var notesEl=$('#bdNotes'),noteEls={};
function hash(s){var h=0;for(var i=0;i<s.length;i++)h=(h*31+s.charCodeAt(i))|0;return h}
function lockedByOther(st){return st.lock&&st.lock!==me&&now()-(st.lockT||0)<8000}
function noteH(st){var el=noteEls[st.id];return el?el.offsetHeight:BD.NOTE_MIN_H}
function renderNotes(){
  var list=S().stickies.filter(function(x){return x.f===curF}),keep={};
  list.forEach(function(st){
    keep[st.id]=1;var el=noteEls[st.id];
    if(!el){el=document.createElement('div');el.className='bd-note';el.setAttribute('data-id',st.id);el.innerHTML='<div class="tx"></div><div class="lk"></div><div class="by"><i></i><span></span></div>';notesEl.appendChild(el);noteEls[st.id]=el;el.style.setProperty('--rot',((hash(st.id)%5)-2)*.7+'deg')}
    if(!(act&&act.kind==='note'&&act.id===st.id)){el.style.left=st.x+'px';el.style.top=st.y+'px'}
    el.style.setProperty('--n',st.color||BD.NOTE_COLORS[0]);
    var tx=$('.tx',el);if(editing!==st.id){if(tx.textContent!==(st.text||''))tx.textContent=st.text||''}
    var emptyT=!(st.text||'').length&&editing!==st.id;el.classList.toggle('empty',emptyT);tx.setAttribute('data-ph',t('Ghi chú trống','Empty note','空のメモ'));
    var au=st.a||st.u,u=TCN.user(au);el.querySelector('.by').style.setProperty('--c',u.color);$('.by span',el).textContent=BD.callName(au);
    var lk=lockedByOther(st);el.classList.toggle('locked',!!lk);if(lk){el.style.setProperty('--c',TCN.user(st.lock).color);$('.lk',el).textContent=t(BD.callName(st.lock)+' đang sửa…',BD.callName(st.lock)+' is editing…',BD.callName(st.lock)+'さんが編集中…')}
    el.classList.toggle('sel',!!(sel&&sel.n.indexOf(st.id)>=0));
  });
  Object.keys(noteEls).forEach(function(id){if(!keep[id]){var e=noteEls[id];e.remove();delete noteEls[id]}});
  posFloat();
}
function noteAt(p){var a=S().stickies;for(var i=a.length-1;i>=0;i--){var st=a[i];if(st.f!==curF)continue;var h=noteH(st);if(p.x>=st.x&&p.x<=st.x+BD.NOTE_W&&p.y>=st.y&&p.y<=st.y+h)return st}return null}
function sticky(id){return S().stickies.filter(function(x){return x.id===id})[0]}

/* ---------- soạn chữ ghi chú dán (khóa mềm L.lock) ---------- */
var edBox=$('#bdEditor'),edTa=$('#bdEdTa'),edSend=null,edBeat=null,edThrottle=null;
function startEdit(id){
  var st=sticky(id);if(!st||!canDraw())return;
  if(lockedByOther(st)){TCN.toast({vi:BD.callName(st.lock)+' đang sửa ghi chú này',en:BD.callName(st.lock)+' is editing this note',ja:BD.callName(st.lock)+'さんがこのメモを編集中です'});return}
  if(editing&&editing!==id)endEdit();
  if(!st.a)L.sticky({id:id,u:st.u,a:st.u});
  if(!L.lock(id))return;
  editing=id;edTa.value=st.text||'';edBox.style.setProperty('--n',st.color||BD.NOTE_COLORS[0]);edBox.classList.add('show');
  edTa.setAttribute('placeholder',t('Gõ ghi chú…','Type a note…','メモを入力…'));
  posEditor();setTimeout(function(){edTa.focus();edTa.setSelectionRange(edTa.value.length,edTa.value.length)},30);
  clearInterval(edBeat);edBeat=setInterval(function(){if(editing)L.lock(editing)},4000);
  L.busy(false,true);renderNotes();
}
function endEdit(){
  if(!editing)return;var id=editing;editing=null;clearInterval(edBeat);clearTimeout(edThrottle);
  var st=sticky(id),txt=edTa.value;edBox.classList.remove('show');edTa.blur();
  if(st){if((txt||'').trim()===''){L.delSticky(id)}else{L.sticky({id:id,u:st.u,text:txt});L.unlock(id)}}
  L.busy(false,false);renderNotes();dirty('hint');
}
edTa.addEventListener('input',function(){clearTimeout(edThrottle);var id=editing;edThrottle=setTimeout(function(){var st=id&&sticky(id);if(st)L.sticky({id:id,u:st.u,text:edTa.value})},140);posEditor()});
edTa.addEventListener('blur',function(){setTimeout(function(){if(editing&&document.activeElement!==edTa)endEdit()},120)});
edTa.addEventListener('keydown',function(e){if(e.key==='Escape'){e.preventDefault();endEdit()}});
function posEditor(){
  if(!editing)return;var st=sticky(editing);if(!st){edBox.classList.remove('show');return}
  var z=view.z,h=noteH(st),x=view.tx+st.x*z,y=view.ty+st.y*z,w=Math.max(BD.NOTE_W*z,230),hh=Math.max(h*z,130);
  x=Math.max(8,Math.min(vw-w-8,x));y=Math.max(8,Math.min(vh-hh-8,y));
  edBox.style.left=x+'px';edBox.style.top=y+'px';edBox.style.width=w+'px';edBox.style.height=hh+'px';edTa.style.fontSize=Math.max(16,Math.min(34,24*z))+'px';
}

/* ---------- thanh thao tác nổi (xóa / sửa / đổi màu) ---------- */
var actBar=$('#bdAct'),selBox=$('#bdSelbox');
function selRect(){
  if(!sel||(!sel.s.length&&!sel.n.length))return null;var x1=1e9,y1=1e9,x2=-1e9,y2=-1e9,st=S().strokes;
  sel.s.forEach(function(id){var s=st.filter(function(q){return q.id===id})[0];if(!s)return;var b=BD.bbox(s),m=(s.w||4)*(s.tool==='highlight'?2.5:1.2);x1=Math.min(x1,b.x-m);y1=Math.min(y1,b.y-m);x2=Math.max(x2,b.x2+m);y2=Math.max(y2,b.y2+m)});
  sel.n.forEach(function(id){var n=sticky(id);if(!n)return;x1=Math.min(x1,n.x-6);y1=Math.min(y1,n.y-6);x2=Math.max(x2,n.x+BD.NOTE_W+6);y2=Math.max(y2,n.y+noteH(n)+6)});
  if(x1>x2)return null;return {x:x1+selOff.dx,y:y1+selOff.dy,w:x2-x1,h:y2-y1};
}
function posFloat(){
  var r=selRect();
  if(!r){selBox.style.display='none';actBar.classList.remove('show');posEditor();return}
  selBox.style.display='block';selBox.style.left=r.x+'px';selBox.style.top=r.y+'px';selBox.style.width=r.w+'px';selBox.style.height=r.h+'px';
  if(act&&(act.kind==='lasso'||act.kind==='selmove'||act.kind==='note')&&act.moved){actBar.classList.remove('show')}
  else{actBar.classList.add('show');var bw=actBar.offsetWidth,sx=view.tx+(r.x+r.w/2)*view.z-bw/2,sy=view.ty+r.y*view.z-58;if(sy<6)sy=view.ty+(r.y+r.h)*view.z+10;actBar.style.left=Math.max(6,Math.min(vw-bw-6,sx))+'px';actBar.style.top=Math.max(6,Math.min(vh-58,sy))+'px'}
  posEditor();
}
function renderAct(){
  var single=sel&&!sel.s.length&&sel.n.length===1;
  actBar.innerHTML=(single?'<button data-a="edit" aria-label="'+esc(t('Sửa chữ','Edit text','テキストを編集'))+'">'+TCN.icon('edit','sm')+'<span>'+esc(t('Sửa','Edit','編集'))+'</span></button><button data-a="color" aria-label="'+esc(t('Đổi màu','Change color','色を変更'))+'">'+TCN.icon('palette','sm')+'</button>':'')+'<button class="dg" data-a="del" aria-label="'+esc(t('Xóa vùng chọn','Delete selection','選択を削除'))+'">'+TCN.icon('trash','sm')+'<span>'+esc(t('Xóa','Delete','削除'))+'</span></button><button data-a="clr" aria-label="'+esc(t('Bỏ chọn','Deselect','選択解除'))+'">'+TCN.icon('x','sm')+'</button>';
}
actBar.addEventListener('click',function(e){
  var b=e.target.closest('[data-a]');if(!b||!sel)return;var a=b.getAttribute('data-a');
  if(a==='clr'){sel=null;renderNotes();paint();posFloat()}
  else if(a==='edit'){var id=sel.n[0];sel=null;renderNotes();posFloat();startEdit(id)}
  else if(a==='color'){var n=sticky(sel.n[0]);if(!n)return;var i=(BD.NOTE_COLORS.indexOf(n.color)+1)%BD.NOTE_COLORS.length,old=n.color;L.sticky({id:n.id,u:n.u,color:BD.NOTE_COLORS[i]});var nid=n.id;pushH({undo:function(){var q=sticky(nid);if(q)L.sticky({id:nid,u:q.u,color:old})},redo:function(){var q=sticky(nid);if(q)L.sticky({id:nid,u:q.u,color:BD.NOTE_COLORS[i]})}})}
  else if(a==='del'){deleteSel()}
});
function deleteSel(){
  if(!sel)return;var strokes=S().strokes.filter(function(s){return sel.s.indexOf(s.id)>=0}).map(clone),notes=S().stickies.filter(function(s){return sel.n.indexOf(s.id)>=0}).map(clone);
  strokes.forEach(function(s){L.delStroke(s.id)});notes.forEach(function(n){L.delSticky(n.id)});sel=null;
  pushH({undo:function(){strokes.forEach(function(s){L.addStroke(clone(s))});notes.forEach(function(n){L.sticky(clone(n))})},redo:function(){strokes.forEach(function(s){L.delStroke(s.id)});notes.forEach(function(n){L.delSticky(n.id)})}});
  renderNotes();paint();posFloat();dirty('hint');
}
function clone(o){return JSON.parse(JSON.stringify(o))}

/* ---------- lịch sử Hoàn tác / Làm lại CỦA RIÊNG MÌNH ---------- */
function pushH(h){hist.push(h);redoS.length=0;if(hist.length>80)hist.shift();dirty('tools')}
function undo(){
  if(!canDraw()){toastReason();return}
  var h=hist.pop();if(!h){TCN.toast({vi:'Không còn gì để hoàn tác',en:'Nothing to undo',ja:'元に戻す操作はありません'});return}
  endEdit();h.undo();redoS.push(h);
  if(!undoHinted){undoHinted=true;TCN.toast({vi:'Hoàn tác chỉ lùi thao tác của bạn, không đụng nét của người khác',en:'Undo only reverts your own actions, never other people’s ink',ja:'元に戻すのは自分の操作だけです。他の人の線は消えません'})}
  dirty('tools','canvas','notes','hint');
}
function redo(){if(!canDraw()){toastReason();return}var h=redoS.pop();if(!h)return;h.redo();hist.push(h);dirty('tools','canvas','notes','hint')}

/* ---------- Pointer Events: bút / ngón / chuột ---------- */
var ptrs={},gest=null,act=null;
function lp(e){var r=vp.getBoundingClientRect();return {sx:e.clientX-r.left,sy:e.clientY-r.top}}
function toL(sx,sy){return {x:(sx-view.tx)/view.z,y:(sy-view.ty)/view.z}}
function touchIds(){return Object.keys(ptrs).filter(function(k){return ptrs[k].type==='touch'})}
function effTool(e){if(!canDraw())return 'hand';if(e.pointerType==='pen'&&(e.buttons&32))return 'eraser';return tool}
function pressure(e){if(e.pointerType==='pen')return e.pressure>0?e.pressure:.5;return .5}
function palm(e){return e.pointerType==='touch'&&performance.now()-lastPen<900}
function notePen(){
  lastPen=performance.now();
  if(!penAutoDone){penAutoDone=true;if(!penOnly&&canDraw()){setPenOnly(true);TCN.toast({vi:'Đã nhận ra bút: bật “Chỉ nhận bút” để tránh chạm nhầm lòng bàn tay',en:'Pen detected: “Pen only” is on to avoid accidental palm touches',ja:'ペンを検出：手のひらの誤タッチを防ぐため「ペンのみ」をオンにしました'},{act:{vi:'Tắt',en:'Turn off',ja:'オフ'},fn:function(){setPenOnly(false)},ms:5200})}}
}
function setPenOnly(v){penOnly=v;BD.storeSet('bd-penonly',v?'1':'0');var sw=$('#swPen');if(sw){sw.classList.toggle('on',v);sw.setAttribute('aria-checked',v)}}
cv.addEventListener('pointerdown',function(e){
  if(e.pointerType==='pen')notePen();
  var l=lp(e);ptrs[e.pointerId]={sx:l.sx,sy:l.sy,type:e.pointerType};
  if(editing)endEdit();
  if(e.pointerType==='touch'&&touchIds().length>=2){startGesture();return}
  if(palm(e))return;
  begin(e,l);
});
cv.addEventListener('pointermove',function(e){
  if(e.pointerType==='pen')lastPen=performance.now();
  var l=lp(e),q=ptrs[e.pointerId];if(q){q.sx=l.sx;q.sy=l.sy}
  if(gest&&(e.pointerId==gest.a||e.pointerId==gest.b)){doGesture();return}
  if(!act||act.id!==e.pointerId)return;
  var evs=(e.getCoalescedEvents&&e.getCoalescedEvents())||[];if(!evs.length)evs=[e];
  for(var i=0;i<evs.length;i++){var ll=lp(evs[i]);move(evs[i],ll)}
  if(act&&act.kind==='draw')broadcastLive(false);
});
function up(e){
  var had=ptrs[e.pointerId];delete ptrs[e.pointerId];
  if(gest&&(e.pointerId==gest.a||e.pointerId==gest.b)){gest=null;return}
  if(act&&act.id===e.pointerId)finish(e.type==='pointercancel');
  if(!had)return;
}
cv.addEventListener('pointerup',up);cv.addEventListener('pointercancel',up);
cv.addEventListener('contextmenu',function(e){e.preventDefault()});
cv.addEventListener('wheel',function(e){e.preventDefault();var l=lp(e);if(e.ctrlKey||e.metaKey){setZoom(view.z*Math.exp(-e.deltaY*.01),l.sx,l.sy)}else{view.tx-=e.deltaX;view.ty-=e.deltaY;zoomed=true;applyView()}},{passive:false});

function startGesture(){
  cancelAct();var ids=touchIds(),a=ptrs[ids[0]],b=ptrs[ids[1]];
  gest={a:ids[0],b:ids[1],d0:Math.hypot(a.sx-b.sx,a.sy-b.sy)||1,cx:(a.sx+b.sx)/2,cy:(a.sy+b.sy)/2,z0:view.z,tx0:view.tx,ty0:view.ty};zoomed=true;
}
function doGesture(){
  var a=ptrs[gest.a],b=ptrs[gest.b];if(!a||!b)return;var d=Math.hypot(a.sx-b.sx,a.sy-b.sy)||1,cx=(a.sx+b.sx)/2,cy=(a.sy+b.sy)/2;
  var mn=fitZ()*.7,mx=Math.max(2.5,fitZ()*6),z=Math.max(mn,Math.min(mx,gest.z0*d/gest.d0)),wx=(gest.cx-gest.tx0)/gest.z0,wy=(gest.cy-gest.ty0)/gest.z0;
  view.z=z;view.tx=cx-wx*z;view.ty=cy-wy*z;applyView();
}
function cancelAct(){
  if(!act)return;
  if(act.kind==='draw'){L.strokeLive(act.s.id,curF,act.s.tool,act.s.color,act.s.w,[],true);live=null;L.busy(false,false)}
  else finish(true);
  act=null;paint();
}
function begin(e,l){
  var eff=effTool(e),p=toL(l.sx,l.sy);
  if(e.pointerType==='touch'&&penOnly&&canDraw()){
    var onObj=eff==='select'&&(noteAt(p)||inSel(p));
    if(!(eff==='hand'||eff==='sticky'||onObj))return;
  }
  try{cv.setPointerCapture(e.pointerId)}catch(_){}
  if(eff==='hand'){act={kind:'pan',id:e.pointerId,sx:l.sx,sy:l.sy,tx0:view.tx,ty0:view.ty};cv.classList.add('panning');return}
  if(eff==='pen'||eff==='highlight'){
    var s={id:BD.rid('s'),f:curF,tool:eff,color:inkColor,w:penW,pts:[[r1(p.x),r1(p.y),r2(pressure(e))]],t0:now()};
    act={kind:'draw',id:e.pointerId,s:s};live=s;L.busy(true,false);dirty('hint');paint();broadcastLive(false);return;
  }
  if(eff==='eraser'){act={kind:'erase',id:e.pointerId,erased:[],denied:false};eraserAt=p;eraseAt(p);paint();return}
  if(eff==='select'||eff==='sticky'){
    if(eff==='select'&&sel&&inSel(p)){act={kind:'selmove',id:e.pointerId,p0:p,moved:false};return}
    var n=noteAt(p);
    if(n){
      if(lockedByOther(n)){TCN.toast({vi:BD.callName(n.lock)+' đang sửa ghi chú này',en:BD.callName(n.lock)+' is editing this note',ja:BD.callName(n.lock)+'さんがこのメモを編集中です'});return}
      act={kind:'note',id:e.pointerId,nid:n.id,ox:p.x-n.x,oy:p.y-n.y,x0:n.x,y0:n.y,sx:l.sx,sy:l.sy,moved:false,u:n.u};return;
    }
    if(eff==='sticky'){act={kind:'place',id:e.pointerId,p:p,sx:l.sx,sy:l.sy,moved:false};return}
    sel=null;act={kind:'lasso',id:e.pointerId,moved:false};lasso=[[p.x,p.y]];renderNotes();posFloat();paint();
  }
}
function r1(v){return Math.round(v*10)/10}function r2(v){return Math.round(v*100)/100}
function inSel(p){var r=selRect();return !!r&&p.x>=r.x-14&&p.x<=r.x+r.w+14&&p.y>=r.y-14&&p.y<=r.y+r.h+14}
function move(e,l){
  var a=act;if(!a)return;var p=toL(l.sx,l.sy);
  switch(a.kind){
  case 'pan':view.tx=a.tx0+(l.sx-a.sx);view.ty=a.ty0+(l.sy-a.sy);zoomed=true;applyView();break;
  case 'draw':{var pts=a.s.pts,q=pts[pts.length-1],md=1.1/Math.max(.3,Math.min(1,view.z*1.4));if(Math.hypot(p.x-q[0],p.y-q[1])>=md){pts.push([r1(p.x),r1(p.y),r2(pressure(e))])}paint();break}
  case 'erase':eraserAt=p;eraseAt(p);paint();break;
  case 'lasso':lasso.push([p.x,p.y]);a.moved=true;paint();break;
  case 'selmove':selOff={dx:p.x-a.p0.x,dy:p.y-a.p0.y};a.moved=true;
    sel.n.forEach(function(id){var n=sticky(id),el=noteEls[id];if(n&&el){el.style.left=(n.x+selOff.dx)+'px';el.style.top=(n.y+selOff.dy)+'px'}});posFloat();paint();break;
  case 'note':{
    if(!a.moved&&Math.hypot(l.sx-a.sx,l.sy-a.sy)<8)break;
    if(!a.moved){a.moved=true;var el0=noteEls[a.nid];if(el0)el0.classList.add('dragging');sel=null;actBar.classList.remove('show')}
    var nx=Math.round(p.x-a.ox),ny=Math.round(p.y-a.oy),el=noteEls[a.nid];if(el){el.style.left=nx+'px';el.style.top=ny+'px'}
    a.nx=nx;a.ny=ny;if(!a.t||now()-a.t>90){a.t=now();L.sticky({id:a.nid,u:a.u,x:nx,y:ny})}break}
  case 'place':if(Math.hypot(l.sx-a.sx,l.sy-a.sy)>=10)a.moved=true;break;
  }
}
function broadcastLive(end){if(!act||act.kind!=='draw')return;var s=act.s;L.strokeLive(s.id,s.f,s.tool,s.color,s.w,s.pts.slice(-12),end)}
function finish(cancelled){
  var a=act;act=null;cv.classList.remove('panning');if(!a)return;
  switch(a.kind){
  case 'draw':{
    var s=a.s;live=null;
    if(cancelled){L.strokeLive(s.id,s.f,s.tool,s.color,s.w,[],true);L.busy(false,false);paint();break}
    if(s.pts.length<2){var q=s.pts[0];s.pts.push([r1(q[0]+.4),q[1],q[2]])}
    L.strokeLive(s.id,s.f,s.tool,s.color,s.w,[],true);
    var d=now()-s.t0,saved=L.addStroke({id:s.id,f:s.f,tool:s.tool,color:s.color,w:s.w,pts:s.pts,d:d}),snap=clone(saved);
    L.busy(false,false);if(!firstStroke){firstStroke=true;TCN.goal('live-draw-stroke')}
    pushH({undo:function(){var last=lastMine(snap.f);if(last&&last.id===snap.id)L.undoMine(snap.f);else L.delStroke(snap.id)},redo:function(){L.addStroke(clone(snap))}});
    dirty('canvas','hint');break}
  case 'erase':
    eraserAt=null;
    if(a.erased.length){var er=a.erased;pushH({undo:function(){er.forEach(function(s){L.addStroke(clone(s))})},redo:function(){er.forEach(function(s){L.delStroke(s.id)})}})}
    if(a.denied)TCN.toast({vi:'Chỉ Chủ sở hữu và Quản trị viên xóa được nét của người khác',en:'Only Owners and Admins can erase other people’s ink',ja:'他の人の線を消せるのはオーナーと管理者だけです'});
    dirty('hint');paint();break;
  case 'lasso':finishLasso(a);break;
  case 'selmove':
    if(a.moved&&(selOff.dx||selOff.dy)){var dx=selOff.dx,dy=selOff.dy;selOff={dx:0,dy:0};var ent={s:sel.s.slice(),n:sel.n.slice()};shiftSel(ent,dx,dy);sel={s:ent.s,n:ent.n};pushH({undo:function(){shiftSel(ent,-dx,-dy);sel={s:ent.s.slice(),n:ent.n.slice()}},redo:function(){shiftSel(ent,dx,dy);sel={s:ent.s.slice(),n:ent.n.slice()}}})}
    renderNotes();paint();posFloat();break;
  case 'note':{
    var el=noteEls[a.nid];if(el)el.classList.remove('dragging');
    if(a.moved&&!cancelled){var nx=a.nx,ny=a.ny,x0=a.x0,y0=a.y0,nid=a.nid,u=a.u;L.sticky({id:nid,u:u,x:nx,y:ny});pushH({undo:function(){var q=sticky(nid);if(q)L.sticky({id:nid,u:q.u,x:x0,y:y0})},redo:function(){var q=sticky(nid);if(q)L.sticky({id:nid,u:q.u,x:nx,y:ny})}});sel=null}
    else if(!cancelled){if(tool==='select'||tool==='sticky')startEdit(a.nid)}
    renderNotes();break}
  case 'place':
    if(!a.moved&&!cancelled)createNote(a.p);break;
  }
}
function lastMine(f){var a=S().strokes;for(var i=a.length-1;i>=0;i--){if(a[i].u===me&&a[i].f===f)return a[i]}return null}
function shiftSel(ent,dx,dy){
  var ns=[];ent.s.forEach(function(id){var s=S().strokes.filter(function(q){return q.id===id})[0];if(!s)return;var c=clone(s);c.id=BD.rid('s');c.pts=c.pts.map(function(p){return [r1(p[0]+dx),r1(p[1]+dy),p[2]]});L.delStroke(id);L.addStroke(c);ns.push(c.id)});
  ent.s=ns;ent.n.forEach(function(id){var n=sticky(id);if(n)L.sticky({id:id,u:n.u,x:Math.round(n.x+dx),y:Math.round(n.y+dy)})});
}
function finishLasso(a){
  var poly=lasso;lasso=null;var bx1=1e9,by1=1e9,bx2=-1e9,by2=-1e9;poly.forEach(function(p){bx1=Math.min(bx1,p[0]);by1=Math.min(by1,p[1]);bx2=Math.max(bx2,p[0]);by2=Math.max(by2,p[1])});
  if(poly.length<4||Math.max(bx2-bx1,by2-by1)<22/view.z){sel=null;renderNotes();posFloat();paint();return}
  var ss=[],ns=[];
  S().strokes.forEach(function(s){if(s.f!==curF||s.u!==me)return;var c=0;s.pts.forEach(function(p){if(BD.pip(poly,p[0],p[1]))c++});if(c/s.pts.length>=.5)ss.push(s.id)});
  S().stickies.forEach(function(n){if(n.f!==curF)return;if(BD.pip(poly,n.x+BD.NOTE_W/2,n.y+noteH(n)/2))ns.push(n.id)});
  if(!ss.length&&!ns.length){sel=null;if(!lassoHinted){lassoHinted=true;TCN.toast({vi:'Vòng chọn chỉ lấy nét của bạn và ghi chú dán',en:'The lasso picks only your ink and sticky notes',ja:'投げ縄で選べるのは自分の線と付箋だけです'})}}
  else{sel={s:ss,n:ns};selOff={dx:0,dy:0}}
  renderAct();renderNotes();posFloat();paint();
}
function eraseAt(p){
  var r=eraserR();S().strokes.slice().forEach(function(s){
    if(s.f!==curF)return;if(!BD.hitStroke(s,p.x,p.y,r))return;
    if(s.u!==me&&!L.isCoHost()){act.denied=true;return}
    act.erased.push(clone(s));L.delStroke(s.id);
  });
}
function createNote(p){
  var st=L.sticky({f:curF,x:Math.round(Math.max(0,Math.min(W-BD.NOTE_W,p.x-BD.NOTE_W/2))),y:Math.round(Math.max(0,Math.min(H-BD.NOTE_MIN_H,p.y-50))),text:'',color:BD.NOTE_COLORS[noteIdx%BD.NOTE_COLORS.length],a:me,t:now()});
  TCN.goal('live-sticky');var id=st.id;renderNotes();startEdit(id);
  pushH({undo:function(){var q=sticky(id);if(q){this.snap=clone(q);L.delSticky(id)}},redo:function(){if(this.snap)L.sticky(clone(this.snap))}});
}

/* ---------- khung (theo mục chương trình) ---------- */
function goFrame(id,by){
  if(id===curF||frameIdx(id)<0)return;endEdit();curF=id;sel=null;selOff={dx:0,dy:0};
  Object.keys(noteEls).forEach(function(k){noteEls[k].remove();delete noteEls[k]});
  dirty('notes','canvas','frames','hint','top','act');
  if(!BD.reduced()&&world.animate){world.animate([{opacity:.25},{opacity:1}],{duration:280,easing:'ease-out'})}
  if(by==='user'){follow=(id===agendaFrame())}
}
function applySession(){
  var s=S().session,sp=s.spotlight,key=sp?sp.u+':'+sp.f:'',agChanged=s.agendaIdx!==lastAgenda;lastAgenda=s.agendaIdx;
  if(key!==lastSpotKey){lastSpotKey=key;if(sp&&sp.u!==me){followSpot=true}}
  if(sp&&sp.u!==me&&followSpot&&sp.f){goFrame(sp.f,'spot');return}
  if(agChanged&&follow){var af=agendaFrame();if(af)goFrame(af,'auto')}
}
lastSpotKey=S().session.spotlight?S().session.spotlight.u+':'+S().session.spotlight.f:'';

/* ---------- dựng giao diện ---------- */
var dirtySet={},dRaf=0;
function dirty(){for(var i=0;i<arguments.length;i++)dirtySet[arguments[i]]=1;if(!dRaf)dRaf=requestAnimationFrame(flush)}
function dirtyAll(){dirty('top','people','spot','banners','frames','tools','notes','canvas','hint','mins','add','act','mode')}
function flush(){
  dRaf=0;var d=dirtySet;dirtySet={};
  if(frameIdx(curF)<0){curF=agendaFrame();d.notes=d.canvas=d.frames=1}
  if(d.top)renderTop();if(d.people)renderPeople();if(d.spot)renderSpot();if(d.banners)renderBanners();if(d.frames)renderFrames();
  if(d.tools)renderTools();if(d.notes)renderNotes();if(d.canvas){paint()}if(d.hint)renderHint();if(d.mins)renderMinutes();if(d.add)renderAdd();if(d.act){renderAct();posFloat()}if(d.mode)renderModeMenu();
}
function elapsed(){var s=S().session;return BD.dur(now()-(s.started||now()))}
function renderTop(){
  var s=S().session,ag=s.agenda[s.agendaIdx],n=s.agenda.length;
  $('#bdTitle').textContent=s.title;
  var agt=ag?TCN.t(ag.t):'';
  $('#bdSub').textContent=t('Mục '+(s.agendaIdx+1)+'/'+n+': '+agt+' · '+elapsed(),'Item '+(s.agendaIdx+1)+'/'+n+': '+agt+' · '+elapsed(),'項目 '+(s.agendaIdx+1)+'/'+n+'：'+agt+' · '+elapsed());
  var m=L.mode()||'watch',b=$('#bdModeBtn');
  b.innerHTML=(m==='draw'?BD.ico('pen','sm'):TCN.icon(m==='type'?'keyboard':'eye','sm'))+'<span class="lbl">'+esc(BD.modeName(m))+'</span>'+TCN.icon('chevron_d','sm');
  b.classList.toggle('ro',m!=='draw');
  b.setAttribute('aria-label',t('Chế độ tham gia: '+BD.modeName(m)+'. Chạm để đổi','Participation mode: '+BD.modeName(m)+'. Tap to change','参加モード：'+BD.modeName(m)+'。タップで変更'));
  $('#miHost').classList.toggle('hide',!L.isCoHost());
  var hand=S().hands.indexOf(me)>=0;$('#miHandT').textContent=hand?t('Hạ tay','Lower hand','手を下げる'):t('Giơ tay','Raise hand','手を挙げる');
  $('#miSimT').textContent=simOn?t('Dừng mô phỏng','Stop simulation','シミュレーションを停止'):t('Mô phỏng đồng đội','Simulate teammates','チームメイトを再現');
  $('#miSideT').textContent=document.body.getAttribute('data-hand')==='left'?t('Chuyển thanh công cụ sang phải','Move toolbar to the right','ツールバーを右へ'):t('Chuyển thanh công cụ sang trái','Move toolbar to the left','ツールバーを左へ');
  $('#bdFtitle').textContent=(frames()[frameIdx(curF)]||{}).title||'';
}
function pendTxt(){return pending?t('Chưa gửi '+pending,'Unsent '+pending,'未送信 '+pending+'件'):t('Đã lưu trên máy','Saved on device','端末に保存済み')}
function devName(d){return d==='ipad'?'iPad':d==='web'?'Web':t('điện thoại','phone','スマホ')}
function renderPeople(){
  var s=S(),ids=Object.keys(s.participants).filter(function(k){return s.participants[k].online});
  ids.sort(function(a,b){if(a===me)return -1;if(b===me)return 1;var pa=s.participants[a],pb=s.participants[b];return (pb.drawing?2:pb.typing?1:0)-(pa.drawing?2:pa.typing?1:0)||pa.since-pb.since});
  var h='<div class="bd-pp-row" role="list">',dr=[],ty=[];
  ids.forEach(function(id){
    var p=s.participants[id],u=TCN.user(id),hand=s.hands.indexOf(id)>=0,st=p.drawing?'drawing':p.typing?'typing':'';
    if(p.drawing)dr.push(id);if(p.typing)ty.push(id);
    var al=u.name+(id===me?t(' (bạn)',' (you)','（あなた）'):'')+', '+devName(p.device)+', '+BD.modeName(p.mode)+(p.drawing?', '+t('đang vẽ','drawing','描画中'):'')+(p.typing?', '+t('đang gõ','typing','入力中'):'')+(hand?', '+t('giơ tay','hand raised','挙手中'):'');
    h+='<button class="bd-pp '+st+(id===me?' me':'')+'" role="listitem" style="--c:'+u.color+'" data-go="SCR-LIVE-PEOPLE" aria-label="'+esc(al)+'">'+TCN.avatar(u,'')+'<span class="dev">'+BD.devIcon(p.device)+'</span>'+(p.drawing?'<span class="act">'+BD.ico('pen')+'</span>':p.typing?'<span class="act">'+TCN.icon('keyboard')+'</span>':'')+(hand?'<span class="hand" aria-hidden="true">✋</span>':'')+'</button>';
  });
  h+='</div>';
  var parts=[];
  dr.forEach(function(id){if(id!==me)parts.push('<b>'+esc(BD.callName(id))+'</b> '+esc(t('đang vẽ','is drawing','が描画中')))});
  ty.forEach(function(id){if(id!==me)parts.push('<b>'+esc(BD.callName(id))+'</b> '+esc(t('đang gõ','is typing','が入力中')))});
  h+='<div class="bd-status" aria-live="polite">'+(parts.length?parts.join(' · '):'<span class="muted">'+esc(t(ids.length+' người trong phòng','Number in room: '+ids.length,'参加者 '+ids.length+'人'))+'</span>')+'</div>';
  h+=isOff()?'<button class="sync-pill offline" data-go="SCR-LIVE-OFFLINE"><span class="d"></span>'+esc(pendTxt())+'</button>':'<span class="sync-pill"><span class="d"></span>'+esc(t('Đã đồng bộ','Synced','同期済み'))+'</span>';
  var el=$('#bdPeople');el.innerHTML=h;
}
function renderSpot(){
  var sp=S().session.spotlight,el=$('#bdSpot');
  if(!sp){el.classList.add('hide');return}
  el.classList.remove('hide');var mine=sp.u===me,nm=BD.callName(sp.u),fr=frames()[frameIdx(sp.f)];
  var txt=mine?t('Bạn đang trình bày — mọi người đang theo bạn','You are presenting — everyone follows you','あなたが発表中です — 全員が追従しています'):t(nm+' đang trình bày','Presenter: '+nm,nm+'さんが発表中');
  var btn=mine?'<button class="chip" data-sp="stop">'+esc(t('Dừng','Stop','停止'))+'</button>':(followSpot?'<button class="chip sel" data-sp="tg" aria-pressed="true">'+TCN.icon('check','sm')+esc(t('Đang theo dõi','Following','追従中'))+'</button>':'<button class="chip" data-sp="tg" aria-pressed="false">'+esc(t('Về chỗ '+nm,'Back to '+nm,nm+'さんの画面へ'))+'</button>');
  el.innerHTML=TCN.icon('sparkle')+'<span class="txt">'+esc(txt)+(fr?'<span class="muted"> · '+esc(fr.title)+'</span>':'')+'</span>'+btn;
}
$('#bdSpot').addEventListener('click',function(e){var b=e.target.closest('[data-sp]');if(!b)return;if(b.getAttribute('data-sp')==='stop'){L.spotlight(false);return}followSpot=!followSpot;var sp=S().session.spotlight;if(followSpot&&sp)goFrame(sp.f,'spot');renderSpot()});
function renderBanners(){
  var r=reason(),h='';
  if(demoNote)h+='<div class="banner slim">'+TCN.icon('info','sm')+'<span>'+esc(t('Thử: bạn đang xem bằng tài khoản '+BD.uname(me)+' ('+BD.roleName(role)+') để thấy trạng thái này.','Demo: you are viewing as '+BD.uname(me)+' ('+BD.roleName(role)+') to show this state.','デモ：この状態を見せるため '+BD.uname(me)+'（'+BD.roleName(role)+'）として表示しています。'))+'</span></div>';
  if(isOff())h+='<div class="banner warn slim">'+TCN.icon('wifi_off','sm')+'<span>'+esc(t('Ngoại tuyến. Nét và ghi chú vẫn lưu trên máy, tự gửi khi có mạng.','Offline. Ink and notes stay on this device and send when you reconnect.','オフライン。線とメモは端末に保存され、接続後に自動送信されます。'))+'</span><button class="act" data-go="SCR-LIVE-OFFLINE">'+esc(pending?pendTxt():t('Xem chi tiết','Details','詳細'))+'</button></div>';
  if(r==='locked')h+='<div class="banner warn">'+TCN.icon('lock','sm')+'<span>'+esc(reasonText(r))+'</span></div>';
  if(r==='role')h+='<div class="banner">'+TCN.icon('eye','sm')+'<span>'+esc(reasonText(r))+'</span><button class="act" data-go="SCR-LIVE-WATCH">'+esc(t('Mở màn hình Chỉ xem','Open Watch screen','閲覧画面を開く'))+'</button></div>';
  if(r==='mode')h+='<div class="banner">'+TCN.icon('eye','sm')+'<span>'+esc(reasonText(r))+'</span><button class="act" data-mode="draw">'+esc(t('Vẽ & ghi','Draw & note','描画とメモ'))+'</button></div>';
  var el=$('#bdBanners');el.innerHTML=h;
}
$('#bdBanners').addEventListener('click',function(e){var b=e.target.closest('[data-mode]');if(b)chooseMode(b.getAttribute('data-mode'))});
function renderFrames(){
  var fs=frames(),ai=Math.min(S().session.agendaIdx,fs.length-1),h='';
  fs.forEach(function(f,i){h+='<button class="bd-frame'+(f.id===curF?' sel':'')+'" data-f="'+f.id+'" aria-pressed="'+(f.id===curF)+'"><span class="n">'+(i+1)+'</span><span class="tt">'+esc(f.title)+'</span>'+(i===ai?'<span class="now" role="img" aria-label="'+esc(t('Mục đang họp','Current agenda item','現在の項目'))+'"></span>':'')+'</button>'});
  var af=agendaFrame();
  if(curF!==af)h+='<button class="bd-frame back" data-act="back"><span class="n">'+TCN.icon('arrow_l','sm')+'</span><span class="tt">'+esc(t('Về mục đang họp','Back to current item','現在の項目へ'))+'</span></button>';
  if(L.isCoHost()&&curF!==af&&frameIdx(curF)<S().session.agenda.length)h+='<button class="bd-frame setnow" data-act="setnow"><span class="tt">'+esc(t('Đặt làm mục đang họp','Make this the current item','現在の項目にする'))+'</span></button>';
  if(canDraw())h+='<button class="bd-frame add" data-open="dFrame" aria-label="'+esc(t('Thêm khung','Add frame','フレームを追加'))+'">'+TCN.icon('plus','sm')+'<span class="tt">'+esc(t('Thêm khung','Add frame','フレームを追加'))+'</span></button>';
  $('#bdFrames').innerHTML=h;
}
$('#bdFrames').addEventListener('click',function(e){
  var b=e.target.closest('[data-f],[data-act]');if(!b)return;
  if(b.hasAttribute('data-f')){goFrame(b.getAttribute('data-f'),'user');if(b.getAttribute('data-f')!==curF)return;renderFrames();return}
  var a=b.getAttribute('data-act');
  if(a==='back'){follow=true;var sp=S().session.spotlight;if(sp&&sp.u!==me&&followSpot&&sp.f)goFrame(sp.f,'spot');else goFrame(agendaFrame(),'auto');renderFrames()}
  if(a==='setnow'){var i=frameIdx(curF);if(i>=0){L.agenda(i);follow=true;TCN.toast({vi:'Đã chuyển mục đang họp — mọi người đang theo dõi sẽ đi theo',en:'Current item changed — people following will move with you',ja:'現在の項目を変更しました。追従中の人も移動します'})}}
});
function renderHint(){
  var empty=!S().strokes.some(function(s){return s.f===curF})&&!S().stickies.some(function(s){return s.f===curF})&&!live&&!Object.keys(remote).length,el=$('#bdHint');
  if(!empty){el.classList.add('hide');return}
  el.classList.remove('hide');var cd=canDraw();
  el.innerHTML='<div class="card"><svg class="sq" viewBox="0 0 160 60" aria-hidden="true"><path d="M8 40C22 8 40 8 50 30s22 28 36 4 20-34 34-8 18 20 32-2"/></svg><h3 class="t-h mt2">'+esc(cd?t('Bảng còn trống','This board is empty','ボードはまだ空です'):t('Khung này chưa có gì','Nothing on this frame yet','このフレームにはまだ何もありません'))+'</h3>'+
  (cd?'<ul><li>'+BD.ico('pen')+'<span>'+esc(t('Vẽ bằng bút Apple Pencil, ngón tay hoặc chuột','Draw with Apple Pencil, finger or mouse','Apple Pencil・指・マウスで描く'))+'</span></li><li>'+BD.ico('sticky')+'<span>'+esc(t('Chọn Ghi chú dán rồi chạm vào bảng để đặt','Pick Sticky note, then tap the board to place one','付箋を選んでボードをタップして貼る'))+'</span></li><li>'+BD.ico('twofinger')+'<span>'+esc(t('Hai ngón tay để cuộn và phóng to bảng','Two fingers to scroll and zoom the board','2本指でボードをスクロール・拡大'))+'</span></li></ul>':'<p class="t-sm soft mt2">'+esc(t('Nét của người trình bày sẽ hiện ngay ở đây khi họ bắt đầu vẽ.','Ink appears here as soon as someone starts drawing.','誰かが描き始めるとここに表示されます。'))+'</p>')+'</div>';
}

/* ----- công cụ ----- */
var toolSig='';
var TOOLS=[['pen','Bút','Pen','ペン'],['highlight','Bút nhấn','Highlighter','蛍光ペン'],['eraser','Tẩy','Eraser','消しゴム'],['select','Chọn','Select','選択'],['sticky','Ghi chú dán','Sticky note','付箋'],['hand','Di chuyển','Pan','移動']];
function histBtns(locked,cls){
  var u=t('Hoàn tác của tôi','Undo mine','自分の操作を元に戻す');
  return '<button class="'+cls+(locked?' lk':'')+'" data-act="undo"'+(hist.length?'':' disabled')+' aria-label="'+esc(u)+'" title="'+esc(u+' (Ctrl/⌘ Z)')+'">'+TCN.icon('undo')+(cls?'<span class="lb">'+esc(t('Hoàn tác','Undo','元に戻す'))+'</span>':'')+'</button><button class="'+cls+(locked?' lk':'')+'" data-act="redo"'+(redoS.length?'':' disabled')+' aria-label="'+esc(t('Làm lại','Redo','やり直す'))+'" title="'+esc(t('Làm lại','Redo','やり直す'))+'">'+TCN.icon('redo')+(cls?'<span class="lb">'+esc(t('Làm lại','Redo','やり直す'))+'</span>':'')+'</button>';
}
function renderTools(){
  var r=reason(),el=$('#bdTools'),sig=[r,tool,hist.length,redoS.length,inkColor,noteIdx,P.lang,L.mode(),S().session.boardLocked,document.body.getAttribute('data-size')].join('|');
  if(sig===toolSig)return;toolSig=sig;
  if(r==='role'||r==='mode'){
    el.classList.add('ro');$('#bdHist').innerHTML='';
    var ok=r==='mode'&&L.allowedModes().indexOf('draw')>=0;
    el.innerHTML='<div class="bd-ro"><div class="txt"><b>'+esc(r==='role'?t('Chế độ chỉ xem','View-only mode','閲覧のみモード'):t('Bạn đang ở chế độ '+BD.modeName(L.mode()),'You are in '+BD.modeName(L.mode())+' mode',BD.modeName(L.mode())+'モード中'))+'</b>'+esc(r==='role'?t('Vai trò '+BD.roleName(role)+' không vẽ được. Bạn vẫn kéo để di chuyển bảng, hai ngón để phóng to.','The '+BD.roleName(role)+' role can’t draw. You can still drag to pan and pinch to zoom.',BD.roleName(role)+'は描画できません。ドラッグで移動、ピンチで拡大はできます。'):t('Công cụ vẽ ẩn để tránh chạm nhầm. Kéo để di chuyển bảng.','Drawing tools are hidden to avoid mis-taps. Drag to pan the board.','誤タッチを防ぐため描画ツールは非表示です。ドラッグでボードを移動できます。'))+'</div>'+
      (r==='role'?'<button class="btn tonal sm" data-go="SCR-LIVE-WATCH">'+TCN.icon('eye','sm')+esc(t('Mở Chỉ xem','Open Watch','閲覧画面'))+'</button>':(ok?'<button class="btn primary sm" data-mode="draw">'+BD.ico('pen','sm')+esc(t('Chuyển sang Vẽ & ghi','Switch to Draw & note','描画とメモに切替'))+'</button>':''))+'</div>';
    measure();return;
  }
  el.classList.remove('ro');var locked=r==='locked',h='';
  if(locked)h+='<div class="bd-lockline">'+TCN.icon('lock','sm')+'<span>'+esc(t('Bảng đã khóa','Board locked','ロック中'))+'</span></div>';
  TOOLS.forEach(function(x){var nm=P.lang==='en'?x[2]:P.lang==='ja'?x[3]:x[1];h+='<button class="bd-tool'+(tool===x[0]?' on':'')+(locked?' lk':'')+'" data-tool="'+x[0]+'" aria-pressed="'+(tool===x[0])+'"'+(locked?' aria-disabled="true"':'')+' aria-label="'+esc(nm)+'" title="'+esc(nm)+'">'+BD.ico(x[0]==='select'?'lasso':x[0])+'<span class="lb">'+esc(nm)+'</span></button>'});
  h+='<span class="bd-sep"></span><button class="bd-tool'+(locked?' lk':'')+'" data-act="pop" aria-label="'+esc(t('Màu và độ dày','Color and size','色と太さ'))+'" title="'+esc(t('Màu và độ dày','Color and size','色と太さ'))+'"><span class="cdot" style="--c:'+(tool==='sticky'?'color-mix(in srgb,'+BD.NOTE_COLORS[noteIdx%5]+' 100%,var(--surface))':BD.inkColor(inkColor))+'"></span><span class="lb">'+esc(t('Màu','Color','色'))+'</span></button>';
  var hb=histBtns(locked,'bd-tool hist');
  h+='<span class="bd-sep hist"></span>'+hb;
  $('#bdHist').innerHTML=histBtns(locked,'');
  el.innerHTML=h;measure();
}
function toolClick(e){
  var b=e.target.closest('[data-tool],[data-act],[data-mode]');if(!b)return;
  if(b.hasAttribute('data-mode')){chooseMode(b.getAttribute('data-mode'));return}
  if(!canDraw()){toastReason();return}
  if(b.hasAttribute('data-tool')){var nt=b.getAttribute('data-tool');if(nt===tool&&(nt==='pen'||nt==='highlight'||nt==='sticky'||nt==='eraser')){togglePop();return}setTool(nt);return}
  var a=b.getAttribute('data-act');if(a==='pop')togglePop();if(a==='undo')undo();if(a==='redo')redo();
}
$('#bdTools').addEventListener('click',toolClick);$('#bdHist').addEventListener('click',toolClick);
function setTool(x){if(tool===x)return;tool=x;BD.storeSet('bd-tool',x);if(x!=='select'){sel=null;renderNotes()}closePop();cv.setAttribute('data-tool',x);dirty('tools','act','canvas');posFloat()}

/* ----- bảng màu / độ dày ----- */
var pop=$('#bdPop');
function renderPop(){
  var ink=BD.INK(me),h='';ink.forEach(function(c,i){h+='<button style="--c:'+BD.inkColor(c)+'" class="'+(c.toLowerCase()===inkColor.toLowerCase()?'on':'')+'" data-ink="'+c+'" aria-label="'+esc(t(i===0?'Màu của bạn':'Màu '+(i+1),i===0?'Your color':'Color '+(i+1),i===0?'あなたの色':'色'+(i+1)))+'"></button>'});
  $('#swInk').innerHTML=h;
  var n='';BD.NOTE_COLORS.forEach(function(c,i){n+='<button style="--c:'+c+'" class="'+(i===noteIdx%5?'on':'')+'" data-note="'+i+'" aria-label="'+esc(t('Giấy dán '+(i+1),'Note color '+(i+1),'付箋の色'+(i+1)))+'"></button>'});
  $('#swNote').innerHTML=n;
  $('#popInk').classList.toggle('hide',tool==='sticky'||tool==='eraser'||tool==='hand'||tool==='select');
  $('#popW').classList.toggle('hide',tool==='sticky'||tool==='hand'||tool==='select');
  $('#popNote').classList.toggle('hide',tool!=='sticky');
  $('#wRange').value=penW;var pw=$('#wPrev');pw.style.height=Math.max(2,penW*(tool==='highlight'?2.2:1))+'px';pw.style.background=BD.inkColor(inkColor);
  pw.style.opacity=tool==='highlight'?.4:1;
  var sw=$('#swPen');sw.classList.toggle('on',penOnly);sw.setAttribute('aria-checked',penOnly);
}
function placePop(){
  var secs=$$('.sec',pop).filter(function(x){return !x.classList.contains('hide')});secs.forEach(function(x,i){x.style.borderTop=i?'':'0';x.style.marginTop=i?'':'0';x.style.paddingTop=i?'':'0'});
  if(document.body.getAttribute('data-size')!=='expanded'){pop.style.top='';return}
  var b=$('#bdTools [data-act="pop"]'),st=$('#bdStage').getBoundingClientRect();if(!b)return;var br=b.getBoundingClientRect(),ph=pop.offsetHeight;
  pop.style.top=Math.max(8,Math.min(st.height-ph-8,br.top-st.top+br.height/2-ph/2))+'px';
}
function togglePop(){if(pop.classList.contains('show')){closePop();return}renderPop();measure();placePop();pop.classList.add('show')}
function closePop(){pop.classList.remove('show')}
pop.addEventListener('click',function(e){
  var i=e.target.closest('[data-ink]'),n=e.target.closest('[data-note]');
  if(i){inkColor=i.getAttribute('data-ink');BD.storeSet('bd-ink-'+me,inkColor);renderPop();placePop();dirty('tools')}
  if(n){noteIdx=+n.getAttribute('data-note');BD.storeSet('bd-note',noteIdx);renderPop();dirty('tools')}
});
$('#wRange').addEventListener('input',function(){penW=+this.value;BD.storeSet('bd-w',penW);renderPop();placePop()});
pop.addEventListener('tcn:change',function(e){if(e.target.id==='swPen'){penOnly=e.target.classList.contains('on');BD.storeSet('bd-penonly',penOnly?'1':'0');penAutoDone=true}});
document.addEventListener('pointerdown',function(e){if(pop.classList.contains('show')&&!e.target.closest('#bdPop,[data-act="pop"]'))closePop()},true);

/* ----- chế độ tham gia ----- */
function renderModeMenu(){
  var al=L.allowedModes(),cur=L.mode(),h='';
  [['draw','Bảng lớn, bút và ghi chú dán','Large board, pen and sticky notes','大きなボードでペンと付箋',BD.ico('pen')],['type','Gõ quyết định, công việc, câu hỏi','Type decisions, tasks and questions','決定事項・タスク・質問を入力',TCN.icon('keyboard')],['watch','Xem và theo dõi người trình bày','Watch and follow the presenter','閲覧して発表者を追う',TCN.icon('eye')]].forEach(function(m){
    var ok=al.indexOf(m[0])>=0,c=m[0]===cur;
    h+='<button class="bd-mi'+(c?' cur':'')+(ok?'':' lk')+'" data-mode="'+m[0]+'" '+(ok?'':'aria-disabled="true" ')+'role="menuitemradio" aria-checked="'+c+'"><span class="ic1">'+m[4]+'</span><span class="tx"><b>'+esc(BD.modeName(m[0]))+'</b>'+(ok?'<span>'+esc(t(m[1],m[2],m[3]))+'</span>':'<span class="why">'+esc(t('Vai trò '+BD.roleName(role)+' chỉ xem được','The '+BD.roleName(role)+' role can only watch',BD.roleName(role)+'の権限では閲覧のみです'))+'</span>')+'</span>'+(c?'<span class="tick">'+TCN.icon('check')+'</span>':(ok?'':'<span class="tick" style="color:var(--ink-3)">'+TCN.icon('lock','sm')+'</span>'))+'</button>';
  });
  $('#mMode').innerHTML=h;
}
$('#mMode').addEventListener('click',function(e){var b=e.target.closest('[data-mode]');if(!b)return;if(b.getAttribute('aria-disabled')==='true'){TCN.toast({vi:'Vai trò '+BD.roleName(role)+' chỉ xem được',en:'The '+BD.roleName(role)+' role can only watch',ja:BD.roleName(role)+'の権限では閲覧のみです'});return}TCN.close();chooseMode(b.getAttribute('data-mode'))});
function chooseMode(m){
  if(!L.setMode(m)){TCN.toast({vi:'Vai trò '+BD.roleName(role)+' chỉ xem được',en:'The '+BD.roleName(role)+' role can only watch',ja:BD.roleName(role)+'の権限では閲覧のみです'});return}
  endEdit();sel=null;dirtyAll();
  var go=m==='type'?'SCR-LIVE-TYPE':m==='watch'?'SCR-LIVE-WATCH':null;
  TCN.toast({vi:'Chế độ: '+BD.modeName(m),en:'Mode: '+BD.modeName(m),ja:'モード：'+BD.modeName(m)},go?{act:{vi:'Mở màn hình này',en:'Open that screen',ja:'その画面を開く'},fn:function(){TCN.go(go)}}:null);
}

/* ----- biên bản ----- */
var side=$('#bdSide');
function minutesSorted(){return S().minutes.slice().sort(function(a,b){return (a.t||0)-(b.t||0)})}
function renderMinutes(){
  var all=minutesSorted(),list=minFilter==='all'?all:all.filter(function(m){return m.lane===minFilter}),cnt={};all.forEach(function(m){cnt[m.lane]=(cnt[m.lane]||0)+1});
  $('#bdMinCount').textContent=all.length;$('#bdMinCount2').textContent=all.length;
  var lc='<button class="chip'+(minFilter==='all'?' sel':'')+'" data-lane="all">'+esc(t('Tất cả','All','すべて'))+' <span class="c">'+all.length+'</span></button>';
  BD.LANES.forEach(function(l){lc+='<button class="chip'+(minFilter===l?' sel':'')+'" data-lane="'+l+'">'+esc(BD.laneName(l))+' <span class="c">'+(cnt[l]||0)+'</span></button>'});
  $('#bdLanes').innerHTML=lc;
  var firstTime=seenMin===null;if(firstTime)seenMin={};
  var h='';
  list.forEach(function(m){
    var u=TCN.user(m.u),fresh=!firstTime&&!seenMin[m.id];seenMin[m.id]=1;
    var meta='<span class="ln '+m.lane+'">'+esc(BD.laneName(m.lane))+'</span>'+TCN.avatar(u,'xs')+'<span>'+esc(BD.callName(m.u))+' · '+BD.clock(m.t||now())+'</span>';
    if(m.assignee)meta+='<span>→ '+esc(BD.callName(m.assignee))+'</span>';if(m.due)meta+='<span>'+esc(t('Hạn ','Due ','期限 ')+m.due)+'</span>';
    h+='<div class="bd-min'+(fresh?' new':'')+(m.done?' done':'')+'" data-id="'+m.id+'"><span class="bd-lane '+m.lane+'">'+TCN.icon(BD.LANE_ICON[m.lane]||'note','sm')+'</span><div class="txt"><div class="m1">'+esc(m.text)+'</div><div class="m2">'+meta+'</div></div>'+(m.lane==='action'?'<button class="check-hit" data-done="'+m.id+'" role="checkbox" aria-checked="'+(!!m.done)+'" aria-label="'+esc(t('Hoàn thành','Done','完了'))+'"><span class="check round'+(m.done?' on':'')+'" data-lock="1">'+TCN.icon('check','sm')+'</span></button>':'')+'</div>';
  });
  if(!list.length)h='<div class="bd-none">'+esc(minFilter==='all'?t('Chưa có mục nào. Ghi quyết định, công việc hoặc câu hỏi ở ô bên dưới.','Nothing here yet. Add a decision, task or question below.','まだ項目がありません。下の入力欄から決定事項・タスク・質問を追加できます。'):t('Chưa có mục nào ở làn này.','Nothing in this lane yet.','このレーンにはまだ項目がありません。'))+'</div>';
  var box=$('#bdList'),near=box.scrollHeight-box.scrollTop-box.clientHeight<80;box.innerHTML=h;if(near||firstTime)box.scrollTop=box.scrollHeight;
  var last=all[all.length-1];$('#bdMinPv').textContent=last?(BD.laneName(last.lane)+': '+last.text):t('Chưa có mục nào — chạm để ghi','Nothing yet — tap to add','まだ項目なし — タップして追加');
}
$('#bdLanes').addEventListener('click',function(e){var b=e.target.closest('[data-lane]');if(b){minFilter=b.getAttribute('data-lane');renderMinutes()}});
$('#bdList').addEventListener('click',function(e){
  var b=e.target.closest('[data-done]');if(!b)return;if(!L.canType()){TCN.toast({vi:'Bạn chưa đánh dấu được: '+addWhy(),en:'You can’t mark this yet: '+addWhy(),ja:'まだ操作できません：'+addWhy()});return}
  var m=S().minutes.filter(function(x){return x.id===b.getAttribute('data-done')})[0];if(m)L.minute({id:m.id,u:m.u,t:m.t,done:!m.done});
});
function addWhy(){var r=rk(role)<rk('editor');return r?t('Vai trò '+BD.roleName(role)+' chỉ xem và bình luận được','The '+BD.roleName(role)+' role can only view and comment',BD.roleName(role)+'は閲覧とコメントのみです'):t('chế độ Chỉ xem không gõ được vào biên bản','Watch-only mode can’t type into the minutes','閲覧のみモードでは議事録に入力できません')}
function renderAdd(){
  var can=L.canType(),lanes='';
  BD.LANES.forEach(function(l){lanes+='<button class="chip'+(addLane===l?' sel':'')+'" data-al="'+l+'" aria-pressed="'+(addLane===l)+'">'+TCN.icon(BD.LANE_ICON[l],'sm')+esc(BD.laneName(l))+'</button>'});
  $('#bdAddLanes').innerHTML=lanes;
  var who=$('#bdWho'),sl=$('#bdAssignee');who.classList.toggle('hide',addLane!=='action'||!can);
  var o='<option value="">'+esc(t('Giao cho: chưa chọn','Assign to: nobody','担当者：未設定'))+'</option>';TCN.data.users.forEach(function(u){o+='<option value="'+u.id+'"'+(assignee===u.id?' selected':'')+'>'+esc(t('Giao cho ','Assign to ','担当：')+u.name)+'</option>'});sl.innerHTML=o;
  var inp=$('#bdAddIn');inp.disabled=!can;inp.setAttribute('placeholder',can?(addLane==='decision'?t('Quyết định là gì?','What was decided?','何が決まりましたか？'):addLane==='action'?t('Công việc cần làm…','Task to do…','やること…'):addLane==='question'?t('Câu hỏi cần trả lời…','Question to answer…','答えたい質問…'):t('Ghi chú nhanh…','Quick note…','クイックメモ…')):t('Chưa gõ được','Typing is off','入力できません'));
  $('#bdSend').disabled=!can||!inp.value.trim();
  var why=$('#bdAddWhy');if(can)why.classList.add('hide');else{why.classList.remove('hide');why.innerHTML=TCN.icon('lock','sm')+'<span>'+esc(t('Không gõ được: '+addWhy()+'.','Can’t type: '+addWhy()+'.','入力不可：'+addWhy()+'。'))+'</span>'}
}
$('#bdAddLanes').addEventListener('click',function(e){var b=e.target.closest('[data-al]');if(b){addLane=b.getAttribute('data-al');renderAdd()}});
$('#bdAssignee').addEventListener('change',function(){assignee=this.value});
var typingT=null,addIn=$('#bdAddIn');
addIn.addEventListener('input',function(){$('#bdSend').disabled=!L.canType()||!addIn.value.trim();L.busy(false,true);clearTimeout(typingT);typingT=setTimeout(function(){L.busy(false,false)},2500)});
addIn.addEventListener('blur',function(){clearTimeout(typingT);L.busy(false,false)});
addIn.addEventListener('keydown',function(e){if(e.key==='Enter'&&!e.isComposing){e.preventDefault();sendMin()}});
$('#bdSend').addEventListener('click',sendMin);
function sendMin(){
  var txt=addIn.value.trim();if(!txt)return;if(!L.canType()){renderAdd();return}
  var m={lane:addLane,text:txt};if(addLane==='action'&&assignee)m.assignee=assignee;L.minute(m);addIn.value='';$('#bdSend').disabled=true;L.busy(false,false);addIn.focus();
}
function setSide(v){sideOpen=v;side.classList.toggle('open',v);$('#bdSideTg').setAttribute('aria-expanded',v)}
$('#bdSideTg').addEventListener('click',function(){if(document.body.getAttribute('data-size')==='compact')setSide(!sideOpen)});
$('#bdSideX').addEventListener('click',function(){setSide(false)});
$('#bdMinBtn').addEventListener('click',function(){setSide(true)});

/* ---------- phản ứng nổi, laser, nhãn bút, nét người khác ---------- */
function reactFloat(r){
  if(S().session.reactionsOff||!r)return;var el=document.createElement('div');el.className='bd-react';el.textContent=r.e;el.style.left=(vw-80-Math.random()*Math.min(120,vw*.3))+'px';$('#bdFl').appendChild(el);setTimeout(function(){el.remove()},2500);
}
var laserEl=$('#bdLaser'),laserT=null;
function laserOp(op){
  if(isOff())return;if(op.off||op.f!==curF){laserEl.classList.add('hide');return}
  laserEl.classList.remove('hide');laserEl.style.left=op.x+'px';laserEl.style.top=op.y+'px';laserEl.style.background=TCN.user(op.from).color;clearTimeout(laserT);laserT=setTimeout(function(){laserEl.classList.add('hide')},2200);
}
function liveOp(op){
  if(isOff())return;var r=remote[op.id];
  if(op.end){if(r){r.ended=true;setTimeout(function(){delete remote[op.id];paint();dirty('hint')},350)}dropPen(op.u);return}
  if(!r)r=remote[op.id]={f:op.f,tool:op.tool,color:op.color,w:op.w,pts:[],u:op.u};
  var np=op.pts||[];if(np.length){var last=r.pts[r.pts.length-1],from=0;if(last){for(var i=np.length-1;i>=0;i--){if(np[i][0]===last[0]&&np[i][1]===last[1]){from=i+1;break}}}for(var j=from;j<np.length;j++)r.pts.push(np[j])}
  if(op.f===curF){var tip=r.pts[r.pts.length-1];if(tip)penLabel(op.u,tip[0],tip[1]);dirty('hint')}
  paint();
}
function penLabel(u,x,y){
  var p=pens[u];if(!p){var el=document.createElement('div');el.className='bd-pen';el.style.setProperty('--c',TCN.user(u).color);el.innerHTML=BD.penLabelHtml(u);over.appendChild(el);p=pens[u]={el:el,t:0}}
  p.el.classList.remove('out');p.el.style.left=x+'px';p.el.style.top=y+'px';p.t=now();
}
function dropPen(u){var p=pens[u];if(!p)return;p.el.classList.add('out');var el=p.el;delete pens[u];setTimeout(function(){el.remove()},350)}

/* ---------- bắt sự kiện đồng bộ ---------- */
var MINE_OPS={stroke:1,strokeDel:1,sticky:1,stickyDel:1,minute:1,minuteDel:1};
L.on('*',function(d,type){
  if(d&&d.from===me&&MINE_OPS[type]&&isOff()&&!(d.s&&('lock' in d.s))){pending++;BD.storeSet('live-pending',String(pending));dirty('people','banners')}
  switch(type){
  case 'live':liveOp(d);break;
  case 'laser':laserOp(d);break;
  case 'react':reactFloat(d.r);break;
  case 'stroke':if(d.s)delete remote[d.s.id];dirty('canvas','hint');break;
  case 'strokeDel':dirty('canvas','hint');break;
  case 'sticky':case 'stickyDel':dirty('notes','hint','act');break;
  case 'minute':case 'minuteDel':dirty('mins');break;
  case 'join':case 'leave':case 'mode':case 'busy':case 'hand':dirty('people','top','tools','banners','add','mode','frames');break;
  case 'session':applySession();dirty('top','spot','banners','frames','tools','notes','canvas','people','add','hint');break;
  case 'frame':dirty('frames');break;
  case 'reset':curF=agendaFrame();dirtyAll();break;
  case 'change':if(d&&d.k==='sync'){seenMin=null;dirtyAll()}break;
  }
});

/* ---------- menu ⋯ ---------- */
$('#miShot').addEventListener('click',function(){TCN.close();exportPng()});
$('#miClear').addEventListener('click',function(){TCN.close();if(!canDraw()){toastReason();return}TCN.open('dClear')});
$('#bdClearOk').addEventListener('click',function(){
  TCN.close();var mine=S().strokes.filter(function(s){return s.u===me&&s.f===curF}).map(clone);
  if(!mine.length){TCN.toast({vi:'Bạn chưa vẽ nét nào trên khung này',en:'You have no ink on this frame',ja:'このフレームに自分の線はありません'});return}
  mine.forEach(function(s){L.delStroke(s.id)});
  var h={undo:function(){mine.forEach(function(s){L.addStroke(clone(s))})},redo:function(){mine.forEach(function(s){L.delStroke(s.id)})}};pushH(h);
  TCN.toast({vi:'Đã xóa '+mine.length+' nét của bạn',en:'Removed '+mine.length+' of your strokes',ja:'自分の線を'+mine.length+'本削除しました'},{act:{vi:'Hoàn tác',en:'Undo',ja:'元に戻す'},fn:function(){undo()},ms:5200});
});
$('#miHand').addEventListener('click',function(){TCN.close();if(!L.canReact()){TCN.toast({vi:'Người điều phối đang tắt phản ứng',en:'The host turned reactions off',ja:'ホストがリアクションをオフにしています'});return}var on=S().hands.indexOf(me)<0;L.hand(on);TCN.toast(on?{vi:'Bạn đã giơ tay',en:'Hand raised',ja:'手を挙げました'}:{vi:'Đã hạ tay',en:'Hand lowered',ja:'手を下げました'});dirty('top')});
$('#miSide').addEventListener('click',function(){TCN.close();var v=document.body.getAttribute('data-hand')==='left'?'right':'left';document.body.setAttribute('data-hand',v);BD.storeSet('bd-hand',v);dirty('top');setTimeout(function(){measure();resize()},60)});
$('#miSim').addEventListener('click',function(){
  TCN.close();simOn=!simOn;
  if(simOn){TCNLive.sim.start({users:['u2','u3','u5','u6'].filter(function(x){return x!==me})});TCN.toast({vi:'Đồng đội mô phỏng đang vẽ và gõ (25 giây) — chỉ để thử',en:'Simulated teammates are drawing and typing (25 s) — for testing only',ja:'チームメイトが描画・入力中（25秒）— テスト専用'});setTimeout(function(){if(simOn){simOn=false;dirty('top')}},26500)}
  else{TCNLive.sim.stop()}
  dirty('top');
});
$('#miReset').addEventListener('click',function(){TCN.close();TCNLive.sim.stop();TCNLive.reset();BD.storeSet(DK,'');BD.storeSet('live-pending','0');TCN.toast({vi:'Đã đặt lại bảng mẫu',en:'Sample board reset',ja:'サンプルボードをリセットしました'});setTimeout(function(){location.reload()},350)});
var leaveBtn=$('#bdLeave'),endBtn=$('#bdEnd');
leaveBtn.addEventListener('click',function(){L.leave()});
function renderLeave(){var host=L.isHost();$('#dLeaveH').classList.toggle('hide',!host);$('#dLeaveM').classList.toggle('hide',host);endBtn.classList.toggle('hide',!host)}
$('#bdFrameOk').addEventListener('click',function(){
  var inp=$('#bdFrameName'),n=inp.value.trim()||(P.lang==='ja'?'フレーム '+(frames().length+1):P.lang==='en'?'Frame '+(frames().length+1):'Khung '+(frames().length+1));
  TCN.close();var f=L.addFrame(n);inp.value='';goFrame(f.id,'user');
});
$('#bdFrameName').addEventListener('keydown',function(e){if(e.key==='Enter'&&!e.isComposing){e.preventDefault();$('#bdFrameOk').click()}});

/* ---------- xuất PNG ---------- */
function exportPng(){
  var sc=1.25,c=document.createElement('canvas');c.width=W*sc;c.height=H*sc;var g=c.getContext('2d');g.scale(sc,sc);
  g.fillStyle=BD.cssVar('--surface')||'#fff';g.fillRect(0,0,W,H);
  g.fillStyle=BD.cssVar('--ink-3')||'#777';g.font='700 30px system-ui,-apple-system,"Hiragino Sans",sans-serif';g.textBaseline='top';
  var fr=frames()[frameIdx(curF)]||{title:''};g.fillText(fr.title,24,16);
  g.font='500 20px system-ui,-apple-system,"Hiragino Sans",sans-serif';g.fillText(S().session.title+' · '+BD.clock(now()),24,H-36);
  S().strokes.forEach(function(s){if(s.f===curF)BD.drawStroke(g,s)});
  S().stickies.forEach(function(n){if(n.f===curF)BD.drawNote(g,n)});
  var url=c.toDataURL('image/png');$('#bdShotImg').src=url;var dl=$('#bdShotDl');dl.href=url;dl.setAttribute('download','bang-hop-'+BD.clock(now()).replace(':','')+'.png');
  TCN.open('mShot');
}

/* ---------- phím tắt ---------- */
document.addEventListener('keydown',function(e){
  var tg=e.target;if(tg&&(tg.tagName==='INPUT'||tg.tagName==='TEXTAREA'||tg.tagName==='SELECT'))return;
  var mod=e.metaKey||e.ctrlKey;
  if(mod&&(e.key==='z'||e.key==='Z')){e.preventDefault();e.shiftKey?redo():undo();return}
  if(mod&&(e.key==='y'||e.key==='Y')){e.preventDefault();redo();return}
  if((e.key==='Delete'||e.key==='Backspace')&&sel){e.preventDefault();deleteSel();return}
  if(e.key==='Escape'){if(sel){sel=null;renderNotes();paint();posFloat()}closePop();return}
  if(!mod&&e.key>='1'&&e.key<='6'&&canDraw()){setTool(TOOLS[+e.key-1][0])}
});
$('#bdZoomIn').addEventListener('click',function(){setZoom(view.z*1.3)});
$('#bdZoomOut').addEventListener('click',function(){setZoom(view.z/1.3)});
$('#bdZoomLbl').addEventListener('click',function(){fit(true)});

/* ---------- khởi động ---------- */
function init(){
  cv.setAttribute('data-tool',tool);
  var ro=window.ResizeObserver&&new ResizeObserver(function(){resize()});if(ro)ro.observe(vp);else window.addEventListener('resize',resize);
  S().stickies.filter(function(n){return (n.a||n.u)===me&&!(n.text||'').trim()&&!lockedByOther(n)}).forEach(function(n){L.delSticky(n.id)});
  seenMin=null;dirtyAll();flush();resize();applyView();
  setInterval(function(){
    var changed=false;S().stickies.forEach(function(st){var el=noteEls[st.id];if(el){var lk=!!lockedByOther(st);if(lk!==el.classList.contains('locked'))changed=true}});if(changed)renderNotes();
    var n=now();Object.keys(pens).forEach(function(u){if(n-pens[u].t>1800)dropPen(u)});
    if(n%20000<1100)renderTop();
  },1000);
  window.addEventListener('tcn:params',function(){seenMin=null;toolSig='';dirtyAll();flush();paint();renderPop();renderLeave()});
  renderLeave();
  document.addEventListener('click',function(e){if(e.target.closest('[data-open="dLeave"]'))renderLeave()},true);
}
if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',init);else init();
window.BDBoard={L:L,view:view,paint:paint};
})();
