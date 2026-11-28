// Nạp trước mọi test (node --import): đặt biến môi trường giả để không cần .env hay DB thật.
// Giá trị thật (nếu có) được giữ nguyên.
process.env.NODE_ENV ||= 'test';
process.env.PORT ||= '5000';
process.env.JWT_SECRET ||= 'test-jwt-secret-at-least-32-chars-long';
process.env.SUPABASE_URL ||= 'http://localhost:54321';
process.env.SUPABASE_SERVICE_ROLE_KEY ||= 'test-service-role-key';
process.env.GEMINI_API_KEY ||= 'test-gemini-key';
process.env.GEMINI_MODEL ||= 'gemini-3.5-flash-lite';
process.env.GOOGLE_CLIENT_IDS ||= 'test-client-id.apps.googleusercontent.com';
process.env.CORS_ORIGINS ||= 'http://localhost:3000';
