<div align="center">
  <img src="../../assets/logo.png" width="112" height="112" alt="Seahorse">
  <h1>Seahorse</h1>
  <p><strong>Eine macOS-Sammlung für Links, Bilder und Text.</strong></p>
  <p>Speichere Referenzen bei der Arbeit. Finde sie mit Kategorien, Tags und Suche wieder.</p>
  <p>
    <a href="https://github.com/SSBun/Seahorse/releases/latest"><img src="https://img.shields.io/github/v/release/SSBun/Seahorse?style=flat-square&amp;color=178b91" alt="GitHub release"></a>
    <img src="https://img.shields.io/badge/macOS-15.2%2B-123b49?style=flat-square&amp;logo=apple" alt="macOS 15.2+">
    <img src="https://img.shields.io/badge/Apple_Silicon-arm64-123b49?style=flat-square" alt="Apple Silicon arm64">
    <a href="https://www.swift.org/"><img src="https://img.shields.io/badge/Swift-5-F05138?style=flat-square&amp;logo=swift&amp;logoColor=white" alt="Swift 5"></a>
    <a href="../../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-178b91?style=flat-square" alt="MIT-Lizenz"></a>
    <a href="https://github.com/SSBun/Seahorse/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/SSBun/Seahorse/build.yml?style=flat-square&amp;label=CI%20%28release%29" alt="Status des Release-Builds"></a>
    <a href="#support"><img src="https://img.shields.io/badge/Sponsor-not%20open%20yet-ea4aaa?style=flat-square&amp;logo=githubsponsors&amp;logoColor=white" alt="GitHub Sponsors noch nicht eröffnet"></a>
  </p>
  <p><a href="https://github.com/SSBun/Seahorse/releases/latest"><strong>Download</strong></a> · <a href="https://ssbun.github.io/Seahorse">Website</a> · <a href="#quick-start">Schnellstart</a></p>
  <p><a href="../../../README.md">English</a> · <a href="../../../README_ZH.md">简体中文</a> · <a href="../zh-TW/README.md">繁體中文</a> · <a href="../ja/README.md">日本語</a> · <a href="../ko/README.md">한국어</a> · <a href="README.md">Deutsch</a> · <a href="../fr/README.md">Français</a> · <a href="../es/README.md">Español</a> · <a href="../pt-BR/README.md">Português (Brasil)</a> · <a href="../ru/README.md">Русский</a></p>
</div>

![Eine macOS-Sammlung für Links, Bilder und Text.](../../assets/library.png)

<sub>Die Seahorse-Sammlung mit Lesezeichenvorschau, Kategorien und Tags.</sub>

<a id="quick-start"></a>

## Installieren und den ersten Eintrag speichern

Erfordert macOS 15.2 oder neuer. Das Release-Artefakt von v1.15.1 ist arm64 (Apple Silicon). Ein Intel-Installer wurde nicht verifiziert.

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

## Konfiguration und Daten

Einstellungen → Allgemein enthält Sprache, Darstellung, Speicher, Sicherung sowie Import und Export. Einstellungen → Erweitert enthält Kopiererkennung und Updates. Einstellungen → AI enthält Provider, Analyse und MCP.

Die lokale Sammlung nutzt `Data` und `Images`. Web-Metadaten, entfernte Bilder und AI-Anfragen benötigen Netzwerkdienste. AI sendet relevante Inhalte an den gewählten Provider. Prüfe vor dem Aktivieren dessen Datenrichtlinie.

## Versionen und Grenzen

Das am 2026-12-01 geprüfte neueste GitHub-Release ist **v1.15.1**. Veröffentlichte Änderungen stehen im [Änderungsprotokoll](../../../CHANGELOG.md). Diese README behandelt macOS. Vorhandener iOS-Quellcode bedeutet keinen veröffentlichten iOS-Download.

Die [Raycast-Erweiterung](../../../raycast-extension/README.md) erfordert eine separate lokale Einrichtung aus dem aktuellen Arbeitsverzeichnis. Ihre Aufnahme in die DMG von v1.15.1 wird nicht zugesagt. Änderungen im Arbeitsverzeichnis sind nicht automatisch veröffentlicht.

README-Übersetzungen garantieren keine vollständige Übersetzung der App oder der Anleitungen. Diese Dokumentationsänderung belegt weder Installation noch Leistung oder Zuverlässigkeit der AI-Dienste. Es gibt keine neuen Benchmark-Aussagen.

## Anleitungen und Entwicklung

[Versionsverlauf](../../../CHANGELOG.md) · [Architektur und Code](../../analysis/SUMMARY.md) · [Raycast einrichten](../../../raycast-extension/README.md) · [Problem melden](https://github.com/SSBun/Seahorse/issues)

Nutze ein kompatibles Xcode mit macOS-SDK ab 15.2. Baue den Helper mit Node.js 22.22.2 und npm. Öffne danach `Seahorse.xcodeproj`, wähle das Schema Seahorse und My Mac, setze dein Signierungsteam und baue die App. Die Paketierung hat weitere Voraussetzungen; lies vorher `scripts/create-dmg.sh`.

```bash
cd MCPHelper
npm ci
npm run build
cd ..
open Seahorse.xcodeproj
```

Die folgenden Befehle installieren Helper-Abhängigkeiten und kompilieren TypeScript. Sie installieren weder die macOS-App noch erstellen sie eine DMG. Für diese Dokumentationsänderung wurde die App nicht neu gebaut.

<a id="support"></a>

## Seahorse unterstützen

Das Projekt ist für **GitHub Sponsors** von [SSBun](https://github.com/SSBun) konfiguriert. Das Konto hat seine Sponsors-Seite noch nicht eröffnet; derzeit sind keine Spenden möglich. Nach der Einrichtung durch den Eigentümer lautet das Ziel `https://github.com/sponsors/SSBun`. Bis dahin helfen auch Fehlerberichte, Verbesserungen und das Teilen des Projekts.

Das CI-Badge zeigt den tatsächlichen Status des Workflows **Build and Release**. Er läuft bei Versions-Tags oder manuellem Start und bedeutet nicht, dass jeder Commit oder PR getestet wurde.

## Lizenz und Marke

Seahorse steht unter der [MIT-Lizenz](../../../LICENSE). Nutzung, Änderung und Weiterverteilung sind auch kommerziell erlaubt, sofern der Urheberrechts- und der Erlaubnisvermerk erhalten bleiben. Für Abhängigkeiten und Materialien Dritter gelten deren eigene Lizenzen und Rechte.
