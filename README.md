# Moonlight Edit

Eigenständiger Texteditor im Norton-/mcedit-Stil für macOS (AppKit), abgespalten aus dem Editor von [Moonlight Commander](https://github.com/patrickdoern/mc). Syntaxhervorhebung, Suchen und Ersetzen mit Regex, Blockbefehle über F3/F5/F6/F8, Wechsel der Codierung, Hex-Ansicht im Viewer-Modus und Markdown-/HTML-Vorschau.

```bash
./scripts/install.sh
mcedit ~/notizen.md
mcedit -v build.log
```

`./scripts/bundle.sh` erzeugt `build/Moonlight Edit.app`, `./scripts/install.sh` installiert sie nach `/Applications/Moonlight Edit.app` und das Kommando `mcedit` nach `~/.local/bin`. `mcedit <Datei>…` öffnet zum Bearbeiten, eine noch nicht vorhandene Datei entsteht beim ersten Sichern; `mcedit -v <Datei>…` öffnet schreibgeschützt im Viewer. Release-DMG: `MCEDIT_SIGN_IDENTITY="Developer ID Application: …" MCEDIT_NOTARY_PROFILE=<notarytool-Profil> ./scripts/dist.sh` baut, signiert und notarisiert `build/mcedit.dmg`. Während der Entwicklung: `swift run MCEdit <Datei>`. Tests: `swift test`. Läuft ab macOS 14.

Wer die App per DMG installiert, legt das Kommando über das Menü Moonlight Edit → „Befehl mcedit installieren …“ nach `~/.local/bin`; die App bietet an, den Ordner in `~/.zshrc` zum `PATH` hinzuzufügen. Menüpunkt und `./scripts/install.sh` ersetzen ein vorhandenes `~/.local/bin/mcedit` aus Moonlight Commander. Moonlight Commander lässt dieses `mcedit` danach in Ruhe, auch über seinen Menüpunkt „Befehle mc und mcedit installieren …“.

Tasten im Editor: F1 Hilfe, F2 Sichern, F3 Block markieren, F4 Ersetzen, F5 Block kopieren, F6 Block verschieben, F7 Suchen (⇧F7 weiter), F8 Block löschen, F9 Vorschau bei Markdown und HTML, Ctrl-Y Zeile löschen, F10/Esc Ende. In der Vorschau ist der Text nicht bearbeitbar, F9 oder Esc führt zurück an dieselbe Stelle; gezeigt wird auch der noch nicht gesicherte Stand. Im Viewer: F2 Umbruch, F4 Hex, F5 Gehe zu Zeile, F8 Codierung, F9 Vorschau.

Farbschema (Norton Blau, Dunkel, Hell) im Menü „Ansicht“. Nach Rückfrage beim ersten Start sucht die App höchstens einmal am Tag über die GitHub-Release-API nach einer neueren Version und zeigt dann nur einen Hinweis; im Menü „Moonlight Edit“ lässt sich das abschalten oder von Hand prüfen. Details stehen in der [Datenschutzerklärung](https://moonlight-commander.org/datenschutz/) ([English](https://moonlight-commander.org/en/privacy/)). Die Oberfläche folgt der Systemsprache (Deutsch oder Englisch).

Das Icon liegt als Vorlage in `scripts/icon/logo.png`; `./scripts/make-icon.sh` erzeugt daraus `Sources/MCEdit/Resources/AppIcon.icns`.

## Moonlight Commander

Moonlight Edit stammt aus [Moonlight Commander](https://github.com/patrickdoern/mc), dem Zwei-Panel-Dateimanager im Stil des Norton Commander für macOS mit SFTP, FTP/FTPS, SMB-Freigaben und Direktverbindung zwischen zwei Macs. Dort ist derselbe Editor mit F4 eingebaut. [Webseite](https://moonlight-commander.org) · [Download (DMG, signiert und notarisiert)](https://github.com/patrickdoern/mc/releases/latest)

Entscheidungen stehen in [docs/adr](docs/adr/README.md).
