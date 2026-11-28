/* _pz.js — tiện ích dùng chung cho 5 màn hình Cá nhân hóa · Với tới · Cử chỉ · Nhanh · Tùy chỉnh lần đầu (T205r).
   Nạp SAU core.js và prefs.js. Không sửa assets/. Mọi khóa đọc/ghi qua TCNPrefs (đúng hợp đồng GUIDE mục 9). */
(function(){
'use strict';
var PZ=window.PZ={};
function $(s,r){return (r||document).querySelector(s)}
function $$(s,r){return Array.prototype.slice.call((r||document).querySelectorAll(s))}
PZ.$=$;PZ.$$=$$;
PZ.t=function(a,b,c){return TCN.t({vi:a,en:b,ja:c})};
PZ.esc=function(s){return String(s).replace(/[&<>"]/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]})};
PZ.ls=function(k){try{return localStorage.getItem('tcnp-'+k)}catch(e){return null}};
PZ.lsSet=function(k,v){try{localStorage.setItem('tcnp-'+k,v)}catch(e){}};
PZ.lsDel=function(k){try{localStorage.removeItem('tcnp-'+k)}catch(e){}};
PZ.json=function(k){try{return JSON.parse(PZ.ls(k))}catch(e){return null}};
PZ.reduced=function(){return TCN.params.motion==='1'||(window.matchMedia&&matchMedia('(prefers-reduced-motion:reduce)').matches)};
PZ.UNDO={vi:'Hoàn tác',en:'Undo',ja:'元に戻す'};
PZ.wide=function(){return document.body.classList.contains('wide')};
PZ.icon=function(n,c){return TCN.icon(n,c||'')};
PZ.needNet=function(){TCN.toast({vi:'Cần có mạng để làm việc này',en:'You need to be online for this',ja:'この操作にはネット接続が必要です'})};

/* ---------- rung + âm thanh (tôn trọng fb.haptics / fb.sounds) ---------- */
PZ.buzz=function(p){if(!TCNPrefs.get('fb.haptics'))return false;if(navigator.vibrate){try{return navigator.vibrate(p)}catch(e){}}return false};
var AC=null;
PZ.tone=function(kind,force){
  if(!force&&!TCNPrefs.get('fb.sounds'))return false;
  try{AC=AC||new (window.AudioContext||window.webkitAudioContext)();if(AC.state==='suspended')AC.resume();
    var seq={tap:[[880,.0,.05]],done:[[660,0,.07],[990,.08,.1]],del:[[520,0,.07],[300,.08,.14]],swipe:[[420,0,.05],[560,.05,.05]]}[kind]||[[700,0,.06]];
    var t0=AC.currentTime;seq.forEach(function(n){var o=AC.createOscillator(),g=AC.createGain();o.type='sine';o.frequency.value=n[0];
      g.gain.setValueAtTime(0,t0+n[1]);g.gain.linearRampToValueAtTime(.08,t0+n[1]+.01);g.gain.exponentialRampToValueAtTime(.0001,t0+n[1]+n[2]);
      o.connect(g);g.connect(AC.destination);o.start(t0+n[1]);o.stop(t0+n[1]+n[2]+.02)});return true}catch(e){return false}
};

/* ---------- đồng bộ giao diện đã lưu khi mở trang (khung riêng, ngoài lab) ---------- */
var MAP={'lang':'lang','look.theme':'theme','look.accent':'accent','look.density':'density','look.radius':'radius','look.touch':'touch','look.onehand':'onehand','look.hand':'hand','look.motion':'motion','look.scale':'scale'};
PZ.syncLook=function(){
  var q=new URLSearchParams(location.search),req={},P=TCN.params;
  Object.keys(MAP).forEach(function(k){var n=MAP[k];if(q.has(n)||TCNPrefs.isDefault(k))return;
    var v=TCNPrefs.get(k);if(typeof v==='boolean')v=v?'1':'0';v=String(v).replace('#','');if(String(P[n])!==v)req[n]=v});
  if(Object.keys(req).length)TCN.request(req);
};

/* ---------- đổi nhiều khóa một lúc, có Hoàn tác ---------- */
PZ.snap=function(keys){var s={};keys.forEach(function(k){s[k]=TCNPrefs.get(k)});return s};
PZ.restore=function(s){Object.keys(s).forEach(function(k){TCNPrefs.set(k,s[k])})};
PZ.apply=function(ch,msg,opt){
  opt=opt||{};var keys=Object.keys(ch),snap=PZ.snap(keys),any=false;
  keys.forEach(function(k){if(TCNPrefs.set(k,ch[k]))any=true});
  if(any){PZ.lastSnap=snap;if(msg)TCN.toast(msg,{act:PZ.UNDO,fn:function(){PZ.restore(snap);if(opt.onUndo)opt.onUndo()},ms:opt.ms||4200})}
  return any;
};
PZ.scopeBadge=function(k){return TCNPrefs.badge(k)};
PZ.fillScopes=function(root){$$('[data-scope]',root).forEach(function(e){e.innerHTML=TCNPrefs.badge(e.getAttribute('data-scope'))})};
PZ.fillDots=function(root){$$('[data-dot]',root).forEach(function(e){e.classList.toggle('on',!TCNPrefs.isDefault(e.getAttribute('data-dot')))});
  $$('[data-reset]',root).forEach(function(e){var ks=e.getAttribute('data-reset').split(',');e.classList.toggle('hide',ks.every(function(k){return TCNPrefs.isDefault(k)}))})};

/* ---------- màu: hex, độ sáng tương đối, tỉ lệ tương phản (WCAG) — khớp cách core.js tô --primary ---------- */
PZ.hex=function(s){s=String(s||'').trim().replace(/^#/,'');if(/^[0-9a-f]{3}$/i.test(s))s=s.replace(/./g,'$&$&');return /^[0-9a-f]{6}$/i.test(s)?s.toUpperCase():null};
PZ.rgb=function(h){var n=parseInt(h,16);return [n>>16,(n>>8)&255,n&255]};
PZ.toHex=function(c){return c.map(function(v){return ('0'+Math.max(0,Math.min(255,Math.round(v))).toString(16)).slice(-2)}).join('').toUpperCase()};
PZ.relL=function(c){var a=c.map(function(v){v/=255;return v<=.03928?v/12.92:Math.pow((v+.055)/1.055,2.4)});return .2126*a[0]+.7152*a[1]+.0722*a[2]};
PZ.ratio=function(a,b){var x=PZ.relL(a),y=PZ.relL(b);return (Math.max(x,y)+.05)/(Math.min(x,y)+.05)};
PZ.mix=function(a,b,p){return a.map(function(v,i){return v*p+b[i]*(1-p)})};
PZ.SURF={light:[255,255,255],dark:[27,31,35]};
/* trả về màu nền nút thực tế + màu chữ tự chọn + tỉ lệ, đúng theo applyParams() của core.js */
PZ.render=function(hex,dark){
  var raw=PZ.rgb(hex),lum=(0.299*raw[0]+0.587*raw[1]+0.114*raw[2])/255;
  var bg=dark?PZ.mix(raw,[255,255,255],.72):raw;
  var darkInk=dark?lum>0.35:lum>0.6;var ink=darkInk?[16,24,26]:[255,255,255];
  return {bg:bg,ink:ink,inkName:darkInk?'dark':'light',btn:PZ.ratio(ink,bg),surf:PZ.ratio(bg,PZ.SURF[dark?'dark':'light'])};
};
/* màu mặc định của app (không có accent): đúng như tokens.css */
PZ.renderDefault=function(dark){var bg=dark?[63,193,179]:[15,118,110],ink=dark?[6,32,29]:[255,255,255];return {bg:bg,ink:ink,inkName:dark?'dark':'light',btn:PZ.ratio(ink,bg),surf:PZ.ratio(bg,PZ.SURF[dark?'dark':'light'])}};
PZ.accentOK=function(hex,dark){var r=PZ.render(hex,dark);return r.btn>=4.5&&r.surf>=3};
/* nhích màu về phía đen/trắng đến khi đạt (chữ nút ≥ 4.5:1 và màu trên nền ≥ 3:1) ở giao diện hiện tại */
PZ.fixAccent=function(hex,dark){
  var raw=PZ.rgb(hex);if(PZ.accentOK(hex,dark))return hex;
  var dirs=dark?[[255,255,255],[0,0,0]]:[[0,0,0],[255,255,255]];
  for(var d=0;d<2;d++){for(var s=1;s<=20;s++){var h=PZ.toHex(PZ.mix(dirs[d],raw,s*.04));if(PZ.accentOK(h,dark))return h}}
  return hex;
};
PZ.cm=function(dp){return dp*0.15875/10};/* 1dp = 1/160 inch */

/* ---------- bấm cả hàng để bật/tắt công tắc ---------- */
document.addEventListener('click',function(e){var r=e.target.closest('.pz-swrow');
  if(r&&!e.target.closest('.switch,.switch-hit,.check,button,a,input,.pz-try')){var s=r.querySelector('.switch');if(s)s.click()}});
PZ.hold=function(el,ms,onHold,onTap){/* nhấn giữ ≥ ms → onHold; chạm ngắn → onTap */
  var tm=null,sx=0,sy=0,held=false,down=false;
  el.addEventListener('pointerdown',function(e){down=true;held=false;sx=e.clientX;sy=e.clientY;el.classList.add('holding');
    tm=setTimeout(function(){held=true;el.classList.remove('holding');onHold(e)},ms)});
  el.addEventListener('pointermove',function(e){if(down&&Math.hypot(e.clientX-sx,e.clientY-sy)>10){clearTimeout(tm);el.classList.remove('holding')}});
  function up(e){if(!down)return;down=false;clearTimeout(tm);el.classList.remove('holding')}
  el.addEventListener('pointerup',up);el.addEventListener('pointercancel',up);el.addEventListener('pointerleave',up);
  el.addEventListener('contextmenu',function(e){e.preventDefault();if(!held){clearTimeout(tm);held=true;onHold(e)}});
  el.addEventListener('click',function(e){e.stopPropagation();e.preventDefault();if(held){held=false;return}onTap(e)},true);
  el.addEventListener('keydown',function(e){if(e.key==='ContextMenu'||(e.shiftKey&&e.key==='Enter')){e.preventDefault();held=true;onHold(e)}});
};
})();
