// Rule-based links between recipes, labels, organs and conditions (no ML).
// The mapping tables (wellness_organ_labels, wellness_condition_labels) are reviewed by the dietitian.

/**
 * @param {string[]} labels  recipe labels, e.g. ['Low-Sodium', 'Heart-Friendly']
 * @param {Object<string,string[]>} organLabelMap  e.g. { Heart: ['Low-Sodium','Heart-Friendly'], Liver: ['Low-Sugar'] }
 * @returns {string[]} organs this recipe can link to
 */
function organsForLabels(labels, organLabelMap) {
  const have = new Set(labels);
  return Object.entries(organLabelMap)
    .filter(([, organLabels]) => organLabels.some((l) => have.has(l)))
    .map(([organ]) => organ);
}

module.exports = { organsForLabels };
