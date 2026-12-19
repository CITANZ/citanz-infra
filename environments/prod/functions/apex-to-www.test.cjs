const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const context = {};
vm.runInNewContext(fs.readFileSync(path.join(__dirname, 'apex-to-www.js'), 'utf8'), context);
const event = (host, uri, querystring = {}) => ({
  request: { uri, headers: { host: { value: host } }, querystring },
});

const redirected = context.handler(event('CITA.ORG.NZ', '/events', {
  id: { value: '1' },
  tag: { value: 'a', multiValue: [{ value: 'a' }, { value: 'b' }] },
  search: { value: 'a%20b' },
}));
assert.equal(redirected.statusCode, 301);
assert.equal(redirected.headers.location.value,
  'https://www.cita.org.nz/events?id=1&tag=a&tag=b&search=a%20b');

for (const hostname of ['www.cita.org.nz', 'prod.cita.org.nz']) {
  const original = event(hostname, '/events');
  assert.equal(context.handler(original), original.request);
}

console.log('Apex redirect tests passed.');
