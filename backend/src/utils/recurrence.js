import { MAX_OCCURRENCES } from '~/constants/reminder.js';

const DAY_MS = 24 * 60 * 60 * 1000;
const DAYS_PER_WEEK = 7;
const MONTHS_PER_YEAR = 12;
const formatters = new Map();

// Tạo Intl.DateTimeFormat tốn kém nên giữ lại theo từng múi giờ
function getFormatter(timezone) {
  if (!formatters.has(timezone)) {
    const options = { timeZone: timezone, hourCycle: 'h23', year: 'numeric', month: 'numeric', day: 'numeric', hour: 'numeric', minute: 'numeric', second: 'numeric' };
    formatters.set(timezone, new Intl.DateTimeFormat('en-US', options));
  }
  return formatters.get(timezone);
}

// Instant UTC -> các thành phần giờ treo tường tại múi giờ đó
function localParts(date, timezone) {
  const parts = {};
  for (const { type, value } of getFormatter(timezone).formatToParts(date)) parts[type] = Number(value);
  const { year, month, day, hour, minute, second } = parts;
  return { year, month, day, hour, minute, second };
}

// Coi giờ treo tường như giờ UTC để so sánh / cộng trừ (chưa phải instant thật)
function wallMs({ year, month, day, hour = 0, minute = 0, second = 0 }) {
  return Date.UTC(year, month - 1, day, hour, minute, second);
}

// Độ lệch (ms) của múi giờ so với UTC tại một instant; làm tròn xuống giây vì giờ treo tường không có ms
function offsetMs(date, timezone) {
  const seconds = Math.floor(date.getTime() / 1000) * 1000;
  return wallMs(localParts(date, timezone)) - seconds;
}

// Giờ treo tường -> instant UTC.
// Thử độ lệch trước và sau (±1 ngày) để đúng cả khi quanh đó có đổi giờ DST.
// Giờ mơ hồ (lùi giờ) lấy lần đầu; giờ không tồn tại (nhảy giờ, vd 02:30) không có
// candidate nào khớp nên lấy mốc muộn hơn = dời lên giờ hợp lệ kế tiếp (03:30).
function localToUtc(parts, timezone) {
  const wall = wallMs(parts);
  const offsets = [wall - DAY_MS, wall + DAY_MS].map(near => offsetMs(new Date(near), timezone));
  const candidates = offsets.map(offset => wall - offset);
  const valid = candidates.filter(ms => wallMs(localParts(new Date(ms), timezone)) === wall);
  return new Date(valid.length ? Math.min(...valid) : Math.max(...candidates));
}

// Ngày lịch của chu kỳ thứ k với daily/weekly: cộng ngày lịch (không cộng 24h) để giữ giờ địa phương
function stepDate(base, repeat, k) {
  const step = repeat === 'weekly' ? DAYS_PER_WEEK : 1;
  const date = new Date(Date.UTC(base.year, base.month - 1, base.day + k * step));
  return { year: date.getUTCFullYear(), month: date.getUTCMonth() + 1, day: date.getUTCDate() };
}

// Ngày lịch của chu kỳ thứ k với monthly: luôn neo ngày gốc, tháng thiếu ngày thì lấy ngày cuối tháng
function monthDate(base, k) {
  const index = base.month - 1 + k;
  const year = base.year + Math.floor(index / MONTHS_PER_YEAR);
  const month = (index % MONTHS_PER_YEAR) + 1;
  const lastDay = new Date(Date.UTC(year, month, 0)).getUTCDate();
  return { year, month, day: Math.min(base.day, lastDay) };
}

function cycleDate(base, repeat, k) {
  return repeat === 'monthly' ? monthDate(base, k) : stepDate(base, repeat, k);
}

function buildBase(remindAt, timezone) {
  return { ...localParts(remindAt, timezone), timezone, remindAt };
}

// Lần kêu thứ k (k = 0 là chính remindAt, trả nguyên để không lệch khi giờ mơ hồ)
function occurrenceAt(base, repeat, k) {
  if (k === 0) return new Date(base.remindAt);
  return localToUtc({ ...base, ...cycleDate(base, repeat, k) }, base.timezone);
}

// Ước lượng số chu kỳ từ remindAt tới instant bằng phép chia, để khỏi lặp từng ngày khi máy tắt lâu
function estimateCycles(base, repeat, instant) {
  const local = localParts(instant, base.timezone);
  if (repeat === 'monthly') return (local.year - base.year) * MONTHS_PER_YEAR + local.month - base.month;
  const days = Math.floor((wallMs(local) - wallMs({ ...base, hour: 0, minute: 0, second: 0 })) / DAY_MS);
  return repeat === 'weekly' ? Math.floor(days / DAYS_PER_WEEK) : days;
}

// Chỉ số chu kỳ đầu tiên có lần kêu > instant.
// Ước lượng lùi 1 chu kỳ cho chắc chắn không vượt quá, rồi chỉnh tiến vài bước.
function firstIndexAfter(base, repeat, instant) {
  let k = Math.max(0, estimateCycles(base, repeat, instant) - 1);
  while (occurrenceAt(base, repeat, k) <= instant) k += 1;
  return k;
}

function nextOccurrence({ remindAt, repeat, after, timezone }) {
  if (remindAt > after) return new Date(remindAt);
  if (repeat === 'none') return null;
  const base = buildBase(remindAt, timezone);
  return occurrenceAt(base, repeat, firstIndexAfter(base, repeat, after));
}

function singleBetween(remindAt, from, to) {
  return remindAt >= from && remindAt < to ? [new Date(remindAt)] : [];
}

function occurrencesBetween({ remindAt, repeat, from, to, timezone }) {
  if (repeat === 'none') return singleBetween(remindAt, from, to);
  const base = buildBase(remindAt, timezone);
  // Khoảng [from, to) nên lần kêu đúng bằng from vẫn được tính: tìm lần > from - 1ms
  let k = firstIndexAfter(base, repeat, new Date(from.getTime() - 1));
  const result = [];
  for (let at = occurrenceAt(base, repeat, k); at < to && result.length < MAX_OCCURRENCES; at = occurrenceAt(base, repeat, k)) {
    result.push(at);
    k += 1;
  }
  return result;
}

export { nextOccurrence, occurrencesBetween };
