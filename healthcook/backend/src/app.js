const express = require('express');
const cors = require('cors');
const requestLogger = require('./middleware/requestLogger');
const errorHandler = require('./middleware/errorHandler');
const { createMlClient } = require('./services/ml/mlClient.service');

/**
 * Builds the API. server.js calls createApp() with the real database and ML service.
 * Tests pass fakes: createApp({ repos: fakeRepos, ranker: null }).
 *   repos  - database access (src/data/)
 *   ranker - ML ranking function, or null to use the rule order (match %) only
 */
function createApp({ repos, ranker } = {}) {
  const app = express();
  app.locals.repos = repos || require('./data');
  if (ranker !== undefined) {
    app.locals.ranker = ranker;
  } else {
    const ml = createMlClient();
    app.locals.ranker = (userIngredients, candidates) => ml.rank(userIngredients, candidates);
  }

  app.use(cors());
  app.use(express.json());
  app.use(requestLogger);

  app.get('/api/health', (req, res) => res.json({ status: 'ok' }));

  app.use('/api/auth', require('./routes/auth.routes'));
  app.use('/api/profile', require('./routes/profile.routes'));
  app.use('/api/recipes', require('./routes/recipes.routes'));
  app.use('/api/ingredients', require('./routes/ingredients.routes'));
  app.use('/api/scan', require('./routes/scan.routes'));
  app.use('/api/meal-plans', require('./routes/mealplan.routes'));
  app.use('/api/saved-recipes', require('./routes/saved.routes'));
  app.use('/api/shopping-list', require('./routes/shoppingList.routes'));
  app.use('/api/wellness', require('./routes/wellness.routes'));
  app.use('/api/admin', require('./routes/admin.routes')); // admin, super_admin, reviewer

  app.use(errorHandler);
  return app;
}

module.exports = createApp;
