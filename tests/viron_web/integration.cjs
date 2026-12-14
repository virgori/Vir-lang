// Black-box tests of the native Vir CLI against a real loopback HTTP server.
// Node is test-only; production runtime uses native Vir, curl and openssl.
const assert = require('node:assert/strict');
const http = require('node:http');
const https = require('node:https');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const crypto = require('node:crypto');
const { spawn, execFile } = require('node:child_process');
const { promisify } = require('node:util');
const execute = promisify(execFile);

const binary = path.resolve(process.argv[2]);
const root = fs.mkdtempSync(path.join(os.tmpdir(), 'viron-web-test-'));
const home = path.join(root, 'vir home');
fs.mkdirSync(home, { mode: 0o700 });
const archive = path.join(root, 'sample archive.tar.zst');
const archiveBytes = Buffer.concat([Buffer.from([0x28, 0xb5, 0x2f, 0xfd]), Buffer.alloc(2500000, 42)]);
fs.writeFileSync(archive, archiveBytes);
const secret = 'access.TOP-SECRET~123';
const refreshSecret = 'refresh.TOP-SECRET+456';
let base, mode = 'success', requests = [], polls = [], challenge, redirectUri, refreshCount = 0, tlsServer;
const serverErrors = [];
const server = http.createServer(async (request, response) => {
  try {
    const chunks = [];
    for await (const chunk of request) chunks.push(chunk);
    const body = Buffer.concat(chunks);
    const url = new URL(request.url, base);
    const form = new URLSearchParams(body.toString());
    requests.push({ path: url.pathname, query: url.searchParams, headers: request.headers, body, form, at: Date.now() });
    const json = (status, value) => {
      response.writeHead(status, { 'Content-Type': 'application/json' });
      response.end(typeof value === 'string' ? value : JSON.stringify(value));
    };
    if (url.pathname === '/device') {
      assert.equal(request.method, 'POST');
      assert.equal(form.get('client_id'), 'test public client');
      assert.equal(form.get('scope'), 'packages:read packages:write');
      polls = [];
      if (mode === 'device-http-error') return json(500, { access_token: secret });
      const value = { device_code: 'private device&code', user_code: 'ABCD-1234', verification_uri: `${base}/verify`, expires_in: 40, interval: 1 };
      if (mode === 'bad-device') value.interval = -1;
      if (mode === 'wrong-device-type') value.expires_in = '40';
      if (mode === 'unsafe-verify') value.verification_uri = 'http://example.com/verify';
      return json(200, value);
    }
    if (url.pathname === '/token') {
      assert.equal(request.method, 'POST');
      assert.equal(request.headers.authorization, undefined);
      assert.equal(form.get('client_id'), 'test public client');
      const grant = form.get('grant_type');
      if (grant === 'urn:ietf:params:oauth:grant-type:device_code') {
        assert.equal(form.get('device_code'), 'private device&code');
        polls.push(Date.now());
        if (mode === 'denied') return json(400, { error: 'access_denied' });
        if (mode === 'expired') return json(400, { error: 'expired_token' });
        if (mode === 'pending' || (mode === 'pending-once' && polls.length === 1)) return json(400, { error: 'authorization_pending' });
        if (mode === 'slow' && polls.length === 1) return json(400, { error: 'slow_down' });
        if (mode === 'token-redirect') {
          response.writeHead(302, { Location: `${base}/leak` }); return response.end();
        }
      } else if (grant === 'authorization_code') {
        assert.equal(form.get('code'), 'private browser&code');
        assert.equal(form.get('redirect_uri'), redirectUri);
        const verifier = form.get('code_verifier');
        assert.match(verifier, /^[A-Za-z0-9_-]{43}$/);
        assert.equal(crypto.createHash('sha256').update(verifier).digest('base64url'), challenge);
      } else if (grant === 'refresh_token') {
        refreshCount++;
        assert.equal(form.get('refresh_token'), refreshSecret);
        if (mode === 'refresh-denied') return json(400, { error: 'invalid_grant' });
        return json(200, { access_token: secret, token_type: 'Bearer', refresh_token: 'rotated.refresh.secret', expires_in: 3600 });
      } else throw new Error(`unexpected grant ${grant}`);
      if (mode === 'duplicate-json') return json(200, `{"access_token":"${secret}","access_token":"other","token_type":"Bearer"}`);
      if (mode === 'invalid-json') return json(200, '{"access_token":');
      if (mode === 'nul-json') return json(200, `{"access_token":"${secret}","token_type":"Bearer"}\u0000`);
      if (mode === 'bad-token-type') return json(200, { access_token: secret, token_type: 'MAC' });
      if (mode === 'wrong-expiry-type') return json(200, { access_token: secret, token_type: 'Bearer', expires_in: '3600' });
      if (mode === 'header-token') return json(200, { access_token: 'a\r\nInjected: b', token_type: 'Bearer' });
      if (mode === 'large-token') return json(200, { access_token: 'a'.repeat(70000), token_type: 'Bearer', expires_in: 3600 });
      return json(200, { access_token: secret, token_type: 'Bearer', refresh_token: refreshSecret, expires_in: mode === 'short-expiry' ? 1 : 3600, extra: { array: [true, null, 1.5, '\u2603', { nested: false }] } });
    }
    if (url.pathname === '/search') return json(200, { query: url.searchParams.get('q'), packages: ['real.mock.package'] });
    if (url.pathname.startsWith('/v1/packages/')) return json(200, { name: decodeURIComponent(url.pathname.slice('/v1/packages/'.length)), versions: {} });
    if (url.pathname === '/publish') {
      assert.equal(request.headers.authorization, `Bearer ${secret}`);
      assert.equal(request.headers['content-type'], 'application/octet-stream');
      assert.deepEqual(body, archiveBytes);
      if (mode === 'publish-slow') return setTimeout(() => json(201, { accepted: true }), 1500).unref();
      if (mode === 'publish-denied') return json(403, { error: 'forbidden', token: secret });
      if (mode === 'publish-redirect') { response.writeHead(307, { Location: `${base}/leak` }); return response.end(); }
      return json(201, { accepted: true });
    }
    if (url.pathname === '/large') return json(200, { value: 'x'.repeat(70000) });
    if (url.pathname === '/many-fields') return json(200, Object.fromEntries(Array.from({ length: 12000 }, (_, index) => [`field${index}`, index])));
    if (url.pathname === '/long-key') return json(200, { ['k'.repeat(70000)]: 'value' });
    if (url.pathname === '/deep') return json(200, '{"nested":' + '['.repeat(130) + '0' + ']'.repeat(130) + '}');
    if (url.pathname === '/invalid-utf8') {
      response.writeHead(200, { 'Content-Type': 'application/json' });
      return response.end(Buffer.concat([Buffer.from('{"value":"'), Buffer.from([0xc0, 0xaf]), Buffer.from('"}')]));
    }
    if (url.pathname === '/unicode') return json(200, '{"value":"\\uD83D\\uDE80","number":1.25e+3}');
    if (url.pathname === '/delay') return setTimeout(() => json(200, { ok: true }), 2500).unref();
    return json(404, { error: 'missing' });
  } catch (error) {
    serverErrors.push(error);
    response.writeHead(500); response.end('mock assertion failed');
  }
});

