// node explore/wiring/shots.mjs SITE_BEFORE SITE_AFTER: the blueprint box of the calculator, before and after, on desktop and phone.
import { createRequire } from 'node:module'; const { chromium } = createRequire(import.meta.url)('playwright');
import http from 'node:http'; import {readFileSync,existsSync,statSync} from 'node:fs'; import path from 'node:path';
const mime={'.html':'text/html; charset=utf-8','.js':'text/javascript','.css':'text/css','.json':'application/json','.wasm':'application/wasm','.png':'image/png','.svg':'image/svg+xml'};
const serve=(root,port)=>new Promise(r=>{const s=http.createServer((q,a)=>{let f=path.join(root,decodeURIComponent(new URL(q.url,'http://x').pathname)); if(existsSync(f)&&statSync(f).isDirectory())f=path.join(f,'index.html'); if(!existsSync(f)){a.writeHead(404);return a.end();} a.writeHead(200,{'content-type':mime[path.extname(f)]??'application/octet-stream'});a.end(readFileSync(f));}).listen(port,'127.0.0.1',()=>r(s));});
const ss=[await serve(process.argv[2],8101),await serve(process.argv[3],8102)];
const b=await chromium.launch();
for(const [w,port] of [['before',8101],['after',8102]]) for(const [n,hash,vw] of [['1.5','silicon=1.5&p=serpulo',1100],['3','silicon=3&p=serpulo',1100],['4.5','silicon=4.5&p=serpulo',1100],['6','silicon=6&p=serpulo',1100],['7.5','silicon=7.5&p=serpulo',1100],['graphite','graphite=1&p=serpulo',1100],['large','silicon=30&p=serpulo',1100],['phone','silicon=4.5&p=serpulo',390],['phone-1.5','silicon=1.5&p=serpulo',390],['phone-6','silicon=6&p=serpulo',390],['phone-graphite','graphite=1&p=serpulo',390]]) {
  const p=await b.newPage({viewport:{width:vw,height:1400},deviceScaleFactor:2}); p.on('pageerror',e=>console.log(w,n,'ERR',e.message)); p.on('console',m=>m.type()==='error'&&console.log(w,n,m.text().slice(0,200)));
  await p.goto(`http://127.0.0.1:${port}/calc/#${hash}`); await p.click('#c-bp-btn'); await p.waitForFunction(()=>/tiles/.test(document.querySelector('#c-bp')?.innerText??''),null,{timeout:60000}).catch(e=>console.log(w,n,'timeout'));
  await p.waitForTimeout(600);
  if(w==='after') await p.evaluate(()=>{const d=document.querySelector('.bp-known'); if(d) d.open=location.hash.includes('silicon=4.5')});
  await p.waitForTimeout(200);
  const el=await p.$('.bp-row'); await el.screenshot({path:`explore/wiring/shots/${w}-${n}.png`});
  if(!n.startsWith('phone')) console.log(w,n,(await p.innerText('#c-bp')).replace(/\s+/g,' ').slice(0,420));
  console.log(w,n,'overflow',await p.evaluate(()=>document.documentElement.scrollWidth-innerWidth)); await p.close();
}
await b.close(); ss.forEach(s=>s.close());
