import { MAX_OCCURRENCES, REPEAT_TYPES, DAY_MS, DAYS_PER_WEEK, MONTHS_PER_YEAR } from '~/constants/reminder.js';

// Hợp đồng: `timezone` phải là tên IANA hợp lệ, đã được validate ở tầng zod (không bắt lỗi trong util này).
const formatters = new Map();
const FORMAT_OPTIONS = { hourCycle: 'h23', year: 'numeric', month: 'numeric', day: 'numeric', hour: 'numeric', minute: 'numeric', second: 'numeric' };

// Tạo Intl.DateTimeFormat tốn kém nên giữ lại theo từng múi giờ.
// Khóa viết thường: Intl không phân biệt hoa thường, nếu không client đổi hoa thường sẽ làm cache phình vô hạn.
function getFormatter(timezone) {
  const key = timezone.toLowerCase();
  if (!formatters.has(key)) {
    formatters.set(key, new Intl.DateTimeFormat('en-US', { ...FORMAT_OPTIONS, timeZone: timezone }));
  }
  return formatters.get(key);
}

// Chỉ để test canh cache không phình
function formatterCacheSize() {
  return formatters.size;
}

// Instant UTC -> các thành phần giờ treo tường tại múi giờ đó
function localParts(date, timezone) {
  const parts = {};
  const pieces = getFormatter(timezone).formatToParts(date);
  for (const { type, value } of pieces) parts[type] = Number(value);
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
  const nears = [wall - DAY_MS, wall + DAY_MS];
  const offsets = nears.map(near => offsetMs(new Date(near), timezone));
  const candidates = offsets.map(offset => wall - offset);
  const valid = candidates.filter(ms => wallMs(localParts(new Date(ms), timezone)) === wall);
  return new Date(valid.length ? Math.min(...valid) : Math.max(...candidates));
}

// Ngày lịch của chu kỳ thứ k với daily/weekly: cộng ngày lịch (không cộng 24h) để giữ giờ địa phương
function stepDate(base, repeat, k) {
  const step = repeat === 'weekly' ? DAYS_PER_WEEK : 1;
  const day = base.day + k * step;
  const date = new Date(Date.UTC(base.year, base.month - 1, day));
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
  const parts = { ...base, ...cycleDate(base, repeat, k) };
  return localToUtc(parts, base.timezone);
}

// Số tháng lịch từ ngày gốc tới ngày địa phương của instant
function monthsBetween(base, local) {
  const years = local.year - base.year;
  return years * MONTHS_PER_YEAR + local.month - base.month;
}

// Số ngày lịch từ ngày gốc tới ngày địa phương của instant
function daysBetween(base, local) {
  const baseDay = wallMs({ year: base.year, month: base.month, day: base.day });
  const localDay = wallMs({ year: local.year, month: local.month, day: local.day });
  return Math.floor((localDay - baseDay) / DAY_MS);
}

// Ước lượng số chu kỳ từ remindAt tới instant bằng phép chia, để khỏi lặp từng ngày khi máy tắt lâu
function estimateCycles(base, repeat, instant) {
  const local = localParts(instant, base.timezone);
  if (repeat === 'monthly') return monthsBetween(base, local);
  const days = daysBetween(base, local);
  return repeat === 'weekly' ? Math.floor(days / DAYS_PER_WEEK) : days;
}

// Chỉ số chu kỳ đầu tiên có lần kêu > instant.
// Ước lượng lùi 1 chu kỳ cho chắc chắn không vượt quá, rồi chỉnh tiến vài bước.
function firstIndexAfter(base, repeat, instant) {
  let k = Math.max(0, estimateCycles(base, repeat, instant) - 1);
  while (occurrenceAt(base, repeat, k) <= instant) k += 1;
  return k;
}

// Chuẩn hóa đầu vào: nhận Date hoặc chuỗi ISO, Date không hợp lệ thì ném lỗi rõ ràng
function toDate(value, name) {
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) throw new Error(`recurrence: ${name} không phải thời điểm hợp lệ`);
  return date;
}

// Không lặng lẽ coi kiểu lặp lạ là daily
function assertRepeat(repeat) {
  if (!REPEAT_TYPES.includes(repeat)) throw new Error(`recurrence: repeat "${repeat}" không hợp lệ`);
}

function nextOccurrence(input) {
  assertRepeat(input.repeat);
  const remindAt = toDate(input.remindAt, 'remindAt');
  const after = toDate(input.after, 'after');
  if (remindAt > after) return remindAt;
  if (input.repeat === 'none') return null;
  const base = buildBase(remindAt, input.timezone);
  return occurrenceAt(base, input.repeat, firstIndexAfter(base, input.repeat, after));
}

function singleBetween(remindAt, from, to) {
  return remindAt >= from && remindAt < to ? [remindAt] : [];
}

// Gom các lần kêu từ chu kỳ k tới khi hết khoảng hoặc đủ giới hạn
function collectFrom(base, repeat, startIndex, { to, limit }) {
  const result = [];
  let k = startIndex;
  let at = occurrenceAt(base, repeat, k);
  while (at < to && result.length < limit) {
    result.push(at);
    k += 1;
    at = occurrenceAt(base, repeat, k);
  }
  return result;
}

function occurrencesBetween(input) {
  assertRepeat(input.repeat);
  const remindAt = toDate(input.remindAt, 'remindAt');
  const from = toDate(input.from, 'from');
  const to = toDate(input.to, 'to');
  if (input.repeat === 'none') return singleBetween(remindAt, from, to);
  const base = buildBase(remindAt, input.timezone);
  // Khoảng [from, to) nên lần kêu đúng bằng from vẫn được tính: tìm lần > from - 1ms
  const start = firstIndexAfter(base, input.repeat, new Date(from.getTime() - 1));
  return collectFrom(base, input.repeat, start, { to, limit: input.limit ?? MAX_OCCURRENCES });
}

export { localToUtc, offsetMs, nextOccurrence, occurrencesBetween, formatterCacheSize };
