// server.js
require('dotenv').config();
const express = require('express');
const cors = require('cors');
// Rutas de autenticación y usuario
const authRoutes = require('./routes/auth');
// sirve para leer variables de entorno desde un archivo .env
const app = express();
const PORT = process.env.PORT || 3000;
// Middleware globales 
app.use(cors());
app.use(express.json());

// Rutas
app.use('/api/auth', authRoutes);

app.get('/', (req, res) => res.send('API backend funcionando ✅'));

// Escuchar en 0.0.0.0 para que pueda aceptar conexiones de otros dispositivos
app.listen(PORT, '0.0.0.0', () => {
  console.log(`Servidor corriendo en http://localhost:${PORT}`);
});