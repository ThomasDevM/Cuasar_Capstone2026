import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import { BrowserRouter } from "react-router-dom";
import App from "./App";
import { AuthProvider } from "./auth";
import { ToastProvider } from "./ui";
import "./styles.css";

// onFocus global: al entrar a un campo de texto, número, teléfono o búsqueda se selecciona su contenido
// (se puede sobrescribir de inmediato). No aplica a áreas de texto, claves, fechas ni casillas.
const SELECCIONABLES = new Set(["text", "number", "tel", "search", "email", "url"]);
document.addEventListener("focusin", (e) => {
  const el = e.target;
  if (el instanceof HTMLInputElement && SELECCIONABLES.has(el.type) && !el.readOnly && el.value) {
    requestAnimationFrame(() => { if (document.activeElement === el) el.select(); });   // evita que el clic deshaga la selección
  }
});

createRoot(document.getElementById("root")!).render(
  <StrictMode><BrowserRouter><AuthProvider><ToastProvider><App /></ToastProvider></AuthProvider></BrowserRouter></StrictMode>,
);
