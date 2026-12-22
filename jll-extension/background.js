// Loads JLL's own rental search for one position (nearest first) and returns the office of the first listing.
// Only runs when somebody clicks "Office from JLL"; one page per click, no cookies, nothing about the caller.
function searchUrl(lat, lon, place) {
  return "https://residential.jll.co.uk/search?" + new URLSearchParams({ tenureType: "rent", placeName: `${place}, London, UK`,
    latEnc: lat, lngEnc: lon, radius: 2, sortBy: "distance", sortDirection: "asc", frequency: "monthly" });
}
function firstOffice(html) {
  const data = html.match(/<script id="__NEXT_DATA__"[^>]*>([\s\S]*?)<\/script>/);
  const list = data && JSON.parse(data[1])?.props?.pageProps?.properties;
  if (!Array.isArray(list)) throw new Error("JLL's page looks different than expected");
  for (const p of list) {                              // the first listing that names an office
    const name = (p.brokers || []).map(b => b?.fullName || "").find(n => /^JLL\s*[-–]\s*\S/i.test(n));
    if (name) return { office: name.replace(/^JLL\s*[-–]\s*/i, "").trim(), listing: String(p.title || p.addressLine1 || ""),
      lat: Number(p.lat) || null, lon: Number(p.lng) || null };
  }
  return { office: "" };
}
async function lookUp({ lat, lon, place }) {
  if (!Number.isFinite(lat) || !Number.isFinite(lon)) throw new Error("no position");
  const r = await fetch(searchUrl(lat, lon, String(place || "").slice(0, 100)), { credentials: "omit", signal: AbortSignal.timeout(20000) });
  if (!r.ok) throw new Error(`JLL answered with ${r.status}`);
  return firstOffice(await r.text());
}
chrome.runtime.onMessage.addListener((msg, sender, reply) => {
  if (sender.id !== chrome.runtime.id || msg?.type !== "office") return;
  lookUp(msg).then(reply, e => reply({ error: e.name === "TimeoutError" ? "JLL did not answer in time" : e.message }));
  return true;                                         // the answer comes later
});
