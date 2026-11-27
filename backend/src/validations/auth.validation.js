import { z } from 'zod';

const googleLoginSchema = z.object({
  idToken: z.string('idToken là bắt buộc').min(20, 'idToken quá ngắn').max(4096, 'idToken quá dài'),
});

const refreshSchema = z.object({
  refreshToken: z.string('refreshToken là bắt buộc').min(20, 'refreshToken quá ngắn').max(200, 'refreshToken quá dài'),
});

export { googleLoginSchema, refreshSchema };
