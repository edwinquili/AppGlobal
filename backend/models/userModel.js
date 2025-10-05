// models/userModel.js
const fs = require('fs').promises;
const path = require('path');

const filePath = path.join(__dirname, '..', 'data', 'users.json');

// Aseguramos que el archivo existe
//  si no, lo creamos con un array vacío
async function ensureFile() {
  try {
    await fs.access(filePath);
  } catch (err) {
    // si no existe, crear carpeta y archivo
    await fs.mkdir(path.dirname(filePath), { recursive: true });
    await fs.writeFile(filePath, '[]', 'utf8');
  }
}

// Leemos todos los usuarios del archivo JSON
// y devolvemos un array
async function readUsers() {
  await ensureFile();
  const raw = await fs.readFile(filePath, 'utf8');
  return JSON.parse(raw || '[]');
}
// Escribimos el array de usuarios en el archivo JSON
async function writeUsers(users) {
  await fs.writeFile(filePath, JSON.stringify(users, null, 2), 'utf8');
}
// Buscamos un usuario por su email
async function findByEmail(email) {
  const users = await readUsers();
  return users.find(u => u.email === email);
}
// Buscamos un usuario por su ID
async function findById(id) {
  const users = await readUsers();
  return users.find(u => u.id === id);
}
// Añadimos un nuevo usuario al archivo JSON
async function addUser(user) {
  const users = await readUsers();

  // aquí forzamos que siempre tenga los campos nuevos
  const newUser = {
    id: user.id || Date.now().toString(),
    name: user.name,
    email: user.email,
    password: user.password, // encriptado desde el controller
    universidad: user.universidad || "",
    carrera: user.carrera || "",
    telefono: user.telefono || "",
    createdAt: new Date().toISOString(),
  };
  // Añadimos el nuevo usuario al array y guardamos
  // Push sirve para añadir al final del array
  users.push(newUser);
  await writeUsers(users);
  return newUser;
}
// Exportamos las funciones
module.exports = {
  readUsers,
  writeUsers,
  findByEmail,
  findById,
  addUser,
};
