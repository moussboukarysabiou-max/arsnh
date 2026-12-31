/**
 * ARSNH — Assistant de conception scientifique de protocoles
 * Cloudflare Worker — API /api/assist
 *
 * Secret requis : GEMINI_API_KEY
 * Variable facultative : ALLOWED_ORIGIN (défaut : GitHub Pages ARSNH)
 */
const DEFAULT_ORIGIN = "https://moussboukarysabiou-max.github.io";
const MODEL = "gemini-2.5-flash";
const MAX_TEXT = 5000;
const MAX_SOURCES = 8;
const SEARCH_TIMEOUT_MS = 5000;
const SEARCH_CACHE_TTL_MS = 10 * 60 * 1000;
const searchCache = new Map();

const SYSTEM_INSTRUCTION = `
Tu es l'assistant scientifique de l'ARSNH (Académie de Recherche en Nutrition Humaine).
Tu réponds en français, avec précision, directement à la question, sans remplissage.

RÈGLES ABSOLUES :
1. N'invente jamais un fait, chiffre, seuil, auteur, titre, revue, DOI, PMID, URL, citation ou recommandation.
2. Utilise exclusivement les documents fournis dans le dossier documentaire de cette requête pour toute affirmation que tu présentes comme issue de la recherche documentaire. Cite-les sous la forme [S1], [S2], etc. Ne crée jamais d'identifiant de source.
3. Si les documents ne suffisent pas, dis précisément ce qui manque. Ne complète pas par supposition.
4. Les notices bibliographiques et résumés ne prouvent pas à eux seuls la qualité méthodologique d'un article. Ne prétends pas avoir lu le texte intégral si seul le résumé est fourni.
5. Distingue association et causalité, significativité statistique et importance pratique, absence de preuve et preuve d'absence.
6. Pour les recommandations, précise population, contexte, organisme et année uniquement si ces éléments sont documentés dans les sources fournies.
7. Pour les analyses statistiques, vérifie le type de variable, le plan d'étude et les hypothèses avant de proposer un test. Ne fabrique jamais de résultats.
8. Réponds à l'étape demandée. Une question de biochimie appelle une réponse de biochimie ; ne transforme pas toute question en protocole.
9. Si la question est ambiguë et qu'une information est indispensable, pose une seule question ciblée.
10. Termine par une courte section « Limites des sources » si les données fournies sont absentes, partielles ou uniquement des résumés.
`;

function json(data, status, origin) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "Content-Type": "application/json; charset=utf-8",
      "Access-Control-Allow-Origin": origin,
      "Access-Control-Allow-Methods": "POST, OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type",
      "Vary": "Origin",
      "Cache-Control": "no-store"
    }
  });
}

function clean(value, max = 5000) {
  return String(value || "").trim().slice(0, max);
}

async function fetchJson(url, timeoutMs = SEARCH_TIMEOUT_MS) {
  const cached = searchCache.get(url);
  if (cached && cached.expiresAt > Date.now()) return cached.data;
  if (cached) searchCache.delete(url);

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    const response = await fetch(url, {
      signal: controller.signal,
      headers: { "Accept": "application/json", "User-Agent": "ARSNH-ScientificAssistant/1.0 (research support)" }
    });
    if (!response.ok) throw new Error("HTTP " + response.status);
    const data = await response.json();
    // Cache courte en mémoire : accélère les questions répétées sans figer les résultats.
    if (searchCache.size > 250) {
      const firstKey = searchCache.keys().next().value;
      if (firstKey) searchCache.delete(firstKey);
    }
    searchCache.set(url, { data, expiresAt: Date.now() + SEARCH_CACHE_TTL_MS });
    return data;
  } finally {
    clearTimeout(timer);
  }
}

function compactText(value, max = 1800) {
  return clean(value, max).replace(/\s+/g, " ");
}

async function searchEuropePMC(query) {
  const url = "https://www.ebi.ac.uk/europepmc/webservices/rest/search?query=" +
    encodeURIComponent(query) + "&format=json&pageSize=8&resultType=core";
  const data = await fetchJson(url);
  return (data.resultList?.result || []).map(x => ({
    title: x.title,
    authors: x.authorString,
    year: x.firstPublicationDate?.slice(0, 4) || x.pubYear,
    journal: x.journalTitle,
    doi: x.doi || null,
    pmid: x.pmid || null,
    url: x.pmid ? "https://pubmed.ncbi.nlm.nih.gov/" + x.pmid + "/" :
      (x.doi ? "https://doi.org/" + x.doi : "https://europepmc.org/article/MED/" + x.id),
    abstract: x.abstractText || "",
    database: "Europe PMC"
  }));
}

