// Deja las claves de Sandra y del profesional en "Deva2026!" (claves por defecto) sin borrar datos.
// Se ejecuta dentro del contenedor de la aplicacion con claves-default.bat. Al ingresar, el sistema pide cambiarlas.
import bcrypt from "bcryptjs";
import pg from "pg";
const CLAVE = "Deva2026!";
const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL });
try {
  const h = await bcrypt.hash(CLAVE, 10);
  const r = await pool.query(
    "UPDATE usuarios SET password_hash=$1, debe_cambiar_clave=TRUE, intentos_fallidos=0, bloqueado_hasta=NULL, activo=TRUE WHERE lower(username)=ANY($2) RETURNING username",
    [h, ["sandra", (process.env.PROFESIONAL_USER || "profesional").toLowerCase()]]);
  const todos = (await pool.query("SELECT username, rol FROM usuarios ORDER BY id")).rows;
  console.log("RESTABLECIDOS: " + (r.rows.map((x) => x.username).join(", ") || "ninguno"));
  console.log("USUARIOS EN EL SISTEMA: " + todos.map((x) => `${x.username} (${x.rol})`).join(", "));
} finally { await pool.end(); }
