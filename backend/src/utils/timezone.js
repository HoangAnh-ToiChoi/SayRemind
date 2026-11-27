// Intl ném RangeError với tên múi giờ lạ: kiểm trước khi đưa vào recurrence
function isValidTimezone(timezone) {
  if (!timezone) return false;
  try {
    new Intl.DateTimeFormat('en-US', { timeZone: timezone });
    return true;
  } catch {
    return false;
  }
}

export { isValidTimezone };
