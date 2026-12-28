// Merender motion.html + music.wav (dari music.py) jadi MP4: node render.js [fps] [detik,detik,... untuk cuplikan PNG saja]
const http = require('http'), fs = require('fs'), path = require('path');
const { spawn } = require('child_process');
const { chromium } = require(process.env.PLAYWRIGHT_CORE || 'playwright-core');

const FPS = +(process.argv[2] || 60), DURATION = 15;
const stills = process.argv[3]?.split(',').map(Number);
const root = path.join(__dirname, '..');

(async () => {
  const server = http.createServer((q, r) => {
    const f = path.join(root, decodeURIComponent(q.url.split('?')[0]));
    if (!f.startsWith(root) || !fs.existsSync(f)) return r.writeHead(404).end();
    r.setHeader('content-type', 'text/html; charset=utf-8');
    fs.createReadStream(f).pipe(r);
  }).listen(0, '127.0.0.1');
  await new Promise(r => server.once('listening', r));

  const browser = await chromium.launch({ channel: 'msedge' });
  const page = await browser.newPage({ viewport: { width: 1080, height: 1920 }, colorScheme: 'light', reducedMotion: 'no-preference' });
  page.on('pageerror', e => { console.error('ERROR', e.message); process.exitCode = 1; });
  await page.goto(`http://127.0.0.1:${server.address().port}/preview/motion.html`, { waitUntil: 'networkidle' });
  await page.evaluate(() => ready());
  const cdp = await page.context().newCDPSession(page);
  const shot = async (format, quality) => Buffer.from((await cdp.send('Page.captureScreenshot', { format, quality })).data, 'base64');

  const out = path.join(__dirname, 'reloop-preview-15-detik-v4.mp4');
  const ff = stills ? null : spawn('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'image2pipe', '-framerate', FPS, '-c:v', 'mjpeg', '-i', '-', '-i', path.join(__dirname, 'music.wav'), '-vf', 'scale=in_range=pc:out_range=tv,format=yuv420p', '-c:v', 'libx264', '-preset', 'slow', '-crf', '16', '-af', 'loudnorm=I=-14:TP=-1.5:LRA=11', '-ar', '48000', '-c:a', 'aac', '-b:a', '256k', '-shortest', '-movflags', '+faststart', out], { stdio: ['pipe', 'inherit', 'inherit'] });

  for (let i = 0; i < FPS * DURATION; i++) {
    const t = i / FPS;
    await page.evaluate(t => seek(t), t);
    if (stills) {
      if (stills.some(s => Math.abs(s - t) < .5 / FPS)) fs.writeFileSync(path.join(process.env.STILLS || __dirname, `still-${t.toFixed(2)}.png`), await shot('png'));
    } else if (!ff.stdin.write(await shot('jpeg', 96))) await new Promise(r => ff.stdin.once('drain', r));
  }
  if (ff) { ff.stdin.end(); const code = await new Promise(r => ff.once('close', r)); if (code) process.exitCode = code; }
  await browser.close();
  server.close();
})();
