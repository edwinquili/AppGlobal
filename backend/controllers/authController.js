// controllers/authController.js
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
require("dotenv").config();

// Simulamos una base de datos con un array en memoria
const { findByEmail, addUser } = require("../models/userModel");

const JWT_SECRET = process.env.JWT_SECRET;
const TOKEN_EXPIRATION = process.env.TOKEN_EXPIRATION || "1h";

// Registro de usuario
// Login de usuario
// Obtener datos del usuario autenticado
async function register(req, res) {
  try {
    const { name, email, password, universidad, carrera, telefono } = req.body;
    if (!name || !email || !password) {
      return res.status(400).json({ message: "Faltan campos obligatorios" });
    }

    const existing = await findByEmail(email);
    if (existing) {
      return res.status(400).json({ message: "El correo ya está en uso" });
    }

    const salt = await bcrypt.genSalt(10);
    const hashed = await bcrypt.hash(password, salt);
    // Guardamos los nuevos campos en el usuario
    // universidad, carrera y telefono son opcionales y pueden ser null
    const user = {
      id: Date.now().toString(),
      name,
      email,
      password: hashed,
      universidad: universidad || null,
      carrera: carrera || null,
      telefono: telefono || null,
      createdAt: new Date().toISOString(),
    };

    await addUser(user);
    const { password: _p, ...userSafe } = user;
    return res.status(201).json({ user: userSafe });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: "Error del servidor" });
  }
}

// Login de usuario
// Devolvemos token JWT y datos del usuario (sin password)
async function login(req, res) {
  try {
    const { email, password } = req.body;
    if (!email || !password) {
      return res.status(400).json({ message: "Faltan campos" });
    }

    const user = await findByEmail(email);
    if (!user) {
      return res.status(401).json({ message: "Credenciales inválidas" });
    }

    const match = await bcrypt.compare(password, user.password);
    if (!match) {
      return res.status(401).json({ message: "Credenciales inválidas" });
    }

    const token = jwt.sign({ id: user.id, email: user.email }, JWT_SECRET, {
      expiresIn: TOKEN_EXPIRATION,
    });

    // devolvemos también los campos nuevos
    return res.json({
      token,
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        universidad: user.universidad,
        carrera: user.carrera,
        telefono: user.telefono,
      },
    });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: "Error del servidor" });
  }
}

// Obtener datos del usuario autenticado
// req.user viene del middleware de autenticación
function me(req, res) {
  return res.json({ user: req.user });
}

module.exports = { register, login, me };
