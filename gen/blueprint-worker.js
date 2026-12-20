// One request per worker: terminating it also releases all WASM factory handles.
self.onunhandledrejection = event => { self.postMessage({ error: String(event.reason) }); };
self.onmessage = async ({ data }) => {
  try {
    const version = self.location.search;
    importScripts('/assets/blueprint-wasm.js' + version);
    self.Blueprint = await createBlueprintWasm(await fetch('/assets/blueprint.wasm' + version));
    self.blueprintWorkerHash = data.hash;
    importScripts('/assets/calc.js' + version);
  } catch (e) { self.postMessage({ error: String(e) }); }
};
