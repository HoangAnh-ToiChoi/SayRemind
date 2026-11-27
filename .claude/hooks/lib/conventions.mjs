// Luật quy ước của CLAUDE.md có thể kiểm tra bằng máy.
// Hàm thuần: nhận đường dẫn tương đối từ gốc repo + nội dung file, trả danh sách vi phạm.
// Luật cần đọc hiểu nghiệp vụ (auth đúng chỗ, lọc user_id, đủ 4 trạng thái UI…) để cho agent review.

// Thứ tự quan trọng: providers/ nằm trong screens/ nên phải xét trước để lấy ngưỡng 150.
const LINE_LIMITS = [
  { test: (p) => /^backend\/src\/controllers\/.+\.js$/.test(p), limit: 100, kind: 'controller' },
  { test: (p) => /^backend\/src\/services\/.+\.js$/.test(p), limit: 200, kind: 'service' },
  { test: (p) => /^backend\/src\/models\/.+\.js$/.test(p), limit: 250, kind: 'model' },
  { test: (p) => /^mobile\/lib\/(?:.+\/)?providers\/.+\.dart$/.test(p), limit: 150, kind: 'provider' },
  { test: (p) => /^mobile\/lib\/services\/.+\.dart$/.test(p), limit: 200, kind: 'service mobile' },
  { test: (p) => /^mobile\/lib\/(?:screens\/.+|(?:.+\/)?widgets\/.+)\.dart$/.test(p), limit: 200, kind: 'screen/widget' },
];

const isBackendSrc = (p) => p.startsWith('backend/src/') && p.endsWith('.js');
const isDartLib = (p) => p.startsWith('mobile/lib/') && p.endsWith('.dart');

