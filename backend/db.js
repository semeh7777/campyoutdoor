// Importe le module mysql2 avec support des promesses
const mysql = require('mysql2/promise');
// Charge les variables d'environnement depuis .env
require('dotenv').config();

// Crée un pool de connexions MySQL
const pool = mysql.createPool({
  // Hôte de la base de données
  host: process.env.DB_HOST,
  // Utilisateur de la base de données
  user: process.env.DB_USER,
  // Mot de passe de la base de données
  password: process.env.DB_PASSWORD,
  // Nom de la base de données
  database: process.env.DB_NAME,
  // Attend les connexions
  waitForConnections: true,
  // Limite de connexions
  connectionLimit: 10,
  // Limite de file d'attente
  queueLimit: 0
});

// Exporte le pool pour utilisation dans d'autres modules
module.exports = pool;
