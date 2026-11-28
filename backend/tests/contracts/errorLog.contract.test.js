import assert from 'node:assert/strict';
import { describe, it } from 'node:test';

const { describeError } = await import('~/controllers/errorHandle.controller.js');

describe('dòng log lỗi 5xx', () => {
    it('lỗi thường thì ghi stack', () => {
        const err = new Error('hỏng');
        assert.equal(describeError(err), err.stack);
    });

    it('lỗi Supabase không có stack thì ghi mã và thông báo, không ghi details', () => {
        const line = describeError({ code: 'PGRST205', message: 'table not found', details: 'dữ liệu dòng' });
        assert.equal(line, 'PGRST205 table not found');
    });
});
