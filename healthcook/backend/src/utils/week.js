// Meal plans are stored per week. A week starts on Monday; day 0 = Monday ... 6 = Sunday (same as the app).

/** "YYYY-MM-DD" of the Monday of the week that contains `date` (local time). */
function mondayOf(date = new Date()) {
  const d = new Date(date.getFullYear(), date.getMonth(), date.getDate());
  const back = (d.getDay() + 6) % 7; // Sunday (0) -> 6 days back
  d.setDate(d.getDate() - back);
  return toIsoDate(d);
}

function toIsoDate(d) {
  const p = (n) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`;
}

/** Accepts "YYYY-MM-DD" (any day of the week) and returns that week's Monday, or null if it is not a date. */
function parseWeekStart(value) {
  if (value == null || value === '') return mondayOf();
  const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(String(value));
  if (!m) return null;
  const d = new Date(Number(m[1]), Number(m[2]) - 1, Number(m[3]));
  if (d.getMonth() !== Number(m[2]) - 1) return null;
  return mondayOf(d);
}

module.exports = { mondayOf, parseWeekStart, toIsoDate };
