<div align="center">
  <img src="../../assets/logo.png" width="112" height="112" alt="Seahorse">
  <h1>Seahorse</h1>
  <p><strong>Eine macOS-Sammlung für Links, Bilder und Text.</strong></p>
  <p>Speichere Referenzen bei der Arbeit. Finde sie mit Kategorien, Tags und Suche wieder.</p>
  <p>
    <a href="https://github.com/SSBun/Seahorse/releases/latest"><img src="https://img.shields.io/github/v/release/SSBun/Seahorse?style=flat-square&amp;color=178b91" alt="GitHub release"></a>
    <img src="https://img.shields.io/badge/macOS-15.2%2B-123b49?style=flat-square&amp;logo=apple" alt="macOS 15.2+">
    <img src="https://img.shields.io/badge/Apple_Silicon-arm64-123b49?style=flat-square" alt="Apple Silicon arm64">
    <a href="https://www.swift.org/"><img src="https://img.shields.io/badge/Swift-6-F05138?style=flat-square&amp;logo=swift&amp;logoColor=white" alt="Swift 6"></a>
    <a href="../../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-178b91?style=flat-square" alt="MIT-Lizenz"></a>
    <a href="https://github.com/SSBun/Seahorse/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/SSBun/Seahorse/build.yml?style=flat-square&amp;label=CI%20%28release%29" alt="Status des Release-Builds"></a>
  </p>
  <p><a href="https://github.com/SSBun/Seahorse/releases/latest"><strong>Download</strong></a> · <a href="https://ssbun.github.io/Seahorse">Website</a> · <a href="#quick-start">Schnellstart</a></p>
  <p><a href="../../../README.md">English</a> · <a href="../../../README_ZH.md">简体中文</a> · <a href="../zh-TW/README.md">繁體中文</a> · <a href="../ja/README.md">日本語</a> · <a href="../ko/README.md">한국어</a> · <a href="README.md">Deutsch</a> · <a href="../fr/README.md">Français</a> · <a href="../es/README.md">Español</a> · <a href="../pt-BR/README.md">Português (Brasil)</a> · <a href="../ru/README.md">Русский</a></p>
</div>

![Eine macOS-Sammlung für Links, Bilder und Text.](../../assets/library.png)

<sub>Die Seahorse-Sammlung mit Lesezeichenvorschau, Kategorien und Tags. Diese ältere Aufnahme kann von der aktuellen Symbolleiste und Oberfläche abweichen.</sub>

<a id="quick-start"></a>

## Installieren und den ersten Eintrag speichern

Erfordert macOS 15.2 oder neuer. Das Release-Artefakt von v1.17.0 ist arm64 (Apple Silicon). Ein Intel-Installer wurde nicht verifiziert.

