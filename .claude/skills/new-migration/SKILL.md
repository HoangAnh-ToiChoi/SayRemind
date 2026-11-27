---
name: new-migration
description: Tạo migration SQL mới cho Supabase Postgres của SayRemind — đánh số tiếp theo, tên camelCase, chạy lại nhiều lần không lỗi, kèm index cho cột lọc. Dùng khi cần thêm bảng/cột/index/hàm SQL hoặc người dùng gõ /new-migration <mô tả>.
argument-hint: "<tênMigration> — mô tả"
---

# Migration mới — SayRemind

Theo quy ước `backend/scripts/migrations/`.

## 1. Đặt tên
```bash
ls backend/scripts/migrations/
```
Số = lớn nhất hiện có + 1, 3 chữ số (chưa có file nào thì bắt đầu từ `001`; không điền lại số bị bỏ trống). Tên `00N_tenMigration.sql` camelCase.

**Không sửa migration đã commit** (hook `guardFiles` sẽ hỏi lại): thay đổi tiếp theo luôn là file mới.

## 2. Viết idempotent
- `CREATE TABLE IF NOT EXISTS`, `ALTER TABLE … ADD COLUMN IF NOT EXISTS`, `CREATE INDEX IF NOT EXISTS`, `CREATE OR REPLACE FUNCTION`.
- Ràng buộc/kiểu enum: bọc `DO $$ BEGIN … EXCEPTION WHEN duplicate_object THEN NULL; END $$;`.
- Kiểu: `uuid` khóa (theo bảng hiện có), `timestamptz` cho thời gian, `text`, `numeric` cho tiền, `boolean`.
- Khóa ngoại có `ON DELETE` rõ ràng; cột `user_id` của dữ liệu người dùng có index. Bảng mới: `ENABLE ROW LEVEL SECURITY`, không tạo policy (backend dùng service role).
- Cột mới dùng để lọc/sắp xếp → index (cân nhắc index ghép: cột bằng trước, khoảng sau).
- Đổi/xóa cột đang dùng → expand–contract: thêm mới → code đọc cả hai → chuyển dữ liệu → bỏ cũ ở migration sau.

## 3. Đồng bộ
- Cập nhật tài liệu schema trong `docs/` (nếu có) cho bảng liên quan; ghi vào `docs/setupGuide.md` mục Supabase nếu người dùng phải chạy migration thủ công.
- Model chọn cột mới cụ thể (không SELECT *).

## 4. Kiểm tra
Không có DB thật trong phiên → đọc lại toàn file, tự hỏi "chạy lần hai có lỗi không?". Báo người dùng cách chạy migration (xem `docs/setupGuide.md` mục Supabase) — Claude không chạy lên DB thật khi chưa được yêu cầu.
