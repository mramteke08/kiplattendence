module.exports = (err, req, res, next) => {
  console.error(`[ERROR] ${new Date().toISOString()} ${req.method} ${req.originalUrl}`, err);
  res.status(err.statusCode || 500).json({
    message: err.message || 'Something went wrong'
  });
};
