import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "https://moussboukarysabiou-max.github.io",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "GET, OPTIONS",
  "Content-Type": "application/json; charset=utf-8",
  "Cache-Control": "no-store"
};

function json(status: number, body: Record<string, unknown>) {
  return new Response(JSON.stringify(body), { status, headers: corsHeaders });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "GET") {
    return json(405, { status: "error", message: "Méthode non autorisée." });
  }

  const origin = req.headers.get("origin");
  if (origin !== "https://moussboukarysabiou-max.github.io") {
    return json(403, { status: "error", message: "Origine non autorisée." });
  }

  const expectedAnonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const suppliedApiKey = req.headers.get("apikey");
  if (!expectedAnonKey || suppliedApiKey !== expectedAnonKey) {
    return json(401, { status: "error", message: "Clé publique API absente ou invalide." });
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!supabaseUrl || !serviceRoleKey) {
    return json(503, { status: "error", message: "Configuration serveur incomplète." });
  }

  try {
    const db = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false, autoRefreshToken: false },
      db: { schema: "oain" }
    });

    const [countries, indicators, datasets, observations] = await Promise.all([
      db.from("countries").select("country_id", { count: "exact", head: true }).eq("is_active", true),
      db.from("indicators").select("indicator_id", { count: "exact", head: true }).eq("is_active", true),
      db.from("datasets").select("dataset_id", { count: "exact", head: true }).eq("dataset_status", "validated"),
      db.from("observations").select("observation_id", { count: "exact", head: true })
        .eq("validation_status", "validated").eq("value_status", "available")
    ]);

    const errors = [countries.error, indicators.error, datasets.error, observations.error].filter(Boolean);
    if (errors.length) {
      console.error("OAIN dashboard query error:", errors);
      return json(503, { status: "error", message: "Lecture des indicateurs indisponible." });
    }

    return json(200, {
      status: "ok",
      generated_at: new Date().toISOString(),
      summary: {
        countries_referenced: countries.count ?? 0,
        indicators_documented: indicators.count ?? 0,
        datasets_validated: datasets.count ?? 0,
        observations_validated: observations.count ?? 0
      },
      methodology: "Seuls les jeux de données au statut validated et les observations validated avec value_status=available sont comptabilisés. Les valeurs nulles ne sont jamais transformées en zéro."
    });
  } catch (error) {
    console.error("OAIN dashboard unexpected error:", error);
    return json(500, { status: "error", message: "Erreur interne du service OAIN DATA." });
  }
});
