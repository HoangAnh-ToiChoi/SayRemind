import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

import { checkFile, dartHelperTestPath, newFindings } from '../lib/conventions.mjs';
import { checkGitCommand } from '../lib/gitPolicy.mjs';
import { fileDecision } from '../lib/filePolicy.mjs';

const rules = (path, content) => checkFile(path, content).map((f) => f.rule);

test('BE: bắt select(*), require, ../, async arrow, console.log', () => {
  const src = [
    "import x from '../utils/a.js';",
    "const a = require('fs');",
    "const run = async (id) => id;",
    "console.log('x');",
    "db.from('t').select('*');",
  ].join('\n');
  const found = rules('backend/src/models/x.model.js', src);
  for (const r of ['parent-import', 'commonjs', 'async-arrow', 'console-log', 'select-star']) assert.ok(found.includes(r), r);
});

test('BE: controller không try và không res.json; service không gọi getSupabase', () => {
  assert.deepEqual(rules('backend/src/controllers/a.controller.js', 'try {\n} catch {}\nres.status(200).json({});'), [
    'controller-try',
    'controller-raw-json',
  ]);
  assert.deepEqual(rules('backend/src/services/a.service.js', 'const { data } = await getSupabase().from("x");'), ['service-db-client']);
  assert.deepEqual(rules('backend/src/controllers/response.controller.js', 'res.status(200).json({});'), []);
});

test('BE: export bản dùng chung qua biến và constructor nhận phụ thuộc bị bắt', () => {
  const src = 'class A {\n  constructor(model) {}\n}\nconst a = new A();\nexport default a;';
  assert.deepEqual(rules('backend/src/services/a.service.js', src), ['export-instance', 'constructor-deps']);
  assert.deepEqual(rules('backend/src/services/a.service.js', 'class A {}\nexport default new A();'), []);
});

test('Ngưỡng dòng theo loại file', () => {
  const lines = (n) => Array.from({ length: n }, () => 'x;').join('\n');
  assert.deepEqual(rules('backend/src/controllers/a.controller.js', lines(101)), ['line-limit']);
  assert.deepEqual(rules('backend/src/controllers/a.controller.js', lines(100)), []);
});

test('newFindings chỉ giữ vi phạm do lần sửa thêm vào', () => {
  const before = checkFile('backend/src/models/a.model.js', "x.select('*');");
  const after = checkFile('backend/src/models/a.model.js', "x.select('*');\ny.select('*', { count: 1 });");
  assert.equal(newFindings(before, after).length, 1);
  assert.equal(newFindings(after, after).length, 0);
});

test('git: chặn commit trên main/dev, --no-verify, push main, force-push dev, add .env', () => {
  assert.match(checkGitCommand('git commit -m "x"', 'dev'), /dev/);
  assert.match(checkGitCommand('git commit -m "x"', 'main'), /main/);
  assert.match(checkGitCommand('git checkout dev && git commit -m x', 'feat/a'), /dev/);
  assert.match(checkGitCommand('git commit --no-verify -m x', 'feat/a'), /no-verify/);
  assert.match(checkGitCommand('git push origin main', 'feat/a'), /main/);
  assert.match(checkGitCommand('git push -f origin dev', 'feat/a'), /force/);
  assert.match(checkGitCommand('git add backend/.env', 'feat/a'), /\.env/);
  assert.match(checkGitCommand('git merge feat/a', 'dev'), /--no-ff/);
});

test('git: cho phép quy trình chuẩn', () => {
  assert.equal(checkGitCommand('git commit -m "feat: x"', 'feat/a'), null);
  assert.equal(checkGitCommand('git push -u origin feat/a', 'feat/a'), null);
  assert.equal(checkGitCommand('git checkout dev && git merge --no-ff feat/a && git push origin dev', 'feat/a'), null);
  assert.equal(checkGitCommand('git add backend/.env.example', 'feat/a'), null);
});

