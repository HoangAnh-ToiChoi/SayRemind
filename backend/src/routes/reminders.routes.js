import { Router } from 'express';
import reminderController from '~/controllers/reminder.controller.js';
import { auth } from '~/middlewares/auth.js';
import validate from '~/middlewares/validate.js';
import {
  idParamSchema, listQuerySchema, createReminderSchema, batchCreateSchema, updateReminderSchema,
} from '~/validations/reminder.validation.js';

const router = Router();

router.use(auth);

router.get('/', validate(listQuerySchema, 'query'), reminderController.list);
router.post('/', validate(createReminderSchema), reminderController.create);
router.post('/batch', validate(batchCreateSchema), reminderController.createMany);
router.patch('/:id/done', validate(idParamSchema, 'params'), reminderController.markDone);
router.patch('/:id', validate(idParamSchema, 'params'), validate(updateReminderSchema), reminderController.update);
router.delete('/:id', validate(idParamSchema, 'params'), reminderController.remove);

export default router;
