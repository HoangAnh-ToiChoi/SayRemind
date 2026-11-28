// Giờ tóm tắt dạng HH:MM, từ 00:00 đến 23:59
const SUMMARY_TIME_PATTERN = /^([01]\d|2[0-3]):[0-5]\d$/;

// Cột time của Postgres trả HH:MM:SS, API chỉ trả HH:MM
const HHMM_LENGTH = 5;

const SETTINGS_MESSAGES = Object.freeze({
  UPDATED: 'Đã cập nhật cài đặt',
});

// Tên IANA dài nhất chỉ khoảng 32 ký tự; chặn chuỗi rác trước khi đưa vào Intl
const TIMEZONE_MAX = 64;

export { TIMEZONE_MAX, SUMMARY_TIME_PATTERN, HHMM_LENGTH, SETTINGS_MESSAGES };
