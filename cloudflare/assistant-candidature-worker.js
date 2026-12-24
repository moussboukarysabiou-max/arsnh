/**
 * ARSNH — Assistant CV & lettre de motivation
 * Déploiement : Cloudflare Worker nommé arsn​​h-candidature-api (nom sans caractères invisibles : arsnh-candidature-api).
 * Variable secrète requise : GEMINI_API_KEY.
 * Variable texte : ALLOWED_ORIGIN=https://moussboukarysabiou-max.github.io
 * Endpoint : POST /api/generate
 */
const corsHeaders = origin => ({
  "Access-Control-Allow-Origin": origin,
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type",
  "Vary": "Origin"
});
export default {
 async fetch(request, env) {
  const allowed = env.ALLOWED_ORIGIN || "https://moussboukarysabiou-max.github.io";
  const origin = request.headers.get("Origin") || "";
  if (origin && origin !== allowed) return new Response(JSON.stringify({success:false,error:"Origine non autorisée."}),{status:403,headers:{"Content-Type":"application/json"}});
  const headers = {...corsHeaders(allowed),"Content-Type":"application/json; charset=utf-8"};
  if (request.method === "OPTIONS") return new Response(null,{status:204,headers});
  const url = new URL(request.url);
  if (url.pathname !== "/api/generate" || request.method !== "POST") return new Response(JSON.stringify({success:false,error:"Route introuvable."}),{status:404,headers});
  if (!env.GEMINI_API_KEY) return new Response(JSON.stringify({success:false,error:"Le service IA n'est pas configuré."}),{status:503,headers});
  try {
   const raw = await request.text();
   if (raw.length > 40000) return new Response(JSON.stringify({success:false,error:"La demande dépasse la taille autorisée."}),{status:413,headers});
   const body = JSON.parse(raw);
   const p = body.profile || {};
   const offer = String(body.offer || "").trim();
   const fields = ["name","target","education","experience"];
   if (fields.some(k=>!String(p[k]||"").trim()) || offer.length < 250) return new Response(JSON.stringify({success:false,error:"Profil incomplet ou offre trop courte."}),{status:400,headers});
   const input = {
    name:String(p.name).slice(0,120),email:String(p.email||"").slice(0,160),phone:String(p.phone||"").slice(0,60),location:String(p.location||"").slice(0,120),
    target:String(p.target).slice(0,180),education:String(p.education).slice(0,5000),experience:String(p.experience).slice(0,9000),
    skills:String(p.skills||"").slice(0,5000),achievements:String(p.achievements||"").slice(0,5000),constraints:String(p.constraints||"").slice(0,2500),
    offer:offer.slice(0,16000),language:body.language==="en"?"English":"French",tone:String(body.tone||"professional, precise and natural").slice(0,100)
   };
   const prompt = `You are the ARSNH professional career-writing assistant. Return ONLY valid JSON with keys cv, letter, analysis, match_summary. Write in ${input.language}; style: ${input.tone}.
CANDIDATE FACTS (the only permitted source of personal facts):
Name: ${input.name}
Email: ${input.email}
Phone: ${input.phone}
Location: ${input.location}
Target role: ${input.target}
Education: ${input.education}
Experience: ${input.experience}
Skills and languages: ${input.skills}
Achievements/projects/publications: ${input.achievements}
Constraints/availability: ${input.constraints}
JOB OFFER:
${input.offer}

MANDATORY RULES:
- Never invent or infer degrees, dates, employers, job titles, achievements, metrics, language levels, tools, certificates, eligibility or contact details.
- If information is missing, omit it or mark a clear [À compléter] placeholder. Never turn a requirement in the job offer into a candidate skill unless the profile supports it.
- Analyse the real match between the candidate evidence and the job requirements. Identify strengths, gaps and questions to clarify. Do not fabricate a match percentage; provide a qualitative assessment (strong/partial/limited) with reasons.
- CV: clear, ATS-readable, reverse chronological only when dates are supplied, concise, tailored to the role, no photo, no tables/columns, no false claims. Include only relevant profile facts.
- Letter: targeted to the named employer and role only if supplied; otherwise use a placeholder. Explain motivation based on supplied facts, connect evidence to requirements, avoid generic flattery, keep to one page in ordinary formatting.
- analysis: separate evidenced strengths, unmet/unclear requirements, improvements before submission, and facts the candidate must verify. Do not provide legal guarantees.
- Respect privacy. Do not repeat unnecessary sensitive information.
- Output JSON strings, no markdown fences.`;
   const api = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key="+encodeURIComponent(env.GEMINI_API_KEY);
   const ai = await fetch(api,{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify({contents:[{parts:[{text:prompt}]}],generationConfig:{temperature:0.25,responseMimeType:"application/json"}})});
   const result = await ai.json();
   if (!ai.ok) return new Response(JSON.stringify({success:false,error:"Le fournisseur IA a refusé la demande. Vérifiez la configuration du service."}),{status:502,headers});
   const text = result.candidates?.[0]?.content?.parts?.map(x=>x.text||"").join("") || "";
   let parsed;
   try { parsed=JSON.parse(text); } catch { return new Response(JSON.stringify({success:false,error:"La réponse IA n'a pas respecté le format attendu. Réessayez."}),{status:502,headers}); }
   if (!parsed.cv || !parsed.letter || !parsed.analysis) return new Response(JSON.stringify({success:false,error:"La réponse IA est incomplète."}),{status:502,headers});
   return new Response(JSON.stringify({success:true,result:{cv:String(parsed.cv),letter:String(parsed.letter),analysis:String(parsed.analysis),match_summary:String(parsed.match_summary||"")}}),{status:200,headers});
  } catch(e) {
   return new Response(JSON.stringify({success:false,error:"Demande invalide ou erreur interne du service."}),{status:400,headers});
  }
 }
};