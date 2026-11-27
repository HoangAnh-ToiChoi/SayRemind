import { Router } from 'express';
import aiController from '~/controllers/ai.controller.js';
import { auth } from '~/middlewares/auth.js';
import { aiLimiter } from '~/middlewares/rateLimiter.js';
import validate from '~/middlewares/validate.js';
import { commandSchema, summarySchema } from '~/validations/ai.validation.js';

const router = Router();

router.use(auth, aiLimiter);

router.post('/command', validate(commandSchema), aiController.command);
router.post('/summary', validate(summarySchema), aiController.summary);

export default router;
