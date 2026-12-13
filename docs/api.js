// Verbindung zu Supabase. Der Schlüssel ist der öffentliche "publishable" Key –
// er darf in der Seite stehen. Zugriff gibt es nur auf die nobody_*-Funktionen.
const SUPABASE_URL = 'https://metezpitwrudpzgroqzm.supabase.co';
const SUPABASE_KEY = 'sb_publishable_Wppbp0KnB0vAfcufXhqvLQ_OX7ijVzJ';

async function rpc(fn, args) {
  const res = await fetch(`${SUPABASE_URL}/rest/v1/rpc/${fn}`, {
    method: 'POST',
    headers: { apikey: SUPABASE_KEY, 'Content-Type': 'application/json' },
    body: JSON.stringify(args || {}),
    cache: 'no-store',
  });
  const data = await res.json().catch(() => null);
  if (!res.ok) {
    const err = new Error((data && data.message) || 'Verbindung fehlgeschlagen');
    err.code = data && data.code;
    throw err;
  }
  return data;
}
