// Express 4 does not catch errors from async handlers. Wrap them so errors reach errorHandler.js.
// Throw httpError(400, 'message') inside a handler to answer with that status.
const asyncHandler = (fn) => (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next);

function httpError(status, message) {
  const err = new Error(message);
  err.status = status;
  return err;
}

module.exports = { asyncHandler, httpError };
