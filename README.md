# Nobody-Zettel

Alle schicken anonym einen Text vom Handy, der Zugleiter mischt auf dem iPad und liest vor –
ohne Handschrift entziffern.

- **Zugleiter (iPad):** `leiter.html` öffnen → „Neues Spiel starten“ → Spielerzahl einstellen.
  Jeder Spieler bekommt einen eigenen QR-Code in einer Farbe (Rot, Blau, Grün …).
- **Spieler (Handy):** den eigenen farbigen QR-Code scannen – oder Startseite öffnen,
  4-Buchstaben-Code eingeben und Farbe wählen.
- **Lesen:** gemischt und anonym, optional mit Vorlesestimme.
- **Auflösung:** nach dem letzten Zettel zeigt das iPad zu jedem Zettel die Farbe.
  Sie bleibt auf dem iPad gespeichert, auch nach „Neue Runde“ oder Neuladen – bis neu gemischt wird.

## Aufbau

- `docs/` – die Webseite (GitHub Pages, reines HTML/JS)
- `supabase/schema.sql` – Datenbank: eigenes Schema `nobody`, nur über `nobody_*`-Funktionen erreichbar.
  Lesen, Mischen und Löschen nur mit dem geheimen Leiter-Schlüssel, der im iPad-Browser gespeichert ist.
  Räume werden nach 24 Stunden gelöscht.
- `lokal/` – Offline-Variante ohne Internet: `python3 lokal/server.py` auf einem Mac im selben WLAN.
