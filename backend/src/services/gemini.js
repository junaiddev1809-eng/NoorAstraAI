const { GoogleGenAI } = require('@google/genai');
const { config } = require('../config');

let client = null;

function getClient() {
  if (!config.geminiApiKey) {
    const err = new Error(
      'GEMINI_API_KEY is missing. Add it to backend/.env (get one at https://aistudio.google.com/apikey).'
    );
    err.status = 503;
    throw err;
  }
  if (!client) {
    client = new GoogleGenAI({ apiKey: config.geminiApiKey });
  }
  return client;
}

function extractJson(text) {
  if (!text) return null;
  const fenced = text.match(/```(?:json)?\s*([\s\S]*?)```/i);
  const raw = fenced ? fenced[1] : text;
  const start = raw.indexOf('{');
  const end = raw.lastIndexOf('}');
  if (start === -1 || end === -1) return null;
  try {
    return JSON.parse(raw.slice(start, end + 1));
  } catch {
    return null;
  }
}

function modelCandidates(preferred) {
  const list = [preferred, ...(config.geminiFallbackModels || [])].filter(Boolean);
  return [...new Set(list)];
}

function isRetryableModelError(err) {
  const status = err?.status || err?.error?.code;
  const msg = String(err?.message || err || '');
  return (
    status === 404 ||
    status === 503 ||
    /no longer available|NOT_FOUND|high demand|UNAVAILABLE|not found for API/i.test(msg)
  );
}

async function generateWithModelFallback(preferred, buildRequest) {
  const ai = getClient();
  const models = modelCandidates(preferred);
  let lastError;
  for (const model of models) {
    try {
      const response = await ai.models.generateContent(buildRequest(model));
      const text = response.text || '';
      return { text, json: extractJson(text), model };
    } catch (err) {
      lastError = err;
      if (!isRetryableModelError(err)) throw err;
      console.warn(`[gemini] model ${model} failed, trying next:`, err.message || err);
    }
  }
  throw lastError || new Error('All Gemini models failed');
}

async function generateText({
  prompt,
  systemInstruction,
  model = config.geminiModel,
  temperature = 0.7,
}) {
  return generateWithModelFallback(model, (m) => ({
    model: m,
    contents: prompt,
    config: {
      systemInstruction,
      temperature,
      responseMimeType: 'application/json',
    },
  }));
}

async function generateVision({
  prompt,
  imageBase64,
  mimeType = 'image/jpeg',
  systemInstruction,
  model = config.geminiVisionModel,
  temperature = 0.4,
}) {
  return generateWithModelFallback(model, (m) => ({
    model: m,
    contents: [
      {
        role: 'user',
        parts: [
          { text: prompt },
          {
            inlineData: {
              mimeType,
              data: imageBase64,
            },
          },
        ],
      },
    ],
    config: {
      systemInstruction,
      temperature,
      responseMimeType: 'application/json',
    },
  }));
}

module.exports = {
  generateText,
  generateVision,
  extractJson,
  getClient,
};
