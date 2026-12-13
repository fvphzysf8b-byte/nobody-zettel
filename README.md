# Nobody-Zettel

Digitale Antwortzettel für Spiele im Stil von „Nobody is perfect“: Jedes Handy schickt verdeckt
eine Antwort, das Spielleiter-Gerät (iPad) dient nur als zentrale Schnittstelle, mischt,
präsentiert und liest vor – und deckt danach per Farbcode auf, von welchem Gerät die Antwort stammt.

## Ablauf

1. **Spielleiter (iPad):** `leiter.html` → „Neues Spiel starten“ → Spielerzahl einstellen.
   Jedes Gerät bekommt einen eigenen QR-Code in einer Farbe (Rot, Blau, Grün …).
   Pro Runde tippt das iPad die **Frage** von der Karte ein (erscheint auf allen Handys) und
   hinterlegt verdeckt die **Original-Antwort** (Pflicht – sie wird mit eingemischt).
2. **Spieler (Handy):** eigenen farbigen QR-Code scannen (oder Startseite öffnen, Code eingeben,
   Farbe wählen) → Antwort schreiben → „Fertig – abgeben“. Bis zum Mischen kann man sie ändern.
3. **iPad oben:** zeigt nur, wer fertig ist („Rot ✓ Blau …“) – nie die Texte.
4. **Alle fertig + Original-Antwort hinterlegt:** 3-Sekunden-Countdown, dann wird automatisch gemischt und gesperrt.
   (Fehlt jemand, geht es auch per Knopf „Jetzt mischen“.)
5. **Präsentieren:** Antworten erscheinen zufällig nacheinander mit Buchstaben A, B, C …
   und werden vorgelesen. Danach „Wer war's?“ → Farbe des Geräts.
6. **Neue Runde:** löscht die Antworten, alle Handys springen zurück zum Schreiben.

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