function config(overrides = {}) {
  const settings = {
    registryUrl: base, searchUrl: `${base}/search`, publishUrl: `${base}/publish`,
    clientId: 'test public client', deviceUrl: `${base}/device`, authorizeUrl: `${base}/authorize`, tokenUrl: `${base}/token`,
    scope: 'packages:read packages:write', allowLoopbackHttp: 'true', requestTimeoutSeconds: '3', loginTimeoutSeconds: '15',
    maxResponseBytes: '1048576', maxCallbackBytes: '16384', ...overrides,
  };
  fs.writeFileSync(path.join(home, 'web.conf'), Object.entries(settings).map(([key, value]) => `${key}=${value}\n`).join(''));
}
function run(args, extra = {}, onOutput) {
  return new Promise((resolve, reject) => {
    const environment = { ...process.env, VIR_HOME: home, NO_PROXY: '127.0.0.1,::1', no_proxy: '127.0.0.1,::1' };
    for (const key of Object.keys(environment)) if (key.startsWith('VIRON_')) delete environment[key];
    const child = spawn(binary, args, { cwd: root, env: { ...environment, ...extra }, stdio: ['ignore', 'pipe', 'pipe'] });
    let output = '', outputError;
    const timer = setTimeout(() => { child.kill('SIGKILL'); reject(new Error(`CLI hung: ${args.join(' ')}`)); }, 25000);
    const receive = chunk => {
      output += chunk;
      if (onOutput) Promise.resolve(onOutput(output, child)).catch(error => { outputError = error; child.kill('SIGKILL'); });
    };
    child.stdout.on('data', receive); child.stderr.on('data', receive);
    child.on('error', reject);
    child.on('close', (code, signal) => {
      clearTimeout(timer);
      if (outputError) { outputError.message += `\nCLI output: ${output}`; return reject(outputError); }
      assert.equal(signal, null, `CLI crashed: ${signal}\n${output}`);
      assert(!output.includes(secret) && !output.includes(refreshSecret) && !output.includes('private device&code') && !output.includes('private browser&code'), `secret leaked: ${output}`);
      assert.deepEqual(serverErrors, []);
      const auth = path.join(home, 'auth');
      if (fs.existsSync(auth) && !fs.lstatSync(auth).isSymbolicLink()) {
        assert.deepEqual(fs.readdirSync(auth).filter(name => name.startsWith('request-')), [], 'private workspace leaked');
      }
      resolve({ code, output });
    });
  });
}
const credentialsPath = () => path.join(home, 'auth', 'credentials.json');
const credentials = () => JSON.parse(fs.readFileSync(credentialsPath(), 'utf8'));
async function expect(args, success, pattern, extra, onOutput) {
  const result = await run(args, extra, onOutput);
  assert.equal(result.code === 0, success, `${args.join(' ')} -> ${result.code}\n${result.output}`);
  if (pattern) assert.match(result.output, pattern);
  return result;
}
let passed = 0;
async function test(name, body) {
  mode = 'success'; config();
  await body();
  passed++;
  console.log(`PASS VIRON-WEB-${String(passed).padStart(3, '0')} ${name}`);
}
async function browser(kind = 'success', extra = {}) {
  let handled = false;
  return expect(['login', '--browser', '--no-browser'], kind === 'success' || kind === 'bad-then-good', undefined, extra, async output => {
    const match = output.match(/\n(http[^\n]+response_type=code[^\n]*)\n/);
    if (!match || handled) return;
    handled = true;
    const url = new URL(match[1]);
    assert.equal(url.origin, base);
    assert.equal(url.searchParams.get('client_id'), 'test public client');
    assert.equal(url.searchParams.get('code_challenge_method'), 'S256');
    challenge = url.searchParams.get('code_challenge');
    redirectUri = url.searchParams.get('redirect_uri');
    const callback = new URL(redirectUri);
    assert.equal(callback.hostname, '127.0.0.1');
    assert.notEqual(callback.port, '0');
    const sendCallback = async (state, parameters) => {
      callback.search = new URLSearchParams({ state, ...parameters }).toString();
      return fetch(callback);
    };
    const state = url.searchParams.get('state');
    assert.match(state, /^[A-Za-z0-9_-]{43}$/);
    if (kind === 'bad-state' || kind === 'bad-then-good') {
      assert.equal((await sendCallback('wrong-state', { code: 'attacker-code' })).status, 400);
      if (kind === 'bad-state') return;
    }
    if (kind === 'denied') assert.equal((await sendCallback(state, { error: 'access_denied' })).status, 200);
    else if (kind === 'duplicate-state') {
      callback.search = `state=${state}&state=${state}&code=bad`;
      assert.equal((await fetch(callback)).status, 400);
    } else assert.equal((await sendCallback(state, { code: 'private browser&code' })).status, 200);
  });
}

