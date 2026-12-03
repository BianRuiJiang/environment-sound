import { createReadStream, existsSync, statSync } from 'node:fs'
import { createServer } from 'node:http'
import { extname, join, normalize, resolve, sep } from 'node:path'

// 静态网关只监听回环地址，公网请求统一经 Cloudflare Tunnel 进入。
const root = resolve(process.argv[2] || '/opt/environment-sound/dist')
const port = Number(process.env.PORT || 8789)

const contentTypes = {
  '.css': 'text/css; charset=utf-8',
  '.html': 'text/html; charset=utf-8',
  '.ico': 'image/x-icon',
  '.jpeg': 'image/jpeg',
  '.jpg': 'image/jpeg',
  '.js': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
  '.txt': 'text/plain; charset=utf-8',
  '.webmanifest': 'application/manifest+json; charset=utf-8',
  '.webp': 'image/webp',
}

function sendText(res, status, body) {
  res.writeHead(status, {
    'cache-control': 'no-store',
    'content-type': 'text/plain; charset=utf-8',
  })
  res.end(body)
}

function safeFilePath(pathname) {
  let decoded
  try {
    decoded = decodeURIComponent(pathname)
  } catch {
    return null
  }
  const target = normalize(join(root, decoded))
  if (target !== root && !target.startsWith(`${root}${sep}`)) return null
  if (!existsSync(target)) return null
  const stat = statSync(target)
  return stat.isDirectory() ? join(target, 'index.html') : target
}

function serveFile(req, res, pathname) {
  const file = safeFilePath(pathname) || join(root, 'index.html')
  if (!existsSync(file)) return sendText(res, 404, '页面不存在')

  const stat = statSync(file)
  const headers = {
    'accept-ranges': 'bytes',
    'cache-control': 'no-cache',
    'content-type': contentTypes[extname(file).toLowerCase()] || 'application/octet-stream',
  }

  if (req.method === 'HEAD') {
    res.writeHead(204, headers)
    return res.end()
  }

  const range = /^bytes=(\d*)-(\d*)$/.exec(req.headers.range || '')
  if (range) {
    const start = Number(range[1] || 0)
    const end = range[2] ? Math.min(Number(range[2]), stat.size - 1) : stat.size - 1
    if (Number.isNaN(start) || start > end || start >= stat.size) {
      res.writeHead(416, { 'content-range': `bytes */${stat.size}` })
      return res.end()
    }
    res.writeHead(206, {
      ...headers,
      'content-length': end - start + 1,
      'content-range': `bytes ${start}-${end}/${stat.size}`,
    })
    return createReadStream(file, { start, end }).pipe(res)
  }

  res.writeHead(200, { ...headers, 'content-length': stat.size })
  createReadStream(file).pipe(res)
}

if (!existsSync(join(root, 'index.html'))) {
  console.error(`找不到静态文件：${join(root, 'index.html')}`)
  process.exit(1)
}

createServer((req, res) => {
  const pathname = (req.url || '/').split('?')[0]
  if (pathname === '/healthz') return sendText(res, 200, 'ok')
  return serveFile(req, res, pathname)
})
  .on('clientError', (_error, socket) => socket.end('HTTP/1.1 400 Bad Request\r\n\r\n'))
  .listen(port, '127.0.0.1', () => {
    console.log(`环境声音静态服务已启动：127.0.0.1:${port}`)
  })

