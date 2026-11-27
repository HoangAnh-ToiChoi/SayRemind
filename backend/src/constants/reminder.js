// Số lần kêu tối đa trả về từ một lần gọi occurrencesBetween (chặn vòng lặp quá dài)
const MAX_OCCURRENCES = 100;

// Các kiểu lặp hợp lệ của một lịch nhắc
const REPEAT_TYPES = Object.freeze(['none', 'daily', 'weekly', 'monthly']);

// Hằng số thời gian dùng khi tính chu kỳ lặp
const DAY_MS = 24 * 60 * 60 * 1000;
const DAYS_PER_WEEK = 7;
const MONTHS_PER_YEAR = 12;

export { MAX_OCCURRENCES, REPEAT_TYPES, DAY_MS, DAYS_PER_WEEK, MONTHS_PER_YEAR };
