/* _bd.replay.js — SCR-LIVE-REPLAY: phát lại bảng theo thời gian (nét vẽ, ghi chú dán, quyết định trong biên bản). */
(function(){
'use strict';
var P=TCN.params,t=BD.t,$=TCN.$,$$=TCN.$$,esc=BD.esc,W=BD.W,H=BD.H;
var L=TCNLive.fromParams(P);
function S(){return TCNLive.snapshot()}
var forceEmpty=P.state==='empty';
var D=null,T=0,tau=0,playing=false,speed=4,compress=true,frameSel='auto',hidden={},lastTick=0,scrubbing=false,wasPlaying=false,atEnd=true,started=false;
var GAP=3500,COMP=900;

/* ---------- dựng dòng thời gian từ dữ liệu thật ---------- */
function strokeDur(s){return Math.min(8000,Math.max(250,s.d||s.pts.length*28))}
function build(){
  var s=S(),ev=[],users={};
  function cnt(u,k){users[u]=users[u]||{u:u,strokes:0,notes:0,minutes:0};users[u][k]++}
  s.strokes.forEach(function(x){var d=strokeDur(x),tt=x.t||Date.now();ev.push({k:'stroke',s:x,t:tt,t0:tt-d,u:x.u,f:x.f});cnt(x.u,'strokes')});
  var tmin=1e18,tmax=0;ev.forEach(function(e){tmin=Math.min(tmin,e.t0);tmax=Math.max(tmax,e.t)});
  s.minutes.forEach(function(m){var tt=m.t||Date.now();tmin=Math.min(tmin,tt);tmax=Math.max(tmax,tt)});
  var noT=s.stickies.filter(function(n){return !n.t}),i=0;
  s.stickies.forEach(function(n){var au=n.a||n.u,tt=n.t;if(!tt){i++;tt=tmin<1e18?tmin+(tmax-tmin)*(i/(noT.length+1)):Date.now()}ev.push({k:'note',s:n,t:tt,t0:tt,u:au,f:n.f,est:!n.t});cnt(au,'notes')});
  s.minutes.forEach(function(m){var tt=m.t||Date.now();ev.push({k:'min',s:m,t:tt,t0:tt,u:m.u,lane:m.lane});cnt(m.u,'minutes')});
  var ink=ev.filter(function(e){return e.k!=='min'});
  if(!ev.length){D={empty:true,ev:[],users:{},total:0,t0:Date.now(),t1:Date.now()};return}
  var a=1e18,b=0;ev.forEach(function(e){a=Math.min(a,e.t0);b=Math.max(b,e.t)});a-=700;b+=900;
  var times=[a,b];ev.forEach(function(e){times.push(e.t0,e.t)});times.sort(function(x,y){return x-y});
  var segs=[],acc=0,strokesEv=ev.filter(function(e){return e.k==='stroke'});
  for(var j=0;j<times.length-1;j++){
    var x=times[j],y=times[j+1],len=y-x;if(len<=0)continue;
    var mid=(x+y)/2,inStroke=strokesEv.some(function(e){return e.t0<mid&&mid<e.t}),cl=(compress&&len>GAP&&!inStroke)?COMP:len;
    segs.push({a:x,b:y,ta:acc,tb:acc+cl,skip:cl<len});acc+=cl;
  }
  D={empty:false,ev:ev,ink:ink,users:users,segs:segs,total:acc,t0:a,t1:b,dec:ev.filter(function(e){return e.k==='min'&&e.lane==='decision'}).sort(function(p,q){return p.t-q.t})};
}
function toTau(tt){var sg=D.segs;if(!sg.length)return 0;if(tt<=sg[0].a)return 0;for(var i=0;i<sg.length;i++){if(tt<=sg[i].b){var f=(tt-sg[i].a)/(sg[i].b-sg[i].a);return sg[i].ta+f*(sg[i].tb-sg[i].ta)}}return D.total}
function toTime(ta){var sg=D.segs;if(!sg.length)return D.t0;if(ta<=0)return sg[0].a;for(var i=0;i<sg.length;i++){if(ta<=sg[i].tb){var f=(ta-sg[i].ta)/((sg[i].tb-sg[i].ta)||1);return sg[i].a+f*(sg[i].b-sg[i].a)}}return D.t1}
function isEmptyView(){return D.empty||forceEmpty||!D.ink.length}

/* ---------- canvas ---------- */
var cv=$('#rpCv'),ctx=cv.getContext('2d'),box=$('#rpBoard'),bw=0,bh=0,dpr=1,pat=null,raf=0;
function placeOverlays(){var exp=document.body.getAttribute('data-size')==='expanded',st=$('#rpStatus'),who=$('#rpWho'),bub=$('#rpBub');if(exp){if(who.parentNode!==box){box.appendChild(who);box.appendChild(bub)}}else if(who.parentNode!==st){st.appendChild(who);st.appendChild(bub)}}
function resize(){placeOverlays();var r=box.getBoundingClientRect();bw=r.width;bh=r.height;if(!bw||!bh)return;dpr=Math.min(window.devicePixelRatio||1,2.5);cv.width=Math.round(bw*dpr);cv.height=Math.round(bh*dpr);paint()}
function paint(){if(!raf)raf=requestAnimationFrame(function(){raf=0;draw()})}
function curFrame(){
  if(frameSel!=='auto')return frameSel;
  var best=null;D.ink.forEach(function(e){if(e.t0<=T&&(!best||e.t0>=best.t0))best=e});
  if(!best){var first=D.ink.slice().sort(function(a,b){return a.t0-b.t0})[0];return first?first.f:'f1'}
  return best.f;
}
function visible(e){return !hidden[e.u]}
function draw(){
  if(!bw||!D)return;var sc=Math.min((bw-16)/W,(bh-16)/H),ox=(bw-W*sc)/2,oy=(bh-H*sc)/2;
  ctx.setTransform(1,0,0,1,0,0);ctx.clearRect(0,0,cv.width,cv.height);
  ctx.setTransform(dpr*sc,0,0,dpr*sc,dpr*ox,dpr*oy);
  ctx.save();ctx.shadowColor=BD.cssVar('--shadow-strong');ctx.shadowBlur=18;ctx.shadowOffsetY=4;ctx.fillStyle=BD.cssVar('--surface');BD.rr(ctx,0,0,W,H,8);ctx.fill();ctx.restore();
  if(!pat){var pc=document.createElement('canvas');pc.width=pc.height=40;var g=pc.getContext('2d');g.fillStyle=BD.cssVar('--line');g.beginPath();g.arc(20,20,1.7,0,6.2832);g.fill();pat=ctx.createPattern(pc,'repeat')}
  ctx.fillStyle=pat;BD.rr(ctx,0,0,W,H,8);ctx.fill();
  var f=curFrame(),fr=(S().frames.filter(function(x){return x.id===f})[0]||{title:''});
  ctx.fillStyle=BD.cssVar('--ink-3');ctx.font='700 30px system-ui,-apple-system,"Hiragino Sans",sans-serif';ctx.textBaseline='top';ctx.fillText(fr.title,24,14);
  var active=null;
  D.ev.forEach(function(e){
    if(e.k==='stroke'&&e.f===f&&visible(e)){
      if(T>=e.t)BD.drawStroke(ctx,e.s);
      else if(T>e.t0){var up=(T-e.t0)/(e.t-e.t0);BD.drawStroke(ctx,e.s,{upto:up});active=e;e.up=up}
    }
  });
  D.ev.forEach(function(e){
    if(e.k==='note'&&e.f===f&&visible(e)&&T>=e.t){var age=Math.min(1,(T-e.t)/380),ea=1-Math.pow(1-age,3);BD.drawNote(ctx,e.s,{alpha:ea,scale:.86+.14*ea})}
  });
  if(active){var pts=active.s.pts,k=Math.max(0,Math.min(pts.length-1,Math.ceil(active.up*pts.length)-1)),p=pts[k];tag(p[0],p[1],BD.callName(active.u),TCN.user(active.u).color,sc)}
  who(active);bubble();
}
function tag(x,y,name,color,sc){
  ctx.save();var k=1/sc;ctx.translate(x+10*k,y+10*k);ctx.scale(k,k);ctx.font='700 13px system-ui,-apple-system,"Hiragino Sans",sans-serif';var w=ctx.measureText(name).width+30;
  ctx.fillStyle=color;BD.rr(ctx,0,0,w,24,12);ctx.fill();ctx.fillStyle=BD.cssVar('--white');ctx.beginPath();ctx.arc(12,12,4,0,6.2832);ctx.fill();ctx.textBaseline='middle';ctx.fillText(name,22,12.5);ctx.restore();
}
function who(active){
  var el=$('#rpWho'),best=null,txt='';
  if(active){best={u:active.u,k:'stroke'}}
  else{var cand=null;D.ev.forEach(function(e){if(!visible(e))return;if(T>=e.t&&T-e.t<1700&&(!cand||e.t>=cand.t))cand=e});if(cand)best={u:cand.u,k:cand.k,lane:cand.lane,e:cand}}
  if(!best){el.classList.add('idle');return}
  var u=TCN.user(best.u),nm=BD.callName(best.u);
  txt=best.k==='stroke'?t(nm+' đang vẽ',nm+' is drawing',nm+'さんが描画中'):best.k==='note'?t(nm+' dán ghi chú',nm+' placed a sticky note',nm+'さんが付箋を貼った'):t(nm+' ghi '+BD.laneName(best.lane).toLowerCase(),nm+' added a '+BD.laneName(best.lane).toLowerCase(),nm+'さんが'+BD.laneName(best.lane)+'を追加');
  el.style.setProperty('--c',u.color);el.innerHTML=TCN.avatar(u,'')+'<span>'+esc(txt)+'</span>';el.classList.remove('idle');
}
function bubble(){
  var el=$('#rpBub'),cur=null;D.dec.forEach(function(e){if(visible(e)&&T>=e.t&&T-e.t<3600)cur=e});
  if(!cur){el.classList.add('hide');return}
  el.classList.remove('hide');var nm=BD.callName(cur.u);
  var h='<small>'+esc(BD.laneName('decision')+' · '+nm+' · '+BD.clock(cur.t))+'</small>'+esc(cur.s.text);if(el.getAttribute('data-id')!==cur.s.id){el.setAttribute('data-id',cur.s.id);el.innerHTML=h;el.style.animation='none';void el.offsetWidth;el.style.animation=''}
}

/* ---------- thanh thời gian ---------- */
var track=$('#rpTrack'),thumb=$('#rpThumb'),fill=$('#rpFill');
function pct(ta){return D.total?Math.max(0,Math.min(100,ta/D.total*100)):0}
function renderTrack(){
  if(!D||D.empty)return;
  var h='<div class="rp-act" id="rpAct"></div>',bars=Math.max(24,Math.min(80,Math.floor(track.clientWidth/9))),b=new Array(bars).fill(0);
  D.ev.forEach(function(e){if(!visible(e))return;var i=Math.min(bars-1,Math.floor(toTau(e.t)/D.total*bars));b[i]++});
  var mx=Math.max.apply(null,b)||1,ah='';b.forEach(function(v,i){ah+='<i data-i="'+i+'" style="height:'+(v?Math.round(10+v/mx*24):3)+'px"></i>'});
  $('#rpAct').innerHTML=ah;
  var mk='';D.dec.forEach(function(e,i){if(!visible(e))return;mk+='<button class="rp-mk" data-t="'+e.t+'" style="left:'+pct(toTau(e.t))+'%" aria-label="'+esc(t('Quyết định lúc '+BD.clock(e.t)+': '+e.s.text,'Decision at '+BD.clock(e.t)+': '+e.s.text,BD.clock(e.t)+'の決定事項：'+e.s.text))+'"></button>'});
  $('#rpMarks').innerHTML=mk;
  $('#rpLabL').textContent='00:00';$('#rpLabR').textContent=BD.dur(D.total/1000*1000);
  updateTrack();
}
function updateTrack(){
  var p=pct(tau);fill.style.width=p+'%';thumb.style.left=p+'%';
  track.setAttribute('aria-valuenow',Math.round(tau/1000));track.setAttribute('aria-valuemax',Math.round(D.total/1000));track.setAttribute('aria-valuetext',BD.dur(tau)+' / '+BD.dur(D.total)+' · '+BD.clockS(T));
  $$('.rp-act i',track).forEach(function(i){i.classList.toggle('on',+i.getAttribute('data-i')/ (document.querySelectorAll('#rpAct i').length)*D.total<=tau)});
  $$('.rp-mk',track).forEach(function(m){m.classList.toggle('past',+m.getAttribute('data-t')<=T)});
  $('#rpClock').innerHTML='<b>'+BD.dur(tau)+' / '+BD.dur(D.total)+'</b><span>'+esc(BD.clockS(T))+'</span>';
  $$('.rp-dec').forEach(function(d){d.classList.toggle('past',+d.getAttribute('data-t')<=T)});
}
function setTau(v,keep){tau=Math.max(0,Math.min(D.total,v));T=toTime(tau);atEnd=tau>=D.total-1;updateTrack();paint()}
function seekFromX(x){var r=track.getBoundingClientRect();setTau((x-r.left)/r.width*D.total)}
track.addEventListener('pointerdown',function(e){if(!D||D.empty||e.target.closest('.rp-mk'))return;e.preventDefault();scrubbing=true;wasPlaying=playing;track.classList.add('drag');try{track.setPointerCapture(e.pointerId)}catch(_){}seekFromX(e.clientX);track.classList.add('mouse');track.focus({preventScroll:true})});
track.addEventListener('pointermove',function(e){if(scrubbing)seekFromX(e.clientX)});
function endScrub(){if(!scrubbing)return;scrubbing=false;track.classList.remove('drag');lastTick=performance.now();if(atEnd&&playing)setPlay(false)}
track.addEventListener('pointerup',endScrub);track.addEventListener('pointercancel',endScrub);
track.addEventListener('keydown',function(e){
  track.classList.remove('mouse');if(!D||D.empty)return;var step=e.shiftKey?5000:1000,k=e.key;
  if(k==='ArrowRight'||k==='ArrowUp'){e.preventDefault();setTau(tau+step)}else if(k==='ArrowLeft'||k==='ArrowDown'){e.preventDefault();setTau(tau-step)}else if(k==='Home'){e.preventDefault();setTau(0)}else if(k==='End'){e.preventDefault();setTau(D.total)}else if(k===' '){e.preventDefault();togglePlay()}
});
$('#rpMarks').addEventListener('click',function(e){var m=e.target.closest('.rp-mk');if(!m)return;var tt=+m.getAttribute('data-t');setTau(toTau(tt)+60);TCN.toast({vi:'Đến lúc ghi quyết định',en:'Jumped to the decision',ja:'決定事項の時点へ移動しました'})});
$('#rpMarks').addEventListener('pointerdown',function(e){e.stopPropagation()});

/* ---------- phát / dừng / tốc độ ---------- */
function setPlay(v){
  playing=v;var b=$('#rpPlay');b.innerHTML=TCN.icon(v?'pause':'play');b.setAttribute('aria-label',v?t('Dừng','Pause','一時停止'):t('Phát','Play','再生'));
  if(v){if(atEnd||tau>=D.total-1){setTau(0)}lastTick=performance.now();if(!started){started=true;TCN.goal('live-replay')}requestAnimationFrame(loop)}
}
function togglePlay(){if(!D||D.empty||isEmptyView())return;setPlay(!playing)}
function loop(n){
  if(!playing)return;if(!scrubbing){var dt=n-lastTick;lastTick=n;setTau(tau+dt*speed);if(tau>=D.total-1){setPlay(false);return}}else lastTick=n;
  requestAnimationFrame(loop);
}
$('#rpPlay').addEventListener('click',togglePlay);
$('#rpSpeed').addEventListener('click',function(e){var b=e.target.closest('[data-sp]');if(!b)return;speed=+b.getAttribute('data-sp')});

/* ---------- bên cạnh: người, khung, quyết định ---------- */
function renderSide(){
  var us=Object.keys(D.users).map(function(k){return D.users[k]}).sort(function(a,b){return (b.strokes+b.notes+b.minutes)-(a.strokes+a.notes+a.minutes)}),h='';
  us.forEach(function(x){var u=TCN.user(x.u),n=x.strokes+x.notes+x.minutes;h+='<button class="chip'+(hidden[x.u]?' off':' sel')+'" data-u="'+x.u+'" aria-pressed="'+(!hidden[x.u])+'">'+TCN.avatar(u,'')+esc(BD.callName(x.u))+' <span class="c">'+n+'</span></button>'});
  $('#rpUsers').innerHTML=h||'<span class="muted t-sm">'+esc(t('Chưa có ai','Nobody yet','まだ誰もいません'))+'</span>';
  var fs=S().frames,fh='<button class="chip'+(frameSel==='auto'?' sel':'')+'" data-f="auto">'+TCN.icon('sparkle','sm')+esc(t('Tự theo','Auto','自動'))+'</button>';
  fs.forEach(function(f,i){fh+='<button class="chip'+(frameSel===f.id?' sel':'')+'" data-f="'+f.id+'">'+(i+1)+'. '+esc(f.title)+'</button>'});
  $('#rpFrames').innerHTML=fh;
  var dh='';D.dec.forEach(function(e){if(!visible(e))return;dh+='<button class="rp-dec" data-t="'+e.t+'"><span class="t">'+BD.clock(e.t)+'</span><span class="tx">'+esc(e.s.text)+'<small>'+esc(BD.callName(e.u))+'</small></span>'+TCN.icon('chevron_r','sm')+'</button>'});
  $('#rpDecs').innerHTML=dh||'<p class="muted t-sm">'+esc(t('Chưa có quyết định nào trong biên bản.','No decisions in the minutes yet.','議事録にまだ決定事項がありません。'))+'</p>';
  $('#rpFrame').textContent=curFrameTitle();
}
function curFrameTitle(){var f=curFrame(),fr=S().frames.filter(function(x){return x.id===f})[0];return (frameSel==='auto'?t('Tự theo · ','Auto · ','自動 · '):'')+(fr?fr.title:'')}
$('#rpUsers').addEventListener('click',function(e){var b=e.target.closest('[data-u]');if(!b)return;var u=b.getAttribute('data-u');if(hidden[u])delete hidden[u];else hidden[u]=1;renderSide();renderTrack();paint()});
$('#rpFrames').addEventListener('click',function(e){var b=e.target.closest('[data-f]');if(!b)return;frameSel=b.getAttribute('data-f');renderSide();paint()});
$('#rpDecs').addEventListener('click',function(e){var b=e.target.closest('[data-t]');if(!b)return;setTau(toTau(+b.getAttribute('data-t'))+60)});
$('#swSkip').addEventListener('tcn:change',function(){compress=$('#swSkip').classList.contains('on');var keep=T;build();setTau(toTau(keep));renderTrack()});

/* ---------- bảng trống & bản mẫu ---------- */
function seedSample(){
  var base=Date.now()-9*60000,sh=TCNLive.shapes,clr={u1:BD.cssVar('--c1'),u2:BD.cssVar('--c4'),u3:BD.cssVar('--c2'),u6:BD.cssVar('--c6')};
  function st(u,f,pts,at,o){o=o||{};L.addStroke({u:u,f:f,tool:o.tool||'pen',color:o.color||clr[u],w:o.w||5,pts:pts,t:base+at,d:Math.max(500,pts.length*34)})}
  function mn(u,lane,text,at,x){var m={u:u,lane:lane,text:text,t:base+at};if(x)for(var k in x)m[k]=x[k];L.minute(m)}
  function nt(u,f,x,y,text,color,at){L.sticky({u:u,a:u,f:f,x:x,y:y,text:text,color:color,t:base+at})}
  st('u2','f1',sh.rect(180,150,300,130),5000);st('u2','f1',sh.squiggle(210,215,230),9500,{w:4});
  var a=sh.arrow(480,215,700,215);st('u2','f1',a.body,14000);st('u2','f1',a.head,16500);st('u2','f1',sh.rect(700,150,300,130),20000);st('u2','f1',sh.squiggle(730,215,220),25000,{w:4});
  mn('u6','note','Phạm vi 1.0: đăng nhập, ghi chú, lịch, ghi chú gắn sự kiện',32000);
  nt('u2','f1',220,380,'Rủi ro: lệch giờ Hà Nội–Tokyo',BD.cssVar('--note-1'),52000);
  st('u1','f1',sh.squiggle(200,340,520),162000,{tool:'highlight',w:6});
  mn('u3','decision','Beta trước 15/12; Should để sau beta',168000);
  nt('u3','f1',560,400,'Cần UX xem lại tuần dọc',BD.cssVar('--note-2'),181000);
  mn('u6','action','Gửi báo giá cho Kuma',190000,{assignee:'u6',due:'Ngày mai'});
  mn('u1','decision','Bảng vẽ chuyển sang bản 1.1; 1.0 giữ biên bản trực tiếp và theo dõi',380000);
  st('u2','f2',sh.line(160,520,1400,520,26),392000,{w:6});[300,700,1100].forEach(function(x,i){st('u2','f2',sh.rect(x-70,440,140,160),398000+i*7000,{color:clr.u2})});
  nt('u1','f2',420,640,'Beta 15/12',BD.cssVar('--note-3'),424000);
  mn('u1','question','Có cần bản xem trên web cho khách không?',436000);
}
$('#rpLoad').addEventListener('click',function(){
  var real=S().strokes.length||S().stickies.length;
  if(!(forceEmpty&&real)){seedSample()}
  forceEmpty=false;boot(true);TCN.toast({vi:'Đã nạp bản mẫu: 3 người, 2 khung, 2 quyết định',en:'Sample loaded: 3 people, 2 frames, 2 decisions',ja:'サンプルを読み込みました：3人・2フレーム・決定事項2件'})
});
$('#miLoad').addEventListener('click',function(){TCN.close();seedSample();forceEmpty=false;boot(false);TCN.toast({vi:'Đã thêm bản mẫu (chỉ để thử)',en:'Sample added (testing only)',ja:'サンプルを追加しました（テスト専用）'})});
$('#miReset').addEventListener('click',function(){TCN.close();TCNLive.reset();TCN.toast({vi:'Đã đặt lại bảng mẫu',en:'Sample board reset',ja:'サンプルボードをリセットしました'});setTimeout(function(){location.reload()},300)});

/* ---------- khởi động / dựng lại ---------- */
function boot(rewind){
  var keep=T,wasEnd=atEnd||!D;compress=$('#swSkip').classList.contains('on');build();
  var emp=isEmptyView();
  $('#rpEmpty').classList.toggle('hide',!emp);$('#rpBody').classList.toggle('hide',emp);
  $('#rpMainCtl').classList.toggle('hide',emp);
  if(emp){$('#rpBoard').classList.add('hide');D.dec=D.dec||[];playing=false;renderEmptyText();return}
  $('#rpBoard').classList.remove('hide');
  renderSide();renderTrack();
  if(rewind||wasEnd){setTau(D.total)}else setTau(toTau(keep));
  resize();
}
function renderEmptyText(){
  var real=S().strokes.length||S().stickies.length,forced=forceEmpty&&real;
  $('#rpEmptyT').textContent=t('Chưa có gì để phát lại','Nothing to replay yet','再生できるものがまだありません');
  $('#rpEmptyP').textContent=t('Phát lại cần nét vẽ hoặc ghi chú dán đã có trên bảng. Hãy vẽ trên bảng, hoặc nạp bản mẫu để thử.','Replay needs ink or sticky notes already on the board. Draw something, or load a sample to try it.','再生にはボード上の線や付箋が必要です。ボードに描くか、サンプルを読み込んで試してください。');
}
window.addEventListener('tcn:params',function(){pat=null;if(D){boot(false);paint()}});
var pend=0;L.on('*',function(d,type){if(type==='stroke'||type==='sticky'||type==='minute'||type==='strokeDel'||type==='stickyDel'||type==='reset'){clearTimeout(pend);pend=setTimeout(function(){boot(false)},250)}});
(window.ResizeObserver?new ResizeObserver(function(){resize();renderTrack()}):{observe:function(){window.addEventListener('resize',function(){resize();renderTrack()})}}).observe(box);
document.addEventListener('keydown',function(e){var tg=e.target;if(tg&&(tg.tagName==='INPUT'||tg.tagName==='TEXTAREA'))return;if(e.key===' '&&tg!==track&&!(tg.tagName==='BUTTON')){e.preventDefault();togglePlay()}});
if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',function(){boot(true)});else boot(true);
window.BDReplay={tick:function(ms){setTau(tau+ms)},state:function(){return {tau:tau,T:T,total:D&&D.total,playing:playing}}};
})();
