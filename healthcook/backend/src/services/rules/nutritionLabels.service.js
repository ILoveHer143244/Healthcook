// Objective 7: Codex-style labels from % Daily Value per serving.
// Rule used in the paper: <= 5% DV = LOW, >= 20% DV = HIGH.
//
// !! CONFIRM these reference values with your dietitian and cite the source in Chapter 2. !!
// (sodium: WHO < 2 g/day; sugar: WHO free sugars 10% of 2000 kcal; the rest: FDA Daily Values)
const DAILY_VALUES = {
  calories: 2000,
  sodium_mg: 2000,
  saturated_fat_g: 20,
  sugar_g: 50,
  fat_g: 78,
  carbs_g: 275,
  protein_g: 50,
  potassium_mg: 4700,
  phosphorus_mg: 1250,
};

/** Names shown to users ("High in sodium"). */
const NUTRIENT_NAMES = {
  calories: 'calories',
  sodium_mg: 'sodium',
  saturated_fat_g: 'saturated fat',
  sugar_g: 'sugar',
  fat_g: 'fat',
  carbs_g: 'carbohydrates',
  protein_g: 'protein',
  potassium_mg: 'potassium',
  phosphorus_mg: 'phosphorus',
};

function percentDV(value, dv) {
  return (value / dv) * 100;
}

function levelFor(pct) {
  if (pct <= 5) return 'low';
  if (pct >= 20) return 'high';
  return 'medium';
}

/** True when the recipe has a number for this nutrient (missing data never creates a label or flag). */
function hasValue(nutrition, key) {
  return nutrition != null && nutrition[key] != null && !Number.isNaN(Number(nutrition[key]));
}

/** @param nutrition per-serving: { sodium_mg, saturated_fat_g, sugar_g } */
function computeLabels(nutrition) {
  const level = (key) => (hasValue(nutrition, key) ? levelFor(percentDV(nutrition[key], DAILY_VALUES[key])) : null);
  const sodium = level('sodium_mg');
  const satFat = level('saturated_fat_g');
  const sugar = level('sugar_g');

  const labels = [];
  if (sodium === 'low') labels.push('Low-Sodium');
  if (sugar === 'low') labels.push('Low-Sugar');
  if (sodium === 'low' && satFat === 'low') labels.push('Heart-Friendly'); // confirm with dietitian
  return labels;
}

/**
 * Information for everyone (not a personal warning): nutrients that are HIGH (>= 20% DV) per serving.
 * @returns e.g. ['High in sodium', 'High in saturated fat']
 */
function highNutrients(nutrition, keys = ['sodium_mg', 'sugar_g', 'saturated_fat_g']) {
  return keys
    .filter((k) => hasValue(nutrition, k) && levelFor(percentDV(nutrition[k], DAILY_VALUES[k])) === 'high')
    .map((k) => `High in ${NUTRIENT_NAMES[k]}`);
}

module.exports = { computeLabels, highNutrients, percentDV, levelFor, hasValue, DAILY_VALUES, NUTRIENT_NAMES };
