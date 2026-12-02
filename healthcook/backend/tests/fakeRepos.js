// In-memory stand-in for src/data/ (same functions), filled from the real seed files in database/seed/.
// Lets the API tests run without MySQL.
const { loadSeed } = require('../scripts/seedData');

function createFakeRepos() {
  const seed = loadSeed();
  const ingByName = new Map(seed.ingredients.map((i, n) => [i.name, { ...i, id: n + 1 }]));

  const recipes = seed.recipes.map((r, n) => ({
    id: n + 1,
    name: r.name,
    description: r.description,
    category: r.category,
    difficulty: r.difficulty,
    prepMinutes: r.prepMinutes,
    cookMinutes: r.cookMinutes,
    servings: r.servings,
    image: r.image,
    validationStatus: 'draft',
    nutrition: r.nutrition,
    labels: r.labels,
    steps: r.steps,
    ingredients: r.ingredients.map((i) => {
      const ing = ingByName.get(i.name);
      return { id: ing.id, name: ing.name, animal_source: ing.animal_source, allergens: ing.allergens, amount: i.amount, unit: i.unit, note: i.note };
    }),
  }));

  const users = [];
  const consents = [];
  const health = new Map(); // userId -> { conditions, allergens, preferences }
  const photos = new Map(); // userId -> { contentType, data, version }
  const planItems = []; // { id, userId, weekStart, recipeId, day, mealType, isEaten }
  const logs = [];
  let nextItem = 1;

  const copy = (x) => JSON.parse(JSON.stringify(x));
  const ingredientJson = (i) => ({
    id: i.id,
    name: i.name,
    category: i.category,
    inputMode: i.input_mode,
    animalSource: i.animal_source,
    description: i.description,
    nutritionNote: i.nutrition_note,
    allergens: [...i.allergens].sort(),
    per100g: i.nutrition ? { ...i.nutrition } : null,
  });

  return {
    _state: { users, consents, health, planItems, logs },
    users: {
      async findByEmail(email) {
        const u = users.find((x) => x.email === email);
        return u ? { ...u } : null;
      },
      async findById(id) {
        const u = users.find((x) => x.id === id);
        if (!u) return null;
        const { passwordHash, ...rest } = u; // eslint-disable-line no-unused-vars
        const photo = photos.get(id);
        return { ...rest, photoVersion: photo ? photo.version : null };
      },
      async getPhoto(userId) {
        const p = photos.get(userId);
        return p ? { contentType: p.contentType, data: p.data } : null;
      },
      async savePhoto(userId, contentType, data) {
        const old = photos.get(userId);
        photos.set(userId, { contentType, data, version: old ? old.version + 1 : 1 });
      },
      async deletePhoto(userId) {
        photos.delete(userId);
      },
      async create({ fullName, email, passwordHash, birthYear = null, sex = null }) {
        const id = users.length + 1;
        users.push({ id, fullName, email, passwordHash, role: 'user', status: 'active', mustChangePassword: false, birthYear, sex });
        return id;
      },
      async updatePersonal(id, changes) {
        const u = users.find((x) => x.id === id);
        for (const [k, v] of Object.entries(changes)) if (v !== undefined) u[k] = v;
      },
      async touchLogin() {},
      async addConsent(userId, purpose, granted) {
        consents.push({ userId, purpose, granted });
      },
      async hasConsent(userId, purpose) {
        const mine = consents.filter((c) => c.userId === userId && c.purpose === purpose);
        return mine.length > 0 && mine[mine.length - 1].granted;
      },
    },
    profile: {
      async getHealth(userId) {
        return copy(health.get(userId) || { conditions: [], allergens: [], preferences: [] });
      },
      async saveHealth(userId, h) {
        health.set(userId, copy(h));
      },
    },
    recipes: {
      async listAll() {
        return copy(recipes);
      },
      async getById(id) {
        const r = recipes.find((x) => x.id === id);
        return r ? copy(r) : null;
      },
      async conditionRules() {
        return seed.conditionRules.map((r) => ({ condition: r.condition, nutrient: r.nutrient, max_percent_dv: r.maxPercentDV }));
      },
      async ingredientNames() {
        return [...ingByName.keys()];
      },
      async ingredientNamesByIds(ids) {
        return [...ingByName.values()].filter((i) => ids.includes(i.id)).map((i) => i.name);
      },
    },
    ingredients: {
      async listAll() {
        return [...ingByName.values()].map(ingredientJson);
      },
      async getById(id) {
        const i = [...ingByName.values()].find((x) => x.id === id);
        if (!i) return null;
        const used = recipes.filter((r) => r.ingredients.some((x) => x.id === id)).map((r) => ({ id: r.id, name: r.name }));
        return { ...ingredientJson(i), recipes: used };
      },
    },
    mealPlans: {
      async getWeek(userId, weekStart) {
        return planItems
          .filter((i) => i.userId === userId && i.weekStart === weekStart)
          .map(({ id, recipeId, day, mealType, isEaten }) => ({ id, recipeId, day, mealType, isEaten }));
      },
      async addItems(userId, weekStart, items) {
        for (const i of items) planItems.push({ id: nextItem++, userId, weekStart, ...i, isEaten: false });
      },
      async addItem(userId, weekStart, item) {
        const id = nextItem++;
        planItems.push({ id, userId, weekStart, ...item, isEaten: false });
        return id;
      },
      async removeItem(userId, itemId) {
        const i = planItems.findIndex((x) => x.id === itemId && x.userId === userId);
        if (i < 0) return false;
        planItems.splice(i, 1);
        return true;
      },
    },
    logs: {
      async add(level, source, event, userId) {
        logs.push({ level, source, event, userId });
      },
    },
  };
}

module.exports = { createFakeRepos };
