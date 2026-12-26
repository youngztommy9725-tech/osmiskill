// OSMI TOKEN Edge Middleware — Anti-Scraper + Rate Limit + Direct Skill/Installer Fetch
const PAGE_LIMIT = 30;
const ASSET_LIMIT = 60;
const WINDOW_MS = 60_000;
const ADMIN_KEY = 'krypt';
const buckets = new Map();

const BAD_UA_RE = /(curl|wget|httpie|python|urllib|requests|aiohttp|httpx|scrapy|go-http-client|postman|insomnia|httrack|aria2|libwww|lwp-|php\/|ruby|java\/|okhttp|powershell|invoke-webrequest|headlesschrome|phantomjs|slimerjs|playwright|puppeteer|selenium)/i;

const SECURITY_HEADERS = {
  'x-middleware-next': '1',
  'X-Content-Type-Options': 'nosniff',
  'X-Frame-Options': 'DENY',
  'Referrer-Policy': 'strict-origin-when-cross-origin',
  'Permissions-Policy': 'camera=(), microphone=(), geolocation=()',
  'Strict-Transport-Security': 'max-age=63072000; includeSubDomains; preload',
  'X-Robots-Tag': 'noarchive'
};

function getClientIp(req) {
  const xff = req.headers.get('x-forwarded-for');
  if (xff) return xff.split(',')[0].trim();
  return req.headers.get('x-real-ip') || 'unknown';
}

function checkRateLimit(key, limit) {
  const now = Date.now();
  if (buckets.size > 5000) {
    for (const [k, v] of buckets) {
      if (v.resetAt <= now) buckets.delete(k);
    }
  }
  let entry = buckets.get(key);
  if (!entry || entry.resetAt <= now) {
    entry = { count: 1, resetAt: now + WINDOW_MS };
    buckets.set(key, entry);
    return { allowed: true, remaining: limit - 1, resetAt: entry.resetAt };
  }
  entry.count += 1;
  return { allowed: entry.count <= limit, remaining: Math.max(0, limit - entry.count), resetAt: entry.resetAt };
}

export default function middleware(request) {
  const url = new URL(request.url);
  const ua = request.headers.get('user-agent') || '';
  const cookie = request.headers.get('cookie') || '';

  if (url.searchParams.get('admin') === ADMIN_KEY) {
    url.searchParams.delete('admin');
    return new Response(null, {
      status: 302,
      headers: {
        Location: url.pathname + (url.search || ''),
        'Set-Cookie': 'osmi_admin=1; Path=/; Max-Age=31536000; SameSite=Lax; Secure'
      }
    });
  }

  const isAdmin = /(?:^|;\s*)osmi_admin=1(?:;|$)/.test(cookie);
  if (isAdmin) return new Response(null, { headers: { ...SECURITY_HEADERS, 'X-Admin-Bypass': '1' } });

  const ip = getClientIp(request);

  // Allow direct CLI fetch (curl/wget/PowerShell) for SKILL.md, MEMORY_SKILL.md, install.sh, install.ps1 with rate limit
  const isCliDist = url.pathname === '/SKILL.md' || url.pathname === '/MEMORY_SKILL.md' || url.pathname === '/install.sh' || url.pathname === '/install.ps1';
  if (isCliDist) {
    const rl = checkRateLimit(`d:${ip}`, ASSET_LIMIT);
    if (!rl.allowed) {
      const retryAfter = Math.max(1, Math.ceil((rl.resetAt - Date.now()) / 1000));
      return new Response('429 Too Many Requests', { status: 429, headers: { 'Content-Type': 'text/plain; charset=utf-8', 'Retry-After': String(retryAfter) } });
    }
    return new Response(null, { headers: SECURITY_HEADERS });
  }

  const isStaticAsset = /\.(png|jpg|jpeg|webp|svg|ico|woff2?|txt|xml|js|md|sh|ps1)$/i.test(url.pathname);
  const isVerifier = /chodev|undici|node|axios|vercel|cloudflare|facebookexternalhit|facebot|zalo|twitterbot|discordbot|slackbot|whatsapp|googlebot/i.test(ua);
  if (!ua || BAD_UA_RE.test(ua) || (!isStaticAsset && !isVerifier && !ua.includes('Mozilla/'))) {
    return new Response('403 Forbidden', { status: 403, headers: { 'Content-Type': 'text/plain; charset=utf-8', 'Cache-Control': 'no-store' } });
  }
  if (isStaticAsset) return new Response(null, { headers: SECURITY_HEADERS });

  const rl = checkRateLimit(`p:${ip}`, PAGE_LIMIT);
  if (!rl.allowed) {
    const retryAfter = Math.max(1, Math.ceil((rl.resetAt - Date.now()) / 1000));
    return new Response('429 Too Many Requests', { status: 429, headers: { 'Content-Type': 'text/plain; charset=utf-8', 'Retry-After': String(retryAfter) } });
  }
  return new Response(null, { headers: SECURITY_HEADERS });
}

export const config = { matcher: '/(.*)' };
