// Số lượt gọi /ai/* mỗi user mỗi ngày (ngày tính theo múi giờ user gửi lên)
const AI_DAILY_LIMIT = 50;

// Quá thời gian này thì hủy request Gemini để app chuyển sang form tay
const AI_TIMEOUT_MS = 10 * 1000;

// Lịch gửi kèm câu lệnh: sắp tới trong chừng này ngày, cộng lịch không lặp mới lỡ (để còn "dời" được)
const UPCOMING_DAYS = 30;
const MISSED_DAYS = 7;

// Chặn prompt phình to theo số lịch của user
const MAX_CONTEXT_REMINDERS = 100;

const COMMAND_TEXT_MAX = 500;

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
  TOOL_ACTIONS, AI_REPLIES,
};
