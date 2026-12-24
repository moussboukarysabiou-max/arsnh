import { Pool } from "jsr:@db/postgres@^0";

const ALLOWED_ORIGIN = "https://moussboukarysabiou-max.github.io";
const databaseUrl = Deno.env.get("SUPABASE_DB_URL");
const pool = databaseUrl ? new Pool(databaseUrl, 1) : null;

function headersFor(req: Request): Headers {
  const headers = new Headers({
    "Content-Type": "application/json; charset=utf-8",
    "Cache-Control": "no-store",
    "Vary": "Origin",
    "Access-Control-Allow-Methods": "GET, OPTIONS",
    "Access-Control-Allow-Headers": "authorization, apikey, x-client-info, content-type"
  });
  if (req.headers.get("origin") === ALLOWED_ORIGIN) {
    headers.set("Access-Control-Allow-Origin", ALLOWED_ORIGIN);
  }
  return headers;
}

function json(req: Request, status: number, body: Record<string, unknown>) {
  return new Response(JSON.stringify(body), {
    status,
    headers: headersFor(req)
  });
}

Deno.serve(async (req: Request) => {
  const origin = req.headers.get("origin");

  if (origin && origin !== ALLOWED_ORIGIN) {
    return json(req, 403, {
      status: "error",
      message: "Origine non autorisée."
    });
  }

  if (req.method === "OPTIONS") {
    return new Response("ok", {
      status: 200,
      headers: headersFor(req)
    });
  }

  if (req.method !== "GET") {
    return json(req, 405, {
      status: "error",
      message: "Méthode non autorisée."
    });
  }

  if (!pool) {
    return json(req, 503, {
      status: "error",
      message: "Connexion à la base non configurée."
    });
  }

  let connection;

  try {
    connection = await pool.connect();

    const result = await connection.queryObject<{
      countries_referenced: number;
      indicators_documented: number;
      datasets_validated: number;
      observations_validated: number;
    }>`
      SELECT
        (SELECT COUNT(*)::int FROM oain.countries WHERE is_active = true) AS countries_referenced,
        (SELECT COUNT(*)::int FROM oain.indicators WHERE is_active = true) AS indicators_documented,
        (SELECT COUNT(*)::int FROM oain.datasets WHERE dataset_status = 'validated') AS datasets_validated,
        (SELECT COUNT(*)::int FROM oain.observations
          WHERE validation_status = 'validated' AND value_status = 'available') AS observations_validated
    `;

    const counts = result.rows[0];
    if (!counts) {
      throw new Error("La requête de synthèse n'a retourné aucune ligne.");
    }

    return json(req, 200, {
      status: "ok",
      generated_at: new Date().toISOString(),
      summary: {
        countries_referenced: Number(counts.countries_referenced),
        indicators_documented: Number(counts.indicators_documented),
        datasets_validated: Number(counts.datasets_validated),
        observations_validated: Number(counts.observations_validated)
      },
      methodology:
        "Les compteurs décrivent le référentiel et les enregistrements validés. Ils ne constituent pas des estimations nutritionnelles. Aucune valeur manquante n'est convertie en zéro."
    });

  } catch (error) {
    console.error("OAIN public dashboard error:", error);
    return json(req, 503, {
      status: "error",
      message: "Lecture du service OAIN DATA indisponible."
    });
  } finally {
    connection?.release();
  }
});
