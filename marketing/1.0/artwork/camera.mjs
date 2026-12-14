// The camera, lens reflection and landscape are vector artwork. All measurements
// here are in the viewBox of the drawing. No external fonts or images are used.
export const ink = '#0A1C29', cream = '#FFF0C9', amber = '#FFB344'
export const orange = '#FA623F', teal = '#15858A', sea = '#81D6C7'
export const repeat = (n, fn) => Array.from({length:n}, (_,i)=>fn(i)).join('')
export const svg = (w,h,body) => `<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">${body}</svg>`
export const group = (trans,body) => `<g transform="${trans}">${body}</g>`
export const box = (x,y,w,h,c,r=0) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="${c}"/>`
export const dot = (x,y,r,c) => `<circle cx="${x}" cy="${y}" r="${r}" fill="${c}"/>`
export const ring = (x,y,r,c,t) => `<circle cx="${x}" cy="${y}" r="${r}" fill="none" stroke="${c}" stroke-width="${t}"/>`
export const path = (d,c,s='none',t=1) => `<path d="${d}" fill="${c}" stroke="${s}" stroke-width="${t}" stroke-linejoin="round" stroke-linecap="round"/>`
export const line = (x,y,X,Y,c,t=2) => path(`M${x} ${y}L${X} ${Y}`,'none',c,t)
export const star = (x,y,s,c) => group(`translate(${x} ${y}) scale(${s})`,path('M0-1Q.1-.09 .8 0Q.1 .07 0 1Q-.1 .07-.8 0Q-.1-.09 0-1',c))
const spoke = (i,n,top,len,w,color) => group(`rotate(${i*360/n})`,box(-w/2,top,w,len,color,w/2))

// The six blades echo the app icon. Each blade ends at a different vertex of the opening.
export const iris = (color,bg) => dot(0,0,40,color) + repeat(6,i=>group(`rotate(${60*i})`,
  path('M-9-15.59H9L30.2 21.12','none',bg,3.6))) + path('M-9-15.59H9L18 0L9 15.59H-9L-18 0Z',bg)

const varnish = '#12384A', metal='#C8DDDB', shadow='#819CA7', ice='#F7FFF6'
const gradients = `<defs>
  <linearGradient id="alloy" x1="0" x2="1">
    <stop stop-color="#83A0AC"/><stop offset=".035" stop-color="#F7FFF6"/>
    <stop offset=".12" stop-color="#D7E5DF"/><stop offset=".49" stop-color="#ADC7C9"/>
    <stop offset=".9" stop-color="#E9F3E8"/><stop offset=".97" stop-color="#CFDDD3"/>
    <stop offset="1" stop-color="#7D98A2"/>
  </linearGradient>
  <linearGradient id="hide" x1="0" y1="0" x2=".18" y2="1">
    <stop stop-color="#22898C"/><stop offset="1" stop-color="#155467"/>
  </linearGradient>
  <linearGradient id="glass" x1=".45" y1="0" x2=".5" y2=".72">
    <stop stop-color="#238297"/><stop offset=".4" stop-color="#77CCB6"/>
    <stop offset=".78" stop-color="#FFD990"/><stop offset="1" stop-color="#FF8853"/>
  </linearGradient>
  <pattern id="grain" width="8" height="8" patternUnits="userSpaceOnUse">
    <path fill="#081B28" opacity=".26" d="M0 0h2v2H0ZM4 4h2v2H4Z"/>
  </pattern>
  <clipPath id="glassEdge"><circle r="110"/></clipPath>
