<<<<<<< HEAD
import { createContext, useCallback, useContext, useEffect, useLayoutEffect, useRef, useState, type InputHTMLAttributes, type ReactNode } from "react";
=======
<<<<<<< HEAD
import { createContext, useCallback, useContext, useEffect, useLayoutEffect, useRef, useState, type InputHTMLAttributes, type ReactNode } from "react";
=======
import { createContext, useCallback, useContext, useEffect, useRef, useState, type ReactNode } from "react";
>>>>>>> f5696ef1b817b1f8a864eb05e536ce0d12149e83
>>>>>>> 21a3e54e1641d512fe48dfa3ac73d96c91a24b80
import { ESTADOS } from "./api";

/* ---------- Avisos ---------- */
const ToastCtx = createContext<(m: string, tipo?: "ok" | "error") => void>(() => {});
export const useToast = () => useContext(ToastCtx);
export function ToastProvider({ children }: { children: ReactNode }) {
  const [items, setItems] = useState<{ id: number; m: string; tipo: string }[]>([]);
  const push = useCallback((m: string, tipo: "ok" | "error" = "ok") => {
    const id = Date.now() + Math.random(); setItems((x) => [...x, { id, m, tipo }]);
    setTimeout(() => setItems((x) => x.filter((i) => i.id !== id)), 4200);
  }, []);
  return <ToastCtx.Provider value={push}>{children}<div className="toasts" role="status">{items.map((i) => <div key={i.id} className={`toast toast-${i.tipo}`}>{i.m}</div>)}</div></ToastCtx.Provider>;
}

/* ---------- Carga de datos ---------- */
export function useData<T>(fn: () => Promise<T>, deps: unknown[] = []) {
  const [data, setData] = useState<T | null>(null);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);
  const [tick, setTick] = useState(0);
  useEffect(() => {
    let vivo = true; setLoading(true);
    fn().then((d) => { if (vivo) { setData(d); setError(""); } }).catch((e) => vivo && setError(e.message)).finally(() => vivo && setLoading(false));
    return () => { vivo = false; };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [...deps, tick]);
  return { data, error, loading, reload: () => setTick((t) => t + 1), setData };
}

/* ---------- Componentes base ---------- */
export function Modal({ titulo, onClose, children, ancho = 560 }: { titulo: string; onClose(): void; children: ReactNode; ancho?: number }) {
  useEffect(() => { const k = (e: KeyboardEvent) => e.key === "Escape" && onClose(); window.addEventListener("keydown", k); return () => window.removeEventListener("keydown", k); }, [onClose]);
  return (
    <div className="modal-fondo" onMouseDown={(e) => e.target === e.currentTarget && onClose()}>
      <div className="modal" style={{ maxWidth: ancho }} role="dialog" aria-modal="true" aria-label={titulo}>
        <div className="modal-cab"><h3>{titulo}</h3><button className="btn-icono" onClick={onClose} aria-label="Cerrar">×</button></div>
        <div className="modal-cuerpo">{children}</div>
      </div>
    </div>
  );
}
<<<<<<< HEAD
export const Campo = ({ label, children, ancho, error }: { label: string; children: ReactNode; ancho?: boolean; error?: string }) => <label className={`campo${ancho ? " ancho" : ""}${error ? " con-error" : ""}`}><span>{label}</span>{children}{error && <small className="error-campo" role="alert">{error}</small>}</label>;
=======
<<<<<<< HEAD
export const Campo = ({ label, children, ancho, error }: { label: string; children: ReactNode; ancho?: boolean; error?: string }) => <label className={`campo${ancho ? " ancho" : ""}${error ? " con-error" : ""}`}><span>{label}</span>{children}{error && <small className="error-campo" role="alert">{error}</small>}</label>;
=======
export const Campo = ({ label, children, ancho }: { label: string; children: ReactNode; ancho?: boolean }) => <label className={`campo${ancho ? " ancho" : ""}`}><span>{label}</span>{children}</label>;
>>>>>>> f5696ef1b817b1f8a864eb05e536ce0d12149e83
>>>>>>> 21a3e54e1641d512fe48dfa3ac73d96c91a24b80
export const Alerta = ({ children, tipo = "error" }: { children?: ReactNode; tipo?: "error" | "ok" | "info" }) => (children ? <div className={`alerta alerta-${tipo}`} role="alert">{children}</div> : null);
export const Insignia = ({ estado }: { estado: string }) => <span className={`insignia est-${estado}`}>{ESTADOS[estado] ?? estado}</span>;
export const Cargando = () => <div className="cargando">Cargando…</div>;
export const Vacio = ({ children }: { children: ReactNode }) => <p className="vacio">{children}</p>;
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> 21a3e54e1641d512fe48dfa3ac73d96c91a24b80
// Primera opción de un <select>: evita que una lista vacía parezca un error.
export const opcionInicial = (lista: unknown[] | null, vacio: string) => (lista === null ? "Cargando…" : lista.length ? "Seleccione…" : vacio);
export const SinOpciones = ({ children }: { children: ReactNode }) => <small className="sin-opciones">{children}</small>;

