module.exports = function errorHandler(err, req, res, next) { // eslint-disable-line
  const status = err.status || (err.type === 'entity.parse.failed' ? 400 : 500);
  if (status >= 500) console.error(err); // 4xx are normal answers ("wrong password"), not server problems
  res.status(status).json({ error: status === 400 && err.type === 'entity.parse.failed' ? 'Invalid JSON body.' : err.message || 'Server error' });
};
