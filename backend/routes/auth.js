const express = require('express');
const router = express.Router();
const { register, login, me } = require('../controllers/authController');
const authMiddleware = require('../middleware/authMiddleware');

// Rutas de autenticación que usan el controlador
// y el middleware de autenticación
router.post('/register', register);
router.post('/login', login);
router.get('/me', authMiddleware, me);

// Exportamos el router
module.exports = router;


