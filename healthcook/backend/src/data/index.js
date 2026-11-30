// The real database access (MySQL). Tests use fake versions with the same functions (tests/fakeRepos.js).
const pool = require('../config/db');

module.exports = {
  users: require('./users.repo')(pool),
  profile: require('./profile.repo')(pool),
  recipes: require('./recipes.repo')(pool),
  ingredients: require('./ingredients.repo')(pool),
  mealPlans: require('./mealPlans.repo')(pool),
  logs: require('./logs.repo')(pool),
};
