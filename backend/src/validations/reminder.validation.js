import { z } from 'zod';
import { REPEAT_TYPES, TITLE_MAX, NOTE_MAX, MAX_RANGE_DAYS, MAX_BATCH, DAY_MS } from '~/constants/reminder.js';

// ISO bắt buộc có offset (hoặc Z) để không đoán múi giờ
const isoTime = (name) => z.iso.datetime({ offset: true, error: `${name} phải là thời điểm ISO có múi giờ` });

const title = z.string('title là bắt buộc').trim().min(1, 'title không được rỗng').max(TITLE_MAX, `title tối đa ${TITLE_MAX} ký tự`);
const note = z.string().max(NOTE_MAX, `note tối đa ${NOTE_MAX} ký tự`).nullable();
const remindAt = isoTime('remind_at');
const repeat = z.enum(REPEAT_TYPES, 'repeat không hợp lệ');

const idParamSchema = z.object({ id: z.uuid('id không hợp lệ') });

const checkRange = ({ from, to }, ctx) => {
  if (!from && !to) return;
  if (!from || !to) {
    ctx.addIssue({ code: 'custom', path: [from ? 'to' : 'from'], message: 'from và to phải đi cùng nhau' });
    return;
  }
  const span = new Date(to) - new Date(from);
  if (span <= 0) ctx.addIssue({ code: 'custom', path: ['to'], message: 'to phải sau from' });
  else if (span > MAX_RANGE_DAYS * DAY_MS) ctx.addIssue({ code: 'custom', path: ['to'], message: `Khoảng tối đa ${MAX_RANGE_DAYS} ngày` });
};

const listQuerySchema = z.object({ from: isoTime('from').optional(), to: isoTime('to').optional() })
  .superRefine(checkRange);

const createReminderSchema = z.object({
  title,
  note: note.optional(),
  remind_at: remindAt,
  repeat: repeat.default('none'),
});

const batchCreateSchema = z.object({
  items: z.array(createReminderSchema, 'items là bắt buộc')
    .min(1, 'items không được rỗng')
    .max(MAX_BATCH, `Tối đa ${MAX_BATCH} lịch một lần`),
});

const updateReminderSchema = z.object({
  title: title.optional(),
  note: note.optional(),
  remind_at: remindAt.optional(),
  repeat: repeat.optional(),
}).refine((body) => Object.keys(body).length > 0, { message: 'Cần ít nhất một trường để sửa' });

export {
  title, note, remindAt, repeat, idParamSchema, listQuerySchema, createReminderSchema, batchCreateSchema, updateReminderSchema,
};
