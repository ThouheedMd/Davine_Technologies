// Small web service used for the Week 9 CI/CD and deployment-strategy pipeline.
const http = require('http');
const os = require('os');

function createServer(options = {}) {
  const version = options.version || process.env.APP_VERSION || 'dev';
  // FAIL_HEALTH=true simulates a bad release (used for the controlled deployment issue)
  const failHealth = options.failHealth !== undefined
    ? options.failHealth
    : process.env.FAIL_HEALTH === 'true';

  return http.createServer((req, res) => {
    if (req.url === '/health') {
      if (failHealth) {
        res.writeHead(500, { 'Content-Type': 'application/json' });
        return res.end(JSON.stringify({ status: 'unhealthy', version }));
      }
      res.writeHead(200, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify({ status: 'ok', version }));
    }
    if (req.url === '/version') {
      res.writeHead(200, { 'Content-Type': 'text/plain' });
      return res.end(`version=${version}`);
    }
    res.writeHead(200, { 'Content-Type': 'text/html' });
    res.end(`<!DOCTYPE html><html><head><title>CI/CD App</title></head>
<body style="font-family:Arial;margin:40px">
<h1>CI/CD Demo App</h1>
<p>Version: <b>${version}</b></p>
<p>Served by pod: <b>${os.hostname()}</b></p>
</body></html>`);
  });
}

module.exports = { createServer };

if (require.main === module) {
  const port = process.env.PORT || 3000;
  createServer().listen(port, () => console.log(`App listening on ${port}`));
}