async function main() {
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
  await test('config requires endpoints', async () => {
    fs.unlinkSync(path.join(home, 'web.conf'));
    await expect(['config', 'init'], true, /Created/);
    await expect(['config', 'init'], false, /never overwritten/);
    await expect(['config', 'check'], false, /configure/);
  });
  await test('config check performs no I/O to service', async () => {
    const before = requests.length; await expect(['config', 'check'], true, /valid/); assert.equal(requests.length, before);
  });
  await test('HTTP loopback requires explicit opt-in', async () => {
    config({ allowLoopbackHttp: 'false' }); await expect(['config', 'check'], false);
  });
  await test('non-loopback plaintext rejected even with opt-in', async () => {
    config({ tokenUrl: 'http://127.0.0.1.evil.example/token' }); await expect(['config', 'check'], false);
  });
  await test('userinfo and URL control characters rejected', async () => {
    config({ tokenUrl: 'https://user:password@example.com/token' }); await expect(['config', 'check'], false);
    config({ tokenUrl: 'https://example.com/token with-space' }); await expect(['config', 'check'], false);
  });
  await test('unknown settings fail closed', async () => { config({ typo: 'x' }); await expect(['config', 'check'], false, /unknown/); });
  await test('numeric configuration overflow fails closed', async () => {
    config({ maxResponseBytes: '99999999999999999999999999' }); await expect(['config', 'check'], false);
  });
  await test('TLS rejects an untrusted local certificate', async () => {
    const key = path.join(root, 'tls.key'), certificate = path.join(root, 'tls.crt');
    await execute('openssl', ['req', '-x509', '-newkey', 'rsa:2048', '-nodes', '-subj', '/CN=localhost', '-days', '1', '-keyout', key, '-out', certificate]);
    tlsServer = https.createServer({ key: fs.readFileSync(key), cert: fs.readFileSync(certificate) }, (_, response) => response.end('{"ok":true}'));
    await new Promise(resolve => tlsServer.listen(0, '127.0.0.1', resolve));
    config({ searchUrl: `https://127.0.0.1:${tlsServer.address().port}/search` });
    await expect(['search', 'x'], false, /curl exit code 60/);
  });
  await test('real search and form encoding', async () => {
    const result = await expect(['search', 'a+b & Unicode tiếng Việt'], true, /real.mock.package/);
    assert.equal(JSON.parse(result.output).query, 'a+b & Unicode tiếng Việt');
  });
  await test('metadata path encoding', async () => {
    await expect(['registry', 'info', 'vir.core/name'], true);
    assert.equal(requests.at(-1).path, '/v1/packages/vir.core%2Fname');
  });
  await test('missing endpoints never print canned packages', async () => { config({ searchUrl: '' }); await expect(['search', 'x'], false, /configure searchUrl/); });
  await test('HTTP error propagates nonzero', async () => { config({ searchUrl: `${base}/missing` }); await expect(['search', 'x'], false, /HTTP status/); });
  await test('offline makes zero requests', async () => {
    const before = requests.length; await expect(['search', 'x', '--offline'], false, /offline/); assert.equal(requests.length, before);
  });
  await test('device login persists mode 0600 credentials', async () => {
    await expect(['login', '--device'], true, /Logged in/);
    assert.equal(credentials().accessToken, secret); assert.equal(credentials().refreshToken, refreshSecret);
    assert.equal(fs.statSync(credentialsPath()).mode & 0o777, 0o600);
    assert.equal(fs.statSync(path.dirname(credentialsPath())).mode & 0o777, 0o700);
    await expect(['auth', 'status'], true, /matches/);
  });
  await test('pending is retried at provider interval', async () => {
    mode = 'pending-once'; await expect(['login', '--device'], true); assert.equal(polls.length, 2); assert(polls[1] - polls[0] >= 900);
  });
  await test('slow_down adds five seconds', async () => {
    mode = 'slow'; await expect(['login', '--device'], true); assert.equal(polls.length, 2); assert(polls[1] - polls[0] >= 5900);
  });
  for (const rejected of ['denied', 'expired', 'bad-device', 'wrong-device-type', 'unsafe-verify', 'device-http-error', 'duplicate-json', 'invalid-json', 'nul-json', 'bad-token-type', 'wrong-expiry-type', 'header-token', 'token-redirect']) {
    await test(`rejects ${rejected} without replacing credentials`, async () => {
      const before = fs.readFileSync(credentialsPath()); mode = rejected;
      await expect(['login', '--device'], false);
      assert.deepEqual(fs.readFileSync(credentialsPath()), before);
      assert(!requests.some(request => request.path === '/leak'));
    });
  }
  await test('token and credential storage grow beyond 64 KiB', async () => {
    mode = 'large-token'; await expect(['login', '--device'], true);
    assert.equal(credentials().accessToken.length, 70000); await expect(['auth', 'status'], true);
  });
  await test('device deadline is bounded', async () => { mode = 'pending'; await expect(['login', '--device'], false, /timed out/, { VIRON_LOGIN_TIMEOUT_SECONDS: '2' }); });
  await test('browser callback and PKCE exchange', async () => { await browser(); assert.equal(credentials().accessToken, secret); });
  await test('unrelated invalid state does not consume callback', async () => { await browser('bad-then-good'); });
  await test('invalid callback state never exchanges code', async () => {
    const before = requests.length; await browser('bad-state', { VIRON_LOGIN_TIMEOUT_SECONDS: '2' }); assert.equal(requests.length, before);
  });
  await test('duplicate state rejected', async () => { await browser('duplicate-state', { VIRON_LOGIN_TIMEOUT_SECONDS: '2' }); });
  await test('browser authorization denial', async () => { await browser('denied'); });
  await test('prepared archive dry run has zero network mutations', async () => {
    const before = requests.length; await expect(['publish', '--archive', archive, '--dry-run'], true, /contents were not validated/); assert.equal(requests.length, before);
    await expect(['publish', '--dry-run'], false, /requires/);
    await expect(['publish', '--archive', path.join(root, 'missing'), '--dry-run'], false, /missing/);
  });
  await test('real authenticated publication streams all 2.5 MB', async () => { await expect(['publish', '--archive', archive], true, /accepted/); });
  await test('publication error is nonzero and response body redacted', async () => { mode = 'publish-denied'; await expect(['publish', '--archive', archive], false, /rejected/); });
  await test('publication redirects never forward credentials', async () => {
    mode = 'publish-redirect'; await expect(['publish', '--archive', archive], false); assert(!requests.some(request => request.path === '/leak'));
  });
  await test('configuration changes invalidate saved login', async () => {
    for (const changed of [{ clientId: 'different client' }, { registryUrl: `${base}/different` }, { publishUrl: `${base}/another-publish` }, { tokenUrl: `${base}/another-token` }]) {
      config(changed); const before = requests.length; await expect(['publish', '--archive', archive], false, /matching/); assert.equal(requests.length, before);
    }
  });
  await test('expiry refresh rotates token atomically', async () => {
    mode = 'short-expiry'; await expect(['login', '--device'], true);
    mode = 'success'; await expect(['publish', '--archive', archive], true);
    assert.equal(refreshCount, 1); assert.equal(credentials().refreshToken, 'rotated.refresh.secret');
  });
  await test('refresh rejection prevents publication', async () => {
    mode = 'short-expiry'; await expect(['login', '--device'], true);
    mode = 'refresh-denied'; const before = requests.filter(request => request.path === '/publish').length;
    await expect(['publish', '--archive', archive], false); assert.equal(requests.filter(request => request.path === '/publish').length, before);
  });
  await test('world-readable credentials rejected', async () => {
    fs.chmodSync(credentialsPath(), 0o644); await expect(['auth', 'status'], false); fs.chmodSync(credentialsPath(), 0o600);
  });
  await test('symlink credential file rejected', async () => {
    const saved = fs.readFileSync(credentialsPath()); const other = path.join(root, 'other.json');
    fs.writeFileSync(other, saved, { mode: 0o600 }); fs.unlinkSync(credentialsPath()); fs.symlinkSync(other, credentialsPath());
    await expect(['auth', 'status'], false); fs.unlinkSync(credentialsPath()); fs.writeFileSync(credentialsPath(), saved, { mode: 0o600 });
  });
  await test('world-accessible auth directory rejected', async () => {
    fs.chmodSync(path.dirname(credentialsPath()), 0o755); await expect(['auth', 'status'], false, /0700/); fs.chmodSync(path.dirname(credentialsPath()), 0o700);
  });
  await test('response growth beyond 64 KiB is complete', async () => {
    config({ searchUrl: `${base}/large` }); const result = await expect(['search', 'x'], true); assert.equal(JSON.parse(result.output).value.length, 70000);
  });
  await test('JSON field storage grows without quadratic token allocation', async () => {
    config({ searchUrl: `${base}/many-fields`, requestTimeoutSeconds: '10' });
    const result = await expect(['search', 'x'], true); const parsed = JSON.parse(result.output);
    assert.equal(Object.keys(parsed).length, 12000); assert.equal(parsed.field11999, 11999);
  });
  await test('JSON key hashing handles a 70 KiB key', async () => {
    config({ searchUrl: `${base}/long-key` }); const result = await expect(['search', 'x'], true);
    assert.equal(JSON.parse(result.output)['k'.repeat(70000)], 'value');
  });
  await test('explicit response-size policy rejects overflow', async () => {
    config({ searchUrl: `${base}/large`, maxResponseBytes: '1000' }); await expect(['search', 'x'], false);
  });
  await test('explicit nesting policy rejects excessive JSON depth', async () => { config({ searchUrl: `${base}/deep` }); await expect(['search', 'x'], false); });
  await test('JSON rejects invalid UTF-8', async () => { config({ searchUrl: `${base}/invalid-utf8` }); await expect(['search', 'x'], false); });
  await test('JSON accepts surrogate pairs and exponent numbers', async () => {
    config({ searchUrl: `${base}/unicode` }); const result = await expect(['search', 'x'], true); assert.equal(JSON.parse(result.output).value, '🚀');
  });
  await test('transport timeout is bounded', async () => {
    config({ searchUrl: `${base}/delay`, requestTimeoutSeconds: '1' }); const started = Date.now(); await expect(['search', 'x'], false); assert(Date.now() - started < 2300);
  });
  await test('environment token works without persistence', async () => {
    await expect(['logout'], true); assert(!fs.existsSync(credentialsPath()));
    await expect(['publish', '--archive', archive], true, undefined, { VIRON_TOKEN: secret }); assert(!fs.existsSync(credentialsPath()));
    await expect(['auth', 'status'], true, /environment/, { VIRON_TOKEN: secret });
  });
  await test('tokens never appear in process arguments', async () => {
    mode = 'publish-slow';
    const before = requests.length;
    const publication = run(['publish', '--archive', archive], { VIRON_TOKEN: secret });
    const deadline = Date.now() + 5000;
    while (requests.length === before && Date.now() < deadline) await new Promise(resolve => setTimeout(resolve, 10));
    assert(requests.length > before, 'publication did not start');
    const { stdout } = await execute('/bin/ps', ['-ax', '-o', 'command=']);
    assert.match(stdout, /curl --disable --config/);
    assert(!stdout.includes(secret) && !stdout.includes(refreshSecret));
    const directories = fs.readdirSync(path.join(home, 'auth')).filter(name => name.startsWith('request-'));
    assert.equal(directories.length, 1);
    for (const name of fs.readdirSync(path.join(home, 'auth', directories[0]))) {
      assert.equal(fs.statSync(path.join(home, 'auth', directories[0], name)).mode & 0o777, 0o600);
    }
    assert.equal((await publication).code, 0);
  });
  console.log(`Viron web: ${passed}/${passed} PASS`);
}
main().catch(error => { console.error(error); process.exitCode = 1; }).finally(async () => {
  if (tlsServer) { tlsServer.closeAllConnections(); await new Promise(resolve => tlsServer.close(resolve)); }
  server.closeAllConnections(); await new Promise(resolve => server.close(resolve));
  fs.rmSync(root, { recursive: true, force: true });
});
