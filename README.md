# Nobody-Zettel

Alle schicken anonym einen Text vom Handy, der Zugleiter mischt auf dem iPad und liest vor –
ohne Handschrift entziffern.

- **Zugleiter (iPad):** `leiter.html` öffnen → „Neues Spiel starten“ → QR-Code zeigen
- **Spieler (Handy):** QR-Code scannen oder Startseite öffnen und den 4-Buchstaben-Code eingeben

## Aufbau

- `docs/` – die Webseite (GitHub Pages, reines HTML/JS)
- `supabase/schema.sql` – Datenbank: eigenes Schema `nobody`, nur über `nobody_*`-Funktionen erreichbar.
  Lesen, Mischen und Löschen nur mit dem geheimen Leiter-Schlüssel, der im iPad-Browser gespeichert ist.
  Räume werden nach 24 Stunden gelöscht.
- `lokal/` – Offline-Variante ohne Internet: `python3 lokal/server.py` auf einem Mac im selben WLAN.
