'use strict';

const {createServer} = require('node:http');
const {createReadStream} = require('node:fs');
const {stat} = require('node:fs/promises');
const {join, extname} = require('node:path');
const {execFile} = require('node:child_process');

const host = '127.0.0.1';
const portOption = process.argv.find(arg => arg.startsWith('--port='));
const port = portOption === undefined ? 25325 : Number(portOption.slice(7));
const autoOpen = !process.argv.includes('--no-open');
if (!Number.isInteger(port) || port < 0 || port > 65535) {
 console.error('Port must be an integer from 0 to 65535.');
 process.exit(1);
}

const types = {
 '.html':'text/html; charset=utf-8',
 '.js':'text/javascript; charset=utf-8',
 '.css':'text/css; charset=utf-8',
 '.webp':'image/webp',
 '.mp3':'audio/mpeg'
};
const assetPath = /^\/(?:src\/[a-z]+\/[\w-]+\.js|src\/styles\/[\w-]+\.css|assets\/[\w-]+\.webp|music\/\d{2}\.mp3)$/;
const server = createServer(async (req, res) => {
 const method = req.method;
 if (method !== 'GET' && method !== 'HEAD') {
  res.writeHead(405, {Allow:'GET, HEAD'}).end();
  return;
 }
 const url = req.url.split('?')[0];
 const track = /^\/tracks\/(\d{2})$/.exec(url);
 const resource = track ? '/music/' + track[1] + '.mp3'
  : url === '/' ? '/index.html' : url;
 if (resource !== '/index.html' && !assetPath.test(resource)) {
  res.writeHead(url === '/favicon.ico' ? 204 : 404).end();
  return;
 }
 const file = join(__dirname, resource.slice(1));
 let detail;
 try {
  detail = await stat(file);
 } catch (error) {
  res.writeHead(error.code === 'ENOENT' ? 404 : 500).end();
  return;
 }
 if (!detail.isFile()) {
  res.writeHead(404).end();
  return;
 }
 res.writeHead(200, {
  'Content-Type':track ? 'application/octet-stream' : types[extname(file)],
  'Content-Length':detail.size,
  'Cache-Control':'no-cache'
 });
 if (method === 'HEAD') {
  res.end();
  return;
 }
 const stream = createReadStream(file);
 stream.once('error', () => res.destroy());
 res.once('close', () => stream.destroy());
 stream.pipe(res);
});
server.on('error', error => {
 if (error.code === 'EADDRINUSE') {
  console.error('Port ' + port + ' is already in use. Check for a running copy of this game.');
 } else {
  console.error(error.message);
 }
 process.exitCode = 1;
});
server.listen(port, host, () => {
 const url = 'http://' + host + ':' + server.address().port + '/';
 console.log(url);
 if (!autoOpen) return;
 const [command, args] = process.platform === 'win32'
  ? ['rundll32.exe', ['url.dll,FileProtocolHandler',url]]
  : [process.platform === 'darwin' ? 'open' : 'xdg-open', [url]];
 execFile(command, args, error => {
  if (error) console.error('Open the URL above in your browser.');
 });
});
