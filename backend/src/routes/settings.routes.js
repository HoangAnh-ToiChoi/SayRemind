import { Router } from 'express';
import settingsController from '~/controllers/settings.controller.js';
import { auth } from '~/middlewares/auth.js';
import validate from '~/middlewares/validate.js';
import { updateSettingsSchema } from '~/validations/settings.validation.js';

const router = Router();

router.use(auth);

router.get('/', settingsController.get);
router.patch('/', validate(updateSettingsSchema), settingsController.update);

export default router;
