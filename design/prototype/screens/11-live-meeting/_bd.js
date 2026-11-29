/* _bd.js — phần dùng chung của "Bảng vẽ" (SCR-LIVE-BOARD) và "Phát lại" (SCR-LIVE-REPLAY), khu 11-live-meeting.
   Không đụng assets/. Cung cấp: chuỗi đa ngôn ngữ, màu thích ứng sáng/tối, vẽ nét + ghi chú dán lên canvas, hình học. */
(function(){
'use strict';
var BD=window.BD={W:1600,H:1000,NOTE_W:260,NOTE_MIN_H:140};
var $=function(s,r){return (r||document).querySelector(s)};

/* ---------- chuỗi & tiện ích chung ---------- */
BD.t=function(vi,en,ja){return TCN.t({vi:vi,en:en,ja:ja})};
BD.esc=function(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]})};
BD.roleName=function(r){return BD.t(({owner:'Chủ sở hữu',admin:'Quản trị viên',editor:'Người chỉnh sửa',commenter:'Người bình luận',viewer:'Người xem'})[r]||r,({owner:'Owner',admin:'Admin',editor:'Editor',commenter:'Commenter',viewer:'Viewer'})[r]||r,({owner:'オーナー',admin:'管理者',editor:'編集者',commenter:'コメント可',viewer:'閲覧者'})[r]||r)};
BD.modeName=function(m){return m==='draw'?BD.t('Vẽ & ghi','Draw & note','描画とメモ'):m==='type'?BD.t('Gõ nhanh','Quick typing','クイック入力'):BD.t('Chỉ xem','Watch only','閲覧のみ')};
BD.laneName=function(l){return l==='decision'?BD.t('Quyết định','Decision','決定事項'):l==='action'?BD.t('Công việc','Task','タスク'):l==='question'?BD.t('Câu hỏi','Question','質問'):BD.t('Ghi chú','Note','ノート')};
BD.LANES=['decision','action','note','question'];
BD.LANE_ICON={decision:'flag',action:'checklist',note:'note',question:'help'};
BD.uname=function(id){var u=TCN.user(id);return u?u.name:id};
BD.ushort=function(id){var u=TCN.user(id);return u?u.name.split(' ')[0]:id};
/* tên gọi ngắn khi nói "X đang vẽ": họ tên Việt lấy tên (từ cuối), tên Nhật lấy họ */
BD.callName=function(id){var u=TCN.user(id);return u?String(u.name).split(' ')[0]:id};
BD.pad=function(n){return (n<10?'0':'')+n};
BD.clock=function(ms){var d=new Date(ms);return BD.pad(d.getHours())+':'+BD.pad(d.getMinutes())};
BD.clockS=function(ms){var d=new Date(ms);return BD.pad(d.getHours())+':'+BD.pad(d.getMinutes())+':'+BD.pad(d.getSeconds())};
BD.dur=function(ms){var s=Math.max(0,Math.round(ms/1000));return BD.pad(Math.floor(s/60))+':'+BD.pad(s%60)};
BD.rid=function(p){return p+Math.random().toString(36).slice(2,8)};
BD.storeGet=function(k,d){try{var v=localStorage.getItem('tcnp-'+k);return v==null?d:v}catch(e){return d}};
BD.storeSet=function(k,v){try{localStorage.setItem('tcnp-'+k,v)}catch(e){}};
BD.reduced=function(){return document.documentElement.getAttribute('data-motion')==='reduce'||(window.matchMedia&&matchMedia('(prefers-reduced-motion:reduce)').matches)};

