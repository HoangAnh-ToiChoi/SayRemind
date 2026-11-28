// Sinh tiếng chuông cho báo thức (tự tạo, không dính bản quyền).
// Chạy: node mobile/tool/make_alarm_sound.mjs
import { mkdirSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const RATE = 22050;
const SECONDS = 2;
// Ba tiếng cao dần rồi nghỉ, lặp lại thì nghe như chuông báo
const BEEPS = [
  { start: 0.0, length: 0.25, hz: 880 },
  { start: 0.35, length: 0.25, hz: 1175 },
  { start: 0.7, length: 0.45, hz: 1568 },
];
const FADE = 0.02;

const samples = new Int16Array(RATE * SECONDS);
for (const { start, length, hz } of BEEPS) {
  for (let i = 0; i < length * RATE; i++) {
    const t = i / RATE;
    // Vuốt hai đầu để không bị tiếng lách cách
    const envelope = Math.min(1, t / FADE, (length - t) / FADE);
    samples[Math.round(start * RATE) + i] = Math.round(
      Math.sin(2 * Math.PI * hz * t) * envelope * 0.8 * 32767,
    );
  }
}

/** Đóng gói mẫu PCM 16 bit một kênh thành file WAV. */
function wav(pcm) {
  const data = Buffer.from(pcm.buffer);
  const header = Buffer.alloc(44);
  header.write('RIFF', 0);
  header.writeUInt32LE(36 + data.length, 4);
  header.write('WAVEfmt ', 8);
  header.writeUInt32LE(16, 16);
  header.writeUInt16LE(1, 20); // PCM
  header.writeUInt16LE(1, 22); // một kênh
  header.writeUInt32LE(RATE, 24);
  header.writeUInt32LE(RATE * 2, 28);
  header.writeUInt16LE(2, 32);
  header.writeUInt16LE(16, 34);
  header.write('data', 36);
  header.writeUInt32LE(data.length, 40);
  return Buffer.concat([header, data]);
}

const folder = new URL('../assets/sounds/', import.meta.url);
mkdirSync(fileURLToPath(folder), { recursive: true });
const save = (name, pcm) =>
  writeFileSync(fileURLToPath(new URL(name, folder)), wav(pcm));
save('alarm.wav', samples);
// Kiểu "Chỉ rung": gói alarm luôn phát một file, nên phát file im lặng
save('silent.wav', new Int16Array(RATE));
