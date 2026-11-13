// Objective 8: flag recipes that "may not be suitable" for a user's conditions.
// Rules should come from the condition_rules table, approved by the dietitian.
// This is a placeholder structure - NOT medical rules. Do not use these numbers as-is.
const PLACEHOLDER_RULES = {
  Hypertension: [{ nutrient: 'sodium_mg', maxPercentDV: 20, dv: 2000 }],
  Diabetes: [{ nutrient: 'sugar_g', maxPercentDV: 20, dv: 50 }],
  'High cholesterol': [{ nutrient: 'saturated_fat_g', maxPercentDV: 20, dv: 20 }],
};

function conditionFlags(userConditions, nutrition, rules = PLACEHOLDER_RULES) {
  const flags = [];
  for (const c of userConditions) {
    for (const r of rules[c] || []) {
      const pct = (nutrition[r.nutrient] / r.dv) * 100;
      if (pct > r.maxPercentDV) {
        flags.push({ condition: c, nutrient: r.nutrient, percentDV: Math.round(pct), message: 'May not be suitable' });
      }
    }
  }
  return flags;
}

module.exports = { conditionFlags };
