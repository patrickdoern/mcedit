# ADR-0002: Moonlight Edit sucht nur mit Zustimmung nach Updates und zeigt dann nur einen Hinweis

- Status: Superseded by ADR-0003
- Datum: 2026-11-28

## Kontext

Moonlight Edit wird wie Moonlight Commander außerhalb des App Stores als DMG über GitHub-Releases verteilt. Ohne Prüfung bemerken Nutzer neue Versionen nicht. Moonlight Commander löst das in seinem ADR-0011 mit einer Abfrage der GitHub-Release-API nach Zustimmung.

## Entscheidung

Moonlight Edit übernimmt dieses Verfahren: Beim ersten Start fragt die App einmal, ob sie beim Start nach neuen Versionen suchen darf. Nur bei Zustimmung ruft sie höchstens einmal je 24 Stunden `https://api.github.com/repos/patrickdoern/mcedit/releases/latest` ab, ohne persönliche Daten, mit `User-Agent: Moonlight-Edit/<Version>`. „Nach Updates suchen …“ im App-Menü prüft jederzeit; „Beim Start nach Updates suchen“ im selben Menü schaltet die Zustimmung um, weil es keinen Einstellungsdialog gibt. Bei einer neueren Version erscheint nur ein Hinweis mit Link zur Download-Seite; die App lädt und installiert nichts selbst.

## Konsequenzen

GitHub sieht bei jeder Abfrage IP-Adresse und User-Agent. Das Update bleibt ein manueller Schritt. Weitere Netzfunktionen brauchen ebenfalls Zustimmung oder einen ausdrücklichen Aufruf.

## Verworfene Alternativen

Sparkle (zusätzliche Abhängigkeit und Signaturschlüssel), Prüfung ohne Rückfrage (Datenschutz), nur manuelle Prüfung (neue Versionen bleiben unbemerkt).

## Geltungsbereich und Ausnahmen

Die Update-Prüfung der App. Entwicklungsbuilds ohne Versionsnummer im Bundle prüfen nicht.
