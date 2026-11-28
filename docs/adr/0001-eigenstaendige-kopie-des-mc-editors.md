# ADR-0001: Moonlight Edit ist eine eigenständige Kopie des Editors aus Moonlight Commander

- Status: Accepted
- Datum: 2026-11-28

## Kontext

Der mcedit-artige Editor aus Moonlight Commander soll als eigene App ohne Dateipanels nutzbar sein und sich dafür frei verändern lassen. In Moonlight Commander hängt er an Theme, KeyBar, ClassicDialog, MarkupRenderer, SyntaxHighlighter, HexDump, PosixPath, der Lokalisierung und dem FileSystem-Protokoll mit SFTP, FTP, SMB und Direktverbindung.

## Entscheidung

Moonlight Edit entstand als Kopie aus Moonlight Commander (Stand `9535876`) und entwickelt sich unabhängig weiter. Es gibt kein gemeinsames Paket. Moonlight Edit bearbeitet nur lokale Dateien; das FileSystem-Protokoll ist durch `TextFile` ersetzt, libssh2 und libcurl entfallen. Dialoge bleiben im Norton-Stil (`ClassicDialog`), Texte stehen auf Deutsch im Code und werden über `localized` mit englischer Tabelle übersetzt.

## Konsequenzen

Änderungen am Editor in einem der beiden Repos wandern nicht automatisch ins andere; Fehlerkorrekturen müssen bei Bedarf von Hand übertragen werden. Dafür bleibt Moonlight Commander unberührt und Moonlight Edit kann Tastenbelegung, Menüs und Verhalten frei ändern.

## Verworfene Alternativen

Gemeinsames Swift-Paket, das Moonlight Commander einbindet: hält beide synchron, verlangt aber einen Umbau von Moonlight Commander und koppelt jede Anpassung am eigenständigen Editor an Moonlight Commander.

## Geltungsbereich und Ausnahmen

Gilt für den gesamten Editor-Code. Der Datei-öffnen-Dialog ist das System-`NSOpenPanel`, weil es keinen eigenen Dateibrowser gibt.
