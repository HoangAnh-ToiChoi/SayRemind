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

// Câu trả lời / tóm tắt để đọc to: dài hơn thì cắt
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
  REMINDER_NOT_FOUND: 'Không tìm thấy lịch phù hợp.',
  NOTHING_TODAY: 'Hôm nay bạn không có lịch nào.',
  NOTHING_THAT_DAY: 'Ngày này bạn không có lịch nào.',
});

export {
  AI_DAILY_LIMIT, AI_TIMEOUT_MS, UPCOMING_DAYS, MISSED_DAYS, MAX_CONTEXT_REMINDERS, COMMAND_TEXT_MAX,
  ANSWER_MAX_CHARS, MAX_OUTPUT_TOKENS, TOOL_ACTIONS, AI_REPLIES,
};
