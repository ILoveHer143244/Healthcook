// Rule-based name matching: turns what the user has ("Ampalaya", "bitter gourd", "Eggs", "sibuyas")
// into the ingredient names stored in the database ("ampalaya (bitter gourd)", "egg", "onion").
const { normalize } = require('./matching.service');

/**
 * Every name an ingredient can be called by.
 * "ampalaya (bitter gourd)" -> ["ampalaya (bitter gourd)", "ampalaya", "bitter gourd"]
 * "green onion / scallion"  -> ["green onion / scallion", "green onion", "scallion"]
 */
function aliasesOf(name) {
  const full = String(name).trim().toLowerCase();
  const out = new Set([full]);
  const inside = full.match(/\(([^)]*)\)/);
  const outside = full.replace(/\([^)]*\)/g, ' ');
  const parts = [outside, inside ? inside[1] : ''];
  for (const part of parts) {
    for (const piece of part.split(/\s*\/\s*/)) {
      const p = piece.replace(/\s+/g, ' ').trim();
      if (p) out.add(p);
    }
  }
  return [...out];
}

/** Map of alias -> database name. The first ingredient keeps an alias if two share it. */
function buildAliasIndex(ingredientNames) {
  const index = new Map();
  for (const n of ingredientNames) {
    for (const a of aliasesOf(n)) if (!index.has(a)) index.set(a, n);
  }
  return index;
}

/** Simple English plurals: eggs -> egg, tomatoes -> tomato, berries -> berry */
function singulars(word) {
  const out = [];
  if (word.endsWith('ies')) out.push(word.slice(0, -3) + 'y');
  if (word.endsWith('oes') || word.endsWith('ches') || word.endsWith('shes')) out.push(word.slice(0, -2));
  if (word.endsWith('s')) out.push(word.slice(0, -1));
  return out;
}

/**
 * @param {string} name   what the user has
 * @param {Map} index     from buildAliasIndex
 * @returns the database name, or null when unknown
 */
function toCanonical(name, index) {
  const n = String(name).trim().toLowerCase().replace(/\s+/g, ' ');
  const tries = [n, normalize(n), ...singulars(n)];
  for (const t of tries) {
    if (index.has(t)) return index.get(t);
    // e.g. "string beans" -> "sitaw" (Filipino/English pairs in matching.service.js) -> "sitaw (string beans)"
    const viaSynonym = normalize(t);
    if (index.has(viaSynonym)) return index.get(viaSynonym);
  }
  return null;
}

/** @returns { names: [database names], unknown: [what could not be matched] } */
function resolveIngredients(userNames, index) {
  const names = new Set();
  const unknown = [];
  for (const u of userNames) {
    const c = toCanonical(u, index);
    if (c) names.add(c);
    else unknown.push(u);
  }
  return { names: [...names], unknown };
}

module.exports = { aliasesOf, buildAliasIndex, toCanonical, resolveIngredients };