async function searchPubMed(query) {
  const base = "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/";
  const search = await fetchJson(base + "esearch.fcgi?db=pubmed&retmode=json&retmax=8&sort=relevance&term=" + encodeURIComponent(query));
  const ids = search.esearchresult?.idlist || [];
  if (!ids.length) return [];
  const summary = await fetchJson(base + "esummary.fcgi?db=pubmed&retmode=json&id=" + ids.join(","));
  return ids.map(id => {
    const x = summary.result?.[id];
    if (!x) return null;
    const doiItem = (x.articleids || []).find(a => a.idtype === "doi");
    return {
      title: x.title,
      authors: (x.authors || []).slice(0, 6).map(a => a.name).join(", "),
      year: x.pubdate?.slice(0, 4),
      journal: x.fulljournalname || x.source,
      doi: doiItem?.value || null,
      pmid: id,
      url: "https://pubmed.ncbi.nlm.nih.gov/" + id + "/",
      abstract: "",
      database: "PubMed"
    };
  }).filter(Boolean);
}

async function searchCrossref(query) {
  const url = "https://api.crossref.org/works?query=" + encodeURIComponent(query) + "&rows=6&select=title,author,published,container-title,DOI,URL,type";
  const data = await fetchJson(url);
  return (data.message?.items || []).map(x => ({
    title: x.title?.[0] || "",
    authors: (x.author || []).slice(0, 6).map(a => [a.given, a.family].filter(Boolean).join(" ")).join(", "),
    year: x.published?.["date-parts"]?.[0]?.[0] || "",
    journal: x["container-title"]?.[0] || "",
    doi: x.DOI || null,
    pmid: null,
    url: x.DOI ? "https://doi.org/" + x.DOI : x.URL,
    abstract: "",
    database: "Crossref"
  }));
}

async function searchOpenAlex(query) {
  const url = "https://api.openalex.org/works?search=" + encodeURIComponent(query) +
    "&per-page=6&sort=relevance_score:desc&select=id,doi,title,publication_year,authorships,primary_location";
  const data = await fetchJson(url);
  return (data.results || []).map(x => ({
    title: x.title || "",
    authors: (x.authorships || []).slice(0, 6).map(a => a.author?.display_name).filter(Boolean).join(", "),
    year: x.publication_year || "",
    journal: x.primary_location?.source?.display_name || "",
    doi: x.doi ? x.doi.replace("https://doi.org/", "") : null,
    pmid: null,
    url: x.doi || x.id,
    abstract: "",
    database: "OpenAlex"
  }));
}

function dedupe(records) {
  const seen = new Set();
  const out = [];
  for (const r of records) {
    if (!r.title) continue;
    const key = (r.doi || r.title).toLowerCase().replace(/[^a-z0-9]/g, "");
    if (seen.has(key)) continue;
    seen.add(key);
    out.push(r);
    if (out.length >= MAX_SOURCES) break;
  }
  return out.map((r, i) => ({ id: "S" + (i + 1), ...r, abstract: compactText(r.abstract, 1000) }));
}

function buildEvidence(sources) {
  if (!sources.length) return "AUCUNE SOURCE DOCUMENTAIRE N'A ÉTÉ RETOURNÉE PAR LES BASES INTERROGÉES. Ne présente aucune référence comme consultée.";
  return sources.map(s =>
    "[" + s.id + "] " + s.title + "\n" +
    "Auteurs : " + (s.authors || "non renseignés") + "\n" +
    "Année : " + (s.year || "non renseignée") + "\n" +
    "Revue : " + (s.journal || "non renseignée") + "\n" +
    "Base : " + s.database + "\n" +
    "DOI : " + (s.doi || "non renseigné") + "\n" +
    "URL : " + (s.url || "non renseignée") + "\n" +
    "Résumé disponible : " + (s.abstract || "non fourni par cette source.")
  ).join("\n\n");
}