test('git: chặn cả cú pháp PowerShell và lệnh nhiều dòng', () => {
  assert.match(checkGitCommand('git status; if ($?) { git push origin main }', 'feat/a'), /main/);
  assert.match(checkGitCommand('if ($?) { git checkout dev; git commit -m x }', 'feat/a'), /dev/);
  assert.match(checkGitCommand('& git push -f origin dev', 'feat/a'), /force/);
  assert.match(checkGitCommand('git.exe commit --no-verify -m x', 'feat/a'), /no-verify/);
  assert.match(checkGitCommand('& "C:\\Program Files\\Git\\cmd\\git.exe" push origin main', 'feat/a'), /main/);
  assert.match(checkGitCommand('git status\r\ngit push origin main', 'feat/a'), /main/);
  assert.match(checkGitCommand('git push `\n  origin main', 'feat/a'), /main/);
  assert.match(checkGitCommand("git commit -m @'\nmo ta\n'@ --no-verify", 'feat/a'), /no-verify/);
});

test('git: chữ trong thông điệp commit nhiều dòng không bị coi là lệnh', () => {
  assert.equal(checkGitCommand("git commit -m @'\ntieu de\ngit push origin main\n'@", 'feat/a'), null);
  assert.equal(checkGitCommand('git commit -m "tieu de\ngit push origin main"', 'feat/a'), null);
  assert.equal(checkGitCommand("git commit -F - <<'EOF'\ntieu de\ngit push origin main\nEOF", 'feat/a'), null);
});

test('hook chặn lệnh chạy cho cả Bash và PowerShell', () => {
  const settings = JSON.parse(readFileSync(new URL('../../settings.json', import.meta.url), 'utf8'));
  const guard = settings.hooks.PreToolUse.find((h) => h.hooks.some((x) => x.command.includes('guardBash.mjs')));
  for (const tool of ['Bash', 'PowerShell']) assert.match(tool, new RegExp(`^(${guard.matcher})$`));
});

test('file: chặn .env, khóa ký và google-services; hỏi khi sửa lint, analysis_options, migration đã commit', () => {
  assert.equal(fileDecision('backend/.env', { existsAtHead: false }).action, 'deny');
  assert.equal(fileDecision('backend/.env.example', { existsAtHead: true }), null);
  for (const p of ['mobile/android/key.properties', 'mobile/android/app/upload.jks', 'mobile/android/release.keystore', 'mobile/android/app/google-services.json']) {
    assert.equal(fileDecision(p, { existsAtHead: false }).action, 'deny', p);
  }
  assert.equal(fileDecision('mobile/android/app/build.gradle', { existsAtHead: true }), null);
  assert.equal(fileDecision('vendor/ecc/README.md', { existsAtHead: true }), null);
  assert.equal(fileDecision('backend/.eslintrc.cjs', { existsAtHead: true }).action, 'ask');
  assert.equal(fileDecision('mobile/analysis_options.yaml', { existsAtHead: true }).action, 'ask');
  assert.equal(fileDecision('backend/scripts/migrations/006_userSessions.sql', { existsAtHead: true }).action, 'ask');
  assert.equal(fileDecision('backend/scripts/migrations/009_new.sql', { existsAtHead: false }), null);
  assert.equal(fileDecision('backend/src/app.js', { existsAtHead: true }), null);
});

test('BE: AppError kiểu cũ và process.env trong service bị bắt', () => {
  assert.deepEqual(rules('backend/src/services/a.service.js', "throw AppError.notFound('x', 'X');"), ['app-error-legacy']);
  assert.deepEqual(rules('backend/src/services/a.service.js', "throw new AppError('Sai', 400);"), ['app-error-legacy']);
  assert.deepEqual(rules('backend/src/services/a.service.js', 'throw new AppError(saved.ALREADY_SAVED);'), []);
  assert.deepEqual(rules('backend/src/services/a.service.js', 'const k = process.env.GEMINI_API_KEY;'), ['process-env']);
  assert.deepEqual(rules('backend/src/configs/gemini.config.js', 'const k = process.env.GEMINI_API_KEY;'), []);
});

