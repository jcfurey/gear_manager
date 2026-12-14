// Frame one unmodified app capture per editable SVG. The PNGs are the upload files.
import {readFileSync, writeFileSync, mkdirSync} from 'node:fs'
import {fileURLToPath} from 'node:url'
import {execFileSync} from 'node:child_process'
import {svg, dot, group, path, line, box, ring, iris, star, repeat, ink} from './camera.mjs'
import {lineup, devices} from './lineup.mjs'

const dir = fileURLToPath(new URL('../',import.meta.url))
const output = dir+'../../build/shutter-manager-release/1.0/'
const url = file => 'data:image/png;base64,'+readFileSync(file).toString('base64')
const placed = (href,x,y,w,h) => `<image xlink:href="${href}" x="${x}" y="${y}" width="${w}" height="${h}" preserveAspectRatio="xMidYMid meet"/>`
const escape = s => s.replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;')

function headline({first,second,title},bg,fg,pad) {
  const size = pad ? 141 : 163
  const type = (v,y) => `<text text-anchor="middle" fill="${fg}" y="${y}" font-family="Avenir Next" font-weight="700" font-size="${size}" letter-spacing="-${size*.031}">${escape(v)}</text>`
  const emblem = group('translate(0 83)',group('scale(.89)',iris(fg,bg))+
    repeat(3,i=>line(-177,i*15-15,-57,i*15-15,fg,5)+line(57,i*15-15,177,i*15-15,fg,5)))
  return emblem+(pad ? type(title,290) : type(first,274)+type(second,446))
}

function landscape([bg,fg,sun,far,near],w,h,pad) {
  const r = pad ? 1040 : 744, y = pad ? 1730 : 1790
  const halo = dot(w/2,y,r,sun)+repeat(5,i=>ring(w/2,y,r+33+i*29,sun,6))
  const s = pad ? 1.32 : 1
  const ridge = group(`translate(0 ${h-1210*s}) scale(${w/1320} ${s})`,
    path('M-2 327L75 232L181 342L468 202L897 390L1114 223L1165 264L1266 137L1322 194V1212H-2Z',far)+
    path('M-2 403L59 516L105 478L211 574L698 409L1139 508L1214 400L1250 428L1322 335V1212H-2Z',near)+
    path('M-2 627L53 699L172 806L394 936L1149 662L1197 634L1250 656L1322 601V1212H-2Z',ink))
  return box(0,0,w,h,bg)+halo+ridge+
    group(`scale(${s})`,star(70,649,34,fg)+star(108,758,11,fg))+
    group(`translate(${w} 0) scale(${-s} ${s})`,star(97,860,27,fg)+star(66,743,13,fg))
}

function layout(panel,bitmap,width,height,pad) {
  // Keep the same optical margins for both phone sizes, including the taller 6.3" ratio.
  const w = pad ? width : 1320, h = height*w/width
  const sw = pad ? 1690 : 1012, sh = sw*height/width
  const x = (w-sw)/2, y = pad ? 390 : 566, r = pad ? 51 : 119
  const [bg,fg] = panel.palette
  const edge = (border,color,dy=0) => box(x-border,y-border+dy,sw+border*2,sh+border*2,color,r+border)
  const frame = edge(16,'#05131D',17)+edge(16,fg)+edge(8,'#000')+
    `<defs><clipPath id="screen">${edge(0,'white')}</clipPath></defs>`+
    `<g clip-path="url(#screen)">${placed(bitmap,x,y,sw,sh)}</g>`
  return svg(width,height,group(`scale(${width/w})`,
    landscape(panel.palette,w,h,pad)+group(`translate(${w/2} 0)`,headline(panel,bg,fg,pad))+frame))
}

function render(source,dest,width) {
  const options = width ? ['-w',String(width)] : []
  execFileSync('rsvg-convert',[...options,'-o',dest,source])
}
const proofOnly = process.argv.includes('--proof')
const selected = process.argv.slice(2).filter(k=>k!=='--proof')
for (const device of selected.length ? selected : Object.keys(devices)) {
  if (!Object.hasOwn(devices,device)) throw Error('Unknown capture size: '+device)
  const [width,height] = devices[device], pad = device==='ipad-13'
  const previews = output+'proofs/'+device+'/'
  const source = output+'editable/'+device+'/'
  for (const d of [previews,source]) mkdirSync(d,{recursive:true})
  if (!proofOnly) mkdirSync(dir+device,{recursive:true})
  const panes = []
  for (const panel of lineup) {
    const capture = dir+'captures/'+device+'/'+panel.source
    const file = source+panel.file.replace('.png','.svg')
    writeFileSync(file,layout(panel,url(capture),width,height,pad)+'\n')
    if (!proofOnly) render(file,dir+device+'/'+panel.file)
    const sample = previews+panel.file
    render(file,sample,pad ? 600 : 396)
    panes.push(sample)
  }
  const w = pad ? 282 : 232, h = Math.ceil(w*height/width)
  const columns = 5, W = columns*(w+14)+14, H = Math.ceil(panes.length/columns)*(h+14)+14
  const sheet = svg(W,H,box(0,0,W,H,'#EDF1ED')+panes.map((file,i)=>
    placed(url(file),14+(i%columns)*(w+14),14+Math.floor(i/columns)*(h+14),w,h)).join(''))
  writeFileSync(output+device+'-proof.svg',sheet)
  render(output+device+'-proof.svg',output+device+'-proof.png')
  console.log(device,proofOnly ? 'Proof only' : 'Rendered',panes.length)
}
