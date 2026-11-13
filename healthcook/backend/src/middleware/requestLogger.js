// TODO: also insert into system_logs (level, source, event, user_id) for the Admin "Logs" screen.
module.exports = function requestLogger(req, res, next) {
  res.on('finish', () => console.log(`${req.method} ${req.originalUrl} -> ${res.statusCode}`));
  next();
};
