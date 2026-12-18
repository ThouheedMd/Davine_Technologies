const test = require('node:test');
const assert = require('node:assert');
const http = require('node:http');
const { createServer } = require('../app');

function get(server, path) {
  return new Promise((resolve, reject) => {
    http.get({ port: server.address().port, path }, (res) => {
      let body = '';
      res.on('data', (c) => (body += c));
      res.on('end', () => resolve({ status: res.statusCode, body }));
    }).on('error', reject);
  });
}

async function withServer(options, fn) {
  const server = createServer(options).listen(0);
  await new Promise((r) => server.once('listening', r));
  try { await fn(server); } finally { server.close(); }
}

test('GET /health returns 200 and the version', async () => {
  await withServer({ version: '1.2.3', failHealth: false }, async (s) => {
    const r = await get(s, '/health');
    assert.strictEqual(r.status, 200);
    assert.strictEqual(JSON.parse(r.body).version, '1.2.3');
  });
});

test('GET /version returns the version string', async () => {
  await withServer({ version: '2.0.0', failHealth: false }, async (s) => {
    const r = await get(s, '/version');
    assert.strictEqual(r.body, 'version=2.0.0');
  });
});

test('GET / returns the HTML page', async () => {
  await withServer({ version: 'x', failHealth: false }, async (s) => {
    const r = await get(s, '/');
    assert.strictEqual(r.status, 200);
    assert.ok(r.body.includes('CI/CD Demo App'));
  });
});

test('health returns 500 when a fault is injected', async () => {
  await withServer({ version: 'bad', failHealth: true }, async (s) => {
    const r = await get(s, '/health');
    assert.strictEqual(r.status, 500);
  });
});