1. Lade die DMG-Datei von [Releases](https://github.com/SSBun/Seahorse/releases/latest), öffne sie und ziehe `Seahorse.app` nach Applications.
2. Starte Seahorse. Füge im Fenster mit ⌘V eine URL ein oder nutze die Schaltfläche +. Prüfe, ob der neue Eintrag in der Sammlung erscheint.
3. Zum Speichern aus anderen Apps erlaubst du zuerst Bedienungshilfen in den macOS-Systemeinstellungen. Kehre dann in Seahorse zu Einstellungen → Erweitert zurück und prüfe, ob die Kopiererkennung aktiviert ist. Kopiere denselben Inhalt zweimal innerhalb des eingestellten Intervalls. Seahorse muss laufen.

Wenn macOS den Start blockiert, prüfe Quelle und Release-Informationen, bevor du die App unter Systemeinstellungen → Datenschutz & Sicherheit erlaubst. Entferne das Quarantäneattribut nicht als normalen Installationsschritt.

## Funktionen

- **Sammeln**：Speichere Weblinks, lokale oder entfernte Bilder und Text. Link-Metadaten können Titel, Favicon und Vorschaubild liefern.
- **Ordnen**：Nutze Kategorien, Tags, Favoriten, Smart Collections und Papierkorb. Durchsuche gespeicherte Inhalte in Karten- oder Listenansicht.
- **Lesen und pflegen**：Zeige Markdown an und prüfe den Zustand von Lesezeichen. Zugriffsbeschränkungen oder Netzwerkfehler können Links unbestätigt lassen; sie beweisen keinen defekten Link.
- **AI bei Bedarf**：Nutze einen Agent, analysiere einzelne oder mehrere Lesezeichen und erzeuge Titelbilder. Verbinde unter Einstellungen → AI Codex oder konfiguriere einen OpenAI- oder Claude-kompatiblen Provider. Automatische Analyse ist optional. Modellzugang, Netzwerkdienste und Kosten hängen vom Konto ab.
- **Kopie behalten**：Wähle den Speicherort, importiere Browser-Lesezeichen als HTML oder exportiere die ganze Sammlung mit JSON und lokalen Bildern. Bewahre zur Wiederherstellung den vollständigen Exportordner auf.

## Neue Funktionen im aktuellen Quellcode

Version 1.16.0 entfernt Firebase und die npm-Installation. Das Kontextmenü in der Menüleiste ist jetzt ohne Symbole und linksbündig. Lade die DMG über GitHub Releases herunter oder suche in der App über Sparkle 2 nach Updates. Apple hat die DMG nicht notarisiert.

- **Oberfläche und Sprachen**: Neues App-Symbol, kompakte native Einstellungen und ein GitHub-Star-Badge. Englisch, vereinfachtes und traditionelles Chinesisch, Japanisch und Koreanisch lassen sich ohne Neustart wechseln.
- **Werkzeugmenü**: Im Menü **Tools** der Hauptsymbolleiste findest du Stapelanalyse, Linkprüfung und die Erzeugung von Titelbildern.
- **Manuelle Website-Prüfung**: Erledige nötige Prüfungen oder Anmeldungen selbst in der Webansicht der App. Mit **Use this page** wird der geladene Inhalt für Metadaten oder die AI-Analyse übernommen. Manche Websites können den Zugriff weiterhin verweigern.
- **Durchsuchbarer Export**: Ein vollständiger Export erzeugt zusätzlich eine für Mobilgeräte geeignete `index.html`. Suche im Browser nach Lesezeichen und filtere nach Kategorie oder Favoriten. Für eine vollständige Wiederherstellung bleiben `Data` und `Images` nötig.
- **Agent und MCP**: Der integrierte Agent kann die Bibliothek durchsuchen und verwalten. Änderungen erfordern eine Bestätigung. Externe MCP-Clients können Daten anlegen, ändern und löschen. Gib den MCP-Token nur vertrauenswürdigen Clients.
- **Markdown-Notizen**: Lies und bearbeite Notizen im Detailfenster eines Eintrags.

## Konfiguration und Daten

In den Einstellungen enthält **Basic** Sprache, Darstellung, Speicher, Sicherung und Import/Export. **Organization** verwaltet Kategorien und Tags. **AI** enthält Provider, Analyse und MCP. **Advanced** enthält Kopiererkennung, Speicherrückmeldung und Benachrichtigungen. **About** bietet Updateprüfung und Änderungsverlauf.

Die exportierte `index.html` enthält URLs und Notizen der Lesezeichen. Sie lädt Website-Symbole über Googles Favicon-Dienst; beim Öffnen können deshalb Website-Domains an Google gesendet werden. Prüfe den Inhalt vor dem Teilen.

Die lokale Sammlung nutzt `Data` und `Images`. Web-Metadaten, entfernte Bilder und AI-Anfragen benötigen Netzwerkdienste. AI sendet relevante Inhalte an den gewählten Provider. Prüfe vor dem Aktivieren dessen Datenrichtlinie.

Die Firebase-Unterstützung wurde aus dem aktuellen Quellcode entfernt. Die Sammlung verwendet weiterhin den gewählten Speicherort und lässt sich vollständig exportieren und wiederherstellen.

## Versionen und Grenzen

Das am 2026-12-12 geprüfte neueste GitHub-Release ist [**v1.17.0**](https://github.com/SSBun/Seahorse/releases/tag/v1.17.0). Veröffentlichte Änderungen stehen im [Änderungsprotokoll](../../../CHANGELOG.md). Diese README behandelt macOS. Vorhandener iOS-Quellcode bedeutet keinen veröffentlichten iOS-Download.

Die [Raycast-Erweiterung](../../../raycast-extension/README.md) wird separat aus dem Repository installiert.

README-Übersetzungen garantieren keine vollständige Übersetzung der App oder der Anleitungen. Diese Dokumentationsänderung belegt weder Installation noch Leistung oder Zuverlässigkeit der AI-Dienste. Es gibt keine neuen Benchmark-Aussagen.

## Anleitungen und Entwicklung

[Versionsverlauf](../../../CHANGELOG.md) · [Architektur und Code](../../analysis/SUMMARY.md) · [Raycast einrichten](../../../raycast-extension/README.md) · [Problem melden](https://github.com/SSBun/Seahorse/issues)

Nutze Xcode 26 oder neuer mit Swift 6.2 oder neuer. Das Projekt verwendet den Swift-6-Sprachmodus und unterstützt macOS ab 15.2. Baue den Helper mit Node.js 22.22.2 und npm. Öffne danach `Seahorse.xcodeproj`, wähle das Schema Seahorse und My Mac, setze dein Signierungsteam und baue die App. Die Paketierung hat weitere Voraussetzungen; lies vorher `scripts/create-dmg.sh`.

```bash
cd MCPHelper
npm ci
npm run build
cd ..
open Seahorse.xcodeproj
```

Die folgenden Befehle installieren Helper-Abhängigkeiten und kompilieren TypeScript. Sie installieren weder die macOS-App noch erstellen sie eine DMG. Für diese Dokumentationsänderung wurde die App nicht neu gebaut.

Das CI-Badge zeigt den tatsächlichen Status des Workflows **Build and Release**. Er läuft bei Versions-Tags oder manuellem Start und bedeutet nicht, dass jeder Commit oder PR getestet wurde.

## Lizenz und Marke

Seahorse steht unter der [MIT-Lizenz](../../../LICENSE). Nutzung, Änderung und Weiterverteilung sind auch kommerziell erlaubt, sofern der Urheberrechts- und der Erlaubnisvermerk erhalten bleiben. Für Abhängigkeiten und Materialien Dritter gelten deren eigene Lizenzen und Rechte.
