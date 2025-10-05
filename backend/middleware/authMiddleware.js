// middleware/authMiddleware.js
require('dotenv').config();
const jwt = require('jsonwebtoken');
const { findById } = require('../models/userModel');
// Importamos la función para buscar usuario por ID
const JWT_SECRET = process.env.JWT_SECRET;


// Middleware para proteger rutas y verificar token JWT
// Si el token es válido, añadimos los datos del usuario a req.user
// y llamamos a next(), si no, respondemos con 401 Unauthorized
module.exports = async function (req, res, next) {
  const authHeader = req.headers['authorization'] || '';
  const token = authHeader.split(' ')[1];
  if (!token) return res.status(401).json({ message: 'No token provided' });

  try {
    const payload = jwt.verify(token, JWT_SECRET);
    const user = await findById(payload.id);
    if (!user) return res.status(401).json({ message: 'Usuario no encontrado' });
    // Exponer datos mínimos
    req.user = { id: user.id, name: user.name, email: user.email };
    next();
  } catch (err) {
    return res.status(401).json({ message: 'No autorizado: token requerido' });
  }
};
