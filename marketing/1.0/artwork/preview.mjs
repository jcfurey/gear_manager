// Self-contained preview of the English product page. All images are local.
import {readFileSync,writeFileSync,mkdirSync} from 'node:fs'
import {lineup,devices} from './lineup.mjs'
import {fileURLToPath} from 'node:url'
import './verify.mjs'

const root = fileURLToPath(new URL('../',import.meta.url))
const out = root+'../../build/shutter-manager-release/1.0/'
const data = path => 'data:image/png;base64,'+readFileSync(root+path).toString('base64')
const escape = s => s.replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('"','&quot;')
const copy = name => escape(readFileSync(root+name+'.txt','utf8').trim())
const sets = [
  ['iphone-6.9','phone','iPhone 6.9″'],
  ['iphone-6.3','medium','iPhone 6.3″'],
  ['ipad-13','tablet','iPad 13″']
]
mkdirSync(out,{recursive:true})

function strip([device,id,label],index) {
  const [w,h] = devices[device]
  const cards = lineup.map(({file,title},i)=>`<button class="shot" aria-label="Enlarge ${escape(title)} on ${label}" data-number="${i}"><img alt="${escape(title)}" loading="lazy" width="${w}" height="${h}" src="${data(device+'/'+file)}"></button>`)
  return `<div class="strip" role="group" aria-label="${label}" id="${id}" ${index?'hidden':''}>${cards.join('')}</div>`
}
function paragraph(block) {
  const [title,...body] = block.split('\n')
  if (!body.length) return `<p>${title}</p>`
  return `<h3>${title}</h3><ul>${body.map(s=>'<li>'+s.replace(/^• /,'')+'</li>').join('')}</ul>`
}

