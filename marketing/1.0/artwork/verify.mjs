// A normal run checks the saved release without Xcode, a renderer or a build folder.
// Use --write only after rendering all galleries and reviewing the new artwork.
import {readFileSync, writeFileSync, readdirSync} from 'node:fs'
import {createHash} from 'node:crypto'
import {fileURLToPath} from 'node:url'
import assert from 'node:assert/strict'
import {lineup, devices} from './lineup.mjs'

const dir = fileURLToPath(new URL('../', import.meta.url))
const update = process.argv.includes('--write')
const checkSVG = update || process.argv.includes('--embedded')
const sha = bytes => createHash('sha256').update(bytes).digest('hex')
const json = file => JSON.parse(readFileSync(dir + file, 'utf8'))
const digests = new Set()
const record = []

function image(file, width, height) {
  const bytes = readFileSync(dir + file)
  assert.equal(bytes.toString('hex', 0, 8), '89504e470d0a1a0a', file)
  assert.equal(bytes.toString('ascii', 12, 16), 'IHDR', file)
  const dimensions = [bytes.readUInt32BE(16), bytes.readUInt32BE(20), bytes[24], bytes[25]]
  assert.deepEqual(dimensions, [width, height, 8, 2], file)
  let offset = 8, end = false
  while (offset < bytes.length) {
    const tag = bytes.toString('ascii', offset + 4, offset + 8)
    assert.notEqual(tag, 'tRNS', file)
    offset += 12 + bytes.readUInt32BE(offset)
    if (tag === 'IEND') {
      end = true
      break
    }
  }
  assert(end && offset === bytes.length, file)
  const digest = sha(bytes)
  assert(!digests.has(digest), 'Repeated image: ' + file)
  digests.add(digest)
  return digest
}

const limits = {
  name:30, subtitle:30, promotional_text:170, description:4000, keywords:100,
  whats_new:4000, review_notes:4000, beta_description:4000, what_to_test:4000
}
const counts = {}
for (const [field, limit] of Object.entries(limits)) {
  const value = readFileSync(dir + field + '.txt', 'utf8').trim()
  const unit = field === 'keywords' ? 'bytes' : 'characters'
  const used = unit === 'bytes' ? Buffer.byteLength(value) : [...value].length
  assert(used > 0 && used <= limit, field)
  if (field === 'keywords') {
    const words = value.split(',')
    assert(words.every(v => v.length >= 2 && v === v.trim()))
    assert.equal(new Set(words.map(v => v.toLowerCase())).size, words.length)
  }
  counts[field] = {[unit]:used, limit}
}

const header = 'header/shutter-manager.png'
record.push({file:header, width:3840, height:1646, sha256:image(header, 3840, 1646)})
const search = 'search/shutter-manager.png'
record.push({file:search, width:3840, height:2560, sha256:image(search, 3840, 2560)})
assert.equal(lineup.length, 10)
const fixture = '../../ShutterManagerUITests/Fixtures/northwind.png'
image(fixture, 1088, 648)
for (const [device, [width, height]] of Object.entries(devices)) {
  const source = 'captures/' + device + '/'
  const captures = json(source + 'capture-manifest.json')
  assert.deepEqual(captures.map(c => c.file).sort(), lineup.map(s => s.source).sort())
  const files = readdirSync(dir + device).filter(f => !f.startsWith('.')).sort()
  assert.deepEqual(files, lineup.map(s => s.file))
  for (const [index, panel] of lineup.entries()) {
    const file = device + '/' + panel.file
    const raw = source + panel.source
    const original = captures.find(c => c.file === panel.source)
    assert.deepEqual([original.width, original.height], [width, height], raw)
    assert.equal(image(raw, width, height), original.sha256, raw)
    if (checkSVG) {
      const path = '../../build/shutter-manager-release/1.0/editable/' + file.replace('.png', '.svg')
      const svg = readFileSync(dir + path, 'utf8')
      const embedded = [...svg.matchAll(/data:image\/png;base64,([^"]+)"/g)]
      assert.equal(embedded.length, 1, file)
      assert.equal((svg.match(/<image /g)||[]).length, 1, file)
      assert.equal(sha(Buffer.from(embedded[0][1], 'base64')), original.sha256, file)
    }
    record.push({file, position:index+1, title:panel.title, width, height, source:raw, captureSha256:original.sha256,
                 sha256:image(file, width, height)})
  }
}

for (const [file, data] of [['assets.json', record], ['field-counts.json', counts]]) {
  if (update) writeFileSync(dir + file, JSON.stringify(data, null, 2) + '\n')
  else assert.deepEqual(data, json(file), 'Mismatch in ' + file)
}
console.log('Verified %d RGB PNGs, %d source captures, display order and %d field lengths%s.',
            record.length, lineup.length*Object.keys(devices).length, Object.keys(counts).length,
            checkSVG ? ', including embedded image hashes' : '')
