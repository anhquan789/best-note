/* TCN prototype core — router, i18n, tham số lab, vai trò, offline, overlay, đo thao tác. Không phụ thuộc thư viện. */
(function(){
'use strict';
var SRC=(document.currentScript&&document.currentScript.src)||'';
var ROOT=SRC.replace(/assets\/js\/core\.js.*$/,'');
var KEYS=['accent','density','touch','onehand','hand','radius','me','lang','theme','scale','role','offline','state','audit','reach','motion','nav','st','sb','dev','embed','taps','raw'];
var DEF={accent:'',density:'comfortable',touch:'48',onehand:'0',hand:'R',radius:'soft',me:'u1',lang:'vi',theme:'light',scale:'100',role:'owner',offline:'0',state:'default',audit:'0',reach:'0',motion:'0',nav:'3',st:'0',sb:'0',dev:'',embed:'0',taps:'0',raw:'0'};
var P={};var q=new URLSearchParams(location.search);KEYS.forEach(function(k){P[k]=q.has(k)?q.get(k):DEF[k]});
var MAN=window.TCN_MANIFEST||{};var ROLES=['viewer','commenter','editor','admin','owner'];
var inFrame=window.top!==window;
function $(s,r){return (r||document).querySelector(s)}function $$(s,r){return Array.prototype.slice.call((r||document).querySelectorAll(s))}
function meta(n){var m=$('meta[name="'+n+'"]');return m?m.content:''}
var SID=meta('scr-id');

var TCN={params:P,root:ROOT,$:$,$$:$$,data:window.TCN_DATA,manifest:MAN,id:SID};
window.TCN=TCN;

/* ---------- Chuyển hướng về lab khi mở trực tiếp ---------- */
if(!inFrame&&P.raw!=='1'&&SID&&!/lab\.html$|index\.html$/.test(location.pathname)){
  var u=ROOT+'lab.html?screen='+encodeURIComponent(SID)+'&'+KEYS.filter(function(k){return q.has(k)&&k!=='embed'}).map(function(k){return k+'='+encodeURIComponent(P[k])}).join('&');
  location.replace(u);return;
}

/* ---------- Áp tham số ---------- */
function applyParams(){
  var d=document.documentElement,b=document.body;
  var th=P.theme==='auto'?(matchMedia('(prefers-color-scheme:dark)').matches?'dark':'light'):P.theme;
  d.setAttribute('data-theme',th);d.setAttribute('data-motion',P.motion==='1'?'reduce':'');
  d.style.setProperty('--font-scale',(parseInt(P.scale,10)||100)/100);
  d.style.setProperty('--safe-top',(P.embed==='1'?0:parseInt(P.st,10)||0)+'px');
  d.style.setProperty('--safe-bottom',(P.embed==='1'?0:parseInt(P.sb,10)||0)+'px');
  b.setAttribute('data-lang',P.lang);b.setAttribute('data-offline',P.offline);b.setAttribute('data-audit',P.audit);
  b.setAttribute('data-reach',P.reach);b.setAttribute('data-role',P.role);b.setAttribute('data-state',P.state);
  b.classList.toggle('embed',P.embed==='1');
  d.lang=P.lang;
  /* cá nhân hóa (Studio giao diện): màu nhấn, mật độ, vùng chạm, bo góc, một tay */
  var dk=th==='dark',ac=/^[0-9a-fA-F]{6}$/.test(P.accent)?'#'+P.accent:'';
  ['--primary','--primary-ink','--primary-soft'].forEach(function(v){d.style.removeProperty(v)});
  if(ac){var n=parseInt(ac.slice(1),16),r=n>>16,g=(n>>8)&255,bl=n&255,lum=(0.299*r+0.587*g+0.114*bl)/255;
    d.style.setProperty('--primary',dk?'color-mix(in srgb,'+ac+' 72%,#fff)':ac);
    d.style.setProperty('--primary-ink',(dk?lum>0.35:lum>0.6)?'#10181A':'#FFFFFF');
    d.style.setProperty('--primary-soft','color-mix(in srgb,var(--primary) '+(dk?'22':'15')+'%,var(--surface))')}
  var dn={compact:.8,comfortable:1,spacious:1.2}[P.density]||1;
  [['--s2',8],['--s3',12],['--s4',16],['--s5',20],['--s6',24]].forEach(function(a){d.style.setProperty(a[0],Math.round(a[1]*dn)+'px')});
  d.style.setProperty('--touch',(parseInt(P.touch,10)||48)+'px');
  var rk={sharp:.4,soft:1,round:1.7}[P.radius]||1;
  [['--r-sm',8],['--r-md',12],['--r-lg',16],['--r-xl',24]].forEach(function(a){d.style.setProperty(a[0],Math.round(a[1]*rk)+'px')});
  b.setAttribute('data-onehand',P.onehand);b.setAttribute('data-hand',P.hand);
  layout();applyI18n();applyRoles();applyState();audit();
  window.dispatchEvent(new Event('tcn:params'));
}
function layout(){
  var w=window.innerWidth,b=document.body;
  b.classList.toggle('has-rail',w>=600);b.classList.toggle('two-col',w>=840&&P.embed!=='1');b.classList.toggle('wide',w>=840);
  b.setAttribute('data-size',w>=840?'expanded':w>=600?'medium':'compact');
}
window.addEventListener('resize',function(){layout();audit()});

/* ---------- i18n: data-vi / data-en / data-ja, data-ph-*, data-label-* ---------- */
function pick(el,pre){var v=el.getAttribute(pre+P.lang);return v}
function applyI18n(){
  $$('[data-vi],[data-en],[data-ja]').forEach(function(el){
    if(!el.hasAttribute('data-vi0'))el.setAttribute('data-vi0',el.innerHTML);
    var v=pick(el,'data-');el.innerHTML=(v!=null&&v!=='')?v:(P.lang==='vi'?el.getAttribute('data-vi0'):(el.getAttribute('data-en')||el.getAttribute('data-vi0')));
  });
  ['placeholder','aria-label','title'].forEach(function(a){
    var pre='data-'+(a==='placeholder'?'ph':a==='aria-label'?'al':'ti')+'-';
    $$('['+pre+'vi],['+pre+'en],['+pre+'ja]').forEach(function(el){
      if(!el.hasAttribute(pre+'vi0'))el.setAttribute(pre+'vi0',el.getAttribute(a)||el.getAttribute(pre+'vi')||'');
      var v=el.getAttribute(pre+P.lang);el.setAttribute(a,v||el.getAttribute(pre+'en')||el.getAttribute(pre+'vi0'));
    });
  });
}
TCN.t=function(o){if(typeof o==='string')return o;return o[P.lang]||o.en||o.vi||''};
TCN.lang=function(){return P.lang};

/* ---------- Icon ---------- */
TCN.icon=function(n,c){var p=(window.TCN_ICONS||{})[n];if(!p)return '';return '<svg class="ic '+(c||'')+'" viewBox="0 0 24 24" aria-hidden="true">'+p+'</svg>'};
function icons(root){$$('i[data-icon]',root).forEach(function(i){var s=TCN.icon(i.getAttribute('data-icon'),i.getAttribute('data-c')||i.className);if(s){var w=document.createElement('span');w.innerHTML=s;var svg=w.firstChild;if(i.style.cssText)svg.style.cssText=i.style.cssText;if(i.id)svg.id=i.id;i.parentNode.replaceChild(svg,i)}})}
TCN.icons=icons;

/* ---------- Vai trò ---------- */
function rank(r){return ROLES.indexOf(r)}
function allowed(el){
  var min=el.getAttribute('data-role-min'),max=el.getAttribute('data-role-max'),only=el.getAttribute('data-role-only'),r=rank(P.role);
  if(min&&r<rank(min))return false;if(max&&r>rank(max))return false;
  if(only&&only.split(/[ ,]+/).indexOf(P.role)<0)return false;return true;
}
function applyRoles(){
  $$('[data-role-min],[data-role-max],[data-role-only]').forEach(function(el){
    var ok=allowed(el),mode=el.getAttribute('data-role-mode')||'hide';
    if(mode==='hide'){el.classList.toggle('hide',!ok)}else{el.setAttribute('data-role-locked',ok?'0':'1');el.classList.toggle('disabled',!ok)}
  });
  $$('[data-role-text]').forEach(function(el){el.textContent=TCN.t({vi:{owner:'Chủ sở hữu',admin:'Quản trị viên',editor:'Người chỉnh sửa',commenter:'Người bình luận',viewer:'Người xem'}[P.role],en:{owner:'Owner',admin:'Admin',editor:'Editor',commenter:'Commenter',viewer:'Viewer'}[P.role],ja:{owner:'オーナー',admin:'管理者',editor:'編集者',commenter:'コメント可',viewer:'閲覧者'}[P.role]})});
}
TCN.can=function(min){return rank(P.role)>=rank(min)};

/* ---------- Trạng thái màn hình ---------- */
function applyState(){
  $$('[data-state-show]').forEach(function(el){el.classList.toggle('hide',el.getAttribute('data-state-show').split(/[ ,]+/).indexOf(P.state)<0)});
  $$('[data-state-hide]').forEach(function(el){if(el.getAttribute('data-state-hide').split(/[ ,]+/).indexOf(P.state)>=0)el.classList.add('hide');else if(!el.hasAttribute('data-state-show'))el.classList.remove('hide')});
}

/* ---------- Điều hướng ---------- */
function qs(extra){var o={};KEYS.forEach(function(k){if(P[k]!==DEF[k]||k==='lang')o[k]=P[k]});if(extra)for(var k in extra)o[k]=extra[k];return Object.keys(o).map(function(k){return k+'='+encodeURIComponent(o[k])}).join('&')}
TCN.href=function(id,extra){var m=MAN[id];if(!m){console.warn('Thiếu màn hình',id);return null}var u=ROOT+m.path;var s=qs(extra);return u+(s?'?'+s:'')};
var busy=false;
TCN.go=function(id,t,extra){
  var href=/^SCR-/.test(id)?TCN.href(id,Object.assign({_t:t||'push'},extra||{})):id;
  if(!href){TCN.toast({vi:'Màn hình này chưa được thiết kế trong prototype',en:'This screen is not in the prototype yet',ja:'この画面はまだプロトタイプにありません'});return}
  if(busy)return;busy=true;var b=document.body;b.setAttribute('data-leave',(t==='pop'?'pop':t==='up'?'up':t==='fade'?'fade':'push'));
  setTimeout(function(){location.href=href},P.motion==='1'?0:150);
};
TCN.back=function(fallback){
  if(busy)return;
  if(history.length>1&&document.referrer){busy=true;document.body.setAttribute('data-leave','pop');setTimeout(function(){history.back()},P.motion==='1'?0:150)}
  else if(fallback)TCN.go(fallback,'pop');else TCN.toast({vi:'Đây là màn hình đầu của luồng',en:'This is the start of the flow',ja:'フローの最初の画面です'});
};
window.addEventListener('pageshow',function(e){busy=false;document.body&&document.body.removeAttribute('data-leave');if(e.persisted)audit()});
var ent=q.get('_t');if(ent)document.addEventListener('DOMContentLoaded',function(){document.body.setAttribute('data-enter',ent);setTimeout(function(){document.body.removeAttribute('data-enter')},500)});

/* ---------- Overlay ---------- */
var scrim;
function ensureScrim(){if(!scrim){scrim=document.createElement('div');scrim.className='scrim';document.body.appendChild(scrim);scrim.addEventListener('click',closeAll)}return scrim}
var openEl=null;
function closeAll(){$$('.sheet.show,.dialog.show,.menu.show').forEach(function(e){e.classList.remove('show')});if(scrim)scrim.classList.remove('show');openEl=null}
TCN.close=closeAll;
TCN.open=function(id,anchor){
  var el=document.getElementById(id);if(!el)return;closeAll();ensureScrim();
  if(el.classList.contains('menu')){
    var r=(anchor||document.body).getBoundingClientRect(),W=window.innerWidth;
    el.style.top=Math.min(r.bottom+4,window.innerHeight-el.offsetHeight-8)+'px';
    if(r.left+r.width/2>W/2){el.style.right=Math.max(8,W-r.right)+'px';el.style.left='auto';el.style.transformOrigin='top right'}else{el.style.left=Math.max(8,r.left)+'px';el.style.right='auto';el.style.transformOrigin='top left'}
    scrim.classList.add('show');scrim.style.background='transparent';
  }else{scrim.style.background='';scrim.classList.add('show')}
  void el.offsetWidth;el.classList.add('show');openEl=el;
  var sh=el.classList.contains('sheet');if(sh)initSheetDrag(el);
  audit();
};
function initSheetDrag(sh){
  if(sh._drag)return;sh._drag=1;var g=$('.grab',sh);if(!g)return;var y0=0,dy=0,on=false;
  g.addEventListener('pointerdown',function(e){on=true;y0=e.clientY;dy=0;sh.classList.add('dragging');g.setPointerCapture(e.pointerId)});
  g.addEventListener('pointermove',function(e){if(!on)return;dy=Math.max(0,e.clientY-y0);sh.style.transform=(document.body.classList.contains('wide')?'translate(-50%,'+dy+'px)':'translateY('+dy+'px)')});
  function end(){if(!on)return;on=false;sh.classList.remove('dragging');sh.style.transform='';if(dy>90)closeAll()}
  g.addEventListener('pointerup',end);g.addEventListener('pointercancel',end);
}
var tHost;
TCN.toast=function(msg,opt){
  opt=opt||{};if(!tHost){tHost=document.createElement('div');tHost.className='toast-host';document.body.appendChild(tHost)}
  var t=document.createElement('div');t.className='toast';t.setAttribute('role','status');
  var s=document.createElement('span');s.textContent=TCN.t(msg);t.appendChild(s);
  if(opt.act){var a=document.createElement('button');a.className='act';a.textContent=TCN.t(opt.act);a.onclick=function(){if(opt.fn)opt.fn();t.remove()};t.appendChild(a)}
  tHost.appendChild(t);setTimeout(function(){t.classList.add('out');setTimeout(function(){t.remove()},250)},opt.ms||2600);
};
TCN.request=function(p){for(var k in p){if(KEYS.indexOf(k)>=0)P[k]=String(p[k])}applyParams();post({tcn:'request',p:p});try{if(window.TCNPrefs&&TCNPrefs.mirror)TCNPrefs.mirror(p)}catch(e){}};
TCN.goal=function(name){post({tcn:'goal',name:name,id:SID})};

/* ---------- Bắt sự kiện chung ---------- */
function toggleOn(el){el.classList.toggle('on');el.setAttribute('aria-checked',el.classList.contains('on'))}
document.addEventListener('click',function(e){
  var t=e.target;
  var locked=t.closest('[data-role-locked="1"]');
  if(locked){e.preventDefault();e.stopPropagation();var need=locked.getAttribute('data-role-min')||'';TCN.toast({vi:'Bạn không có quyền thực hiện thao tác này',en:'You don’t have permission to do this',ja:'この操作の権限がありません'});return}
  var go=t.closest('[data-go]');
  var op=t.closest('[data-open]'),cl=t.closest('[data-close]'),mn=t.closest('[data-menu]');
  var sw=t.closest('.switch,[data-switch]');var ck=t.closest('.check:not([data-lock]),[data-check]');
  var seg=t.closest('.segmented button,.tabs button');
  var tg=t.closest('[data-toast-vi],[data-toast-en],[data-toast-ja],[data-toast]');
  var gl=t.closest('[data-goal]');if(gl)TCN.goal(gl.getAttribute('data-goal'));
  var bk=t.closest('[data-back]');
  var tgl=t.closest('[data-toggle]');
  if(cl){e.preventDefault();closeAll();if(cl.getAttribute('data-close')==='go'&&cl.hasAttribute('data-go')){} else if(!go&&!op&&!tg){return}}
  if(sw){sw.classList.toggle('on');sw.setAttribute('aria-checked',sw.classList.contains('on'));var grp=sw.getAttribute('data-sync');if(grp)$$('[data-sync="'+grp+'"]').forEach(function(o){o.classList.toggle('on',sw.classList.contains('on'))});fire(sw)}
  if(ck&&!t.closest('[data-go],[data-open]')){toggleOn(ck);var row=ck.closest('.cl');if(row)row.classList.toggle('done',ck.classList.contains('on'));fire(ck)}
  if(tgl){var tgt=tgl.getAttribute('data-target');var te=tgt?$(tgt):tgl;if(te)te.classList.toggle(tgl.getAttribute('data-toggle')||'on')}
  var opt=t.closest('.opt[data-group]');if(opt){var gname=opt.getAttribute('data-group');$$('.opt[data-group="'+gname+'"]').forEach(function(o){o.classList.remove('on');var r=$('.radio',o);if(r)r.classList.remove('on');o.setAttribute('aria-checked','false')});opt.classList.add('on');var rr=$('.radio',opt);if(rr)rr.classList.add('on');opt.setAttribute('aria-checked','true');fire(opt)}
  if(seg&&!seg.hasAttribute('data-go')){var par=seg.parentNode;$$('button',par).forEach(function(b){b.classList.remove('on')});seg.classList.add('on');var pn=seg.getAttribute('data-pane');if(pn){var pg=par.getAttribute('data-panes')||'';$$('.pane[data-in="'+(par.id||pg)+'"]').forEach(function(p){p.classList.toggle('hide',p.id!==pn)})}fire(seg)}
  if(mn){e.preventDefault();TCN.open(mn.getAttribute('data-menu'),mn);return}
  if(op){e.preventDefault();TCN.open(op.getAttribute('data-open'),op);return}
  if(tg){var m={vi:tg.getAttribute('data-toast-vi'),en:tg.getAttribute('data-toast-en'),ja:tg.getAttribute('data-toast-ja')};if(!m.vi&&!m.en&&!m.ja)m=tg.getAttribute('data-toast');TCN.toast(m)}
  if(bk&&!go){e.preventDefault();closeAll();TCN.back(bk.getAttribute('data-back')||undefined);return}
  if(go){
    e.preventDefault();var id=go.getAttribute('data-go');var tr=go.getAttribute('data-t')||'push';
    if(go.hasAttribute('data-split')&&document.body.classList.contains('two-col')){var pane=$('.pane-detail iframe');if(pane){var h=TCN.href(id,{embed:'1'});if(h){pane.src=h;var em=$('.pane-detail .pane-empty');if(em)em.classList.add('hide');$$('.sel',go.parentNode.parentNode).forEach(function(x){x.classList.remove('sel')});go.classList.add('sel');return}}}
    closeAll();var gx=go.getAttribute('data-go-x'),ex=null;if(gx){ex={};gx.split('&').forEach(function(kv){var i=kv.indexOf('=');if(i>0)ex[kv.slice(0,i)]=kv.slice(i+1)})}TCN.go(id,tr,ex);
  }
  var rp=t.closest('.btn,.list-item,.icon-btn,.chip,.nav-item,.menu .mi,.note-card,.fmt-bar button');if(rp&&P.motion!=='1')ripple(rp,e);
},true);
function fire(el){el.dispatchEvent(new CustomEvent('tcn:change',{bubbles:true}))}
function ripple(el,e){if(!el.classList.contains('ripple-host')&&getComputedStyle(el).overflow!=='hidden'&&getComputedStyle(el).position==='static')return;var r=el.getBoundingClientRect(),s=Math.max(r.width,r.height)*2;var d=document.createElement('span');d.className='ripple';d.style.cssText='width:'+s+'px;height:'+s+'px;left:'+(e.clientX-r.left-s/2)+'px;top:'+(e.clientY-r.top-s/2)+'px';el.appendChild(d);setTimeout(function(){d.remove()},520)}

/* Cuộn: appbar đổ bóng */
document.addEventListener('scroll',function(e){var c=e.target;if(c&&c.classList&&c.classList.contains('content')){var ab=$('.appbar');if(ab)ab.classList.toggle('scrolled',c.scrollTop>4)}},true);

/* Vuốt hành động trên danh sách */
function initSwipe(){
  $$('.swipe-wrap').forEach(function(w){
    if(w._sw)return;w._sw=1;var f=$('.swipe-front',w),x0=0,y0=0,dx=0,on=false,lock=null;
    f.addEventListener('pointerdown',function(e){x0=e.clientX;y0=e.clientY;dx=0;on=true;lock=null});
    f.addEventListener('pointermove',function(e){if(!on)return;var mx=e.clientX-x0,my=e.clientY-y0;if(lock===null&&(Math.abs(mx)>8||Math.abs(my)>8))lock=Math.abs(mx)>Math.abs(my)?'x':'y';if(lock!=='x')return;dx=Math.max(-120,Math.min(120,mx));w.classList.add('dragging');f.style.transform='translateX('+dx+'px)';try{f.setPointerCapture(e.pointerId)}catch(_){}});
    function end(){if(!on)return;on=false;w.classList.remove('dragging');var did=Math.abs(dx)>70;f.style.transform='';if(did){var s=dx>0?w.getAttribute('data-swipe-r'):w.getAttribute('data-swipe-l');TCN.toast(s?JSON.parse(s):{vi:'Đã thực hiện',en:'Done',ja:'完了'},{act:{vi:'Hoàn tác',en:'Undo',ja:'元に戻す'}})}dx=0}
    f.addEventListener('pointerup',end);f.addEventListener('pointercancel',end);
    f.addEventListener('click',function(e){if(Math.abs(dx)>6){e.stopPropagation();e.preventDefault()}},true);
  });
}

/* ---------- Shell điều hướng ---------- */
var SHELL={notes:{id:'SCR-NOTE-LIST',icon:'notes',vi:'Ghi chú',en:'Notes',ja:'ノート'},calendar:{id:'SCR-CAL-MONTH',icon:'calendar',vi:'Lịch',en:'Calendar',ja:'カレンダー'},notifications:{id:'SCR-NOTIF-LIST',icon:'bell',vi:'Thông báo',en:'Alerts',ja:'通知'},settings:{id:'SCR-SET-HOME',icon:'settings',vi:'Cài đặt',en:'Settings',ja:'設定'}};
function buildShell(){
  var cur=document.body.getAttribute('data-shell');if(!cur||cur==='none'){document.body.classList.add('no-nav');return}
  var app=$('.app');if(!app)return;var order=P.nav==='4'?['notes','calendar','notifications','settings']:['notes','calendar','settings'];
  function item(k){var s=SHELL[k];var a=document.createElement('button');a.className='nav-item'+(k===cur?' active':'');a.setAttribute('data-go',s.id);a.setAttribute('data-t','fade');a.setAttribute('aria-label',s[P.lang]||s.vi);
    a.innerHTML='<span class="pill">'+TCN.icon(s.icon)+'</span><span data-vi="'+s.vi+'" data-en="'+s.en+'" data-ja="'+s.ja+'">'+s.vi+'</span>'+(k==='notifications'?'<span class="nav-badge">2</span>':'');return a}
  var nb=document.createElement('nav');nb.className='navbar';order.forEach(function(k){nb.appendChild(item(k))});app.appendChild(nb);
  var nr=document.createElement('nav');nr.className='navrail';order.forEach(function(k){nr.appendChild(item(k))});app.insertBefore(nr,app.firstChild);
  var fab=$('.fab');if(fab)fab.classList.add('has-nav');
}

/* ---------- Kiểm tra thao tác: vùng chạm, chạm đếm ---------- */
var auditT;
function audit(){
  clearTimeout(auditT);auditT=setTimeout(function(){
    $$('.tap-fail,.tap-ok').forEach(function(e){e.classList.remove('tap-fail','tap-ok');e.removeAttribute('data-size')});
    if(P.audit!=='1')return;
    $$('button,a[href],[data-go],[data-open],[data-menu],[data-toast-vi],[data-toast],.switch,.check-hit,.check,.chip,.list-item,input,.opt,.nav-item,[role=button]').forEach(function(e){
      if(e.closest('.hide')||e.closest('.sheet:not(.show)')||e.closest('.dialog:not(.show)')||e.closest('.menu:not(.show)'))return;
      var r=e.getBoundingClientRect();if(!r.width||!r.height)return;
      if(e.classList.contains('check')&&e.parentNode.classList.contains('check-hit'))return;
      if(e.classList.contains('switch')&&e.parentNode.classList.contains('switch-hit'))return;
      if(e.tagName==='MARK')return;var hr=r;if(e.matches('.check,.switch,.radio')){var hc=e.closest('.check-hit,.switch-hit,.opt,.list-item,label,button,[data-go]');if(hc&&hc!==e)hr=hc.getBoundingClientRect()}var min=Math.min(hr.width,hr.height);e.classList.add(min<43.5?'tap-fail':'tap-ok');if(min<43.5)e.setAttribute('data-size',Math.round(r.width)+'×'+Math.round(r.height));
    });
    post({tcn:'audit',fail:$$('.tap-fail').length,total:$$('.tap-fail,.tap-ok').length});
  },120);
}
TCN.audit=audit;
var ro=window.MutationObserver&&new MutationObserver(function(){audit()});
function post(m){try{window.parent.postMessage(m,'*')}catch(e){}}
document.addEventListener('pointerdown',function(e){
  var el=e.target.closest('button,a,[data-go],[data-open],.list-item,.chip,.switch,.check,.opt,.note-card,.nav-item')||e.target;
  var r=el.getBoundingClientRect();
  post({tcn:'tap',x:e.clientX,y:e.clientY,w:Math.round(r.width),h:Math.round(r.height),label:(el.getAttribute('aria-label')||el.textContent||'').trim().slice(0,28),hit:el!==e.target||!!el.closest('[data-go],[data-open],button,a')});
  if(P.audit==='1'||P.taps==='1'||P.reach!=='0'){var d=document.createElement('div');d.className='tap-dot';d.style.left=e.clientX+'px';d.style.top=e.clientY+'px';document.body.appendChild(d);setTimeout(function(){d.remove()},650)}
},true);
window.addEventListener('message',function(e){
  var m=e.data;if(!m||m.tcn!=='set')return;
  for(var k in m.p){if(KEYS.indexOf(k)>=0)P[k]=String(m.p[k])}
  if(P.nav!==document.body.getAttribute('data-nav')){document.body.setAttribute('data-nav',P.nav);$$('.navbar,.navrail').forEach(function(n){n.remove()});buildShell()}
  applyParams();
});

/* ---------- Tiện ích cho màn hình ---------- */
TCN.typeInto=function(el,text,speed,cb){var i=0;(function step(){if(i<=text.length){el.insertAdjacentText('beforeend',text.charAt(i++));setTimeout(step,speed||60)}else if(cb)cb()})()};
TCN.avatar=function(u,c){return '<span class="avatar '+(c||'')+'" style="background:'+u.color+'">'+u.short+'</span>'};
TCN.user=function(id){return (window.TCN_DATA.users.filter(function(u){return u.id===id})[0])||window.TCN_DATA.users[0]};
TCN.render=function(sel,html){var e=$(sel);if(e){e.innerHTML=html;icons(e);applyI18n();applyRoles();initSwipe();audit()}};

/* ---------- Khởi động ---------- */
document.addEventListener('DOMContentLoaded',function(){
  document.body.setAttribute('data-nav',P.nav);
  var ro2=document.createElement('div');ro2.className='reach-overlay';ro2.innerHTML='<i></i>';document.body.appendChild(ro2);
  icons();buildShell();icons();initSwipe();
  try{if(window.TCNPrefs&&TCNPrefs.restore){var rs=TCNPrefs.restore(P,DEF);for(var rk in rs)P[rk]=String(rs[rk]);if(Object.keys(rs).length)post({tcn:'request',p:rs})}}catch(e){}
  applyParams();
  if(ro)ro.observe(document.body,{childList:true,subtree:true,attributes:true,attributeFilter:['class']});
  var mm=MAN[SID]||{};
  post({tcn:'nav',id:SID,title:meta('scr-title')||mm.title||document.title,us:(meta('scr-us')||'').split(',').filter(Boolean),area:meta('scr-area'),priority:meta('scr-priority'),states:(meta('scr-states')||'default').split(',').filter(Boolean),roles:meta('scr-roles'),path:location.pathname});
  document.body.setAttribute('data-ready','1');
});
})();