/* ---------- icon nội bộ cho công cụ vẽ (không có trong icons.js) ---------- */
var IC={
 pen:'<path d="M4.5 19.5l.9-4L16.2 4.7a2.1 2.1 0 013 3L8.4 18.6z"/><path d="M14.4 6.5l3 3"/>',
 highlight:'<path d="M14.6 4.4l5 5-8.2 8.2-5-5z"/><path d="M6.4 12.6L4 19l6.2-2.2"/><path d="M13 20h7"/>',
 eraser:'<path d="M9 20h10"/><path d="M5.6 14.6l8.2-8.2a2 2 0 012.8 0l2.9 2.9a2 2 0 010 2.8L11.4 20H8.6l-3-3a2 2 0 010-2.4z"/><path d="M9.2 11.2l5.6 5.6"/>',
 lasso:'<path d="M12 4c4.4 0 8 1.9 8 4.8s-3.6 4.8-8 4.8-8-1.9-8-4.8S7.6 4 12 4z" stroke-dasharray="3.2 2.8"/><path d="M9.6 13.4c-1.2 2.2-.8 4.4.9 5.4 1.4.8 2.6.2 3-1"/>',
 sticky:'<path d="M5 4.5h14v9.6L13.6 20H5z"/><path d="M13.6 20v-4.4a1.5 1.5 0 011.5-1.5H19"/>',
 hand:'<path d="M8 12.5V6.3a1.5 1.5 0 013 0V11m0-1.2V4.8a1.5 1.5 0 013 0V11m0-4.4a1.5 1.5 0 013 0V14c0 4.2-2.6 6.2-6 6.2-2.8 0-4.5-1.4-5.9-3.8L4.6 13.3a1.5 1.5 0 012.5-1.6L8 13"/>',
 pointer:'<path d="M5 4l13 6.5-5.6 1.8L10.6 18z"/>',
 twofinger:'<path d="M8 11V5.5a1.4 1.4 0 012.8 0V11m0-2.6V4.6a1.4 1.4 0 012.8 0V11m0-3a1.4 1.4 0 012.8 0v6.2c0 3.6-2.2 5.6-5.2 5.6-2.5 0-4-1.2-5.2-3.3"/>'
};
BD.ico=function(n,c){var p=IC[n];if(!p)return TCN.icon(n,c);return '<svg class="ic '+(c||'')+'" viewBox="0 0 24 24" aria-hidden="true">'+p+'</svg>'};
BD.devIcon=function(dev){return TCN.icon(dev==='ipad'?'tablet':dev==='web'?'globe':'phone','sm')};

/* ---------- màu thích ứng sáng/tối ---------- */
BD.isDark=function(){return document.documentElement.getAttribute('data-theme')==='dark'};
var probe=null;
BD.rgb=function(c){
  if(typeof c==='string'&&c.charAt(0)==='#'){var h=c.slice(1);if(h.length===3)h=h.replace(/./g,'$&$&');var n=parseInt(h,16);if(h.length===6&&!isNaN(n))return [(n>>16)&255,(n>>8)&255,n&255]}
  if(!probe){probe=document.createElement('i');probe.style.cssText='position:absolute;width:0;height:0;visibility:hidden;pointer-events:none';document.body.appendChild(probe)}
  probe.style.color='';probe.style.color=c||'#888';var m=getComputedStyle(probe).color.match(/[\d.]+/g)||[136,136,136];return [+m[0],+m[1],+m[2]];
};
BD.lum=function(rgb){function f(v){v/=255;return v<=.03928?v/12.92:Math.pow((v+.055)/1.055,2.4)}return .2126*f(rgb[0])+.7152*f(rgb[1])+.0722*f(rgb[2])};
/* mực rất tối trên nền tối → tự đảo thành sáng (dữ liệu vẫn giữ màu gốc) */
BD.inkColor=function(c){c=c||BD.cssVar('--pen-1');if(BD.isDark()){var r=BD.rgb(c);if(BD.lum(r)<.07)return BD.cssVar('--theme-ink-dark')}else{var r2=BD.rgb(c);if(BD.lum(r2)>.88)return BD.cssVar('--theme-ink-light')}return c};
BD.cssVar=function(n){return getComputedStyle(document.documentElement).getPropertyValue(n).trim()};
BD.noteMix=function(){return BD.isDark()?.34:.86};
/* màu nền ghi chú dán sau khi trộn theo giao diện (cho canvas; DOM dùng color-mix cùng tỉ lệ) */
BD.noteBg=function(c){var a=BD.rgb(c||BD.cssVar('--note-1')),b=BD.rgb(BD.cssVar('--surface')),m=BD.noteMix();return 'rgb('+Math.round(a[0]*m+b[0]*(1-m))+','+Math.round(a[1]*m+b[1]*(1-m))+','+Math.round(a[2]*m+b[2]*(1-m))+')'};
BD.NOTE_COLORS=[1,2,3,4,5].map(function(i){return BD.cssVar('--note-'+i)});
BD.INK=function(me){var u=TCN.user(me);return [u.color].concat([1,2,3,4,5].map(function(i){return BD.cssVar('--pen-'+i)}))};

