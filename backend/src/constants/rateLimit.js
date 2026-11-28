// Số lượt cho phép trong một cửa sổ thời gian (mili giây)
const RATE_LIMITS = Object.freeze({
  general: { max: 100, windowMs: 60 * 1000 },
  auth: { max: 10, windowMs: 15 * 60 * 1000 },
  ai: { max: 20, windowMs: 60 * 1000 },
});

export { RATE_LIMITS };
