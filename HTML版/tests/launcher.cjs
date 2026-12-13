'use strict';

// Exercise the real launcher against a private loopback port. Stub only the
// request to open a browser, so we cannot touch the player's tabs or storage.
const assert = require('node:assert/strict');
const {execFile} = require('node:child_process');
const {once} = require('node:events');
const {readFileSync} = require('node:fs');
const {createServer} = require('node:http');
const {resolve} = require('node:path');
const test = require('node:test');
const {promisify} = require('node:util');

const root = resolve(__dirname, '..');
const stub = `
 require('node:child_process').execFile = (_command, args, done) => {
  console.log('OPEN ' + args.at(-1));
  done(null);
 };
 require('./start.cjs');
`;

test('Repeated desktop launch only reuses the same web client', async t => {
 const index = readFileSync(resolve(root, 'index.html'), 'utf8');
 const files = new Map([['/', index]]);
 for (const [, name] of index.matchAll(/(?:href|src)="(src\/[^"]+)"/g)) {
  files.set('/' + name, readFileSync(resolve(root, name), 'utf8'));
 }
 let mode = 'same';
 const seen = new Set();
 const server = createServer((request, response) => {
  const path = request.url;
  seen.add(path);
  if (mode === 'redirect') return response.writeHead(302, {Location:'/different'}).end();
  let text = files.get(path);
  if (text === undefined) return response.writeHead(404).end();
  if (mode === 'different' && path === '/') text = '<title>Other game</title>';
  if (mode === 'changed' && path === '/src/core/main.js') text += '\n// edited';
  // A previous checkout may have LF where the current checkout has CRLF.
  const type = path === '/' ? 'text/html' : path.endsWith('.js') ? 'text/javascript' : 'text/css';
  response.setHeader('Content-Type', type + '; charset=utf-8');
  response.end(text.replaceAll('\r\n', '\n'));
 });
 server.listen(0, '127.0.0.1');
 await once(server, 'listening');
 t.after(() => server.close());
 const port = server.address().port;
 const launch = (...args) => promisify(execFile)(process.execPath,
  ['-e', stub, 'start.cjs', '--port=' + port, ...args], {cwd:root, timeout:12000});

 const {stdout} = await launch();
 assert.ok(stdout.includes('OPEN http://127.0.0.1:' + port + '/'));
 assert.deepEqual(seen, new Set(files.keys()));
 const refused = error => error.code === 1 && !error.stdout.includes('OPEN ') &&
                           error.stderr.includes('already in use');
 seen.clear();
 await assert.rejects(launch('--no-open'), refused);
 assert.equal(seen.size, 0);
 for (mode of ['different', 'changed', 'redirect']) {
  await assert.rejects(launch(), refused, mode);
 }
 assert.equal(seen.has('/different'), false);
});
