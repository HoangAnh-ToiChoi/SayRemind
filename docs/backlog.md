# Backlog

Ý tưởng nằm ngoài phạm vi v1 (CLAUDE.md mục 0.2). Mỗi ý một dòng: ngày, ý tưởng, lý do chưa làm.

- 2026-11-28 · Chặn access token của session đã logout (middleware auth kiểm session còn tồn tại) · v1 chấp nhận rủi ro token sống tối đa 15 phút sau logout.
- 2026-11-28 · Phát hiện dùng lại refresh token bị trộm (family_id hoặc bảng token đã dùng) để thu hồi cả chuỗi phiên · v1 chỉ xoay vòng, dùng lại thì 401.