const page = `<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>${copy('name')} · 1.0.0 · Store preview</title>
<style>
:root{color-scheme:light;--ink:#0a1c29;--line:#e0e3e2;--side:clamp(16px,4vw,38px);font:17px/1.5 system-ui,sans-serif;color:var(--ink);background:#edf3f0}
*{box-sizing:border-box} body{margin:0} main{max-width:1050px;margin:auto;background:white;min-height:100vh}
.cover{width:100%;aspect-ratio:3840/1646;display:block} header,.row,.switch,footer,dialog nav{display:flex;align-items:center}
header{gap:clamp(14px,3vw,24px);margin:24px var(--side)}
header img{width:clamp(83px,14vw,124px);border-radius:22%;box-shadow:0 2px 8px #0a1c2916}
h1,h2,h3,p,ul{margin:0}h1,h2,h3{letter-spacing:-.035em;line-height:1.15}
h1{font-size:clamp(21px,4.7vw,34px)}header p{color:#576267;margin:4px 0 8px;line-height:1.22;font-size:clamp(15px,3vw,20px)}
small{font-size:12px;font-weight:650;letter-spacing:.06em;text-transform:uppercase;color:#55666e}
section{margin:0 var(--side);border-top:1px solid var(--line);padding:24px 0}
h2{font-size:24px}h3{font-size:19px;margin:1.1em 0 .25em}section p,ul{max-width:72ch;text-wrap:pretty}
.row{justify-content:space-between;gap:12px;margin-bottom:20px;flex-wrap:wrap}
.switch{border-radius:100px;background:#ecf0f0;padding:3px}button{appearance:none;border:none;cursor:pointer;border-radius:100px;font:inherit;font-size:14px;font-weight:600;padding:10px 16px;background:none;color:inherit}
button[aria-pressed="true"]{background:var(--ink);color:white}button:focus-visible{outline:3px solid #1285ba;outline-offset:3px}
.strip{display:flex;gap:14px;margin-inline:calc(var(--side)*-1);padding:4px var(--side) 16px;scroll-snap-type:x mandatory;scroll-padding:var(--side);overflow-x:auto;overscroll-behavior-x:contain}
[hidden]{display:none!important}.shot{flex:0 0 auto;scroll-snap-align:start;padding:0;border-radius:16px;overflow:hidden;cursor:zoom-in}.shot img{display:block;height:min(540px,125vw,64vh);width:auto}#tablet img{height:min(510px,109vw,62vh)}
.lead{font-size:19px;letter-spacing:-.02em;font-weight:520;color:#105868;margin-bottom:18px}p+p{margin-top:1em}
li+li{margin-top:.45em}ul{padding-left:1.3em}
footer{padding:20px var(--side) 36px;font-size:14px;background:#0a1c29;color:#fff1cf;justify-content:space-between;flex-wrap:wrap;gap:10px}
dialog{border:none;padding:0;background:none;color:white;width:min(100%,980px);max-width:100%;overflow:visible}
dialog::backdrop{background:rgb(4 12 19/.95)}dialog img{display:block;margin:auto;max-width:96vw;max-height:min(82dvh,100dvh - 100px);object-fit:contain;border-radius:12px}
dialog nav{justify-content:center;gap:14px;margin-top:14px}dialog button{background:#ffffff24;font-size:16px;padding:9px 18px}#count{font-variant-numeric:tabular-nums}
@media(max-width:560px){h2{font-size:21px}body{font-size:16px}small{font-size:10px}section{padding:19px 0}button{font-size:13px;padding:10px 11px}.lead{font-size:17px}.row{margin-bottom:12px}.strip{gap:10px}.shot{border-radius:12px}dialog nav{gap:9px}dialog button{padding:11px 13px}}

.switch{flex-wrap:wrap;border-radius:24px}
.hero-copy{flex:1}.hero-copy small{display:block}
.chapter{display:flex;justify-content:space-between;align-items:center;gap:.8em;flex-wrap:wrap;margin-top:8px}
.chapter a{color:#0a5b63;font-weight:600;text-underline-offset:4px}
summary{cursor:pointer;font-size:19px;font-weight:650;padding-block:5px}
details img{display:block;width:100%;max-width:690px;height:auto;border-radius:12px;margin:14px auto 0}
footer small{color:#d5dede}
h3{font-size:15px;letter-spacing:.06em;color:#155467;margin:1.65em 0 .65em}
li::marker{color:#d96c23}
@media(max-width:400px){.switch button{padding:11px 8px;font-size:12px}header img{width:74px}header{gap:10px}.hero-copy p{font-size:14px}}
@media(prefers-color-scheme:dark){
:root{color-scheme:dark;background:#06131c;--ink:#f9f3e6;--line:#32434b}
main{background:#0c1e29}header p,small{color:#c0cdd0}.switch{background:#193240}
button[aria-pressed="true"]{background:#ffb344;color:#0a1c29}.lead,h3,.chapter a{color:#99e1d4}
}
</style></head>
<body><main>
<img class="cover" src="${data('header/shutter-manager.png')}" width="3840" style="height:auto" alt="A silver and teal camera on a striped strap, reflecting a mountain sunrise in its lens">
<header><img alt="" src="${data('../../ShutterManager/Assets.xcassets/AppIcon.appiconset/AppIcon.png')}"><div class="hero-copy"><h1>${copy('name')}</h1><p>${copy('subtitle')}</p><small>Store preview &nbsp; / &nbsp; 1.0.0</small></div></header>
<section><div class="row"><h2>Screenshots</h2><div class="switch" role="group" aria-label="Screen size">
${sets.map(([,id,label],i)=>`<button aria-pressed="${i===0}" aria-controls="${id}">${label}</button>`).join('')}
</div></div>
${sets.map(strip).join('')}
</section>
<section><details><summary>Search results artwork</summary>
<img src="${data('search/shutter-manager.png')}" width="3840" height="2560" alt="The camera over the mountain range in the taller search artwork">
</details></section>
<section><h2>About Shutter Manager</h2>
<p class="lead" style="margin-top:.8em">${copy('promotional_text')}</p>
${copy('description').split('\n\n').map(paragraph).join('\n')}
</section>
<section><h2>Furey Labs</h2><div class="chapter">
<a href="https://jcfurey.github.io/shutter-manager-site/support.html">App support</a>
<a href="https://jcfurey.github.io/shutter-manager-site/privacy.html">Privacy policy</a>
</div></section>
<footer><span>${copy('name')}</span><small>English (U.S.) &nbsp; / &nbsp; iPhone &amp; iPad</small></footer>
</main>
<dialog aria-label="Full-size screenshots"><img id="large" alt=""><nav><button id="back" aria-label="Previous screenshot">←</button><span id="count" aria-live="polite"></span><button id="next" aria-label="Next screenshot">→</button><button id="close">Close</button></nav></dialog>
<script>
const $=s=>document.querySelector(s), all=s=>Array.from(document.querySelectorAll(s))
const dialog=$('dialog')
let current=0
all('.switch button').forEach(b=>b.onclick=()=>{
  all('.switch button').forEach(other=>{
    other.setAttribute('aria-pressed',b===other)
    $('#'+other.getAttribute('aria-controls')).hidden=b!==other
  })
})
function view(index){
  const images=all('.strip:not([hidden]) img')
  current=(index+images.length)%images.length
  const focused=images[current]
  $('#large').src=focused.src
  $('#large').alt=focused.alt
  $('#count').textContent=(current+1)+' / '+images.length
}
all('.shot').forEach(b=>b.onclick=()=>{view(+b.dataset.number);dialog.showModal()})
$('#back').onclick=()=>view(current-1)
$('#next').onclick=()=>view(current+1)
$('#close').onclick=()=>dialog.close()
dialog.onclick=e=>{if(e.target===dialog)dialog.close()}
dialog.onkeydown=e=>{if(e.key==='ArrowLeft')view(current-1);if(e.key==='ArrowRight')view(current+1)}
dialog.onclose=()=>{if(!dialog.open)$('#large').removeAttribute('src')}
</script></body></html>`
writeFileSync(out+'listing-preview.html',page)
console.log('Offline preview: '+out+'listing-preview.html')
