import {ink, cream, amber, orange, teal, sea} from './camera.mjs'

export const devices = {'iphone-6.9':[1320,2868], 'iphone-6.3':[1206,2622], 'ipad-13':[2064,2752]}
const sunrise = [amber, ink, cream, orange, '#A93F44']
const night = [ink, cream, amber, orange, teal]
const daylight = [cream, ink, amber, teal, '#175367']
const lake = ['#105168', cream, '#27A3A3', amber, orange]
const mist = ['#A8E6D2', ink, cream, sea, teal]

// IDs match the XCTest attachments. Reorder this list to change the store sequence.
const panels = [
  ['02-gear-detail',    'Keep tabs',    'on your gear',  sunrise],
  ['05-sun-and-moon',   'Time the',     'golden hour',   night],
  ['07-light-meter',    'Dial in',      'exposure',      daylight],
  ['04-shoot-detail',   'Pack with',    'a checklist',   lake],
  ['01-inventory',      'Track your',   'kit’s value',   mist],
  ['09-depth-of-field', 'Check depth',  'of field',      daylight],
  ['10-milky-way',      'Find a',       'dark night',    night],
  ['03-shoots',         'Plan your',    'next shoot',    sunrise],
  ['08-film-rolls',     'Log each',     'roll of film',  lake],
  ['06-tools',          '13 tools for', 'the field',     mist],
]
export const lineup = panels.map(([id, first, second, palette], i) => ({
  source: id+'.png',
  file: String(i+1).padStart(2,'0') + '-' + id.slice(3) + '.png',
  title: first+' '+second, first, second, palette
}))
