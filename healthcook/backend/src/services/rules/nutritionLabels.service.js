// Objective 7: Codex-style labels from % Daily Value per serving.
// Rule used in the paper: <= 5% DV = LOW, >= 20% DV = HIGH.
//
// !! CONFIRM these reference values with your dietitian and cite the source in Chapter 2. !!
const DAILY_VALUES = {
  sodium_mg: 2000,
  saturated_fat_g: 20,
  sugar_g: 50,
};

function percentDV(value, dv) {
  return (value / dv) * 100;
}

function levelFor(pct) {
  if (pct <= 5) return 'low';
  if (pct >= 20) return 'high';
  return 'medium';
}

/** @param nutrition per-serving: { sodium_mg, saturated_fat_g, sugar_g } */
function computeLabels(nutrition) {
  const sodium = levelFor(percentDV(nutrition.sodium_mg, DAILY_VALUES.sodium_mg));
  const satFat = levelFor(percentDV(nutrition.saturated_fat_g, DAILY_VALUES.saturated_fat_g));
  const sugar = levelFor(percentDV(nutrition.sugar_g, DAILY_VALUES.sugar_g));

  const labels = [];
  if (sodium === 'low') labels.push('Low-Sodium');
  if (sugar === 'low') labels.push('Low-Sugar');
  if (sodium === 'low' && satFat === 'low') labels.push('Heart-Friendly'); // confirm with dietitian
  return labels;
}

module.exports = { computeLabels, percentDV, levelFor, DAILY_VALUES };
