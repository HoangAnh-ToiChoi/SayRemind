// App mobile không bị CORS chặn: request không có origin luôn qua, origin lạ chỉ qua khi nằm trong CORS_ORIGINS
const getAllowedOrigins = () => (process.env.CORS_ORIGINS || '')
  .split(',')
  .map(origin => origin.trim())
  .filter(Boolean);

const corsOrigin = (origin, callback) => callback(null, !origin || getAllowedOrigins().includes(origin));

export { corsOrigin };