</defs>`

function skyInLens() {
  const mountains = path('M-120 14L-94-2L-81 3L-59-16L-38 5L-14 20L20 14L53-8L77-22L112 17V111H-120Z','#EB6743')+
    path('M-126 12L-102 20L-75 12L-60 18L-31-8L-20 4L-5-8L12 0L25-23L37-11L44-16L70 12L86 5L116 21V120H-126Z','#914056')+
    path('M-123 35L-99 19L-82 24L-66 10L-56 14L-38-3L-33-2L-12-30L11-2L23 1L45 22L68 20L99-5L123 11V118H-123Z','#1A5364')+
    path('M-38-3L-33-2L-12-30L11-2L23 1L41 18L18 7L4 5L-9-11L-4 0L-19-6L-30 4L-27-3L-46 11Z',cream)+
    path('M-110 27L-89 23L-81 34L-49 38L-33 47L7 49L21 43L45 41L76 27L110 22V120H-110Z',ink)+
    path('M-55 49H56L20 56L39 62L8 70L22 81L-23 87L-3 76L-22 66L0 60Z',teal)+
    path('M-13 50H39L10 54H-3ZM-12 59H23L5 62H-19ZM-4 73H10L-11 76H-23Z',amber)
  return `<g clip-path="url(#glassEdge)">`+
    box(-112,-112,224,224,'url(#glass)')+
    dot(34,-20,42,amber)+dot(34,-20,32,cream)+
    line(-70,-33,-25,-33,cream,2)+line(-39,-51,10,-51,ice,1.4)+line(57,-41,93,-41,cream,2.5)+
    star(-54,-49,7,ice)+star(-4,-77,5,ice)+star(63,-55,3,ice)+mountains+
    `<path d="M-99-53A112 112 0 0 1 35-107L-108 11Z" fill="#fff" opacity=".13"/>`+
    `</g>`
}

function lens() {
  return dot(0,9,228,'#071520') + dot(0,0,228,ink) + dot(0,0,221,'url(#alloy)')+
    dot(0,0,213,ink)+ring(0,0,205,amber,6)+dot(0,0,198,'#234454')+
    repeat(132,i=>spoke(i,132,-198,14,4.5,ink))+
    dot(0,0,182,ink)+ring(0,0,182,'#65858C',2)+ring(0,0,176,'#405D69',3)+
    dot(0,0,167,'#122B39')+ring(0,0,162,'#4B6D7A',1.4)+
    repeat(60,i=>spoke(i,60,-157,i%5 ? 5 : 12,i%5 ? 1.8 : 3,i%5 ? '#547581' : metal))+
    dot(0,0,139,ink)+ring(0,0,139,'#4C6B73',2)+dot(0,0,130,'#135061')+
    ring(0,0,126,'#319591',3)+dot(0,0,120,ink)+skyInLens()+
    path('M-95-49A107 107 0 0 1-28-103','none',ice,6)+
    path('M55 94Q87 78 99 43','none',sea,4)+
    path('M-89-172A194 194 0 0 1-19-193','none',ice,3.5)+
    path('M-7-209H7L0-199Z',orange)+star(-73,-69,10,ice)+dot(-73,-51,3.5,ice)
}

function screw(x,y,angle) {
  return group(`translate(${x} ${y}) rotate(${angle})`,
    dot(0,0,7,ink)+dot(0,0,5.4,metal)+line(-4,0,4,0,ink,1.6))
}
function dial(x,y,width) {
  return group(`translate(${x} ${y})`,
    box(-width/2-4,-4,width+8,34,ink,7)+box(-width/2,0,width,25,'url(#alloy)',4)+
    repeat(Math.floor(width/6),i=>box(-width/2+3+i*6,6,3,17,ink,1))+
    box(-width/2+5,1,width-10,2,ice,1))
}
function strapLug(x) {
  return group(`translate(${x} -84)`,
    ring(0,0,21,ink,16)+ring(0,0,21,metal,7)+dot(0,0,11,ink))
}

// Centred on the lens. The landscape stays level when the camera is tilted.
export function camera(tilt) {
  const outline='M-370-189H-149Q-137-189-129-202L-95-251Q-86-265-69-265H63Q80-265 90-251L124-200Q133-189 148-189H323Q359-189 359-154V160Q359 194 323 194H-370Q-405 194-405 160V-154Q-405-189-370-189Z'
  const body=path(outline,'url(#alloy)',ink,8)+
    path('M-397-148Q-397-181-367-181H-151Q-128-181-122-192L-89-243Q-80-257-67-257H69','none',ice,4)+
    box(-404,-113,761,270,ink,5)+box(-401,-108,756,258,'url(#hide)',3)+
    box(-400,-108,754,258,'url(#grain)')+
    box(-394,158,743,5,ice,2)+box(-387,179,722,5,shadow,2)+
    path('M-404-103Q-404-117-387-117H-321Q-302-117-295-95L-277-50V101L-306 154H-389Q-405 154-405 143Z',varnish,ink,7)+
    path('M-391-92Q-391-104-382-104H-330Q-313-104-310-88L-297-44V98L-318 139H-382Q-391 139-391 130Z','#102B3A')+
    repeat(14,i=>line(-377,-88+i*16,-328,-88+i*16,'#224555',3))+
    box(-378,-170,106,37,ink,17)+box(-370,-165,89,23,'#486876',11)+
    repeat(9,i=>line(-361+8*i,-164,-361+8*i,-144,ink,3))+
    box(-217,-167,41,31,ink,10)+dot(-196,-151,11,orange)+dot(-200,-155,3,cream)+
    path('M-116-189L-83-241Q-79-248-68-248H66Q76-248 81-240L111-189Z',varnish,ink,6)+
    path('M-96-201L-76-235H75L92-201Z','#08131F')+
    box(191,-171,115,40,ink,8)+box(198,-165,101,28,'#F7EFD6',4)+
    repeat(13,i=>box(203+i*7.3,-164,3,26,shadow))+
    screw(331,-145,-33)+screw(-378,174,32)+screw(331,173,-15)+
    dot(267,91,22,ink)+dot(267,90,16,'url(#alloy)')+dot(267,90,9,shadow)+
    dot(285,-56,16,ink)+dot(285,-56,11,orange)+dot(282,-60,3,cream)+
    box(-257,-43,24,59,ink,12)+box(-252,-38,14,44,shadow,8)+
    line(-136,192,137,192,ink,3)
  const hardware=strapLug(-415)+strapLug(370)+
    dial(-254,-218,96)+dial(263,-215,120)+
    box(-370,-206,51,23,ink,7)+box(-363,-210,37,14,orange,5)+
    box(-48,-280,94,19,ink,4)+box(-42,-278,82,11,metal,2)
  return gradients+group(`rotate(${tilt})`,hardware+body+group(`rotate(${-tilt})`,lens()))
}

export function strap(x,y,angle) {
  return group(`translate(${x} ${y}) rotate(${angle})`,
    box(-1000,-54,1020,108,ink,12)+box(-1000,-49,1005,98,'#145562',9)+
    [cream,amber,orange].map((c,i)=>box(-1000,i*20-30,995,20,c)).join('')+
    repeat(32,i=>line(-970+i*30,-40,-956+i*30,-40,sea,1.8)+line(-970+i*30,40,-956+i*30,40,sea,1.8))+
    box(-108,-56,77,112,ink,6)+box(-99,-49,58,98,shadow,5)+box(-93,-41,46,82,ink,3)+
    box(-85,-39,23,78,metal,3))
}
