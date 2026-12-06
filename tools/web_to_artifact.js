// Převede webový export (build/web) na soubory pro artefakt na claude.ai (build/artifact).
// Artefakt neservíruje .pck a soubory nad 32 MB, proto jdou index.wasm a index.pck zabalené (gzip, base64)
// do game_wasm.js a game_pck.js a index.html je při načtení podstrčí místo stahování.
// Použití: node tools/web_to_artifact.js   (po exportu "Web" do build/web/index.html)
const fs = require('fs'), path = require('path'), zlib = require('zlib');
const src = 'build/web', out = 'build/artifact';
fs.rmSync(out, {recursive: true, force: true});
fs.mkdirSync(out, {recursive: true});
for (const f of ['index.js', 'index.audio.worklet.js', 'index.audio.position.worklet.js', 'index.png'])
  fs.copyFileSync(path.join(src, f), path.join(out, f));
const packed = {'index.wasm': ['game_wasm.js', '__GAME_WASM', 'application/wasm'], 'index.pck': ['game_pck.js', '__GAME_PCK', 'application/octet-stream']};
for (const [file, [js, v]] of Object.entries(packed)) {
  const gz = zlib.gzipSync(fs.readFileSync(path.join(src, file)), {level: 9});
  fs.writeFileSync(path.join(out, js), `// data hry (gzip, base64), rozbalí je index.html\nwindow.${v}="${gz.toString('base64')}";\n`);
}
const shim = `
		<script src="game_wasm.js"></script>
		<script src="game_pck.js"></script>
		<script>
// index.wasm a index.pck jsou zabalené v game_wasm.js a game_pck.js (gzip, base64): podstrčí se místo stahování
{const files=${JSON.stringify(Object.fromEntries(Object.entries(packed).map(([k, [, v, t]]) => [k, [v, t]])))};const f=window.fetch.bind(window);window.fetch=async(u,o)=>{const s=String(u instanceof Request?u.url:u).split("?")[0];const k=Object.keys(files).find(n=>s.endsWith(n));if(!k)return f(u,o);const [v,type]=files[k];const bin=atob(window[v]);const b=new Uint8Array(bin.length);for(let i=0;i<bin.length;i++)b[i]=bin.charCodeAt(i);return new Response(new Blob([b]).stream().pipeThrough(new DecompressionStream("gzip")),{status:200,headers:{"Content-Type":type}});};}
		</script>
`;
const html = fs.readFileSync(path.join(src, 'index.html'), 'utf8');
const tag = '<script src="index.js"></script>';
if (!html.includes(tag)) throw new Error('index.html: nenalezen ' + tag);
fs.writeFileSync(path.join(out, 'index.html'), html.replace(tag, shim.trim() + '\n\t\t' + tag));
for (const f of fs.readdirSync(out)) console.log(f, fs.statSync(path.join(out, f)).size);
