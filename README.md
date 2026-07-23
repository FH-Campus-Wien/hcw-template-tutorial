# Technische Anleitungen mit Quarto, Markdown und Docker

Vorlage für technische Anleitungen und Tutorials der Hochschule Campus Wien.
Geschrieben wird hauptsächlich in Quarto-Markdown (`.qmd`). Quarto, Pandoc,
LuaLaTeX und die HCW-Schriften laufen ausschließlich im öffentlichen,
versionierten Docker-Image und müssen nicht lokal installiert werden.

Das Repository enthält eine freigegebene Kopie des gemeinsamen Quarto-Formats
`hcw-pdf` Version `0.1.0`. Dadurch funktionieren PDF-Erzeugung und Vorschau nach
dem ersten Download des Builder-Images auch ohne Netzwerkverbindung.

## Voraussetzungen

- Git
- Docker Desktop unter Windows/macOS oder Docker Engine unter Linux
- Visual Studio Code (empfohlen) oder ein anderer Texteditor

Unter Windows muss Docker Desktop mit Linux-Containern laufen. Das übliche
WSL-2-Backend ist geeignet. LaTeX, Quarto und Pandoc werden nicht auf dem
eigenen Betriebssystem installiert.

## Herunterladen

```shell
git clone https://github.com/FH-Campus-Wien/hcw-template-tutorial.git
cd hcw-template-tutorial
code .
```

## Visual Studio Code

Installieren Sie die empfohlenen Erweiterungen:

- **Quarto** (`quarto.quarto`) für `.qmd`, YAML, Formeln und Querverweise
- **Container Tools** (`ms-azuretools.vscode-containers`) für Docker
- **vscode-pdf** (`tomoki1207.pdf`) für die PDF-Anzeige in VS Code
- **Code Spell Checker** (`streetsidesoftware.code-spell-checker`) für Englisch
- **German - Code Spell Checker**
  (`streetsidesoftware.code-spell-checker-german`) für Deutsch

Die Rechtschreibprüfung ist für `de-DE,en` vorkonfiguriert.

Über **Terminal → Run Task** beziehungsweise **Terminal → Aufgabe ausführen**
stehen drei Tasks bereit:

- `Tutorial: PDF erstellen` erzeugt `build/anleitung.pdf`.
- `Tutorial: Vorschau starten` stellt die PDF unter
  <http://localhost:4242/anleitung.pdf> bereit und rendert nach dem Speichern
  automatisch neu.
- `Tutorial: Vorschau stoppen` beendet den Vorschau-Container.

`Ctrl+Shift+B` unter Windows/Linux beziehungsweise `Cmd+Shift+B` unter macOS
startet direkt den PDF-Build.

Das Terminal des Vorschau-Tasks bleibt belegt. Öffnen Sie bei Bedarf über das
Plus-Symbol ein zweites Terminal. Die Vorschau lässt sich mit dem Stop-Task,
mit `Ctrl+C` im fokussierten Vorschau-Terminal oder mit folgendem Befehl
beenden:

```shell
docker stop tutorial-preview
```

## Ohne VS Code

Das öffentliche Image kann optional vorab geladen werden:

```shell
docker pull --platform linux/amd64 ghcr.io/fh-campus-wien/hcw-document-builder:1.2.0
```

### Windows PowerShell

```powershell
docker run --rm --platform linux/amd64 `
  --mount "type=bind,source=$PWD,target=/work" `
  --workdir /work `
  ghcr.io/fh-campus-wien/hcw-document-builder:1.2.0 render
```

### Windows-Eingabeaufforderung

```bat
docker run --rm --platform linux/amd64 --mount "type=bind,source=%cd%,target=/work" --workdir /work ghcr.io/fh-campus-wien/hcw-document-builder:1.2.0 render
```

### macOS und Linux

```bash
docker run --rm --platform linux/amd64 \
  --mount "type=bind,source=$PWD,target=/work" \
  --workdir /work \
  ghcr.io/fh-campus-wien/hcw-document-builder:1.2.0 render
```

Auf Macs mit Apple Silicon ist `linux/amd64` beabsichtigt und wird von Docker
emuliert. Die Plattformmeldung ist kein Fehler.

## Projektstruktur

```text
index.qmd                 Inhalt und Metadaten der Anleitung
_quarto.yml               Projekt- und PDF-Einstellungen
references.bib            Literaturdatenbank im BibTeX-Format
images/                   Screenshots und Abbildungen
_extensions/
└── FH-Campus-Wien/hcw/   freigegebene Kopie des gemeinsamen HCW-Formats
hcw-format-version.txt    übernommener Release-Tag des HCW-Formats
scripts/                  lokale Werkzeuge für Vorlagenbetreuer:innen
.vscode/                  Tasks, Erweiterungen und Editor-Einstellungen
build/anleitung.pdf       erzeugtes Ergebnis
```

## Titel und Metadaten

Passen Sie am Anfang von `index.qmd` die YAML-Felder an:

```yaml
---
title: "Gerät in Betrieb nehmen"
subtitle: "Schritt-für-Schritt-Anleitung"
document-type: "Technische Anleitung"
author: "Vorname Nachname"
date: today
version: "1.0"
output-file: anleitung.pdf
---
```

Das HCW-Logo wird vom gemeinsamen Format automatisch links oben auf der
Titelseite eingefügt.

## Struktur und Arbeitsschritte

Überschriften werden mit `#`, `##` und `###` geschrieben. Für Abläufe eignen
sich nummerierte Listen:

```markdown
# Installation

## Anwendung starten

1. Öffnen Sie das Startmenü.
2. Starten Sie die Anwendung.
3. Kontrollieren Sie den Status.
```

