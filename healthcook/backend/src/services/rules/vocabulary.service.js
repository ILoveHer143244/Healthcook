// Translates between the words the apps show (onboarding / Profile options) and the codes the database stores.
// Both apps send what the user tapped, e.g. { allergies: ['Shellfish'], preferences: ['Low Sodium'] }.
// Codes are accepted too, so the web app may send either. Matching ignores upper/lower case.

// App option (exact spelling in the mobile app) -> allergens table names (database/seed/allergens.csv)
const ALLERGIES = [
  ['Shellfish', ['crustacean', 'mollusc']],
  ['Fish', ['fish']],
  ['Peanuts', ['peanut']],
  ['Eggs', ['egg']],
  ['Milk', ['milk']],
  ['Soy', ['soy']],
  ['Wheat (Gluten)', ['wheat/gluten']],
  ['Tree nuts', ['tree nut']],
  ['Sesame', ['sesame']],
];

// App option -> user_preferences.preference
const PREFERENCES = [
  ['Vegetarian', 'vegetarian'],
  ['Vegan', 'vegan'],
  ['Lacto Vegetarian', 'lacto_vegetarian'],
  ['Ovo Vegetarian', 'ovo_vegetarian'],
  ['Pescatarian', 'pescatarian'],
  ['Gluten Free', 'gluten_free'],
  ['Dairy Free', 'dairy_free'],
  ['Halal', 'halal'],
  ['Low Carb', 'low_carb'],
  ['Low Fat', 'low_fat'],
  ['Low Sodium', 'low_sodium'],
];

// The health conditions the apps offer (onboarding + Profile), stored as written in the conditions table.
// Add a new condition here AND in the apps; its rules go in condition_rules (database/seed/condition_rules.csv).
const CONDITIONS = [
  'Diabetes',
  'Hypertension',
  'High cholesterol',
  'Kidney disease',
  'Obesity',
  'Heart disease',
  'Gout',
  'Fatty liver',
  'Asthma',
  'Anemia',
  'Stroke',
];

const ALLERGEN_NAMES = [...new Set(ALLERGIES.flatMap(([, codes]) => codes))];
const PREFERENCE_NAMES = PREFERENCES.map(([, code]) => code);

const key = (s) => String(s).trim().toLowerCase();
const isNone = (s) => key(s) === 'none' || key(s) === '';

/** ['Shellfish', 'milk', 'None'] -> { codes: ['crustacean', 'mollusc', 'milk'], unknown: [] } */
function allergyCodes(options = []) {
  const codes = new Set();
  const unknown = [];
  for (const o of options) {
    if (isNone(o)) continue;
    const found = ALLERGIES.find(([label]) => key(label) === key(o));
    if (found) found[1].forEach((c) => codes.add(c));
    else if (ALLERGEN_NAMES.includes(key(o))) codes.add(key(o));
    else unknown.push(o);
  }
  return { codes: [...codes], unknown };
}

/** ['Low Sodium', 'vegan'] -> { codes: ['low_sodium', 'vegan'], unknown: [] } */
function preferenceCodes(options = []) {
  const codes = new Set();
  const unknown = [];
  for (const o of options) {
    if (isNone(o)) continue;
    const found = PREFERENCES.find(([label, code]) => key(label) === key(o) || code === key(o));
    if (found) codes.add(found[1]);
    else unknown.push(o);
  }
  return { codes: [...codes], unknown };
}

/** ['diabetes', 'None', 'Diabetes'] -> { names: ['Diabetes'], unknown: [] }. Only the apps' options are accepted. */
function conditionNames(options = []) {
  const names = new Set();
  const unknown = [];
  for (const o of options) {
    if (isNone(o)) continue;
    const found = CONDITIONS.find((c) => key(c) === key(o));
    if (found) names.add(found);
    else unknown.push(o);
  }
  return { names: [...names], unknown };
}

/** Database codes -> app options, so the app can show what is selected. ['crustacean', 'milk'] -> ['Shellfish', 'Milk'] */
function allergyOptions(codes = []) {
  const have = new Set(codes);
  return ALLERGIES.filter(([, list]) => list.some((c) => have.has(c))).map(([label]) => label);
}

function preferenceOptions(codes = []) {
  const have = new Set(codes);
  return PREFERENCES.filter(([, code]) => have.has(code)).map(([label]) => label);
}

module.exports = {
  allergyCodes,
  preferenceCodes,
  conditionNames,
  allergyOptions,
  preferenceOptions,
  ALLERGEN_NAMES,
  PREFERENCE_NAMES,
  CONDITIONS,
};
