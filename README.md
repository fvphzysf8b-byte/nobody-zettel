# Nobody-Zettel

Digitale Antwortzettel für Spiele im Stil von „Nobody is perfect“: Jedes Handy schickt verdeckt
eine Antwort, das Spielleiter-Gerät (iPad) dient nur als zentrale Schnittstelle, mischt,
präsentiert und liest vor – und deckt danach per Farbcode auf, von welchem Gerät die Antwort stammt.


## Ein Link für alle

**https://fvphzysf8b-byte.github.io/nobody-zettel/**

- Spieler: Code eingeben oder farbigen QR-Code am iPad scannen → „Mitmachen“.
- Spielleiter: „👑 Ich bin Spielleiter – Spiel starten“ (am besten auf dem iPad).
- In der QR-Ansicht teilt „📤 Spieler-Link teilen“ den Link mit eingetragenem Code (WhatsApp, AirDrop …);
  beim großen Einzel-QR teilt „📤 Link teilen“ den Link für genau diese Farbe.

## Ablauf

1. **iPad (liegt auf dem Tisch):** `leiter.html` → Punkte wählen (**Spielbrett** = Standard, oder **App**)
   → „Neues Spiel starten“ → Spielerzahl einstellen. Die Punkte-Wahl lässt sich in der QR-Ansicht ändern.
   Jeder Spieler bekommt für das ganze Spiel einen eigenen QR-Code in einer festen Farbe.
2. **Chef-Rolle rotiert:** Pro Runde ist eine Farbe Chef (Start: Rot, dann Blau, Grün …).
   Der Chef nimmt das iPad, liest die Frage von der Karte selbst vor und hinterlegt dort verdeckt
   die **Original-Antwort** (Pflicht – sie wird mit eingemischt). Sein Handy zeigt „Du bist Chef“,
   er schreibt keine Antwort. Chef ist frei wählbar: bei „Neue Runde“ (nächster vorausgewählt),
   im Panel oder durch Antippen der 👑-Anzeige oben.
3. **Spieler (Handy):** eigenen farbigen QR-Code scannen (oder Startseite öffnen, Code eingeben,
   Farbe wählen) → Antwort schreiben → „Fertig – abgeben“. Bis zum Mischen kann man sie ändern.
4. **iPad oben:** zeigt nur, wer fertig ist („👑 Grün · Original ✓ · Rot ✓ · Blau …“) – nie die Texte.
5. **Alle fertig + Original-Antwort hinterlegt:** 3-Sekunden-Countdown, dann wird automatisch gemischt und gesperrt.
   (Fehlt jemand, geht es auch per Knopf „Jetzt mischen“.)
6. **Präsentieren:** Antworten erscheinen zufällig nacheinander mit Buchstaben A, B, C …
   und werden vorgelesen.
7. **Tippen:**
   - *Punkte auf dem Spielbrett:* iPad zeigt „Jetzt auf dem Spielbrett tippen!“ mit allen Antworten;
     getippt wird mit den Steinen am Tisch, dann „Auflösen“.
   - *Punkte in der App:* jedes Handy tippt (eigene Antwort gesperrt), das iPad zeigt nur, wer schon
     getippt hat; sind alle durch, wird automatisch aufgedeckt.
8. **Aufdecken:** Antwort für Antwort „Wer war's?“ → Farbe des Geräts (im App-Modus zusätzlich: wer
   darauf getippt hat und die Punkte).
9. **Punktestand (nur App-Modus):** pro Farbe, auch auf jedem Handy („🏆 Deine Punkte“).
10. **Neue Runde:** Antworten weg, Punkte bleiben, nächster Chef.

Alternativ „Sofort nach jeder Antwort“ aufdecken: direkt „Wer war's?“ nach jeder Antwort, ohne Tipp-Runde.

### Punkte in der App (wie im Original)
- richtig getippt: **+3**
- pro Spieler, der auf deine erfundene Antwort reinfällt: **+2**
- selbst die echte Antwort geschrieben: **+3**
- der Chef bekommt in seiner Runde keine Punkte

## Anleihen bei „Nobody is perfect“

- **Original-Antwort** von der Karte wird am iPad verdeckt hinterlegt (Pflicht), mit eingemischt
  und bei der Auflösung als „✓ Die richtige Antwort“ markiert. Sie bleibt nur auf dem iPad.
- **Gleiche Antworten** werden nur einmal präsentiert und zeigen bei der Auflösung alle Farben.
- **Tipp-Runde und Punkte** wie oben.

## Aufbau

- `docs/` – die Webseite (GitHub Pages, reines HTML/JS); `theme.css` und `game-table.webp` enthalten das gemeinsame Spieltisch-Design
- `supabase/schema.sql` – Datenbank: eigenes Schema `nobody`, nur über `nobody_*`-Funktionen erreichbar.
  Mischen, Status und Löschen nur mit dem geheimen Leiter-Schlüssel, der im iPad-Browser gespeichert ist.
  Eine Antwort pro Farbe und Runde; nach dem Mischen gesperrt. Räume werden nach 24 Stunden gelöscht.
- `lokal/` – ältere Offline-Variante ohne Internet (`python3 lokal/server.py`, ohne Farben/Vorlesen).

## Farben und Handys
- Am Handy erscheinen nur so viele Farben, wie am iPad Spieler eingestellt sind.
- Jede Farbe gehört genau einem Handy. Belegte Farben sind gesperrt, ein falsch gescannter Code führt zur Farbauswahl.
- Handy gewechselt? Am iPad unter QR den Code der Farbe groß antippen → „🔓 Farbe freigeben“, dann neu scannen.
  Nach 15 Minuten ohne Lebenszeichen wird eine Farbe auch von selbst frei.

## Vorlesen
- Nach dem Mischen werden alle Antworten automatisch nacheinander vorgelesen („Automatisch vorlesen“).
- „⏮ Von vorne“ liest alle Antworten nochmal ab A, „■ Stopp“ beendet.
- Drei Stimmen (Erzählerin, Erzähler, Showmaster) – je nachdem, welche Stimmen das Gerät dem Browser gibt.
