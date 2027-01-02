/* Lõi nhỏ cho các màn "Ghi chú họp trên lịch" (SCR-MEET-*): dữ liệu họp mẫu + tiện ích.
   Không phải màn hình (tên bắt đầu bằng _). Nạp SAU core.js. Ngày mẫu cố định: Thứ Hai 26/10/2026 (cùng quy ước với _cn.js). */
(function(){
'use strict';
var MN=window.MN={};
function S(a,b,c){return TCN.t({vi:a,en:b,ja:c})}
MN.S=S;
MN.today=new Date(2026,9,26);
MN.nowMin=10*60+30;
function pad(n){return (n<10?'0':'')+n}
MN.pad=pad;
MN.add=function(n){return new Date(2026,9,26+n)};
MN.key=function(d){return d.getFullYear()+'-'+pad(d.getMonth()+1)+'-'+pad(d.getDate())};
MN.dow=function(d){return S(['Chủ nhật','Thứ Hai','Thứ Ba','Thứ Tư','Thứ Năm','Thứ Sáu','Thứ Bảy'][d.getDay()],['Sunday','Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'][d.getDay()],['日曜日','月曜日','火曜日','水曜日','木曜日','金曜日','土曜日'][d.getDay()])};
MN.dowS=function(d){return S(['CN','T2','T3','T4','T5','T6','T7'][d.getDay()],['Sun','Mon','Tue','Wed','Thu','Fri','Sat'][d.getDay()],['日','月','火','水','木','金','土'][d.getDay()])};
MN.dm=function(d){return d.getDate()+'/'+(d.getMonth()+1)};
MN.esc=function(s){return String(s==null?'':s).replace(/&/g,'&amp;').replace(/"/g,'&quot;').replace(/</g,'&lt;')};
function mm(s){var p=s.split(':');return +p[0]*60+ +p[1]}
/* Danh sách họp (nội dung là dữ liệu mẫu, không dịch) */
var M=[
 {id:'w1',title:'Họp tuần team',series:'weekly',off:-21,start:'09:00',end:'10:00',color:1,people:['u1','u2','u3','u6'],tags:['Beta'],note:true,
  decisions:['Chốt mục tiêu quý 4: ra bản beta trước 15/12'],tasks:[{t:'Ước tính công việc từng tính năng',who:'u2',done:true,due:-14}],
  text:'Mục tiêu quý 4: ra bản beta trước 15/12. Ngân sách thiết kế dự kiến 120 triệu. Linh ước tính công việc từng tính năng và gửi lại trước thứ Hai.'},
 {id:'w2',title:'Họp tuần team',series:'weekly',off:-14,start:'09:00',end:'10:00',color:1,people:['u1','u2','u3','u6'],tags:['Beta','Ngân sách'],note:true,
  decisions:['Tăng ngân sách thiết kế thêm 10%','Dời họp khách hàng sang thứ Tư'],tasks:[{t:'Gửi báo giá cho Kuma',who:'u6',done:false,due:-7},{t:'Cập nhật website',who:'u4',done:true,due:-10}],
  text:'Thảo luận ngân sách: tăng thêm 10% cho thiết kế vì cần bản tiếng Nhật. Dời họp khách hàng sang thứ Tư để kịp báo giá. Hà gửi báo giá cho Kuma.'},
 {id:'w3',title:'Họp tuần team',series:'weekly',off:-7,start:'09:00',end:'10:00',color:1,people:['u1','u2','u3','u6'],tags:['Beta'],note:true,
  decisions:['Chốt phạm vi bản 1.0','Thử nghiệm với 5 khách hàng'],tasks:[{t:'Chốt phạm vi bản 1.0 trên tài liệu',who:'u2',done:false,due:-2},{t:'Đặt phòng họp tuần sau',who:'u1',done:true,due:-5}],
  text:'Chốt phạm vi bản 1.0: ghi chú, lịch, chia sẻ. Thử nghiệm với 5 khách hàng đầu tiên. Cần đặt phòng họp tuần sau.'},
 {id:'w4',title:'Họp tuần team',series:'weekly',off:0,start:'09:00',end:'10:00',color:1,people:['u1','u2','u3','u6'],tags:['Beta'],note:true,
  decisions:['Dời beta sang 20/12 nếu review chậm'],tasks:[{t:'議事録を共有する',who:'u3',done:false,due:1},{t:'Mua quà tiệc cuối năm',who:'u6',done:false,due:3}],
  text:'Review đang chậm nên có thể dời beta sang 20/12. Tanaka chia sẻ biên bản bằng tiếng Nhật cho khách. Hà lo quà tiệc cuối năm.'},
 {id:'w5',title:'Họp tuần team',series:'weekly',off:7,start:'09:00',end:'10:00',color:1,people:['u1','u2','u3','u6'],tags:['Beta'],note:false,decisions:[],tasks:[],text:''},
 {id:'k1',title:'Gặp khách hàng Kuma',series:null,off:-2,start:'11:30',end:'12:30',color:3,people:['u1','u3','u4'],tags:['Kuma'],note:true,
  decisions:['Kuma đồng ý thử nghiệm 2 tuần','Cần bản demo tiếng Nhật'],tasks:[{t:'Gửi hợp đồng thử nghiệm',who:'u1',done:false,due:2},{t:'Dịch màn hình demo sang tiếng Nhật',who:'u3',done:false,due:4}],
  text:'Kuma đồng ý thử nghiệm 2 tuần. Họ muốn bản demo tiếng Nhật và hỏi về ngân sách hỗ trợ. Hợp đồng thử nghiệm gửi trong tuần này.'},
 {id:'d1',title:'Review thiết kế màn hình',series:null,off:-1,start:'15:00',end:'16:15',color:2,people:['u1','u6'],tags:['Beta'],note:true,
  decisions:['Dùng thẻ thư viện cho danh sách ghi chú'],tasks:[{t:'Cập nhật prototype theo review',who:'u6',done:false,due:1}],
  text:'Xem lại màn danh sách ghi chú: chọn dạng thẻ thư viện có ảnh xem trước. Hà cập nhật prototype và gửi lại.'},
 {id:'b1',title:'Lập kế hoạch ngân sách quý 1',series:null,off:-6,start:'14:00',end:'15:30',color:4,people:['u1','u2'],tags:['Ngân sách'],note:true,
  decisions:['Giữ nguyên ngân sách marketing','Hoãn mua thiết bị mới sang quý 2'],tasks:[{t:'Tổng hợp bảng ngân sách quý 1',who:'u2',done:false,due:-3}],
  text:'Ngân sách marketing giữ nguyên. Hoãn mua thiết bị mới sang quý 2 để dành tiền cho thuê thêm thiết kế. Linh tổng hợp bảng ngân sách.'},
 {id:'r1',title:'Retro sprint 12',series:null,off:-9,start:'16:30',end:'17:30',color:5,people:['u1','u2','u3','u4','u6'],tags:['Retro'],note:true,
  decisions:['Giảm thời gian review xuống 24 giờ'],tasks:[{t:'Soạn quy tắc review mới',who:'u4',done:true,due:-5}],
  text:'Tốt: giao đúng hạn. Cần cải thiện: review chậm. Quyết định giảm thời gian review xuống 24 giờ và soạn quy tắc mới.'},
 {id:'t1',title:'Họp 1-1 với Tanaka',series:null,off:-13,start:'10:30',end:'11:00',color:3,people:['u1','u3'],tags:['Kuma'],note:true,
  decisions:['Tanaka phụ trách bản dịch tiếng Nhật'],tasks:[],
  text:'Trao đổi bản dịch tiếng Nhật và cách làm việc với khách hàng Kuma. Tanaka phụ trách bản dịch.'},
 {id:'q1',title:'Họp nhanh chốt phạm vi 1.0',series:null,off:-3,start:'10:00',end:'10:30',color:2,people:['u1','u2'],tags:['Beta'],note:false,decisions:[],tasks:[],text:''},
 {id:'l1',title:'Ăn trưa cùng team',series:null,off:-8,start:'12:30',end:'13:30',color:6,people:['u1','u2','u4','u6'],tags:[],note:false,decisions:[],tasks:[],text:''},
 {id:'f1',title:'Demo bản beta cho khách',series:null,off:4,start:'14:00',end:'15:00',color:3,people:['u1','u3','u4'],tags:['Beta','Kuma'],note:false,decisions:[],tasks:[],text:''}
];
M.forEach(function(m){m.date=MN.add(m.off);m.past=m.off<0||(m.off===0&&mm(m.end)<=MN.nowMin);m.sm=mm(m.start);
  m.tasks.forEach(function(t){t.m=m;t.dueD=MN.add(t.due)})});
MN.meetings=M.slice().sort(function(a,b){return a.off-b.off||a.sm-b.sm});
MN.byId=function(id){return M.filter(function(m){return m.id===id})[0]};
MN.open=function(m){return m.tasks.filter(function(t){return !t.done}).length};
MN.allTasks=function(){var r=[];M.forEach(function(m){m.tasks.forEach(function(t){r.push(t)})});return r};
MN.tags=['Beta','Kuma','Ngân sách','Retro'];
MN.hl=function(text,q){
  var e=MN.esc(text);if(!q)return e;
  var qq=MN.esc(q).replace(/[.*+?^${}()|[\]\\]/g,'\\$&');
  try{return e.replace(new RegExp(qq,'gi'),function(x){return '<mark>'+x+'</mark>'})}catch(err){return e}
};
MN.snippet=function(text,q,n){
  if(!text)return '';n=n||70;var i=q?text.toLowerCase().indexOf(q.toLowerCase()):-1;
  if(i<0)return text.length>n*2?text.slice(0,n*2)+'…':text;
  var a=Math.max(0,i-n/2),b=Math.min(text.length,i+q.length+n);
  return (a>0?'…':'')+text.slice(a,b)+(b<text.length?'…':'');
};
MN.avatars=function(ids,max){
  max=max||3;var h='<span class="avatar-stack">'+ids.slice(0,max).map(function(i){return TCN.avatar(TCN.user(i),'xs')}).join('')+'</span>';
  return h;
};
})();
