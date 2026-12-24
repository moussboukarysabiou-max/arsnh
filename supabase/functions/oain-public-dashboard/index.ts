import { Pool } from "jsr:@db/postgres@^0";

const ALLOWED_ORIGIN = "https://moussboukarysabiou-max.github.io";
const corsHeaders = {
  "Access-Control-Allow-Origin": ALLOWED_ORIGIN,
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "GET, OPTIONS",
  "Vary": "Origin",
  "Content-Type": "application/json; charset=utf-8",
  "Cache-Control": "no-store"
};

function json(status: number, body: Record<string, unknown>) {
  return new Response(JSON.stringify(body), { status, headers: corsHeaders });
}

const databaseUrl = Deno.env.get("SUPABASE_DB_URL");
const pool = databaseUrl ? new Pool(databaseUrl, 1, true) : null;

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { status: 200, headers: corsHeaders });
  }
  if (req.method !== "GET") {
    return json(405, { status: "error", message: "Méthode non autorisée." });
  }
  if (req.headers.get("origin") !== ALLOWED_ORIGIN) {
    return json(403, { status: "error", message: "Origine non autorisée." });
  }
  if (!pool) {
    return json(503, { status: "error", message: "Connexion à la base non configurée." });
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
    if (!counts) throw new Error("La requête de synthèse n'a retourné aucune ligne.");

    return json(200, {
      status: "ok",
      generated_at: new Date().toISOString(),
      summary: {
        countries_referenced: Number(counts.countries_referenced),
        indicators_documented: Number(counts.indicators_documented),
        datasets_validated: Number(counts.datasets_validated),
        observations_validated: Number(counts.observations_validated)
      },
      methodology: "Les compteurs décrivent le référentiel et les enregistrements validés. Ils ne constituent pas des estimations nutritionnelles. Aucune valeur manquante n'est convertie en zéro."
    });
  } catch (error) {
    console.error("OAIN public dashboard error:", error);
    return json(503, { status: "error", message: "Lecture du service OAIN DATA indisponible." });
  } finally {
    connection?.release();
  }
});
