# ADR-0003: Moonlight Edit sucht nur mit Zustimmung nach Updates; ein Update lädt sie nur auf ausdrücklichen Klick, öffnet die DMG und beendet sich

- Status: Accepted
- Datum: 2026-11-30

## Kontext

ADR-0002 erlaubte bei einer neueren Version nur einen Hinweis mit Link zur Download-Seite. Um die App aus der DMG zu ersetzen, muss sie beendet sein; der Inhaber wollte das in einem Schritt. Moonlight Commander hat dafür ADR-0011 durch ADR-0020 ersetzt. Ersetzt ADR-0002.

## Entscheidung

- Die Update-Prüfung bleibt wie in ADR-0002 (Zustimmung beim ersten Start, höchstens einmal je 24 Stunden, Umschalter und „Nach Updates suchen …“ im App-Menü).
- Enthält das Release ein `.dmg`-Asset mit HTTPS-Adresse auf `github.com`, bietet der Hinweis „Aktualisieren“, „Download-Seite“ und „Später“ an. Ohne solches Asset bleibt es beim Link zur Download-Seite.
- Nur nach Klick auf „Aktualisieren“ lädt die App die DMG mit Fortschrittsanzeige (abbrechbar) als `Moonlight Edit <Version>.dmg` nach `~/Downloads`, ersetzt dabei eine gleichnamige Datei, öffnet die DMG und beendet sich über den normalen Beenden-Weg (Nachfrage bei ungesicherten Änderungen bleibt).
- Die App ersetzt sich nicht selbst; das Ziehen nach „Applications“ bleibt Schritt des Nutzers.

## Konsequenzen

Beim Download sieht GitHub zusätzlich IP-Adresse und User-Agent; die Datenschutzerklärung beschreibt das. Die Echtheit der DMG sichern Signatur und Notarisierung, die App prüft sie nicht selbst.

## Verworfene Alternativen

- Sparkle oder ein eigenes Selbstersetzen: zusätzliche Abhängigkeit bzw. Installationslogik.
- Nur den Download-Link im Browser öffnen und beenden: der Nutzer müsste die DMG selbst suchen und öffnen.

## Geltungsbereich und Ausnahmen

Update-Prüfung und Update-Download der App. Entwicklungsbuilds ohne Versionsnummer im Bundle prüfen nicht.
