
(() => {
  "use strict";

  const $ = id => document.getElementById(id);

  const form = $("search-form");
  const queryInput = $("query");
  const resultsBox = $("results");
  const statusBox = $("status");
  const countBox = $("result-count");
  const searchButton = $("search-button");

  if (!form || !queryInput || !resultsBox || !statusBox || !countBox) {
    console.error("ARSNH Search : éléments HTML introuvables.");
    return;
  }

  const getValue = id => {
    const element = $(id);
    return element ? element.value || "" : "";
  };

  const isChecked = id => {
    const element = $(id);
    return !!element && element.checked;
  };

  const escapeHTML = value =>
    String(value ?? "").replace(/[&<>"']/g, character => ({
      "&": "&amp;",
      "<": "&lt;",
      ">": "&gt;",
      '"': "&quot;",
      "'": "&#039;"
    })[character]);

  const countries = {
    niger: ["Niger", "Nigerien", "Nigeriens"],
    burkina: ["Burkina Faso", "Burkinabe", "Burkinabè"],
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
    south_africa: ["South Africa", "South African"],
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

  function buildEuropeQuery(query, terms) {
    if (!terms.length) return query;

    const geography = terms
      .map(term => `"${term}"`)
      .join(" OR ");

    return `(${query}) AND (${geography})`;
  }

  function buildPubMedQuery(query, terms) {
    if (!terms.length) return query;

    const geography = terms
      .map(term => `"${term}"[Title/Abstract]`)
      .join(" OR ");

    return `(${query}) AND (${geography})`;
  }

  function buildOpenAlexQuery(query, terms) {
    if (!terms.length) return query;

    return `${query} ${terms.slice(0, 3).join(" ")}`;
  }

  function reconstructAbstract(index) {
    if (!index) return "";

    const words = [];

    Object.entries(index).forEach(([word, positions]) => {
      positions.forEach(position => {
        words[position] = word;
      });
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
        .map(author => author.author?.display_name || "")
        .filter(Boolean)
        .join(", ") || "Auteurs non précisés",
      year: item.publication_year || "",
      journal: item.primary_location?.source?.display_name || "",
      abstract: reconstructAbstract(item.abstract_inverted_index),
      doi: item.doi || "",
      link: item.doi || item.id || "https://openalex.org/",
      source: "OpenAlex"
    };
  }

  async function fetchJSON(url, label) {
    const response = await fetch(url);

    if (!response.ok) {
      throw new Error(`${label} : erreur HTTP ${response.status}.`);
    }

    return response.json();
  }

  async function searchEuropePMC(query, limit) {
    const url = new URL(
      "https://www.ebi.ac.uk/europepmc/webservices/rest/search"
    );

    url.searchParams.set("query", query);
    url.searchParams.set("format", "json");
    url.searchParams.set("resultType", "core");
    url.searchParams.set("pageSize", String(limit));

    const data = await fetchJSON(url, "Europe PMC");

    return (data.resultList?.result || []).map(normalizeEuropePMC);
  }

  async function searchPubMed(query, limit) {
    const url = new URL(
      "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esearch.fcgi"
    );

    url.searchParams.set("db", "pubmed");
    url.searchParams.set("term", query);
    url.searchParams.set("retmode", "json");
    url.searchParams.set("retmax", String(limit));

    const data = await fetchJSON(url, "PubMed");
    const ids = data.esearchresult?.idlist || [];

    if (!ids.length) return [];

    const summaryURL = new URL(
      "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esummary.fcgi"
    );

    summaryURL.searchParams.set("db", "pubmed");
    summaryURL.searchParams.set("id", ids.join(","));
    summaryURL.searchParams.set("retmode", "json");

    const summaryData = await fetchJSON(summaryURL, "PubMed");

    const abstractURL = new URL(
      "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi"
    );

    abstractURL.searchParams.set("db", "pubmed");
    abstractURL.searchParams.set("id", ids.join(","));
    abstractURL.searchParams.set("rettype", "abstract");
    abstractURL.searchParams.set("retmode", "xml");

    const abstracts = {};

    try {
      const response = await fetch(abstractURL);

      if (response.ok) {
        const xml = new DOMParser().parseFromString(
          await response.text(),
          "text/xml"
        );

        xml.querySelectorAll("PubmedArticle").forEach(article => {
          const id = article.querySelector("PMID")?.textContent || "";

          abstracts[id] = Array.from(
            article.querySelectorAll("AbstractText")
          )
            .map(node => node.textContent || "")
            .join(" ");
        });
      }
    } catch (error) {
      console.warn("ARSNH : certains résumés PubMed sont indisponibles.", error);
    }

    return ids.map(id => {
      const item = summaryData.result?.[id] || {};

      return {
        title: item.title || "Titre non disponible",
        authors: (item.authors || [])
          .slice(0, 5)
          .map(author => author.name || "")
          .filter(Boolean)
          .join(", ") || "Auteurs non précisés",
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

    const data = await fetchJSON(url, "OpenAlex");

    return (data.results || []).map(normalizeOpenAlex);
  }

  function renderResults(records) {
    if (!records.length) {
      resultsBox.innerHTML =
        "<p>Aucun résultat trouvé avec ces critères. Essayez d'autres mots-clés ou élargissez la période de recherche.</p>";
      return;
    }

    resultsBox.innerHTML = records.map(item => `
      <article class="result-card">
        <h3>
          <a href="${escapeHTML(item.link)}"
             target="_blank"
             rel="noopener noreferrer">
            ${escapeHTML(item.title)}
          </a>
        </h3>

        <p>
          <strong>Auteurs :</strong>
          ${escapeHTML(item.authors)}
        </p>

        <p>
          <strong>Année :</strong>
          ${escapeHTML(item.year || "Non précisée")}
          ${item.journal
            ? ` | <strong>Revue :</strong> ${escapeHTML(item.journal)}`
            : ""}
        </p>

        <p>
          <strong>Base documentaire :</strong>
          ${escapeHTML(item.source)}
        </p>

        ${item.doi
          ? `<p><strong>DOI :</strong> ${escapeHTML(item.doi)}</p>`
          : ""}

        ${item.abstract
          ? `<p>${escapeHTML(item.abstract.slice(0, 1000))}${item.abstract.length > 1000 ? "…" : ""}</p>`
          : "<p><em>Résumé non disponible.</em></p>"}

        <p>
          <a href="${escapeHTML(item.link)}"
             target="_blank"
             rel="noopener noreferrer">
            Consulter la référence
          </a>
        </p>
      </article>
    `).join("");
  }

  form.addEventListener("submit", async event => {
    event.preventDefault();

    const query = queryInput.value.trim();

    if (!query) {
      statusBox.textContent =
        "Veuillez saisir un sujet ou un mot-clé.";
      return;
    }

    const yearStartValue = getValue("year-start");
    const yearEndValue = getValue("year-end");

    const yearStart = yearStartValue ? Number(yearStartValue) : null;
    const yearEnd = yearEndValue ? Number(yearEndValue) : null;

    if (
      (yearStart && (yearStart < 1900 || yearStart > 2100)) ||
      (yearEnd && (yearEnd < 1900 || yearEnd > 2100))
    ) {
      statusBox.textContent = "Veuillez vérifier les années saisies.";
      return;
    }

    if (yearStart && yearEnd && yearStart > yearEnd) {
      statusBox.textContent =
        "L'année de début ne peut pas être supérieure à l'année de fin.";
      return;
    }

    const limit = Math.max(
      10,
      Math.min(100, Number(getValue("limit")) || 50)
    );

    const geography = getValue("geography");
    const geoTerms = geographyTerms(geography);

    const sources = [];

    if (isChecked("europepmc")) sources.push("europepmc");
    if (isChecked("pubmed")) sources.push("pubmed");
    if (isChecked("openalex")) sources.push("openalex");

    if (!sources.length) {
      statusBox.textContent =
        "Sélectionnez au moins une base documentaire.";
      return;
    }

    statusBox.textContent = "Recherche en cours dans les bases sélectionnées…";
    countBox.textContent = "";
    resultsBox.innerHTML = "";

    if (searchButton) {
      searchButton.disabled = true;
      searchButton.textContent = "Recherche en cours…";
    }

    const tasks = [];

    if (sources.includes("europepmc")) {
      tasks.push({
        name: "Europe PMC",
        promise: searchEuropePMC(
          buildEuropeQuery(query, geoTerms),
          limit
        )
      });
    }

    if (sources.includes("pubmed")) {
      tasks.push({
        name: "PubMed",
        promise: searchPubMed(
          buildPubMedQuery(query, geoTerms),
          limit
        )
      });
    }

    if (sources.includes("openalex")) {
      tasks.push({
        name: "OpenAlex",
        promise: searchOpenAlex(
          buildOpenAlexQuery(query, geoTerms),
          limit
        )
      });
    }

    try {
      const settled = await Promise.allSettled(
        tasks.map(task => task.promise)
      );

      let records = [];
      const errors = [];

      settled.forEach((result, index) => {
        if (result.status === "fulfilled") {
          records.push(...result.value);
        } else {
          errors.push(
            `${tasks[index].name} : ${
              result.reason?.message || "connexion impossible"
            }`
          );
        }
      });

      const seen = new Set();

      records = records.filter(item => {
        const doi = (item.doi || "")
          .toLowerCase()
          .replace(/^https?:\/\/(dx\.)?doi\.org\//, "")
          .trim();

        const title = (item.title || "")
          .toLowerCase()
          .replace(/[^\p{L}\p{N}]+/gu, " ")
          .trim();

        const key = doi || title;

        if (!key || seen.has(key)) return false;

        seen.add(key);
        return true;
      });

      records = records.filter(item => {
        const year = Number(item.year);

        if (yearStart && (!year || year < yearStart)) return false;
        if (yearEnd && (!year || year > yearEnd)) return false;

        return true;
      });

      records.sort((a, b) => {
        return Number(b.year || 0) - Number(a.year || 0);
      });

      records = records.slice(0, limit);

      renderResults(records);

      countBox.textContent =
        `${records.length} référence(s) affichée(s).`;

      if (errors.length && records.length) {
        statusBox.textContent =
          "Recherche partiellement terminée. " +
          errors.join(" ");
      } else if (errors.length) {
        statusBox.textContent =
          "Les bases sélectionnées n'ont pas répondu. " +
          errors.join(" ");
      } else if (geoTerms.length) {
        statusBox.textContent =
          "Recherche terminée. Le pays ou la région a été intégré aux requêtes documentaires. Vérifiez la localisation réelle des études dans les articles.";
      } else {
        statusBox.textContent =
          "Recherche terminée dans les bases sélectionnées.";
      }

    } catch (error) {
      console.error("ARSNH Search :", error);

      statusBox.textContent =
        "Une erreur inattendue est survenue pendant la recherche. Réessayez.";

    } finally {
      if (searchButton) {
        searchButton.disabled = false;
        searchButton.textContent = "Rechercher";
      }
    }
  });

  console.log("ARSNH Search : moteur chargé correctement.");
})();