## Screenshots und Abbildungen

Legen Sie Bilddateien im Ordner `images/` ab. Für
Benutzeroberflächen eignet sich PNG. Verwenden Sie möglichst hochauflösende,
sauber zugeschnittene Screenshots ohne vertrauliche Daten.

```markdown
![Geöffnete Anwendung mit markierter Einstellung](images/einstellung.png){
  #fig-einstellung
  fig-alt="Die Anwendung zeigt links die Navigation und rechts die aktivierte Einstellung."
  width=90%
}

Die relevante Einstellung ist in @fig-einstellung markiert.
```

- Der Text in `![...]` ist die sichtbare Bildunterschrift.
- `#fig-einstellung` vergibt eine eindeutige Kennung.
- `@fig-einstellung` erzeugt einen automatischen Querverweis.
- `fig-alt` beschreibt den Bildinhalt für barriereärmere Ausgabe.
- `width` steuert die Breite relativ zum Textbereich.

Screenshots sollten nur den relevanten Ausschnitt zeigen. Persönliche Daten,
Zugangsdaten, interne URLs und Benachrichtigungen müssen vor der Aufnahme
entfernt oder unkenntlich gemacht werden.

## Hinweise und Warnungen

Hinweisboxen werden in der ersten offlinefähigen Version als Markdown-Zitate
geschrieben:

```markdown
> **Hinweis:** Speichern Sie die Konfiguration vor dem Neustart.

> **Achtung:** Dieser Schritt unterbricht die Netzwerkverbindung.
```

Quartos grafische Callouts benötigen in der PDF-Ausgabe zusätzliche
Font-Awesome-Pakete und sind deshalb vorerst nicht Teil des schlanken
Builder-Images.

## Code und Befehle

Einzelne Befehle stehen in Backticks: `docker info`.

Längere Beispiele verwenden Codeblöcke:

````markdown
```powershell
Get-ChildItem
```

```bash
ls -la
```
````

## Tabellen

```markdown
| Kontrolle | Erwartetes Ergebnis |
|---|---|
| Verbindung | Status ist „verbunden“ |
| Version | Freigegebene Version wird angezeigt |

: Ergebniskontrolle {#tbl-kontrolle}

Siehe @tbl-kontrolle.
```

## Literatur und Links

Quellen werden in `references.bib` im BibTeX-Format gepflegt und im Markdown
über ihre Kennung zitiert:

```markdown
Weitere Details stehen in der Dokumentation [@quarto-docs].
```

Direkte Links können ebenfalls in Markdown geschrieben werden:

```markdown
[Quarto-Dokumentation](https://quarto.org/docs/guide/)
```

## Gemeinsames HCW-Format

Die zentrale Quelle des Layouts ist
<https://github.com/FH-Campus-Wien/hcw-quarto-format>. Diese Vorlage enthält
eine konkrete Kopie unter `_extensions/FH-Campus-Wien/hcw/`, damit normale
Builds keine Netzwerkverbindung benötigen und sich nicht unerwartet verändern.

Format-Aktualisierungen werden von den Vorlagenbetreuer:innen bewusst getestet
und anschließend als eigener Commit übernommen. Studierende müssen die
Erweiterung weder installieren noch aktualisieren.

## Für Maintainer: HCW-Format aktualisieren

Der aktuelle Release-Tag steht in `hcw-format-version.txt`. Für ein Update:

1. Im Repository `hcw-quarto-format` die neue Version in `_extension.yml`
   eintragen, testen und mit einem Tag wie `v0.2.0` veröffentlichen.
2. In diesem Template `hcw-format-version.txt` auf denselben Tag ändern.
3. In VS Code den Task `Maintainer: HCW-Format aktualisieren` ausführen.
4. Die Änderungen unter `_extensions/FH-Campus-Wien/hcw/` mit `git diff`
   kontrollieren.
5. `Tutorial: PDF erstellen` ausführen und die PDF visuell prüfen.
6. Versionsdatei und aktualisierte Erweiterung gemeinsam committen.

Der Maintainer-Task führt innerhalb des Builder-Containers folgenden
versionierten Quarto-Download aus:

```shell
quarto add FH-Campus-Wien/hcw-quarto-format@v0.2.0 --no-prompt
```

Danach prüft das Skript, ob Manifest, Logo und beide LaTeX-Partials vorhanden
sind und ob die installierte Version zum Tag passt. Nur dieser bewusste
Maintainer-Schritt benötigt Netzwerkzugriff. Normales Schreiben, PDF-Erstellen
und Vorschau bleiben offlinefähig.

Ohne VS Code kann dasselbe Skript ausgeführt werden.

Unter macOS und Linux:

```bash
docker run --rm --platform linux/amd64 \
  --mount "type=bind,source=$PWD,target=/work" \
  --workdir /work \
  --entrypoint /bin/sh \
  ghcr.io/fh-campus-wien/hcw-document-builder:1.2.0 \
  scripts/update-hcw-format.sh
```

Unter Windows PowerShell:

```powershell
docker run --rm --platform linux/amd64 `
  --mount "type=bind,source=$PWD,target=/work" `
  --workdir /work `
  --entrypoint /bin/sh `
  ghcr.io/fh-campus-wien/hcw-document-builder:1.2.0 `
  scripts/update-hcw-format.sh
```

Unter Windows `cmd.exe`:

```bat
docker run --rm --platform linux/amd64 --mount "type=bind,source=%cd%,target=/work" --workdir /work --entrypoint /bin/sh ghcr.io/fh-campus-wien/hcw-document-builder:1.2.0 scripts/update-hcw-format.sh
```
