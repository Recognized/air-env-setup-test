const test = require('node:test')
const assert = require('node:assert')
const { summary } = require('./report')
test('counts passed results', () => assert.equal(summary([{ ok: true }, { ok: false }]), '1/2 passed'))
