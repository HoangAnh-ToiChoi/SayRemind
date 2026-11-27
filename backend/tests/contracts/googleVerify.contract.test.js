import { describe, it, mock } from 'node:test';
import assert from 'node:assert/strict';

// Giả lập thư viện Google: test không bao giờ gọi mạng
const verifyIdToken = mock.fn();
mock.module('google-auth-library', {
  namedExports: { OAuth2Client: class { verifyIdToken(...args) { return verifyIdToken(...args); } } },
});

const { default: googleVerify } = await import('~/services/googleVerify.service.js');

const ticket = payload => ({ getPayload: () => payload });
const goodPayload = { sub: 'g-1', email: 'a@b.com', email_verified: true, name: 'An', picture: 'http://img/a.png' };
const TOKEN = 'x'.repeat(30);

describe('services/googleVerify.service.js', () => {
  it('token đúng trả hồ sơ và kiểm audience theo GOOGLE_CLIENT_IDS', async () => {
    verifyIdToken.mock.mockImplementation(async () => ticket(goodPayload));
    const profile = await googleVerify.verify(TOKEN);
    assert.deepEqual(profile, { googleSub: 'g-1', email: 'a@b.com', fullName: 'An', avatarUrl: 'http://img/a.png' });
    const arg = verifyIdToken.mock.calls.at(-1).arguments[0];
    assert.deepEqual(arg.audience, ['test-client-id.apps.googleusercontent.com']);
  });

  it('thư viện ném lỗi (sai/hết hạn/sai audience) → 401 GOOGLE_TOKEN_INVALID', async () => {
    verifyIdToken.mock.mockImplementation(async () => { throw new Error('Wrong recipient'); });
    await assert.rejects(googleVerify.verify(TOKEN), e => e.statusCode === 401 && e.code === 'GOOGLE_TOKEN_INVALID');
  });

  it('không có payload → 401 GOOGLE_TOKEN_INVALID', async () => {
    verifyIdToken.mock.mockImplementation(async () => ticket(undefined));
    await assert.rejects(googleVerify.verify(TOKEN), e => e.code === 'GOOGLE_TOKEN_INVALID');
  });

  it('email chưa xác minh → 401 GOOGLE_EMAIL_UNVERIFIED', async () => {
    verifyIdToken.mock.mockImplementation(async () => ticket({ ...goodPayload, email_verified: false }));
    await assert.rejects(googleVerify.verify(TOKEN), e => e.statusCode === 401 && e.code === 'GOOGLE_EMAIL_UNVERIFIED');
  });

  it('email_verified là chuỗi "true" → 401 GOOGLE_EMAIL_UNVERIFIED', async () => {
    verifyIdToken.mock.mockImplementation(async () => ticket({ ...goodPayload, email_verified: 'true' }));
    await assert.rejects(googleVerify.verify(TOKEN), e => e.statusCode === 401 && e.code === 'GOOGLE_EMAIL_UNVERIFIED');
  });

  it('GOOGLE_CLIENT_IDS rỗng → lỗi cấu hình, không bị đổi thành 401', async () => {
    const saved = process.env.GOOGLE_CLIENT_IDS;
    process.env.GOOGLE_CLIENT_IDS = ' , ';
    try {
      await assert.rejects(googleVerify.verify(TOKEN), e => !e.isOperational && /GOOGLE_CLIENT_IDS/.test(e.message));
    } finally {
      process.env.GOOGLE_CLIENT_IDS = saved;
    }
  });

  it('thiếu email_verified cũng bị từ chối', async () => {
    const { email_verified: _omit, ...rest } = goodPayload;
    verifyIdToken.mock.mockImplementation(async () => ticket(rest));
    await assert.rejects(googleVerify.verify(TOKEN), e => e.code === 'GOOGLE_EMAIL_UNVERIFIED');
  });
});
