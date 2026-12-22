// Conservative wishlist policy: absolute HTTP(S), DNS-style host, no credentials or whitespace.
export function safeWishlist(value) {
  if (typeof value !== 'string') return false;
  if (value === '') return true;
  if (value.length > 500 || /[^\x21-\x7e]/.test(value) || value.includes('\\')) return false;
  if (!/^https?:\/\/(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z](?:[a-z0-9-]{0,61}[a-z0-9])?(?::[0-9]{1,5})?(?:[/?#][!-~]*)?$/i.test(value)) return false;
  try { const u = new URL(value); return !u.username && !u.password && ['http:', 'https:'].includes(u.protocol); } catch { return false; }
}
export function exchangeToday(now = new Date()) { return now.toISOString().slice(0,10); }
