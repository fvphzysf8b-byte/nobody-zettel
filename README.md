# Nobody-Zettel

Digitale Antwortzettel für Spiele im Stil von „Nobody is perfect“: Jedes Handy schickt verdeckt
eine Antwort, das Spielleiter-Gerät (iPad) dient nur als zentrale Schnittstelle, mischt,
präsentiert und liest vor – und deckt danach per Farbcode auf, von welchem Gerät die Antwort stammt.

## Ablauf

1. **iPad (liegt auf dem Tisch):** `leiter.html` → „Neues Spiel starten“ → Spielerzahl einstellen.
   Jeder Spieler bekommt für das ganze Spiel einen eigenen QR-Code in einer festen Farbe.
2. **Chef-Rolle rotiert:** Pro Runde ist eine Farbe Chef (Start: Rot, dann Blau, Grün …).
   Der Chef nimmt das iPad, liest die Frage von der Karte selbst vor und hinterlegt dort verdeckt
   die **Original-Antwort** (Pflicht – sie wird mit eingemischt). Sein Handy zeigt „Du bist Chef“,
   er schreibt keine Antwort. Chef lässt sich am iPad auch von Hand umstellen.
3. **Spieler (Handy):** eigenen farbigen QR-Code scannen (oder Startseite öffnen, Code eingeben,
   Farbe wählen) → Antwort schreiben → „Fertig – abgeben“. Bis zum Mischen kann man sie ändern.
4. **iPad oben:** zeigt nur, wer fertig ist („👑 Grün · Original ✓ · Rot ✓ · Blau …“) – nie die Texte.
5. **Alle fertig + Original-Antwort hinterlegt:** 3-Sekunden-Countdown, dann wird automatisch gemischt und gesperrt.
   (Fehlt jemand, geht es auch per Knopf „Jetzt mischen“.)
6. **Präsentieren:** Antworten erscheinen zufällig nacheinander mit Buchstaben A, B, C …
   und werden vorgelesen. Danach „Wer war's?“ → Farbe des Geräts.
7. **Neue Runde:** löscht die Antworten, der nächste Spieler wird Chef, alle Handys springen um.

## Anleihen bei „Nobody is perfect“

- **Original-Antwort** von der Karte wird am iPad verdeckt hinterlegt (Pflicht), mit eingemischt
  und bei der Auflösung als „✓ Die richtige Antwort“ markiert. Sie bleibt nur auf dem iPad.
- **Gleiche Antworten** werden nur einmal präsentiert und zeigen bei der Auflösung alle Farben.
- **Modus „Erst am Ende“:** erst alle Antworten vorlesen, dann tippen, dann gemeinsam auflösen.

## Aufbau

- `docs/` – die Webseite (GitHub Pages, reines HTML/JS)
- `supabase/schema.sql` – Datenbank: eigenes Schema `nobody`, nur über `nobody_*`-Funktionen erreichbar.
  Mischen, Status und Löschen nur mit dem geheimen Leiter-Schlüssel, der im iPad-Browser gespeichert ist.
  Eine Antwort pro Farbe und Runde; nach dem Mischen gesperrt. Räume werden nach 24 Stunden gelöscht.
- `lokal/` – ältere Offline-Variante ohne Internet (`python3 lokal/server.py`, ohne Farben/Vorlesen).
