const getGeminiApiKey = () => process.env.GEMINI_API_KEY;
const getGeminiModel = () => process.env.GEMINI_MODEL || 'gemini-2.5-flash';

export { getGeminiApiKey, getGeminiModel };
