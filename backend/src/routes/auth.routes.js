import { Router } from 'express';
import authController from '~/controllers/auth.controller.js';
import { auth } from '~/middlewares/auth.js';
import { authLimiter } from '~/middlewares/rateLimiter.js';
import validate from '~/middlewares/validate.js';
import { googleLoginSchema, refreshSchema } from '~/validations/auth.validation.js';

const router = Router();

router.post('/google', authLimiter, validate(googleLoginSchema), authController.google);
router.post('/refresh', authLimiter, validate(refreshSchema), authController.refresh);
router.post('/logout', auth, authController.logout);
router.get('/me', auth, authController.me);
router.delete('/me', auth, authController.deleteMe);

export default router;
