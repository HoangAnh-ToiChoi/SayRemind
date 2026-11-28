import assert from 'node:assert/strict';
import { describe, it } from 'node:test';

const { getSupabaseKey } = await import('~/configs/supabase.js');

const withEnv = (values, run) => {
    const saved = { ...process.env };
    delete process.env.SUPABASE_SERVICE_ROLE_KEY;
    delete process.env.SUPABASE_SECRET_KEY;
    Object.assign(process.env, values);
    try {
        return run();
    } finally {
        process.env = saved;
    }
};

describe('khóa Supabase của backend', () => {
    it('nhận tên cũ service_role', () => {
        assert.equal(withEnv({ SUPABASE_SERVICE_ROLE_KEY: 'cu' }, getSupabaseKey), 'cu');
    });

    it('nhận tên mới secret key', () => {
        assert.equal(withEnv({ SUPABASE_SECRET_KEY: 'moi' }, getSupabaseKey), 'moi');
    });

    it('không nhận khóa publishable', () => {
        assert.equal(withEnv({ SUPABASE_PUBLISHABLE_KEY: 'cong-khai' }, getSupabaseKey), undefined);
    });
});
