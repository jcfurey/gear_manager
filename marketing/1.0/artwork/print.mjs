// Artwork for the header and the fictional camera record in the UI-test library.
import {execFileSync} from 'node:child_process'
import {mkdirSync, writeFileSync} from 'node:fs'
import {fileURLToPath} from 'node:url'
import {camera, strap, svg, group, box, path, ring, star, dot, repeat, ink, cream, amber, orange, teal, sea} from './camera.mjs'

const dir = fileURLToPath(new URL('../',import.meta.url))
const build = dir+'../../build/shutter-manager-release/1.0/'
const fixtures = dir+'../../ShutterManagerUITests/Fixtures/'
for (const folder of [build,fixtures,dir+'header/',dir+'search/']) mkdirSync(folder,{recursive:true})
function render(name, source, png, width) {
  const file = dir+'artwork/'+name+'.svg'
  writeFileSync(file,source+'\n')
  execFileSync('rsvg-convert',[file,'-o',png])
  execFileSync('rsvg-convert',[file,'-w',String(width),'-o',build+name+'.png'])
}

const sun = (x,y,r,n) => dot(x,y,r,amber)+repeat(n,i=>ring(x,y,r+(i+1)*r*.036,amber,r*.006))
const peaks = path('M-5 1200L309 760L381 814L577 617L896 886L1204 824L1918 1302L2707 1012L3050 795L3136 892L3414 665L3459 700L3597 538L3850 795V1650H-5Z',orange)+
  path('M-5 810L181 995L321 916L486 971L567 925L827 1122L1371 923L2130 1242L2870 1098L3102 1044L3397 822L3482 967L3523 952L3850 1176V1650H-5Z','#AD454A')+
  path('M-5 1301L230 1117L391 1188L714 853L914 1065L1207 1191L2169 1293L2921 908L3273 1189L3317 1163L3565 1308L3850 1095V1650H-5Z',teal)+
  path('M514 1062L714 853L915 1066L800 997L741 989L702 945L669 1014L628 1011L567 1074L595 1028Z',sea)+
  path('M-5 1009L185 1191L240 1177L414 1360L501 1328L706 1418L937 1247L1920 1527L2599 1418L3043 1266L3132 1380L3308 1317L3376 1357L3587 1165L3661 1198L3850 1024V1650H-5Z','#134458')+
  path('M-5 1381L364 1513L635 1485L1170 1646H2700L2990 1531L3451 1483L3762 1324L3850 1339V1650H-5Z',ink)
const stars = [[168,233,52],[358,152,14],[548,402,42],[702,187,22],[676,331,12],[215,683,22],
  [2952,160,33],[3038,102,13],[3290,690,48],[3515,540,15],[3673,417,18],[3111,636,35]]
// The lens is centred in the 1646 x 661 safe area for Apple's alternate crops.
const angle = -8
const rig = group(`rotate(${angle})`,strap(-415,-84,27)+strap(370,-84,169))+camera(angle)
const sky = stars.map(([x,y,r])=>star(x,y,r,cream)).join('')
const header = svg(3840,1646,
  box(0,0,3840,1646,ink)+sky+sun(1870,813,1010,5)+peaks+
  group('translate(1920 823) scale(2.61)',rig))
// The taller search card has more room above the sun and below the foothills.
const search = svg(3840,2560,
  box(0,0,3840,2560,ink)+group('translate(0 95)',sky)+
  sun(1920,1230,1090,5)+group('translate(0 511) scale(1 1.25)',peaks)+
  group('translate(1920 1260) scale(3.28)',rig))
const photo = svg(1088,648,group('scale(.8)',box(0,0,1360,810,cream)+sun(680,413,376,4)+
  group('translate(-280 20) scale(.5)',peaks)+
  group('translate(705 422) scale(1.22)',camera(-6))))
render('northwind',photo,fixtures+'northwind.png',680)
render('header',header,dir+'header/shutter-manager.png',1280)
render('search',search,dir+'search/shutter-manager.png',768)
