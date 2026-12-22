// Passes the Caller Log's question on to background.js and the answer back. Runs only on the Caller Log page.
document.documentElement.dataset.jllLookup = "1";      // tells the page that the extension is there
window.addEventListener("message", async e => {
  if (e.source !== window || e.origin !== location.origin || e.data?.type !== "callerlog:office?") return;
  let answer;
  try { answer = await chrome.runtime.sendMessage({ type: "office", lat: e.data.lat, lon: e.data.lon, place: e.data.place }); }
  catch { answer = { error: "the extension was updated – please reload this page" }; }
  window.postMessage({ type: "callerlog:office!", id: e.data.id, ...answer }, location.origin);
});
