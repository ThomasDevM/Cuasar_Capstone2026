import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import { BrowserRouter } from "react-router-dom";
import App from "./App";
import { AuthProvider } from "./auth";
import { ToastProvider } from "./ui";
import "./styles.css";

// onFocus global: al entrar a casi cualquier campo (texto, número, teléfono, búsqueda, correo, clave y áreas de texto)
// se selecciona su contenido, así se puede sobrescribir de inmediato. Quedan fuera casillas, opciones, fechas y campos de solo lectura.
const SELECCIONABLES = new Set(["text", "number", "tel", "search", "email", "url", "password"]);
document.addEventListener("focusin", (e) => {
  const el = e.target;
  const campo = el instanceof HTMLTextAreaElement || (el instanceof HTMLInputElement && SELECCIONABLES.has(el.type));
  if (campo && !el.readOnly && !el.disabled && el.value) {
    requestAnimationFrame(() => { if (document.activeElement === el) el.select(); });   // evita que el clic deshaga la selección
  }
});

createRoot(document.getElementById("root")!).render(
  <StrictMode><BrowserRouter><AuthProvider><ToastProvider><App /></ToastProvider></AuthProvider></BrowserRouter></StrictMode>,
);
