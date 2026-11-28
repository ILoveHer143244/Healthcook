// Runs changes for the same key one after the other.
// Used for meal plans: two Auto-Generate taps (or the phone and the web at the same moment) would otherwise
// both see the same empty meals and fill them twice.
// This works for one backend process (npm run dev / npm start). With several servers, use a database lock instead.
const queues = new Map();

function withLock(key, fn) {
  const before = queues.get(key) || Promise.resolve();
  const run = before.then(() => fn());
  const done = run.catch(() => {}); // a failed change must not block the next one
  queues.set(key, done);
  done.then(() => {
    if (queues.get(key) === done) queues.delete(key);
  });
  return run;
}

module.exports = { withLock };
