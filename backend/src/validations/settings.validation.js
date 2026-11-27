import { z } from 'zod';
import { SUMMARY_TIME_PATTERN, TIMEZONE_MAX } from '~/constants/settings.js';
import { isValidTimezone } from '~/utils/timezone.js';

// Intl bản mới nhận cả offset như "+07:00" nhưng đó không phải tên IANA
const isIanaTimezone = (value) => !/^[+-]/.test(value) && isValidTimezone(value);

const summaryTime = z.string('summary_time phải là chuỗi HH:MM')
  .regex(SUMMARY_TIME_PATTERN, 'summary_time phải theo dạng HH:MM (00:00–23:59)');
const summaryEnabled = z.boolean('summary_enabled phải là true hoặc false');
const timezone = z.string('timezone phải là chuỗi')
  .max(TIMEZONE_MAX, `timezone tối đa ${TIMEZONE_MAX} ký tự`)
  .refine(isIanaTimezone, 'timezone không hợp lệ');

const updateSettingsSchema = z.object({
  summary_time: summaryTime.optional(),
  summary_enabled: summaryEnabled.optional(),
  timezone: timezone.optional(),
}).refine((body) => Object.keys(body).length > 0, { message: 'Cần ít nhất một trường để sửa' });

export { timezone, updateSettingsSchema };
