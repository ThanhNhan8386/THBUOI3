# Hướng dẫn Upload Ảnh lên Firebase Storage

## Các bước thực hiện

### Bước 1: Cài đặt package
- Thêm `firebase_storage` vào pubspec.yaml
- Thêm `image_picker` để chọn ảnh từ thư viện

### Bước 2: Cấu hình Firebase Storage Rules
- Vào Firebase Console > Storage > Rules
- Cho phép đọc công khai, ghi chỉ khi đã đăng nhập
- Tạo folder `review_images` để lưu ảnh review

### Bước 3: User chọn ảnh
- User nhấn nút "Chọn ảnh" trong ReviewForm
- ImagePicker mở thư viện ảnh của thiết bị
- Lưu File ảnh vào state `_imageFile`
- Hiển thị preview ảnh đã chọn

### Bước 4: User submit form
- User nhập nội dung review và chọn rating
- Nhấn nút "Gửi đánh giá"
- Gọi `onSubmit()` và truyền File ảnh xuống RestaurantService

### Bước 5: Upload ảnh lên Storage
- Tạo tên file unique: `userId_timestamp.jpg` để tránh trùng
- Tạo reference đến đường dẫn: `review_images/fileName`
- Upload file bằng `putFile(imageFile)`
- Lấy download URL từ Storage

### Bước 6: Lưu URL vào Firestore
- Nếu có ảnh thì lưu URL vào field `imageUrl`
- Nếu không có ảnh thì để null
- Lưu cùng với các field khác: text, rating, userName, userId, createdAt

### Bước 7: Hiển thị ảnh
- Đọc URL từ Firestore
- Dùng `Image.network(imageUrl)` để hiển thị ảnh
- Ảnh được load từ CDN của Firebase, nhanh và tối ưu

## Giải thích ngắn gọn

### Tại sao không lưu ảnh trực tiếp vào Firestore?
- Firestore giới hạn 1MB/document, ảnh thường lớn hơn
- Chi phí đọc/ghi Firestore cao hơn Storage rất nhiều
- Performance kém khi document quá lớn
- Storage có CDN toàn cầu, load ảnh nhanh hơn

### Luồng dữ liệu
```
User chọn ảnh → Lưu File local → Submit form → 
Upload File lên Storage → Nhận URL → 
Lưu URL vào Firestore → Hiển thị ảnh từ URL
```

### Cấu trúc lưu trữ

Firebase Storage:
```
review_images/
  userId1_1234567890.jpg
  userId2_1234567891.jpg
```

Firestore:
```
restaurants/{restaurantId}/reviews/{reviewId}
  userId: "abc123"
  userName: "user@email.com"
  text: "Ngon lắm"
  rating: 5
  imageUrl: "https://firebasestorage.../review_images/..."
  createdAt: Timestamp
```

## Ưu điểm

- Tiết kiệm chi phí: Storage rẻ hơn Firestore nhiều lần
- Hiệu suất tốt: Document nhỏ gọn, query nhanh
- Dễ quản lý: Có thể xóa ảnh riêng không ảnh hưởng document
- CDN tự động: Firebase Storage có CDN toàn cầu
- Bảo mật: Kiểm soát quyền truy cập qua Storage Rules

## Lưu ý

- Tên file phải unique để tránh ghi đè
- Nên compress ảnh trước khi upload để tiết kiệm bandwidth
- Hiển thị loading state khi đang upload
- Xử lý lỗi khi upload thất bại
- Nếu update review, nên xóa ảnh cũ trên Storage