test('Dart: print( bị bắt, debugPrint và comment thì không', () => {
  assert.deepEqual(rules('mobile/lib/screens/a/a_screen.dart', "print('x');"), ['dart-print']);
  assert.deepEqual(rules('mobile/lib/screens/a/a_screen.dart', "debugPrint('x');"), []);
  assert.deepEqual(rules('mobile/lib/screens/a/a_screen.dart', "// print('x');"), []);
});

test('Dart: màu cứng ngoài theme/ bị bắt, trong theme/ được phép', () => {
  assert.deepEqual(rules('mobile/lib/screens/a/widgets/b.dart', 'final c = Color(0xFF112233);'), ['dart-color']);
  assert.deepEqual(rules('mobile/lib/screens/a/widgets/b.dart', 'final c = Colors.red;'), ['dart-color']);
  assert.deepEqual(rules('mobile/lib/screens/a/widgets/b.dart', 'final c = AppColors.primary;'), []);
  assert.deepEqual(rules('mobile/lib/theme/app_colors.dart', 'const primary = Color(0xFF112233);'), []);
});

test('Dart: package:dio chỉ trong services/', () => {
  assert.deepEqual(rules('mobile/lib/screens/a/a_screen.dart', "import 'package:dio/dio.dart';"), ['dart-dio']);
  assert.deepEqual(rules('mobile/lib/services/api_client.dart', "import 'package:dio/dio.dart';"), []);
});

test('Dart: điều hướng gõ chuỗi bị bắt, dùng Routes thì không', () => {
  assert.deepEqual(rules('mobile/lib/screens/a/a_screen.dart', "context.go('/reminders');"), ['dart-hardcoded-route']);
  assert.deepEqual(rules('mobile/lib/screens/a/a_screen.dart', 'context.push("/reminders/1");'), ['dart-hardcoded-route']);
  assert.deepEqual(rules('mobile/lib/screens/a/a_screen.dart', 'context.go(Routes.reminders);'), []);
});

test('Dart: ngưỡng dòng theo loại file', () => {
  const lines = (n) => Array.from({ length: n }, () => 'var x = 1;').join('\n');
  assert.deepEqual(rules('mobile/lib/screens/a/a_screen.dart', lines(201)), ['line-limit']);
  assert.deepEqual(rules('mobile/lib/screens/a/a_screen.dart', lines(200)), []);
  assert.deepEqual(rules('mobile/lib/screens/a/widgets/b.dart', lines(201)), ['line-limit']);
  assert.deepEqual(rules('mobile/lib/core/x/widgets/b.dart', lines(201)), ['line-limit']);
  assert.deepEqual(rules('mobile/lib/screens/a/providers/p.dart', lines(151)), ['line-limit']);
  assert.deepEqual(rules('mobile/lib/screens/a/providers/p.dart', lines(150)), []);
  assert.deepEqual(rules('mobile/lib/services/a_service.dart', lines(201)), ['line-limit']);
  assert.deepEqual(rules('mobile/lib/services/a_service.dart', lines(200)), []);
});

test('Dart: luật backend không áp lên mobile, luật Dart không áp lên backend', () => {
  assert.deepEqual(rules('backend/src/services/a.service.js', "print('x');"), []);
  assert.deepEqual(rules('mobile/lib/screens/a/a_screen.dart', "x.select('*');"), []);
});

test('Dart: helper mới ánh xạ sang file test gương trong mobile/test/', () => {
  assert.equal(dartHelperTestPath('mobile/lib/screens/a/helpers/format_time.dart'), 'mobile/test/screens/a/helpers/format_time_test.dart');
  assert.equal(dartHelperTestPath('mobile/lib/core/recurrence/helpers/next_date.dart'), 'mobile/test/core/recurrence/helpers/next_date_test.dart');
  assert.equal(dartHelperTestPath('mobile/lib/screens/a/widgets/b.dart'), null);
  assert.equal(dartHelperTestPath('backend/src/utils/x.js'), null);
});
