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

// Spielerfarben: jede Farbe hat ihren eigenen QR-Code. Index = Wert in der Datenbank.
const COLORS = [
  { name: 'Rot',     hex: '#e53935' },
  { name: 'Blau',    hex: '#1e88e5' },
  { name: 'Grün',    hex: '#43a047' },
  { name: 'Gelb',    hex: '#fdd835' },
  { name: 'Orange',  hex: '#fb8c00' },
  { name: 'Lila',    hex: '#8e24aa' },
  { name: 'Pink',    hex: '#ec407a' },
  { name: 'Türkis',  hex: '#00acc1' },
  { name: 'Braun',   hex: '#8d6e63' },
  { name: 'Hellgrün',hex: '#c0ca33' },
  { name: 'Grau',    hex: '#9e9e9e' },
  { name: 'Weiß',    hex: '#f5f5f5' },
];
// Schriftfarbe, die auf der jeweiligen Farbe lesbar ist
const ON_COLOR = c => [3, 9, 11].includes(c) ? '#15161a' : '#ffffff';
