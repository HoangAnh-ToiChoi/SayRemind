---
name: new-endpoint
description: Thêm endpoint/nhóm API backend SayRemind đúng luồng route → controller → service → model + validation zod + contract test, theo mẫu route/controller/service/model hiện có trong backend/src. Dùng khi người dùng muốn thêm API, route, hoặc gõ /new-endpoint <mô tả>.
argument-hint: "<nhóm> <method> <đường dẫn> — mô tả"
---

# Endpoint mới — SayRemind

Đọc `CLAUDE.md` mục 0 (có thuộc v1 không?) và mục 4 (Backend). Mẫu tham chiếu: endpoint cùng loại gần nhất trong `backend/src/{routes,controllers,services,models}`, `validations/`, `tests/contracts/`.

## 0. Làm rõ (hỏi nếu `$ARGUMENTS` chưa nói)
- Ai được gọi: công khai (chỉ đăng nhập/refresh) hay `auth` (Bearer token)? Không có admin trong v1.
- Dữ liệu thuộc về người dùng? (→ lọc `user_id`, không thấy → 404)
- Bảng/cột dùng tới; cần cột/index mới? (→ `/new-migration` trước)
- Có tài liệu API trong `docs/` cần cập nhật không? (code là đúng, nhưng tài liệu nên theo)

## 1. Thứ tự viết (test trước theo TDD)

1. **validation** `validations/<nhóm>.validation.js`: schema zod cho body/query/params; id → `z.string().uuid('…')`; query số → `z.coerce.number()` có min/max. Xuất `export { aSchema, bSchema }`. Endpoint nhận chữ từ người dùng gửi cho Gemini: giới hạn độ dài, và kết quả tool của Gemini cũng phải qua zod.
2. **test** `tests/contracts/<nhóm>.contract.test.js`: đúng / đầu vào sai / không tìm thấy (xem agent `be-test-writer`; Gemini luôn giả lập). Chạy → đỏ.
3. **model** `models/<nhóm>.model.js`: class, mỗi hàm `getSupabase()` riêng, chọn cột cụ thể, `if (error) throw error;`, hàm của người dùng nhận `userId` (`findByIdAndUser(id, userId)`). Cuối file `export default new XModel();`.
4. **lỗi + hằng số**: thêm nhóm/mã vào `constants/errors.js` (`{ statusCode, code, message }`; thông báo có phần thay đổi → hàm). Số ma thuật, MIME, regex, danh sách giá trị → `constants/<nhóm>.js`. Cần biến môi trường → hàm trong `configs/<dịchVụ>.config.js`.
5. **service** `services/<nhóm>.service.js`: nghiệp vụ, `throw new AppError(nhom.MA)` (`import { AppError, nhom } from '~/constants/errors.js'`); gọi model đã import; đọc song song `Promise.all`; hàm phụ là method private `#tên`; không `try/catch` chỉ để đổi lỗi; mỗi dòng ≤ 3 thao tác. `export default new XService();`.
6. **controller** `controllers/<nhóm>.controller.js`: `async ten(req, res) { const data = await xService.y(req.user.id, …); return res.success(data); }` — không try/catch, không nghiệp vụ.
7. **route** `routes/<nhóm>.routes.js` (tự nạp thành `/<nhóm>`): `router.get('/', auth, validate(schema, 'query'), controller.list)`. Endpoint AI thêm `rateLimiter` (50 lượt/user/ngày).

## 2. Ràng buộc
- `async function` / method `async ten() {}`; không async arrow. Import `~/…` có đuôi `.js`.
- Ngưỡng: controller 100 · service 200 · model 250 dòng — sắp vượt thì tách nhóm.
- Lọc phức tạp → mẫu 2 bước (CLAUDE.md "Query").

## 3. Kết thúc
Chạy `/verify` (backend: `npm run lint` + `npm run test:contract`). Báo lại: file đã tạo, route + quyền, mã lỗi mới, test đã thêm.
