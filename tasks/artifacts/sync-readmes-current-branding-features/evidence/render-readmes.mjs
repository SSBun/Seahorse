import fs from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';
import { marked } from '/Users/caishilin/.local/share/mise/installs/node/22.22.3/lib/node_modules/@earendil-works/pi-coding-agent/node_modules/marked/lib/marked.esm.js';

const root=process.cwd();
const output=path.join(root,'tasks/artifacts/sync-readmes-current-branding-features/evidence');
const files=['README.md','README_ZH.md',...fs.readdirSync(path.join(root,'docs/i18n')).filter(n=>fs.existsSync(path.join(root,'docs/i18n',n,'README.md'))).sort().map(n=>`docs/i18n/${n}/README.md`),'raycast-extension/README.md','docs/assets/README.md'];
const pages=files.map(file=>{
 const source=fs.readFileSync(path.join(root,file),'utf8');
 let html=marked.parse(source,{gfm:true});
 html=html.replace(/\b(src|href)="([^"]+)"/g,(all,attribute,value)=>{
  if (/^(https?:|data:|#)/.test(value))return all;
  return `${attribute}="${pathToFileURL(path.resolve(root,path.dirname(file),value)).href}"`;
 });
 return {file,html};
});
fs.writeFileSync(path.join(output,'rendered-readmes.json'),JSON.stringify(pages,null,2));
const data=JSON.stringify(pages).replace(/</g,'\\u003c');
fs.writeFileSync(path.join(output,'readme-preview.html'),`<!doctype html><html lang="zh-CN"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Seahorse README 同步预览</title><style>
:root{color-scheme:light;--bg:#fff;--ink:#1f2328;--muted:#656d76;--line:#d1d9e0;--soft:#f6f8fa;--link:#0969da}html[data-theme=dark]{color-scheme:dark;--bg:#0d1117;--ink:#e6edf3;--muted:#9198a1;--line:#3d444d;--soft:#151b23;--link:#4493f8}*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.6 -apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif}header{position:sticky;top:0;z-index:2;background:var(--bg);border-bottom:1px solid var(--line);padding:12px 24px;display:flex;gap:12px;align-items:center}select,button{font:inherit;padding:5px 10px;background:var(--soft);color:var(--ink);border:1px solid var(--line);border-radius:6px}main{max-width:1012px;margin:auto;padding:32px}h1,h2{border-bottom:1px solid var(--line);padding-bottom:.3em;line-height:1.3}h1{font-size:32px}h2{font-size:24px;margin-top:28px}a{color:var(--link);text-decoration:none}a:hover{text-decoration:underline}img{max-width:100%;height:auto}code,pre{font:85%/1.6 ui-monospace,SFMono-Regular,monospace}code{background:var(--soft);padding:.15em .35em;border-radius:4px}pre{padding:16px;background:var(--soft);overflow:auto;border-radius:6px}pre code{padding:0}li{margin-top:6px}table{border-collapse:collapse;display:block;overflow:auto}th,td{padding:7px 13px;border:1px solid var(--line)}tr:nth-child(2n){background:var(--soft)}sub{color:var(--muted)}
</style><header><label for="document">文档</label><select id="document">${files.map(f=>`<option value="${f}">${f}</option>`).join('')}</select><button id="theme" type="button">切换深浅色</button><span>本地 GFM 预览 · 未发布</span></header><main id="content"></main><script>const pages=${data};const menu=document.getElementById('document');function show(){document.getElementById('content').innerHTML=pages.find(p=>p.file===menu.value).html;window.scrollTo(0,0)}menu.addEventListener('change',show);document.getElementById('theme').addEventListener('click',()=>{document.documentElement.dataset.theme=document.documentElement.dataset.theme==='dark'?'light':'dark'});menu.value='README_ZH.md';show();</script></html>`);
console.log(JSON.stringify({rendered:pages.length,preview:path.join(output,'readme-preview.html')}));
