const authorize = (...roles) => {
  return (req, res, next) => {
    if (!roles.includes(req.user.rol)) {
      return res.status(403).json({
        success: false,
        message: `Rol '${req.user.rol}' no autorizado para esta acción`
      });
    }
    next();
  };
};

module.exports = { authorize };
