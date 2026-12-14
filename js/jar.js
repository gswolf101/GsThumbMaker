// Lê as texturas direto do .jar do Minecraft escolhido pela pessoa (tudo no navegador, nada é enviado)
// e guarda no IndexedDB para as próximas visitas.
const JAR = (() => {
  const DB = 'gsthumbmaker', STORE = 'tex', KEY = 'mc';

  // zip: diretório central -> entradas; deflate com DecompressionStream
  function listZip(buf) {
    const dv = new DataView(buf), n = buf.byteLength;
    let eocd = -1;
    for (let i = n - 22; i >= Math.max(0, n - 70000); i--) if (dv.getUint32(i, true) === 0x06054b50) { eocd = i; break; }
    if (eocd < 0) throw new Error('Esse arquivo não parece um .jar (zip).');
    let p = dv.getUint32(eocd + 16, true);
    const dec = new TextDecoder(), out = new Map();
    while (p + 46 <= n && dv.getUint32(p, true) === 0x02014b50) {
      const method = dv.getUint16(p + 10, true), csize = dv.getUint32(p + 20, true);
      const nlen = dv.getUint16(p + 28, true), xlen = dv.getUint16(p + 30, true), clen = dv.getUint16(p + 32, true), lho = dv.getUint32(p + 42, true);
      out.set(dec.decode(new Uint8Array(buf, p + 46, nlen)), { method, csize, lho });
      p += 46 + nlen + xlen + clen;
    }
    return out;
  }
  async function readEntry(buf, e) {
    const dv = new DataView(buf);
    const start = e.lho + 30 + dv.getUint16(e.lho + 26, true) + dv.getUint16(e.lho + 28, true);
    const data = new Uint8Array(buf, start, e.csize);
    if (e.method === 0) return new Blob([data], { type: 'image/png' });
    const stream = new Blob([data]).stream().pipeThrough(new DecompressionStream('deflate-raw'));
    return new Blob([await new Response(stream).arrayBuffer()], { type: 'image/png' });
  }
  const sizeOf = async blob => { const b = await createImageBitmap(blob); const s = b.width + 'x' + b.height; b.close && b.close(); return s; };

  // vários jars: blocos/itens do primeiro que tiver; mobs pela lista de caminhos (MC_PATHS)
  async function texturesFromJars(files, onProgress) {
    const jars = [];
    for (const f of files) { const buf = await f.arrayBuffer(); jars.push({ buf, list: listZip(buf) }); }
    const raw = {}, jobs = [];
    for (const j of jars) for (const [name, e] of j.list) {
      const m = /^assets\/minecraft\/textures\/((block|item)\/[a-z0-9_]+)\.png$/.exec(name);
      if (m && !(m[1] in raw)) { raw[m[1]] = null; jobs.push([m[1], j, e]); }
    }
    if (!jobs.length) throw new Error('Não achei texturas nesse arquivo. Escolha o .jar da versão (ex.: versions/1.21.4/1.21.4.jar).');
    let done = 0;
    await Promise.all(jobs.map(async ([k, j, e]) => { raw[k] = await readEntry(j.buf, e); if (++done % 200 === 0 && onProgress) onProgress(done / jobs.length); }));
    for (const [key, cands] of Object.entries(window.MC_PATHS || {})) {
      search: for (const cand of cands) {
        const [path, size] = cand.split('@');
        for (const j of jars) {
          const e = j.list.get('assets/minecraft/textures/' + path + '.png');
          if (!e) continue;
          const blob = await readEntry(j.buf, e);
          if (size && await sizeOf(blob) !== size) continue;
          raw[key] = blob; break search;
        }
      }
    }
    for (const k of Object.keys(raw)) if (!raw[k]) delete raw[k];
    return raw;
  }

  function db() {
    return new Promise((res, rej) => {
      const r = indexedDB.open(DB, 1);
      r.onupgradeneeded = () => r.result.createObjectStore(STORE);
      r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error);
    });
  }
  async function save(raw) {
    try {
      const d = await db();
      await new Promise((res, rej) => { const t = d.transaction(STORE, 'readwrite'); t.objectStore(STORE).put(raw, KEY); t.oncomplete = res; t.onerror = () => rej(t.error); });
    } catch (e) { console.warn('Não deu pra guardar as texturas:', e); }
  }
  async function load() {
    try {
      const d = await db();
      return await new Promise(res => { const r = d.transaction(STORE).objectStore(STORE).get(KEY); r.onsuccess = () => res(r.result || null); r.onerror = () => res(null); });
    } catch (e) { return null; }
  }
  async function forget() {
    try { const d = await db(); d.transaction(STORE, 'readwrite').objectStore(STORE).delete(KEY); } catch (e) { /* nada guardado */ }
  }
  return { texturesFromJars, save, load, forget, supported: () => typeof DecompressionStream !== 'undefined' };
})();