/* ---------- Clave con botón para mostrarla u ocultarla ---------- */
export function ClaveInput({ value, onChange, autoComplete, required, minLength, autoFocus }: { value: string; onChange(v: string): void; autoComplete?: string; required?: boolean; minLength?: number; autoFocus?: boolean }) {
  const [ver, setVer] = useState(false);
  return (
    <div className="clave">
      <input type={ver ? "text" : "password"} value={value} onChange={(e) => onChange(e.target.value)} autoComplete={autoComplete} required={required} minLength={minLength} autoFocus={autoFocus} />
      {/* onMouseDown evita que el clic le quite el foco a la clave: así Enter sigue enviando el formulario */}
      <button type="button" onMouseDown={(e) => e.preventDefault()} onClick={() => setVer(!ver)} aria-label={ver ? "Ocultar clave" : "Mostrar clave"} title={ver ? "Ocultar clave" : "Mostrar clave"}>
        <svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
          <path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z" /><circle cx="12" cy="12" r="3" />{ver && <path d="M3 3l18 18" />}
        </svg>
      </button>
    </div>
  );
}

/* ---------- Campo de solo dígitos con formato (montos y celular) ---------- */
// Al reformatear mantiene el cursor en su lugar y deja borrar "a través" de espacios o puntos.
type EntradaDigitosProps = {
  digitos: string; formatear(d: string): string; alCambiar(d: string): void;
  limpiar(d: string): string | null;          // null = no aceptar lo escrito (por ejemplo, supera el largo)
  rechazar?(d: string): boolean; onRechazo?(): void;
} & Omit<InputHTMLAttributes<HTMLInputElement>, "value" | "onChange" | "onKeyDown">;
const digitosAntes = (s: string, pos: number) => s.slice(0, pos).replace(/\D/g, "").length;
function EntradaDigitos({ digitos, formatear, alCambiar, limpiar, rechazar, onRechazo, ...resto }: EntradaDigitosProps) {
  const ref = useRef<HTMLInputElement>(null), cursor = useRef<number | null>(null);
  const texto = formatear(digitos);
  useLayoutEffect(() => {
    const el = ref.current; if (cursor.current === null || !el || document.activeElement !== el) return;
    let n = cursor.current, i = 0;
    while (i < texto.length && n > 0) { if (/\d/.test(texto[i])) n--; i++; }
    el.setSelectionRange(i, i); cursor.current = null;
  });
  const emitir = (d: string, c: number) => { cursor.current = Math.min(c, d.length); alCambiar(d); };
  return (
    <input ref={ref} type="text" inputMode="numeric" {...resto} value={texto}
      onChange={(e) => {
        const raw = e.target.value, borra = ((e.nativeEvent as InputEvent).inputType ?? "").startsWith("delete");
        const d = limpiar(raw.replace(/\D/g, ""));
        if (d === null || (!borra && rechazar?.(d))) { if (d !== null) onRechazo?.(); return; }
        emitir(d, digitosAntes(raw, e.target.selectionStart ?? raw.length));
      }}
      onKeyDown={(e) => {
        const a = e.currentTarget.selectionStart ?? 0;
        if (a !== e.currentTarget.selectionEnd) return;
        if (e.key === "Backspace" && a > 0 && /\D/.test(texto[a - 1])) {
          e.preventDefault(); const k = digitosAntes(texto, a); if (k > 0) emitir(digitos.slice(0, k - 1) + digitos.slice(k), k - 1);
        } else if (e.key === "Delete" && a < texto.length && /\D/.test(texto[a])) {
          e.preventDefault(); const k = digitosAntes(texto, a); emitir(digitos.slice(0, k) + digitos.slice(k + 1), k);
        }
      }} />
  );
}