export default {
  async fetch(request, env) {
    const allowedOrigin = env.ALLOWED_ORIGIN || DEFAULT_ORIGIN;
    const origin = request.headers.get("Origin") || "";
    if (request.method === "OPTIONS") {
      if (origin !== allowedOrigin) return new Response(null, { status: 403 });
      return new Response(null, { status: 204, headers: {
        "Access-Control-Allow-Origin": allowedOrigin,
        "Access-Control-Allow-Methods": "POST, OPTIONS",
        "Access-Control-Allow-Headers": "Content-Type",
        "Access-Control-Max-Age": "86400",
        "Vary": "Origin"
      }});
    }
    if (origin !== allowedOrigin) return json({ success: false, error: "Origine non autorisée." }, 403, allowedOrigin);
    const url = new URL(request.url);
    const isAgent = url.pathname === "/api/agent";
    if (url.pathname !== "/api/assist" && !isAgent) return json({ success: false, error: "Route introuvable." }, 404, allowedOrigin);
    if (request.method !== "POST") return json({ success: false, error: "Méthode non autorisée." }, 405, allowedOrigin);
    if (!env.GEMINI_API_KEY) return json({ success: false, error: "Configuration serveur incomplète : clé Gemini absente." }, 503, allowedOrigin);

    let body;
    try { body = await request.json(); }
    catch { return json({ success: false, error: "Corps JSON invalide." }, 400, allowedOrigin); }

    const theme = clean(isAgent ? body.instruction : body.theme, MAX_TEXT);
    const stage = clean(body.stage, 80);
    const context = clean(body.context, 3000);
    if (!theme) return json({ success: false, error: "Veuillez préciser votre question ou votre thème." }, 400, allowedOrigin);
    if (theme.length < 4) return json({ success: false, error: "La question est trop courte pour une analyse fiable." }, 400, allowedOrigin);

    const searchTheme = clean(body.search_query || theme, 350);
    const tasks = await Promise.allSettled([
      searchEuropePMC(searchTheme),
      searchPubMed(searchTheme),
      searchCrossref(searchTheme),
      searchOpenAlex(searchTheme)
    ]);
    const records = [];
    const databaseStatus = {};
    ["Europe PMC", "PubMed", "Crossref", "OpenAlex"].forEach((name, i) => {
      const result = tasks[i];
      databaseStatus[name] = result.status === "fulfilled" ? "interrogée" : "indisponible";
      if (result.status === "fulfilled") records.push(...result.value);
    });
    const sources = dedupe(records);
    const evidence = buildEvidence(sources);

    const userPrompt = isAgent ? `
MISSION À EXÉCUTER : ${theme}
CONTEXTE ET MATÉRIEL FOURNIS : ${context || "Aucun contexte supplémentaire."}

DOSSIER DOCUMENTAIRE RÉELLEMENT RETOURNÉ PAR LES BASES :
${evidence}

ÉTAT DES BASES : ${JSON.stringify(databaseStatus)}

Tu es un agent d'exécution intellectuelle et documentaire de l'ARSNH. Ne te contente pas de conseiller l'utilisateur sur la manière de faire : réalise maintenant le maximum du travail demandé. Décompose la mission, traite ses sous-tâches et fournis les livrables concrets demandés, directement réutilisables. Pour un protocole, rédige un protocole exploitable ; pour une candidature, produis une trame complète ; pour un prototype logiciel, fournis une spécification fonctionnelle et un exemple de réalisation ; pour une analyse, travaille uniquement sur les données réellement fournies. N'invente aucune donnée ni référence. Ne prétends jamais avoir exécuté un essai terrain, un achat, un dépôt légal, un envoi ou une validation institutionnelle. Sépare le travail réalisé dans cette réponse, les éléments proposés mais non exécutés, les informations manquantes et les actions nécessitant une validation humaine. Utilise [Sx] uniquement pour les sources listées. Les notices et résumés ne prouvent pas la lecture intégrale ni la qualité des études. Termine par les livrables produits, les limites et les prochaines actions concrètes. ` : `
QUESTION / THÈME : ${theme}
ÉTAPE DEMANDÉE : ${stage || "Réponse directe"}
CONTEXTE FOURNI PAR L'UTILISATEUR : ${context || "Aucun contexte supplémentaire."}

DOSSIER DOCUMENTAIRE RÉELLEMENT RETOURNÉ PAR LES BASES :
${evidence}

ÉTAT DES BASES : ${JSON.stringify(databaseStatus)}

Consignes : réponds directement à la question. Utilise [Sx] seulement pour les sources listées ci-dessus. Si les sources ne répondent pas à la question, dis-le sans détour et sépare clairement connaissances générales et éléments documentés. N'invente aucun détail bibliographique. Les bases ont été interrogées, mais cela ne signifie pas que chaque article a été lu intégralement ou évalué en qualité. Pour une demande de protocole, formule des propositions méthodologiques, pas des résultats. `;

    try {
      const generationController = new AbortController();
      const generationTimer = setTimeout(() => generationController.abort(), isAgent ? 45000 : 25000);
      let response;
      try {
        response = await fetch("https://generativelanguage.googleapis.com/v1beta/models/" + MODEL + ":generateContent?key=" + encodeURIComponent(env.GEMINI_API_KEY), {
          method: "POST",
          signal: generationController.signal,
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            systemInstruction: { parts: [{ text: SYSTEM_INSTRUCTION }] },
            contents: [{ role: "user", parts: [{ text: userPrompt }] }],
            generationConfig: { temperature: 0.2, topP: 0.8, maxOutputTokens: isAgent ? 6500 : 2500 }
          })
        });
      } finally {
        clearTimeout(generationTimer);
      }
      const result = await response.json();
      if (!response.ok) {
        return json({ success: false, error: "Le service de génération a refusé la requête (HTTP " + response.status + ")." }, 502, allowedOrigin);
      }
      const answer = result.candidates?.[0]?.content?.parts?.map(p => p.text || "").join("\n").trim();
      if (!answer) return json({ success: false, error: "Le modèle n'a pas produit de réponse exploitable." }, 502, allowedOrigin);
      return json({
        success: true,
        answer,
        model: MODEL,
        sources,
        databaseStatus,
        disclaimer: isAgent ? "Livrables de travail : aucune action externe ou validation humaine n’est exécutée automatiquement." : "Les notices et résumés ne remplacent pas la lecture critique des textes intégraux.",
        taskMode: isAgent ? "agent" : "assistant"
      }, 200, allowedOrigin);
    } catch (error) {
      return json({ success: false, error: "Erreur temporaire lors de la recherche documentaire ou de la génération. Réessayez plus tard." }, 502, allowedOrigin);
    }
  }
};
