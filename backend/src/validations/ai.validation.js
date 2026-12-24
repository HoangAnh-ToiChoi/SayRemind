import { z } from 'zod';
import { COMMAND_TEXT_MAX, WEEKDAY_NAMES } from '~/constants/ai.js';
import { MAX_BATCH } from '~/constants/reminder.js';
import { title, note, remindAt, repeat } from '~/validations/reminder.validation.js';
import { timezone } from '~/validations/settings.validation.js';

// Cố ý không khai báo `now`: app gửi lên cũng bị zod loại, server dùng giờ của mình để client không giả giờ được
const commandSchema = z.object({
  text: z.string('text là bắt buộc').trim().min(1, 'text không được rỗng')
    .max(COMMAND_TEXT_MAX, `text tối đa ${COMMAND_TEXT_MAX} ký tự`),
  timezone,
});

// Một cặp (thứ, giờ) lặp hằng tuần; tên thứ đổi thành số: thứ Hai là 1, Chủ nhật là 7
const slot = z.object({
  weekday: z.enum(WEEKDAY_NAMES).transform((name) => WEEKDAY_NAMES.indexOf(name) + 1),
  time: z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/),
});

// Có slots thì server tự tính ngày; không có thì phải đủ giờ và kiểu lặp
const hasSchedule = ({ slots, remind_at: at, repeat: kind }) => Boolean(slots?.length || (at && kind));

// Tham số Gemini trả về (khóa là tên tool); giới hạn giống API lịch nhắc để app lưu được
const id = z.string().min(1);

const hasChange = ({ id: _id, ...changes }) => Object.keys(changes).length > 0;

const toolArgsSchemas = Object.freeze({
  create_reminder: z.object({
    title,
    note: note.optional(),
    remind_at: remindAt.optional(),
    repeat: repeat.optional(),
    slots: z.array(slot).max(MAX_BATCH).optional(),
  }).refine(hasSchedule),
  update_reminder: z.object({
    id,
    title: title.optional(),
    note: note.optional(),
    remind_at: remindAt.optional(),
    repeat: repeat.optional(),
  }).refine(hasChange),
  delete_reminder: z.object({ id }),
  // Để lỏng: thiếu, lạ hay sai kiểu thì bỏ trường đó, service trả câu mặc định. Chữ tự do bị zod loại
  answer: z.object({
    kind: z.string().optional().catch(undefined),
    reason: z.string().optional().catch(undefined),
    date: z.string().optional().catch(undefined),
    to_date: z.string().optional().catch(undefined),
    ids: z.array(z.string()).optional().catch(undefined),
  }),
});

export { commandSchema, toolArgsSchemas };
