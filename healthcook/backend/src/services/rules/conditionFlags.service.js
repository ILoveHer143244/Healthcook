// Objective 8: flag recipes that "may not be suitable" for a user's conditions.
// The limits come from the condition_rules table (seed: database/seed/condition_rules.csv), approved by the
// dietitian. A serving is flagged when it goes OVER the limit, as a % of the daily value.
const { DAILY_VALUES, NUTRIENT_NAMES, percentDV, hasValue } = require('./nutritionLabels.service');

// Used only when no rules are passed in (unit tests, or before the database is seeded).
// Same values as the draft condition_rules.csv. NOT medical advice until the dietitian approves them.
const PLACEHOLDER_RULES = {
  Hypertension: [{ nutrient: 'sodium_mg', maxPercentDV: 20 }],
  Diabetes: [{ nutrient: 'sugar_g', maxPercentDV: 20 }],
  'High cholesterol': [{ nutrient: 'saturated_fat_g', maxPercentDV: 20 }],
  'Heart disease': [
    { nutrient: 'sodium_mg', maxPercentDV: 20 },
    { nutrient: 'saturated_fat_g', maxPercentDV: 20 },
  ],
};

// condition_rules.nutrient (database ENUM) -> key in the recipe nutrition object
const NUTRIENT_KEYS = {
  calories: 'calories',
  sodium: 'sodium_mg',
  sugar: 'sugar_g',
  saturated_fat: 'saturated_fat_g',
  potassium: 'potassium_mg',
  phosphorus: 'phosphorus_mg',
  protein: 'protein_g',
};

/**
 * Turns condition_rules rows into the shape conditionFlags uses.
 * @param rows [{ condition: 'Hypertension', nutrient: 'sodium', max_percent_dv: 20 }]
 * @returns { Hypertension: [{ nutrient: 'sodium_mg', maxPercentDV: 20 }] }
 */
function rulesFromRows(rows) {
  const rules = {};
  for (const r of rows) {
    const key = NUTRIENT_KEYS[r.nutrient];
    if (!key || r.max_percent_dv == null) continue;
    (rules[r.condition] ||= []).push({ nutrient: key, maxPercentDV: Number(r.max_percent_dv) });
  }
  return rules;
}

function conditionFlags(userConditions, nutrition, rules = PLACEHOLDER_RULES) {
  const flags = [];
  for (const c of userConditions) {
    for (const r of rules[c] || []) {
      if (!hasValue(nutrition, r.nutrient)) continue; // no data -> no flag (and no false "safe" claim either)
      const dv = r.dv || DAILY_VALUES[r.nutrient];
      const pct = percentDV(Number(nutrition[r.nutrient]), dv);
      if (pct > r.maxPercentDV) {
        flags.push({
          condition: c,
          nutrient: r.nutrient,
          percentDV: Math.round(pct),
          message: 'May not be suitable',
          text: `High in ${NUTRIENT_NAMES[r.nutrient] || r.nutrient} for ${c} (${Math.round(pct)}% of daily value)`,
        });
      }
    }
  }
  return flags;
}

module.exports = { conditionFlags, rulesFromRows, PLACEHOLDER_RULES, NUTRIENT_KEYS };
