// Số lượt gọi /ai/* mỗi user mỗi ngày (ngày tính theo giờ Việt Nam ở server, xem ai.service)
const AI_DAILY_LIMIT = 50;

// Quá thời gian này thì hủy request Gemini để app chuyển sang form tay
const AI_TIMEOUT_MS = 10 * 1000;

// Lịch gửi kèm câu lệnh: sắp tới trong chừng này ngày, cộng lịch không lặp mới lỡ (để còn "dời" được)
// 31 để lịch monthly vừa kêu (lần sau có thể cách 31 ngày) không biến mất khỏi ngữ cảnh
const UPCOMING_DAYS = 31;
const MISSED_DAYS = 7;

// Chặn prompt phình to theo số lịch của user
const MAX_CONTEXT_REMINDERS = 100;

const COMMAND_TEXT_MAX = 500;

// Câu trả lời để đọc to: dài hơn thì cắt
const ANSWER_MAX_CHARS = 1000;

// Chặn model sinh vô hạn. Để rộng vì model có "suy nghĩ" tính cả token đó vào giới hạn này
const MAX_OUTPUT_TOKENS = 2048;

// Tên tool Gemini được gọi → action trả cho app
const TOOL_ACTIONS = Object.freeze({
  create_reminder: 'create',
  update_reminder: 'update',
  delete_reminder: 'delete',
  answer: 'answer',
});

const AI_REPLIES = Object.freeze({
  // Câu duy nhất khi không hiểu hoặc ngoài phạm vi
  DEFAULT: 'Mình chưa nghe rõ lịch của bạn, bạn có thể nói lại với mình không?',
});

// Model chỉ chọn loại; chữ người dùng đọc được luôn do server ghép
const ANSWER_KINDS = Object.freeze({ SCHEDULE: 've_lich', CLARIFY: 'hoi_lai', OUT_OF_SCOPE: 'ngoai_pham_vi' });

// App không nhớ câu trước nên câu hỏi lại phải đề nghị nói cả câu
const CLARIFY_REPLIES = Object.freeze({
  thieu_gio: 'Bạn muốn được nhắc lúc mấy giờ? Nói lại cả câu giúp nhé.',
  sang_hay_chieu: 'Bạn muốn nhắc buổi sáng hay chiều tối? Nói lại cả câu kèm buổi nhé.',
  chon_lich: 'Bạn đang nói tới lịch nào vậy? Nói lại kèm tên lịch nhé.',
  nhieu_viec: 'Mỗi lần một việc thôi, bạn nói từng việc nhé.',
  lap_chua_ho_tro: 'Mình lặp được hằng ngày, theo thứ trong tuần hoặc hằng tháng thôi nhé.',
});

// Tên thứ model được chọn, xếp từ thứ Hai. Dùng tên vì cho chọn số thì model lẫn
// "thứ 6" với số 6 và đặt nhầm "thứ bảy" sang Chủ nhật
const WEEKDAY_NAMES = Object.freeze(['thu_hai', 'thu_ba', 'thu_tu', 'thu_nam', 'thu_sau', 'thu_bay', 'chu_nhat']);

const REPEAT_LABELS = Object.freeze({ none: 'một lần', daily: 'hằng ngày', weekly: 'hằng tuần', monthly: 'hằng tháng' });

// Câu trả lời để đọc to: giới hạn số lịch và số ngày
const ANSWER_LIST_MAX = 10;
const ANSWER_MAX_DAYS = 7;

export {
  AI_DAILY_LIMIT, AI_TIMEOUT_MS, UPCOMING_DAYS, MISSED_DAYS, MAX_CONTEXT_REMINDERS, COMMAND_TEXT_MAX,
  ANSWER_MAX_CHARS, MAX_OUTPUT_TOKENS, TOOL_ACTIONS, AI_REPLIES,
  ANSWER_KINDS, CLARIFY_REPLIES, REPEAT_LABELS, WEEKDAY_NAMES, ANSWER_LIST_MAX, ANSWER_MAX_DAYS,
};