/* ---------- vẽ nét ---------- */
function width(s,p){return (s.w||4)*(0.4+1.2*(p==null?.5:p))}
function smoothPath(ctx,pts,n){
  ctx.moveTo(pts[0][0],pts[0][1]);
  if(n===2){ctx.lineTo(pts[1][0],pts[1][1]);return}
  for(var i=1;i<n-1;i++){var mx=(pts[i][0]+pts[i+1][0])/2,my=(pts[i][1]+pts[i+1][1])/2;ctx.quadraticCurveTo(pts[i][0],pts[i][1],mx,my)}
  ctx.lineTo(pts[n-1][0],pts[n-1][1]);
}
/* o: {upto:0..1 phần điểm được vẽ, halo:true vẽ viền chọn, dx,dy dịch tạm} */
BD.drawStroke=function(ctx,s,o){
  o=o||{};var pts=s.pts;if(!pts||!pts.length)return;
  var n=o.upto==null?pts.length:Math.max(1,Math.min(pts.length,Math.ceil(o.upto*pts.length)));
  var dx=o.dx||0,dy=o.dy||0;
  if(dx||dy){pts=pts.map(function(p){return [p[0]+dx,p[1]+dy,p[2]]})}
  ctx.save();ctx.lineCap='round';ctx.lineJoin='round';
  var hl=s.tool==='highlight';
  if(o.halo){ctx.strokeStyle=BD.cssVar('--primary');ctx.globalAlpha=.35;ctx.lineWidth=(hl?(s.w||4)*4.5:(s.w||4)*1.6)+10;ctx.beginPath();if(n===1){ctx.moveTo(pts[0][0],pts[0][1]);ctx.lineTo(pts[0][0]+.01,pts[0][1])}else smoothPath(ctx,pts,n);ctx.stroke();ctx.restore();return}
  ctx.strokeStyle=BD.inkColor(s.color);ctx.fillStyle=ctx.strokeStyle;
  if(hl){
    ctx.globalAlpha=.36;ctx.lineWidth=(s.w||4)*4.5;ctx.lineCap='butt';ctx.beginPath();
    if(n===1){ctx.moveTo(pts[0][0]-2,pts[0][1]);ctx.lineTo(pts[0][0]+2,pts[0][1])}else smoothPath(ctx,pts,n);ctx.stroke();
  }else if(n===1){
    ctx.beginPath();ctx.arc(pts[0][0],pts[0][1],width(s,pts[0][2])/2,0,6.2832);ctx.fill();
  }else{
    var px=pts[0][0],py=pts[0][1];
    for(var i=1;i<n;i++){
      var ex=i===n-1?pts[i][0]:(pts[i][0]+pts[i+1][0])/2,ey=i===n-1?pts[i][1]:(pts[i][1]+pts[i+1][1])/2;
      var pr=((pts[i-1][2]==null?.5:pts[i-1][2])+(pts[i][2]==null?.5:pts[i][2]))/2;
      ctx.lineWidth=width(s,pr);ctx.beginPath();ctx.moveTo(px,py);
      if(i===1||i===n-1)ctx.lineTo(ex,ey);else ctx.quadraticCurveTo(pts[i][0],pts[i][1],ex,ey);
      ctx.stroke();px=ex;py=ey;
    }
  }
  ctx.restore();
};
BD.bbox=function(s){var a=1e9,b=1e9,c=-1e9,d=-1e9;(s.pts||[]).forEach(function(p){if(p[0]<a)a=p[0];if(p[1]<b)b=p[1];if(p[0]>c)c=p[0];if(p[1]>d)d=p[1]});return {x:a,y:b,x2:c,y2:d}};
function segDist(px,py,ax,ay,bx,by){var dx=bx-ax,dy=by-ay,l=dx*dx+dy*dy,t=l?((px-ax)*dx+(py-ay)*dy)/l:0;t=Math.max(0,Math.min(1,t));var x=ax+t*dx-px,y=ay+t*dy-py;return Math.sqrt(x*x+y*y)}
BD.hitStroke=function(s,x,y,r){var p=s.pts;if(!p||!p.length)return false;var bb=BD.bbox(s),m=r+(s.w||4)*(s.tool==='highlight'?2.5:1);if(x<bb.x-m||x>bb.x2+m||y<bb.y-m||y>bb.y2+m)return false;if(p.length===1)return Math.hypot(p[0][0]-x,p[0][1]-y)<=m;for(var i=1;i<p.length;i++){if(segDist(x,y,p[i-1][0],p[i-1][1],p[i][0],p[i][1])<=m)return true}return false};
BD.pip=function(poly,x,y){var c=false;for(var i=0,j=poly.length-1;i<poly.length;j=i++){var xi=poly[i][0],yi=poly[i][1],xj=poly[j][0],yj=poly[j][1];if(((yi>y)!==(yj>y))&&(x<(xj-xi)*(y-yi)/(yj-yi)+xi))c=!c}return c};

