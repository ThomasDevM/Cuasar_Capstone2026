import { useState, type FormEvent } from "react";
import { useAuth } from "../auth";
<<<<<<< HEAD
import { Alerta, ClaveInput } from "../ui";
=======
<<<<<<< HEAD
import { Alerta, ClaveInput } from "../ui";
=======
import { Alerta } from "../ui";
>>>>>>> f5696ef1b817b1f8a864eb05e536ce0d12149e83
>>>>>>> 21a3e54e1641d512fe48dfa3ac73d96c91a24b80

export default function Login() {
  const { login } = useAuth();
  const [username, setU] = useState(""), [password, setP] = useState(""), [error, setError] = useState(""), [cargando, setC] = useState(false);
  async function enviar(e: FormEvent) {
    e.preventDefault(); setError(""); setC(true);
    try { await login(username.trim(), password); } catch (err: any) { setError(err.message); } finally { setC(false); }
  }
  return (
    <div className="login-fondo">
      <div className="login">
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> 21a3e54e1641d512fe48dfa3ac73d96c91a24b80
        <h1 className="login-logo"><img src="/logo-deva.png" alt="Deva Aesthetic House" /></h1>
        <form onSubmit={enviar}>
          <Alerta>{error}</Alerta>
          <label className="campo"><span>Usuario</span><input type="text" value={username} onChange={(e) => setU(e.target.value)} autoComplete="username" autoCapitalize="none" spellCheck={false} autoFocus required /></label>
          <label className="campo"><span>Clave</span><ClaveInput value={password} onChange={setP} autoComplete="current-password" required /></label>
<<<<<<< HEAD
=======
=======
        <h1>Deva</h1><div className="sub">Aesthetic House</div>
        <form onSubmit={enviar}>
          <Alerta>{error}</Alerta>
          <label className="campo"><span>Usuario</span><input type="text" value={username} onChange={(e) => setU(e.target.value)} autoComplete="username" autoFocus required /></label>
          <label className="campo"><span>Clave</span><input type="password" value={password} onChange={(e) => setP(e.target.value)} autoComplete="current-password" required /></label>
>>>>>>> f5696ef1b817b1f8a864eb05e536ce0d12149e83
>>>>>>> 21a3e54e1641d512fe48dfa3ac73d96c91a24b80
          <button className="btn" disabled={cargando}>{cargando ? "Ingresando…" : "Ingresar"}</button>
        </form>
        <small>Sistema interno de gestión · v1.0</small>
      </div>
    </div>
  );
}
