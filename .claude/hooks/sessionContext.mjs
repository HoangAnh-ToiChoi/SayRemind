// SessionStart: nạp bối cảnh ngắn về nhánh và môi trường để Claude theo đúng quy trình ngay từ đầu.
import { existsSync } from 'node:fs';
import path from 'node:path';
import { git, REPO_ROOT } from './lib/hookIo.mjs';

const branch = git(['branch', '--show-current']) || '(detached)';
const hasDev = git(['rev-parse', '--verify', '--quiet', 'dev']) !== '' || git(['rev-parse', '--verify', '--quiet', 'origin/dev']) !== '';
// backend cần node_modules, mobile cần .dart_tool (sinh ra sau `flutter pub get`); chỉ báo khi thư mục tồn tại
const depChecks = [
  { dir: 'backend', marker: 'backend/node_modules', fix: 'npm install (trong backend/)' },
  { dir: 'mobile', marker: 'mobile/.dart_tool', fix: 'flutter pub get (trong mobile/)' },
];
const missingDeps = depChecks.filter((d) => existsSync(path.join(REPO_ROOT, d.dir)) && !existsSync(path.join(REPO_ROOT, d.marker)));
const dirty = git(['status', '--porcelain']).split('\n').filter(Boolean).length;

const notes = [`Nhánh hiện tại: ${branch}${dirty ? ` (${dirty} file chưa commit)` : ''}.`];
if (['main', 'dev'].includes(branch)) {
  notes.push(`Đang ở "${branch}": trước khi sửa code phải tạo nhánh feat/… fix/… refactor/… docs/… từ dev.`);
}
if (!hasDev) notes.push('Chưa thấy nhánh dev ở local/origin: hỏi người dùng nhánh gốc trước khi tạo nhánh hoặc merge.');
if (missingDeps.length) notes.push(`Chưa cài phụ thuộc: ${missingDeps.map((d) => `${d.dir} → ${d.fix}`).join('; ')} trước khi lint/test.`);
notes.push('Đọc CLAUDE.md mục 0 (phạm vi LÀM / KHÔNG LÀM, lạc hướng thì quay về, lỗi tối đa 3 lần thử) trước mỗi task.');
notes.push('Lệnh harness: /verify, /review-diff, /new-endpoint, /new-screen, /new-migration, /ship-dev.');

process.stdout.write(notes.join('\n'));
