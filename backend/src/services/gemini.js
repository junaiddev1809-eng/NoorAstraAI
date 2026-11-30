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

async function generateText({
  prompt,
  systemInstruction,
  model = config.geminiModel,
  temperature = 0.7,
}) {
  const ai = getClient();
  const response = await ai.models.generateContent({
    model,
    contents: prompt,
    config: {
      systemInstruction,
      temperature,
      responseMimeType: 'application/json',
    },
  });
  const text = response.text || '';
  return { text, json: extractJson(text) };
}

async function generateVision({
  prompt,
  imageBase64,
  mimeType = 'image/jpeg',
  systemInstruction,
  model = config.geminiVisionModel,
  temperature = 0.4,
}) {
  const ai = getClient();
  const response = await ai.models.generateContent({
    model,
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
  });
  const text = response.text || '';
  return { text, json: extractJson(text) };
}

module.exports = {
  generateText,
  generateVision,
  extractJson,
  getClient,
};
