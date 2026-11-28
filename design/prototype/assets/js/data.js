/* Dữ liệu mẫu dùng chung (giả). Tên người đa văn hóa Việt–Nhật cho bài thử đa ngôn ngữ. */
window.TCN_DATA={
  me:{id:'u1',name:'Quân Phạm',short:'Q',color:'#0F766E',email:'quan@example.com'},
  users:[
    {id:'u1',name:'Quân Phạm',short:'Q',color:'#0F766E',role:'owner',email:'quan@example.com'},
    {id:'u2',name:'Linh Trần',short:'L',color:'#DB2777',role:'admin',email:'linh@example.com'},
    {id:'u3',name:'田中 優子',short:'田',color:'#2563EB',role:'editor',email:'tanaka@example.com'},
    {id:'u4',name:'Minh Nguyễn',short:'M',color:'#EA580C',role:'commenter',email:'minh@example.com'},
    {id:'u5',name:'佐藤 健',short:'佐',color:'#7C3AED',role:'viewer',email:'sato@example.com'},
    {id:'u6',name:'Hà Lê',short:'H',color:'#CA8A04',role:'editor',email:'ha@example.com'}
  ],
  workspaces:[
    {id:'w1',name:'Studio Hoa Mai',short:'H',color:'#0F766E',members:6,role:'owner'},
    {id:'w2',name:'Kuma 開発チーム',short:'K',color:'#7C3AED',members:4,role:'editor'},
    {id:'w3',name:'Gia đình',short:'G',color:'#EA580C',members:3,role:'admin'}
  ],
  folders:[{id:'f1',name:'Họp hằng tuần',n:12,color:'var(--c1)'},{id:'f2',name:'Ý tưởng sản phẩm',n:8,color:'var(--c3)'},{id:'f3',name:'Khách hàng',n:5,color:'var(--c5)'}],
  tags:['kế-hoạch','khách-hàng','ưu-tiên','設計','retro'],
  notes:[
    {id:'n1',title:'Họp kế hoạch quý 4',preview:'Mục tiêu: ra bản beta trước 15/12. Việc cần làm: chốt phạm vi, phân công…',time:'14:20',pinned:true,folder:'Họp hằng tuần',tags:['kế-hoạch'],by:'u2',collab:2,color:'var(--c1)'},
    {id:'n2',title:'Retro sprint 12',preview:'Tốt: giao đúng hạn. Cần cải thiện: review chậm. Hành động: …',time:'Hôm qua',pinned:true,folder:'Họp hằng tuần',tags:['retro'],by:'u3',collab:0,color:'var(--c2)'},
    {id:'n3',title:'顧客インタビューまとめ',preview:'田中さん：オフラインでも使えることが最重要。日本語入力の…',time:'Hôm qua',pinned:false,folder:'Khách hàng',tags:['khách-hàng'],by:'u3',collab:0,color:'var(--c3)'},
    {id:'n4',title:'Ý tưởng: ghi chú theo giọng nói',preview:'Cho phép đọc nhanh một ý, tự chuyển thành checklist.',time:'T2',pinned:false,folder:'Ý tưởng sản phẩm',tags:[],by:'u1',collab:0,color:'var(--c4)'},
    {id:'n5',title:'Danh sách việc tuần này',preview:'☐ Gửi báo giá  ☐ Đặt phòng họp  ☑ Cập nhật website',time:'T2',pinned:false,folder:'',tags:['ưu-tiên'],by:'u1',collab:0,color:'var(--c6)'},
    {id:'n6',title:'Menu tiệc cuối năm',preview:'Khoảng 24 người. Hỏi dị ứng: hải sản, đậu phộng.',time:'20/10',pinned:false,folder:'',tags:[],by:'u6',collab:0,color:'var(--c7)'},
    {id:'n7',title:'Quy trình onboarding nhân sự mới',preview:'Ngày 1: tài khoản, thiết bị. Ngày 2: giới thiệu team…',time:'18/10',pinned:false,folder:'Họp hằng tuần',tags:['kế-hoạch'],by:'u2',collab:0,color:'var(--c8)'}
  ],
  events:[
    {id:'e1',title:'Họp kế hoạch quý 4',start:'09:00',end:'10:00',color:1,loc:'Phòng Sen · 3F',note:true,attendees:['u1','u2','u3'],day:0},
    {id:'e2',title:'Gặp khách hàng Kuma',start:'11:30',end:'12:30',color:3,loc:'Google Meet',note:true,attendees:['u1','u3'],day:0},
    {id:'e3',title:'Ăn trưa cùng team',start:'12:30',end:'13:30',color:6,loc:'Quán Cơm Nhà',note:false,attendees:['u1','u2','u4','u6'],day:0},
    {id:'e4',title:'Review thiết kế màn hình',start:'15:00',end:'16:15',color:2,loc:'',note:true,attendees:['u1','u6'],day:0},
    {id:'e5',title:'Retro sprint 13',start:'16:30',end:'17:30',color:4,loc:'Phòng Sen · 3F',note:false,attendees:['u1','u2','u3','u4','u6'],day:0}
  ],
  tasks:[
    {id:'t1',text:'Gửi báo giá cho Kuma',due:'Hôm nay',who:'u1',done:false,note:'n1'},
    {id:'t2',text:'Chốt phạm vi bản 1.0',due:'Hôm nay',who:'u2',done:false,note:'n1'},
    {id:'t3',text:'Đặt phòng họp tuần sau',due:'Ngày mai',who:'u6',done:true,note:'n5'},
    {id:'t4',text:'議事録を共有する',due:'Ngày mai',who:'u3',done:false,note:'n3'}
  ],
  comments:[
    {id:'c1',by:'u4',time:'10 phút trước',text:'Mục tiêu này có kịp không? Mình nghĩ nên dời ngày beta.',resolved:false,replies:[{by:'u2',time:'6 phút trước',text:'Để Linh kiểm tra với dev rồi trả lời nhé.'}],anchor:'Mục tiêu: ra bản beta trước 15/12'},
    {id:'c2',by:'u3',time:'Hôm qua',text:'@Quân Phạm 日本語のUI文言を確認してください。',resolved:true,replies:[],anchor:'Giao diện tiếng Nhật'}
  ],
  versions:[
    {id:'v1',time:'14:20 hôm nay',by:'u2',label:'',size:'+120 ký tự'},
    {id:'v2',time:'11:05 hôm nay',by:'u1',label:'Bản gửi khách',size:'+48'},
    {id:'v3',time:'Hôm qua 17:40',by:'u3',label:'',size:'−12'},
    {id:'v4',time:'Hôm qua 09:15',by:'u1',label:'',size:'+300'}
  ],
  notifications:[
    {id:'nt1',type:'mention',who:'u3',text:'đã nhắc đến bạn trong “Họp kế hoạch quý 4”',time:'5 phút',unread:true},
    {id:'nt2',type:'invite',who:'u2',text:'mời bạn tham gia “Review thiết kế màn hình”',time:'1 giờ',unread:true},
    {id:'nt3',type:'task',who:'u2',text:'giao cho bạn công việc “Gửi báo giá cho Kuma”',time:'3 giờ',unread:false},
    {id:'nt4',type:'event',who:'u6',text:'đã đổi giờ “Retro sprint 13” sang 16:30',time:'Hôm qua',unread:false},
    {id:'nt5',type:'reply',who:'u4',text:'đã trả lời bình luận của bạn',time:'Hôm qua',unread:false}
  ]
};
