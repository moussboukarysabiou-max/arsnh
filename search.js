
(() => {
  "use strict";

  const $ = id => document.getElementById(id);

  const form = $("search-form");
  const queryInput = $("query");
  const resultsBox = $("results");
  const statusBox = $("status");
  const countBox = $("result-count");

  if (!form || !queryInput || !resultsBox || !statusBox || !countBox) {
    console.error("ARSNH : éléments HTML introuvables. Vérifiez les identifiants.");
    return;
  }

  const getValue = (...ids) => {
    for (const id of ids) {
      const el = $(id);
      if (el) return el.value || "";
    }
    return "";
  };

  const isChecked = (...ids) => {
    for (const id of ids) {
      const el = $(id);
      if (el) return el.checked;
    }
    return false;
  };

  const escapeHTML = value => String(value || "").replace(/[&<>"']/g, c => ({
    "&": "&amp;", "<": "&lt;", ">": "&gt;",
    '"': "&quot;", "'": "&#039;"
  })[c]);

  const countries = {
    niger: ["Niger", "Nigerien"],
    burkina: ["Burkina Faso", "Burkinabe"],
    mali: ["Mali", "Malian"],
    nigeria: ["Nigeria", "Nigerian"],
    ghana: ["Ghana", "Ghanaian"],
    senegal: ["Senegal", "Senegalese"],
    benin: ["Benin", "Beninese"],
    togo: ["Togo", "Togolese"],
    ivory_coast: ["Côte d'Ivoire", "Cote d'Ivoire", "Ivory Coast"],
    chad: ["Chad", "Chadian"],
    mauritania: ["Mauritania", "Mauritanian"],
    cameroon: ["Cameroon", "Cameroonian"],
    guinea: ["Guinea", "Guinean"],
    kenya: ["Kenya", "Kenyan"],
    ethiopia: ["Ethiopia", "Ethiopian"],
    uganda: ["Uganda", "Ugandan"],
    tanzania: ["Tanzania", "Tanzanian"],
    rwanda: ["Rwanda", "Rwandan"],
    south_africa: ["South Africa"],
    egypt: ["Egypt", "Egyptian"],
    morocco: ["Morocco", "Moroccan"],
    algeria: ["Algeria", "Algerian"],
    tunisia: ["Tunisia", "Tunisian"],
    france: ["France", "French"],
    germany: ["Germany", "German"],
    united_kingdom: ["United Kingdom", "British"],
    united_states: ["United States", "USA", "United States of America"],
    canada: ["Canada", "Canadian"],
    china: ["China", "Chinese"],
    india: ["India", "Indian"],
    japan: ["Japan", "Japanese"],
    australia: ["Australia", "Australian"]
  };

  const regions = {
    west_africa: [
      "Benin", "Burkina Faso", "Cabo Verde", "Cape Verde",
      "Côte d'Ivoire", "Ivory Coast", "Gambia", "Ghana",
      "Guinea", "Guinea-Bissau", "Liberia", "Mali",
      "Mauritania", "Niger", "Nigeria", "Senegal",
      "Sierra Leone", "Togo"
    ],
    sahel: [
      "Burkina Faso", "Chad", "Mali",
      "Mauritania", "Niger", "Senegal"
    ],
    africa: [
      "Algeria", "Angola", "Benin", "Botswana",
      "Burkina Faso", "Burundi", "Cameroon", "Chad",
      "Côte d'Ivoire", "Egypt", "Ethiopia", "Ghana",
      "Guinea", "Kenya", "Liberia", "Libya", "Madagascar",
      "Malawi", "Mali", "Mauritania", "Morocco",
      "Mozambique", "Namibia", "Niger", "Nigeria",
      "Rwanda", "Senegal", "Somalia", "South Africa",
      "Sudan", "Tanzania", "Togo", "Tunisia", "Uganda",
      "Zambia", "Zimbabwe"
    ],
    europe: [
      "France", "Germany", "Italy", "Spain", "Portugal",
      "Belgium", "Netherlands", "Switzerland", "United Kingdom",
      "Sweden", "Norway", "Denmark", "Poland", "Greece"
    ],
    asia: [
      "China", "India", "Japan", "Pakistan", "Bangladesh",
      "Indonesia", "Iran", "Iraq", "Nepal", "Thailand",
      "Vietnam", "Malaysia", "Philippines"
    ],
    america: [
      "United States", "USA", "Canada", "Brazil", "Mexico",
      "Argentina", "Chile", "Colombia", "Peru"
    ]
  };

  function geographyTerms(code) {
    if (!code || code === "all") return [];
    return countries[code] || regions[code] || [];
  }

  function normalizeText(value) {
    return String(value || "")
      .normalize("NFD")
      .replace(/[\u0300-\u036f]/g, "")
      .toLowerCase();
  }

  function containsWholeTerm(text, term) {
    const source = normalizeText(text);
    const target = normalizeText(term);
    const escaped = target.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
    return new RegExp("(^|[^a-z])" + escaped + "([^a-z]|$)", "i").test(source);
  }

  function matchesGeography(record, terms) {
    if (!terms.length) return true;
    const text = `${record.title} ${record.abstract}`;
    return terms.some(term => containsWholeTerm(text, term));
  }

  function reconstructAbstract(index) {
    if (!index) return "";
    const words = [];
    Object.entries(index).forEach(([word, positions]) => {
      positions.forEach(position => { words[position] = word; });
    });
    return words.filter(Boolean).join(" ");
  }

  function normalizeEuropePMC(item) {
    return {
      title: item.title || "Titre non disponible",
      authors: item.authorString || "Auteurs non précisés",
      year: item.firstPublicationDate
        ? item.firstPublicationDate.slice(0, 4)
        : item.pubYear || "",
      journal: item.journalTitle || "",
      abstract: item.abstractText || "",
      doi: item.doi || "",
      link: item.doi
        ? `https://doi.org/${item.doi}`
        : item.pmid
          ? `https://pubmed.ncbi.nlm.nih.gov/${item.pmid}/`
          : "https://europepmc.org/",
      source: "Europe PMC"
    };
  }

  function normalizeOpenAlex(item) {
    return {
      title: item.title || "Titre non disponible",
      authors: (item.authorships || [])
        .slice(0, 5)
        .map(a => a.author?.display_name || "")
        .filter(Boolean).join(", ") || "Auteurs non précisés",
      year: item.publication_year || "",
      journal: item.primary_location?.source?.display_name || "",
      abstract: reconstructAbstract(item.abstract_inverted_index),
      doi: item.doi || "",
      link: item.doi || item.id || "https://openalex.org/",
      source: "OpenAlex"
    };
  }

  async function searchEuropePMC(query, limit) {
    const url = new URL("https://www.ebi.ac.uk/europepmc/webservices/rest/search");
    url.searchParams.set("query", query);
    url.searchParams.set("format", "json");
    url.searchParams.set("resultType", "core");
    url.searchParams.set("pageSize", String(limit));

    const response = await fetch(url);
    if (!response.ok) throw new Error("Europe PMC : connexion impossible.");

    const data = await response.json();
    return (data.resultList?.result || []).map(normalizeEuropePMC);
  }

  async function searchPubMed(query, limit) {
    const url = new URL("https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esearch.fcgi");
    url.searchParams.set("db", "pubmed");
    url.searchParams.set("term", query);
    url.searchParams.set("retmode", "json");
    url.searchParams.set("retmax", String(limit));

    const response = await fetch(url);
    if (!response.ok) throw new Error("PubMed : connexion impossible.");

    const data = await response.json();
    const ids = data.esearchresult?.idlist || [];
    if (!ids.length) return [];

    const summaryURL = new URL("https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esummary.fcgi");
    summaryURL.searchParams.set("db", "pubmed");
    summaryURL.searchParams.set("id", ids.join(","));
    summaryURL.searchParams.set("retmode", "json");

    const summaryResponse = await fetch(summaryURL);
    if (!summaryResponse.ok) throw new Error("PubMed : récupération des notices impossible.");
    const summaryData = await summaryResponse.json();

    const abstractURL = new URL("https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi");
    abstractURL.searchParams.set("db", "pubmed");
    abstractURL.searchParams.set("id", ids.join(","));
    abstractURL.searchParams.set("rettype", "abstract");
    abstractURL.searchParams.set("retmode", "xml");

    const abstracts = {};
    try {
      const abstractResponse = await fetch(abstractURL);
      if (abstractResponse.ok) {
        const xml = new DOMParser().parseFromString(
          await abstractResponse.text(), "text/xml"
        );
        xml.querySelectorAll("PubmedArticle").forEach(article => {
          const id = article.querySelector("PMID")?.textContent || "";
          abstracts[id] = Array.from(article.querySelectorAll("AbstractText"))
            .map(node => node.textContent || "").join(" ");
        });
      }
    } catch (error) {
      console.warn("Résumé PubMed non récupéré.", error);
    }

    return ids.map(id => {
      const item = summaryData.result?.[id] || {};
      return {
        title: item.title || "Titre non disponible",
        authors: (item.authors || []).slice(0, 5)
          .map(a => a.name || "").filter(Boolean).join(", ") || "Auteurs non précisés",
        year: (item.pubdate || "").match(/\d{4}/)?.[0] || "",
        journal: item.fulljournalname || "",
        abstract: abstracts[id] || "",
        doi: "",
        link: `https://pubmed.ncbi.nlm.nih.gov/${id}/`,
        source: "PubMed"
      };
    });
  }

  async function searchOpenAlex(query, limit) {
    const url = new URL("https://api.openalex.org/works");
    url.searchParams.set("search", query);
    url.searchParams.set("per-page", String(limit));
    url.searchParams.set("sort", "relevance_score:desc");

    const response = await fetch(url);
    if (!response.ok) throw new Error("OpenAlex : connexion impossible.");

    const data = await response.json();
    return (data.results || []).map(normalizeOpenAlex);
  }

  function renderResults(records) {
    if (!records.length) {
      resultsBox.innerHTML =
        "<p>Aucun résultat trouvé avec ces critères. Essayez une recherche plus large.</p>";
      return;
    }

    resultsBox.innerHTML = records.map(item => `
      <article class="result-card">
        <h3><a href="${escapeHTML(item.link)}" target="_blank" rel="noopener noreferrer">${escapeHTML(item.title)}</a></h3>
        <p><strong>Auteurs :</strong> ${escapeHTML(item.authors)}</p>
        <p><strong>Année :</strong> ${escapeHTML(item.year || "Non précisée")}
        ${item.journal ? ` | <strong>Revue :</strong> ${escapeHTML(item.journal)}` : ""}</p>
        <p><strong>Base :</strong> ${escapeHTML(item.source)}</p>
        ${item.abstract
          ? `<p>${escapeHTML(item.abstract.slice(0, 700))}${item.abstract.length > 700 ? "…" : ""}</p>`
          : "<p><em>Résumé non disponible.</em></p>"}
        <p><a href="${escapeHTML(item.link)}" target="_blank" rel="noopener noreferrer">Consulter la référence</a></p>
      </article>
    `).join("");
  }

  form.addEventListener("submit", async event => {
    event.preventDefault();

    const query = queryInput.value.trim();
    if (!query) {
      statusBox.textContent = "Veuillez saisir un sujet ou un mot-clé.";
      return;
    }

    const geography = getValue("geography");
    const geoTerms = geographyTerms(geography);
    const yearStart = Number(getValue("year-start", "yearStart", "start-year"));
    const yearEnd = Number(getValue("year-end", "yearEnd", "end-year"));
    const limit = Math.max(10, Math.min(100, Number(getValue("limit")) || 50));

    const sources = [];
    if (isChecked("europepmc", "source-europepmc")) sources.push("europepmc");
    if (isChecked("pubmed", "source-pubmed")) sources.push("pubmed");
    if (isChecked("openalex", "source-openalex")) sources.push("openalex");

    if (!sources.length) {
      statusBox.textContent = "Sélectionnez au moins une base documentaire.";
      return;
    }

    statusBox.textContent = "Recherche en cours…";
    countBox.textContent = "";
    resultsBox.innerHTML = "";

    const geoExpression = geoTerms.length
      ? "(" + geoTerms.map(term => `"${term}"`).join(" OR ") + ")"
      : "";

    const europeQuery = geoExpression
      ? `(${query}) AND ${geoExpression}`
      : query;

    const pubmedQuery = geoTerms.length
      ? `(${query}) AND (${geoTerms.map(term => `"${term}"[Title/Abstract]`).join(" OR ")})`
      : query;

    const openAlexQuery = geoTerms.length
      ? `${query} ${geoTerms[0]}`
      : query;

    const tasks = [];
    if (sources.includes("europepmc")) tasks.push(searchEuropePMC(europeQuery, limit));
    if (sources.includes("pubmed")) tasks.push(searchPubMed(pubmedQuery, limit));
    if (sources.includes("openalex")) tasks.push(searchOpenAlex(openAlexQuery, limit));

    const settled = await Promise.allSettled(tasks);
    let records = [];
    const errors = [];

    settled.forEach(result => {
      if (result.status === "fulfilled") records.push(...result.value);
      else errors.push(result.reason?.message || "Une base n'a pas répondu.");
    });

    const seen = new Set();
    records = records.filter(item => {
      const key = (item.doi || item.title).toLowerCase().trim();
      if (!key || seen.has(key)) return false;
      seen.add(key);
      return true;
    });

    if (geoTerms.length) {
      records = records.filter(item => matchesGeography(item, geoTerms));
    }

    records = records.filter(item => {
      const year = Number(item.year);
      if (yearStart && (!year || year < yearStart)) return false;
      if (yearEnd && (!year || year > yearEnd)) return false;
      return true;
    });

    records.sort((a, b) => Number(b.year || 0) - Number(a.year || 0));

    renderResults(records);
    countBox.textContent = `${records.length} référence(s) affichée(s).`;

    if (errors.length) {
      statusBox.textContent = "Recherche partiellement terminée : " + errors.join(" ");
    } else if (geoTerms.length) {
      statusBox.textContent =
        "Recherche terminée. Le filtre géographique vérifie les mentions du pays dans le titre et le résumé.";
    } else {
      statusBox.textContent = "Recherche terminée dans les bases sélectionnées.";
    }
  });

  console.log("ARSNH Search : moteur chargé correctement.");
})();