/* ---------- ghi chú dán trên canvas (phát lại + xuất PNG) ---------- */
BD.noteLines=function(ctx,text,maxW){
  var lines=[],paras=String(text||'').split('\n');
  paras.forEach(function(p){
    var cur='',words=p.indexOf(' ')>=0?p.split(' '):p.split('');var sep=p.indexOf(' ')>=0?' ':'';
    words.forEach(function(w){var test=cur?cur+sep+w:w;if(ctx.measureText(test).width>maxW&&cur){lines.push(cur);cur=w}else cur=test});
    lines.push(cur);
  });
  return lines;
};
/* trả về chiều cao ghi chú */
BD.drawNote=function(ctx,st,o){
  o=o||{};var a=o.alpha==null?1:o.alpha,W=BD.NOTE_W,x=st.x,y=st.y;
  ctx.save();ctx.font='500 24px system-ui,-apple-system,"Hiragino Sans","Noto Sans JP",sans-serif';
  var lines=BD.noteLines(ctx,st.text,W-32),h=Math.max(BD.NOTE_MIN_H,16+lines.length*32+44);
  var sc=o.scale==null?1:o.scale;
  ctx.globalAlpha=a;
  ctx.translate(x+W/2,y+h/2);if(sc!==1)ctx.scale(sc,sc);ctx.translate(-W/2,-h/2);
  ctx.shadowColor='var(--shadow)';ctx.shadowBlur=14;ctx.shadowOffsetY=5;
  ctx.fillStyle=BD.noteBg(st.color);rr(ctx,0,0,W,h,12);ctx.fill();
  ctx.shadowColor='transparent';ctx.shadowBlur=0;ctx.shadowOffsetY=0;
  ctx.fillStyle=BD.cssVar('--ink');ctx.textBaseline='top';
  lines.forEach(function(l,i){ctx.fillText(l,16,16+i*32)});
  var au=st.a||st.u;ctx.font='650 18px system-ui,-apple-system,"Hiragino Sans",sans-serif';ctx.fillStyle=TCN.user(au).color;
  ctx.beginPath();ctx.arc(24,h-22,7,0,6.2832);ctx.fill();
  ctx.fillStyle=BD.cssVar('--ink-2');ctx.fillText(BD.callName(au),38,h-32);
  ctx.restore();return h;
};
function rr(ctx,x,y,w,h,r){ctx.beginPath();ctx.moveTo(x+r,y);ctx.arcTo(x+w,y,x+w,y+h,r);ctx.arcTo(x+w,y+h,x,y+h,r);ctx.arcTo(x,y+h,x,y,r);ctx.arcTo(x,y,x+w,y,r);ctx.closePath()}
BD.rr=rr;

/* tên người dùng cho nhãn bút (dạng pill) */
BD.penLabelHtml=function(u){return '<span class="bd-pen-dot"></span><span>'+BD.esc(BD.callName(u))+'</span>'};
})();
