// Chạy tay: npm run test:aiPrompts. Gửi câu mẫu trong aiPromptCases.json tới Gemini THẬT, không đụng database.
import 'dotenv/config';
import { readFile } from 'node:fs/promises';
import { setTimeout as sleep } from 'node:timers/promises';
import { getGeminiApiKey, getGeminiModel } from '~/configs/gemini.config.js';
import aiService from '~/services/ai.service.js';
import aiContextService from '~/services/aiContext.service.js';

// Giãn các lượt gọi để khóa miễn phí không bị chặn vì quá số request mỗi phút
const DELAY_MS = 7000;

if (!getGeminiApiKey()) {
  console.error('Thiếu GEMINI_API_KEY. Lấy khóa ở https://aistudio.google.com/apikey, đặt vào backend/.env rồi chạy lại');
  console.error('(xem docs/setupGuide.md, mục Gemini).');
  process.exit(1);
}

const file = new URL('./aiPromptCases.json', import.meta.url);
const { now, timezone, reminders, cases } = JSON.parse(await readFile(file, 'utf8'));
const at = new Date(now);
const context = aiContextService.selectUpcoming(reminders, timezone, at);

const sameValue = (key, actual, expected) => {
  if (key !== 'remind_at') return actual === expected;
  return Date.parse(actual) === Date.parse(expected);
};

// Thẻ nhiều lịch: so tập giờ nhắc, không kể thứ tự
const instants = (list) => list.map((value) => Date.parse(value)).sort().join();

const itemMismatches = (actual, expected) => {
  const got = actual.map((item) => item.remind_at);
  if (instants(got) === instants(expected)) return [];
  return [`giờ nhắc = ${got.join(', ')}, cần ${expected.join(', ')}`];
};

// Trả danh sách chỗ lệch; rỗng nghĩa là đúng
const mismatches = (result, { action, not_text: notText, items, ...fields }) => {
  if (result.action !== action) return [`action = ${result.action}, cần ${action}`];
  if (items) return itemMismatches(result.payload.items, items);
  if (notText && result.payload.text === notText) return ['trả câu mặc định trong khi đây là câu về lịch'];
  const wrong = Object.entries(fields).filter(([key, value]) => !sameValue(key, result.payload[key], value));
  return wrong.map(([key, value]) => `${key} = ${result.payload[key]}, cần ${value}`);
};

async function runCase({ text, expect }) {
  try {
    const result = await aiService.interpret({ text, timezone, reminders: context, at });
    return mismatches(result, expect);
  } catch (error) {
    // Bắt để một câu lỗi không dừng cả lượt chạy, và in nguyên nhân gốc cho người chạy
    return [`${error.code ?? error.name}: ${error.cause?.message ?? error.message}`];
  }
}

console.log(`Model: ${getGeminiModel()} · ${cases.length} câu · giờ giả lập ${now} (${timezone})\n`);
let passed = 0;
for (const [index, testCase] of cases.entries()) {
  if (index > 0) await sleep(DELAY_MS);
  const problems = await runCase(testCase);
  if (problems.length === 0) passed += 1;
  console.log(`${problems.length ? 'SAI ' : 'ĐÚNG'} ${index + 1}. ${testCase.text}`);
  problems.forEach((problem) => console.log(`       ${problem}`));
}
console.log(`\nĐúng ${passed}/${cases.length}`);
process.exitCode = passed === cases.length ? 0 : 1;
