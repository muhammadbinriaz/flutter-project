import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function validWebsite(input: unknown): URL | null {
  if (typeof input !== "string") return null;
  const value = input.trim();
  if (!value || value.length > 253) return null;
  let url: URL;
  try {
    url = new URL(value.includes("://") ? value : `https://${value}`);
  } catch {
    return null;
  }
  if (
    !["http:", "https:"].includes(url.protocol) ||
    !url.hostname.includes(".") ||
    url.username ||
    url.password
  ) {
    return null;
  }
  return url;
}

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return jsonResponse({ error: "Method not allowed." }, 405);
  }

  const authorization = request.headers.get("Authorization");
  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const groqApiKey = Deno.env.get("GROQ_API_KEY");
  const groqModel = Deno.env.get("GROQ_MODEL");
  if (!authorization || !supabaseUrl || !anonKey || !groqApiKey || !groqModel) {
    return jsonResponse({ error: "The function is not configured." }, 500);
  }

  const supabase = createClient(supabaseUrl, anonKey, {
    global: { headers: { Authorization: authorization } },
    auth: { persistSession: false },
  });
  const { data: userData, error: authError } = await supabase.auth.getUser();
  if (authError || !userData.user) {
    return jsonResponse({ error: "A valid user session is required." }, 401);
  }

  let body: { website?: unknown };
  try {
    body = await request.json();
  } catch {
    return jsonResponse({ error: "Request body must be valid JSON." }, 400);
  }
  const website = validWebsite(body.website);
  if (!website) {
    return jsonResponse({ error: "Enter a valid company website." }, 400);
  }

  const domain = website.hostname.toLowerCase().replace(/^www\./, "");
  const groqResponse = await fetch(
    "https://api.groq.com/openai/v1/chat/completions",
    {
      method: "POST",
      headers: {
        Authorization: `Bearer ${groqApiKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        model: groqModel,
        temperature: 0.2,
        response_format: { type: "json_object" },
        messages: [
          {
            role: "system",
            content:
              "Produce a best-effort company profile using only your pretrained knowledge about the supplied domain. You do not have web access and must not claim you visited the website, searched the web, or verified current facts. All returned facts will be labeled unverified. Use null for fields you cannot reasonably estimate; do not invent URLs or citations. Return valid JSON with exactly these keys: company_name (string), industry (string or null), headquarters (string or null), chief_executive (string or null), employee_count (integer or null), annual_revenue (number or null, raw amount in the currency's base units, not billions), revenue_currency (ISO currency string or null), revenue_fiscal_year (integer or null), founded_year (integer or null), company_summary (string), confidence (low, medium, or high). Treat revenue and employee counts as uncertain estimates unless you know a reported fiscal-year figure. Keep the summary concise.",
          },
          {
            role: "user",
            content: JSON.stringify({ company_website: `https://${domain}` }),
          },
        ],
      }),
    },
  );
  if (!groqResponse.ok) {
    const errorText = await groqResponse.text();
    console.error("Groq company profile request failed", groqResponse.status, errorText);
    return jsonResponse({ error: "Company research failed. Please try again." }, 502);
  }

  const completion = await groqResponse.json();
  const content = completion.choices?.[0]?.message?.content;
  if (typeof content !== "string") {
    return jsonResponse({ error: "AI returned an invalid response." }, 502);
  }

  let profile: Record<string, unknown>;
  try {
    profile = JSON.parse(content);
  } catch {
    return jsonResponse({ error: "AI returned malformed company data." }, 502);
  }
  const stringFields = [
    "company_name",
    "industry",
    "headquarters",
    "chief_executive",
    "revenue_currency",
    "company_summary",
    "confidence",
  ];
  const numberFields = [
    "employee_count",
    "annual_revenue",
    "revenue_fiscal_year",
    "founded_year",
  ];
  if (
    stringFields.some(
      (field) =>
        profile[field] !== null &&
        profile[field] !== undefined &&
        typeof profile[field] !== "string",
    ) ||
    numberFields.some(
      (field) =>
        profile[field] !== null &&
        profile[field] !== undefined &&
        (typeof profile[field] !== "number" ||
          !Number.isFinite(profile[field])),
    )
  ) {
    return jsonResponse({ error: "AI returned invalid company data." }, 502);
  }

  const optionalString = (value: unknown) =>
    typeof value === "string" ? value.trim().slice(0, 4000) : "";
  const optionalNumber = (value: unknown) =>
    typeof value === "number" && value > 0 ? value : null;
  const companyName = optionalString(profile.company_name);
  const confidence = ["low", "medium", "high"].includes(
    String(profile.confidence),
  )
    ? String(profile.confidence)
    : "low";
  const employeeCount = optionalNumber(profile.employee_count);
  const annualRevenue = optionalNumber(profile.annual_revenue);
  const foundedYear = optionalNumber(profile.founded_year);
  const revenueFiscalYear = optionalNumber(profile.revenue_fiscal_year);
  if (!companyName) {
    return jsonResponse({ error: "AI could not identify this company." }, 422);
  }
  if (
    (employeeCount !== null && !Number.isInteger(employeeCount)) ||
    (foundedYear !== null && !Number.isInteger(foundedYear)) ||
    (revenueFiscalYear !== null && !Number.isInteger(revenueFiscalYear))
  ) {
    return jsonResponse({ error: "AI returned invalid numeric company data." }, 502);
  }

  return jsonResponse({
    company_name: companyName,
    domain,
    ticker: "",
    cik: "",
    industry: optionalString(profile.industry),
    headquarters: optionalString(profile.headquarters),
    chief_executive: optionalString(profile.chief_executive),
    employee_count: employeeCount,
    annual_revenue: annualRevenue,
    revenue_currency: optionalString(profile.revenue_currency) || "USD",
    revenue_fiscal_year: revenueFiscalYear,
    founded_year: foundedYear,
    company_summary: optionalString(profile.company_summary),
    source_urls: {},
    company_data_source: "unverified_ai",
    company_data_as_of: null,
    company_data_note:
      `AI estimate from pretrained model knowledge only; not live web research. ` +
      `All facts are unverified. Model confidence: ${confidence}.`,
  });
});
