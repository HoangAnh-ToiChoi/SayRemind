// Múi giờ dùng khi user chưa có dòng user_settings
const DEFAULT_TIMEZONE = 'Asia/Ho_Chi_Minh';

// Giới hạn đầu vào của lịch nhắc (khớp check trong migration)
const TITLE_MAX = 120;
const NOTE_MAX = 500;

// Số lịch tối đa tạo trong một lần (một câu nói nhiều thứ, hai buổi mỗi ngày là hết cỡ)
const MAX_BATCH = 14;

// Supabase tự cắt ở 1000 dòng mà không báo lỗi: nêu rõ giới hạn (kèm order) để biết dòng nào bị bỏ
const MAX_PENDING_REMINDERS = 1000;

// Thông báo trả về khi thao tác thành công
const REMINDER_MESSAGES = Object.freeze({
  CREATED: 'Đã tạo lịch nhắc',
  CREATED_MANY: 'Đã tạo các lịch nhắc',
  UPDATED: 'Đã cập nhật lịch nhắc',
  DELETED: 'Đã xóa lịch nhắc',
  DONE: 'Đã đánh dấu xong',
});

// Khoảng from..to tối đa khi liệt kê lịch
const MAX_RANGE_DAYS = 366;

// Số lần kêu tối đa trả về từ một lần gọi occurrencesBetween (chặn vòng lặp quá dài)
const MAX_OCCURRENCES = 100;

// Các kiểu lặp hợp lệ của một lịch nhắc
const REPEAT_TYPES = Object.freeze(['none', 'daily', 'weekly', 'monthly']);

// Hằng số thời gian dùng khi tính chu kỳ lặp
const DAY_MS = 24 * 60 * 60 * 1000;
const DAYS_PER_WEEK = 7;
const MONTHS_PER_YEAR = 12;

export {
  DEFAULT_TIMEZONE, MAX_PENDING_REMINDERS, REMINDER_MESSAGES, TITLE_MAX, NOTE_MAX, MAX_RANGE_DAYS,
  MAX_OCCURRENCES, MAX_BATCH, REPEAT_TYPES, DAY_MS, DAYS_PER_WEEK, MONTHS_PER_YEAR,
};
