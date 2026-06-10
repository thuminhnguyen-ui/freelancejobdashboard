# Freelance Projects Dashboard

## Vấn đề gốc

Phiên bản cũ lưu dữ liệu bằng `localStorage`. Cơ chế đó chỉ tồn tại trong đúng trình duyệt và đúng máy đang mở app. Vì vậy:

- mở trình duyệt khác sẽ không thấy job mới
- mở máy khác cũng không thấy
- deploy lên GitHub Pages vẫn gặp đúng lỗi này

## Cách đã sửa

App hiện có 2 tầng lưu trữ:

1. `Supabase` nếu đã cấu hình: dùng cho đồng bộ nhiều trình duyệt, nhiều máy, và realtime.
2. `localStorage` fallback: app vẫn chạy nếu chưa cấu hình cloud.

Ngoài ra:

- có migrate dữ liệu local cũ lên cloud khi cloud đang rỗng
- có local cache để giảm rủi ro mất dữ liệu tạm thời
- có sync trạng thái trên UI
- có validate dữ liệu đầu vào
- có escape HTML để tránh XSS khi render dữ liệu người dùng nhập

## Cấu hình để đồng bộ đa trình duyệt

### 1. Tạo project Supabase

Tạo một project mới tại [Supabase](https://supabase.com/).

### 2. Tạo bảng

Vào SQL Editor và chạy file:

[`data/supabase-schema.sql`](D:\freelancejobdashboard\data\supabase-schema.sql)

### 3. Cập nhật cấu hình client

Mở file:

[`app-config.js`](D:\freelancejobdashboard\app-config.js)

Điền:

```js
window.APP_CONFIG = {
    supabaseUrl: "https://YOUR_PROJECT.supabase.co",
    supabaseAnonKey: "YOUR_SUPABASE_ANON_KEY"
};
```

`anon key` là public key, có thể dùng ở frontend. Không đưa `service_role` vào đây.

## Deploy trên GitHub Pages

Vì app là static HTML nên có thể deploy trực tiếp:

1. push repo lên GitHub
2. bật GitHub Pages cho branch chứa project
3. đảm bảo `app-config.js` đã có `supabaseUrl` và `supabaseAnonKey`

Nếu không cấu hình Supabase thì app vẫn chạy, nhưng vẫn chỉ lưu cục bộ trên từng trình duyệt.

## Kiến trúc hiện tại

- [`index.html`](D:\freelancejobdashboard\index.html): UI và logic app
- [`app-config.js`](D:\freelancejobdashboard\app-config.js): cấu hình Supabase client
- [`data/supabase-schema.sql`](D:\freelancejobdashboard\data\supabase-schema.sql): schema và policy cho cloud storage

## Gợi ý tiếp theo

Nếu muốn dùng production nghiêm túc hơn, nên siết lại RLS theo user đăng nhập thay vì mở anonymous write cho tất cả mọi người đang có URL app.
