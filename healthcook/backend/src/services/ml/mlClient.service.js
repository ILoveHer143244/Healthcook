// MACHINE LEARNING side. The backend never runs a model itself; it calls ml-service (Flask).
// Pass a fake `http` object in tests so no real server is needed.
const TIMEOUT_MS = 15000;

// axios and form-data are loaded only when really used, so unit tests with a fake `http` need no packages.
function createMlClient(http, baseUrl = process.env.ML_SERVICE_URL || 'http://localhost:5000') {
  const client = http || require('axios');
  return {
    // ML #1: YOLOv8 ingredient detection. Returns [{ ingredient, confidence }]
    async detect(imageBuffer, filename = 'photo.jpg', contentType = 'image/jpeg') {
      const FormData = require('form-data');
      const form = new FormData();
      form.append('image', imageBuffer, { filename, contentType });
      const res = await client.post(`${baseUrl}/detect`, form, {
        headers: form.getHeaders(),
        timeout: TIMEOUT_MS,
      });
      return res.data.detections;
    },

    // ML #2: similarity ranking of candidate recipes. Returns [{ id, score }] best first.
    async rank(userIngredients, candidates, topN = 20) {
      const res = await client.post(
        `${baseUrl}/rank`,
        { userIngredients, recipes: candidates, topN },
        { timeout: TIMEOUT_MS }
      );
      return res.data.ranking;
    },

    // ML #3: similarity to a dietitian-approved target profile. Returns [{ id, score }].
    async suggestFoods(targetProfile, candidates, topN = 10) {
      const res = await client.post(
        `${baseUrl}/suggest-foods`,
        { targetProfile, recipes: candidates, topN },
        { timeout: TIMEOUT_MS }
      );
      return res.data.ranking;
    },
  };
}

module.exports = { createMlClient };
