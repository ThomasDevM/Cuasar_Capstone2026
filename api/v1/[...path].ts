// Punto de entrada serverless para Vercel: expone la misma API Express (/api/v1/*).
// Requiere DATABASE_URL (PostgreSQL externo, p. ej. Neon) y JWT_SECRET; el almacenamiento local de Vercel no persiste.
import type { IncomingMessage, ServerResponse } from "node:http";
import { createApp } from "../../backend/src/app.js";
import { createDb } from "../../backend/src/db.js";
import { seedBase, seedDemo } from "../../backend/src/seed.js";
import { config } from "../../backend/src/config.js";

let listo: Promise<ReturnType<typeof createApp>> | undefined;
async function iniciar() {
  if (!config.databaseUrl) throw new Error("Falta DATABASE_URL: en Vercel los datos deben guardarse en un PostgreSQL externo");
  const db = await createDb({ url: config.databaseUrl });
  await seedBase(db);
  if (config.seedDemo) await seedDemo(db);
  return createApp(db);
}

export default async function handler(req: IncomingMessage, res: ServerResponse) {
  try {
    const app = await (listo ??= iniciar().catch((e) => { listo = undefined; throw e; }));
    app(req as any, res as any);
  } catch (e: any) {
    console.error("[vercel] error al iniciar", e);
    res.statusCode = 500; res.setHeader("Content-Type", "application/json");
    res.end(JSON.stringify({ error: "El servidor no pudo iniciar: revise DATABASE_URL y JWT_SECRET" }));
  }
}
