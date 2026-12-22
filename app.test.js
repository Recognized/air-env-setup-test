const test = require('node:test')
const assert = require('node:assert')
const { server } = require('./app')
test('answers ok', async () => {
    await new Promise((done) => server.listen(0, done))
    const response = await fetch(`http://localhost:${server.address().port}/`)
    assert.equal(await response.text(), 'ok\n')
    server.close()
})
