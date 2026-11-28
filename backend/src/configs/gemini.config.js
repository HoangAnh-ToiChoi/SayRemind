const getGeminiApiKey = () => process.env.GEMINI_API_KEY;
const getGeminiModel = () => process.env.GEMINI_MODEL || 'gemini-3.5-flash-lite';

export { getGeminiApiKey, getGeminiModel };