/* ---------- Monto en pesos: "$" fijo y puntos de miles; el valor guardado son solo dígitos ---------- */
export function MontoCLP({ value, onChange, required, etiqueta, ancho }: { value: string; onChange(v: string): void; required?: boolean; etiqueta?: string; ancho?: number }) {
  return (
    <div className="prefijo" style={ancho ? { width: ancho } : undefined}>
      <span aria-hidden="true">$</span>
      <EntradaDigitos aria-label={etiqueta} required={required} digitos={String(value ?? "").replace(/\D/g, "")} alCambiar={onChange}
        formatear={(d) => (d ? Number(d).toLocaleString("es-CL") : "")}
        limpiar={(d) => d.replace(/^0+(?=\d)/, "").slice(0, 9)} />
    </div>
  );
}

/* ---------- Celular chileno: +56 fijo; se escribe el 9 y los 8 dígitos que siguen ---------- */
const localDe = (v: string) => (v.startsWith("+56") ? v.slice(3) : v).replace(/\D/g, "").slice(0, 9);
const agrupar = (d: string) => [d.slice(0, 1), d.slice(1, 5), d.slice(5, 9)].filter(Boolean).join(" ");
export const celularValido = (v: string) => !v || /^\+56 9 \d{4} \d{4}$/.test(v);
export function CelularCL({ value, onChange, onBlur }: { value: string; onChange(v: string): void; onBlur?(): void }) {
  const [aviso, setAviso] = useState(false);
  const d = localDe(value);
  return (<>
    <div className="prefijo">
      <span aria-hidden="true">+56</span>
      <EntradaDigitos type="tel" autoComplete="tel-national" aria-label="Celular: 9 y 8 dígitos" placeholder="9 1234 5678" digitos={d} formatear={agrupar} onBlur={onBlur}
        alCambiar={(n) => { setAviso(false); onChange(n ? `+56 ${agrupar(n)}` : ""); }}
        limpiar={(n) => (n.length > 9 && n.startsWith("56") ? n.slice(2) : n).slice(0, 9)}   // acepta pegar "+56 9…"; nunca más de 9
        rechazar={(n) => n.length > 0 && n[0] !== "9"} onRechazo={() => setAviso(true)} />
    </div>
    {aviso && <small className="sin-opciones" role="alert">El celular debe empezar con 9.</small>}
  </>);
}
<<<<<<< HEAD
=======
=======
>>>>>>> f5696ef1b817b1f8a864eb05e536ce0d12149e83
>>>>>>> 21a3e54e1641d512fe48dfa3ac73d96c91a24b80
export function Pestanas({ items, activa, onChange }: { items: [string, string][]; activa: string; onChange(k: string): void }) {
  return <div className="pestanas" role="tablist">{items.map(([k, t]) => <button key={k} role="tab" aria-selected={activa === k} className={activa === k ? "activa" : ""} onClick={() => onChange(k)}>{t}</button>)}</div>;
}
export function Metrica({ titulo, valor, nota, tono }: { titulo: string; valor: ReactNode; nota?: string; tono?: "alerta" }) {
  return <div className={`metrica${tono ? " " + tono : ""}`}><h4>{titulo}</h4><p>{valor}</p>{nota && <small>{nota}</small>}</div>;
}

/* ---------- Firma digital (canvas táctil) ---------- */
export function Firma({ onChange }: { onChange(dataUrl: string | null): void }) {
  const ref = useRef<HTMLCanvasElement>(null);
  const estado = useRef({ dibujando: false, trazos: 0 });
  const pos = (e: React.PointerEvent) => { const c = ref.current!, r = c.getBoundingClientRect(); return { x: (e.clientX - r.left) * (c.width / r.width), y: (e.clientY - r.top) * (c.height / r.height) }; };
  const ctx = () => { const c = ref.current!.getContext("2d")!; c.lineWidth = 2.4; c.lineCap = "round"; c.lineJoin = "round"; c.strokeStyle = "#2B2233"; return c; };
  const limpiar = () => { const c = ref.current!; c.getContext("2d")!.clearRect(0, 0, c.width, c.height); estado.current.trazos = 0; onChange(null); };
  return (
    <div>
      <canvas ref={ref} width={640} height={200} className="firma" aria-label="Recuadro de firma"
        onPointerDown={(e) => { e.currentTarget.setPointerCapture(e.pointerId); estado.current.dibujando = true; const p = pos(e), c = ctx(); c.beginPath(); c.moveTo(p.x, p.y); }}
        onPointerMove={(e) => { if (!estado.current.dibujando) return; const p = pos(e), c = ctx(); c.lineTo(p.x, p.y); c.stroke(); estado.current.trazos++; }}
        onPointerUp={() => { estado.current.dibujando = false; onChange(estado.current.trazos > 5 ? ref.current!.toDataURL("image/png") : null); }} />
      <button type="button" className="btn-sec chico" onClick={limpiar}>Limpiar firma</button>
    </div>
  );
}
