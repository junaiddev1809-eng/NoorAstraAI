function notFound(req, res) {
  res.status(404).json({ error: 'Not found', path: req.originalUrl });
}

function errorHandler(err, req, res, next) {
  const status = err.status || err.statusCode || 500;
  console.error('[astraveda]', err.message);
  if (process.env.NODE_ENV !== 'production' && err.stack) {
    console.error(err.stack);
  }
  res.status(status).json({
    error: err.message || 'Internal server error',
    details: err.details || undefined,
  });
}

module.exports = { notFound, errorHandler };