const LINE_RULES = [
  {
    id: 'select-star',
    applies: isBackendSrc,
    re: /select\(\s*['"`]\*['"`]|SELECT\s+\*/,
    message: "Không SELECT * / select('*'): chọn cột cụ thể.",
  },
  {
    id: 'commonjs',
    applies: isBackendSrc,
    re: /\brequire\(|module\.exports/,
    message: 'Dự án là ESM: dùng import/export, không require/module.exports.',
  },
  {
    id: 'parent-import',
    applies: isBackendSrc,
    re: /(?:from\s+|import\(\s*)['"]\.\.\//,
    message: "Import nội bộ dùng '~/', không dùng '../'.",
  },
  {
    id: 'async-arrow',
    applies: isBackendSrc,
    re: /\basync\s+(?:\([^)]*\)|[A-Za-z_$][\w$]*)\s*=>/,
    message: 'Hàm bất đồng bộ dùng `async function` (hoặc method `async ten() {}`), không async arrow.',
  },
  {
    id: 'console-log',
    applies: isBackendSrc,
    re: /\bconsole\.log\(/,
    message: 'Không để console.log.',
  },
  {
    id: 'controller-try',
    applies: (p) => /^backend\/src\/controllers\/(?!errorHandle|response).+\.js$/.test(p),
    re: /\btry\s*\{/,
    message: 'Controller không try/catch: Express 5 tự chuyển lỗi sang errorHandle.controller.',
  },
  {
    id: 'controller-raw-json',
    applies: (p) => /^backend\/src\/controllers\/(?!errorHandle|response).+\.js$/.test(p),
    re: /res\.status\([^)]*\)\.json\(|res\.json\(/,
    message: 'Trả response bằng res.success / res.created / res.error, không tự viết JSON.',
  },
  {
    id: 'service-db-client',
    applies: (p) => /^backend\/src\/services\/.+\.js$/.test(p),
    re: /getSupabase\(|from\s+['"]@supabase\/|from\s+['"]pg['"]|configs\/database/,
    message: 'Service không gọi DB client trực tiếp: đưa truy vấn vào models/.',
  },
  {
    id: 'app-error-legacy',
    applies: isBackendSrc,
    re: /AppError\.(?:badRequest|unauthorized|forbidden|notFound|conflict|internal)\(|utils\/AppError|new AppError\(\s*['"`]/,
    message: "Ném lỗi bằng `new AppError(nhom.MA)` với định nghĩa trong constants/errors.js (import { AppError } from '~/constants/errors.js'), không gõ chữ/mã/status tại chỗ.",
  },
  {
    id: 'process-env',
    applies: (p) => /^backend\/src\/(services|middlewares|controllers|models)\/.+\.js$/.test(p),
    re: /process\.env\b/,
    message: 'Không đọc process.env ở đây: thêm hàm trong configs/<dịchVụ>.config.js rồi gọi.',
  },
  {
    id: 'dart-print',
    applies: isDartLib,
    re: /(?<![\w.])print\(/,
    message: 'Không để print.',
  },
  {
    id: 'dart-color',
    applies: (p) => isDartLib(p) && !p.startsWith('mobile/lib/theme/'),
    re: /\bColor\(0x|\bColors\./,
    message: 'Màu chỉ khai báo trong theme/.',
  },
  {
    id: 'dart-dio',
    applies: (p) => isDartLib(p) && !p.startsWith('mobile/lib/services/'),
    re: /package:dio/,
    message: 'Gọi API qua services/.',
  },
  {
    id: 'dart-hardcoded-route',
    applies: isDartLib,
    re: /context\.(?:go|push)\(\s*['"]\//,
    message: 'Đường dẫn lấy từ Routes.',
  },
];

function lineRuleFindings(relPath, lines) {
  const findings = [];
  for (const rule of LINE_RULES) {
    if (!rule.applies(relPath)) continue;
    lines.forEach((text, i) => {
      if (/^\s*(\*|\/\/|\/\*)/.test(text)) return;
      const code = text.replace(/\s\/\/.*$/, '');
      if (rule.re.test(code)) findings.push({ rule: rule.id, line: i + 1, text: text.trim(), message: rule.message });
    });
  }
  return findings;
}

function fileRuleFindings(relPath, content, lines) {
  const findings = [];

  const limit = LINE_LIMITS.find((l) => l.test(relPath));
  if (limit && lines.length > limit.limit) {
    findings.push({
      rule: 'line-limit',
      line: lines.length,
      text: `${limit.kind}:${limit.limit}`,
      message: `File ${limit.kind} có ${lines.length} dòng, vượt ngưỡng ${limit.limit}: tách trước khi thêm code.`,
    });
  }

  // Bản dùng chung phải export thẳng `export default new X();`
  if (/^backend\/src\/(models|services|controllers)\/.+\.js$/.test(relPath)) {
    const assigned = content.match(/const\s+(\w+)\s*=\s*new\s+\w+\([^)]*\);?[\s\S]*export\s+default\s+(\w+)\s*;/);
    if (assigned && assigned[1] === assigned[2]) {
      findings.push({
        rule: 'export-instance',
        line: lines.findIndex((t) => /export\s+default/.test(t)) + 1,
        text: assigned[0].split('\n').pop().trim(),
        message: 'Cuối file chỉ `export default new TenClass();`, không gán ra biến rồi mới export.',
      });
    }
    if (/constructor\s*\([^)]+\)/.test(content)) {
      findings.push({
        rule: 'constructor-deps',
        line: lines.findIndex((t) => /constructor\s*\(/.test(t)) + 1,
        text: 'constructor(...)',
        message: 'Constructor không nhận phụ thuộc: import model/service ở đầu file rồi gọi thẳng.',
      });
    }
  }

  return findings;
}

/** Trả mọi vi phạm của một file. relPath tính từ gốc repo, dùng dấu '/'. */
export function checkFile(relPath, content) {
  const lines = content.split('\n');
  if (lines.at(-1) === '') lines.pop();
  return [...lineRuleFindings(relPath, lines), ...fileRuleFindings(relPath, content, lines)];
}

/**
 * Chỉ giữ vi phạm mới so với bản cũ của file (cùng luật + cùng nội dung dòng).
 * Vì sao: file legacy đã có sẵn vi phạm, chỉ chặn cái do lần sửa này thêm vào.
 */
export function newFindings(before, after) {
  const remaining = new Map();
  for (const f of before) {
    const key = `${f.rule}|${f.text}`;
    remaining.set(key, (remaining.get(key) || 0) + 1);
  }
  return after.filter((f) => {
    const key = `${f.rule}|${f.text}`;
    const count = remaining.get(key) || 0;
    if (count > 0) {
      remaining.set(key, count - 1);
      return false;
    }
    return true;
  });
}

export function formatFindings(relPath, findings) {
  return findings.map((f) => `- ${relPath}:${f.line} [${f.rule}] ${f.message}`).join('\n');
}

// Helper Dart mới mobile/lib/<đường dẫn>/helpers/x.dart phải có mobile/test/<đường dẫn>/helpers/x_test.dart; trả đường dẫn test hoặc null nếu không phải helper.
export function dartHelperTestPath(relPath) {
  const m = relPath.match(/^mobile\/lib\/(.+\/helpers\/[^/]+?)\.dart$/);
  return m ? `mobile/test/${m[1]}_test.dart` : null;
}
