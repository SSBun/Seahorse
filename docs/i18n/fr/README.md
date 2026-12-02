<div align="center">
  <img src="../../assets/logo.png" width="112" height="112" alt="Seahorse">
  <h1>Seahorse</h1>
  <p><strong>Une bibliothèque macOS pour vos liens, images et textes.</strong></p>
  <p>Enregistrez vos références pendant votre travail. Retrouvez-les avec les catégories, les tags et la recherche.</p>
  <p>
    <a href="https://github.com/SSBun/Seahorse/releases/latest"><img src="https://img.shields.io/github/v/release/SSBun/Seahorse?style=flat-square&amp;color=178b91" alt="GitHub release"></a>
    <img src="https://img.shields.io/badge/macOS-15.2%2B-123b49?style=flat-square&amp;logo=apple" alt="macOS 15.2+">
    <img src="https://img.shields.io/badge/Apple_Silicon-arm64-123b49?style=flat-square" alt="Apple Silicon arm64">
    <a href="https://www.swift.org/"><img src="https://img.shields.io/badge/Swift-5-F05138?style=flat-square&amp;logo=swift&amp;logoColor=white" alt="Swift 5"></a>
    <a href="../../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-178b91?style=flat-square" alt="Licence MIT"></a>
    <a href="https://github.com/SSBun/Seahorse/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/SSBun/Seahorse/build.yml?style=flat-square&amp;label=CI%20%28release%29" alt="État du workflow de compilation des versions"></a>
    <a href="#support"><img src="https://img.shields.io/badge/Sponsor-not%20open%20yet-ea4aaa?style=flat-square&amp;logo=githubsponsors&amp;logoColor=white" alt="GitHub Sponsors pas encore ouvert"></a>
  </p>
  <p><a href="https://github.com/SSBun/Seahorse/releases/latest"><strong>Télécharger</strong></a> · <a href="https://ssbun.github.io/Seahorse">Site web</a> · <a href="#quick-start">Démarrage rapide</a></p>
  <p><a href="../../../README.md">English</a> · <a href="../../../README_ZH.md">简体中文</a> · <a href="../zh-TW/README.md">繁體中文</a> · <a href="../ja/README.md">日本語</a> · <a href="../ko/README.md">한국어</a> · <a href="../de/README.md">Deutsch</a> · <a href="README.md">Français</a> · <a href="../es/README.md">Español</a> · <a href="../pt-BR/README.md">Português (Brasil)</a> · <a href="../ru/README.md">Русский</a></p>
</div>

![Une bibliothèque macOS pour vos liens, images et textes.](../../assets/library.png)

<sub>La bibliothèque Seahorse avec aperçus des favoris, catégories et tags.</sub>

<a id="quick-start"></a>

## Installer et enregistrer un premier élément

macOS 15.2 ou ultérieur est requis. Le fichier distribué pour v1.15.1 est arm64 (Apple Silicon). Aucun installateur Intel n’a été vérifié.

1. Téléchargez le DMG depuis [Releases](https://github.com/SSBun/Seahorse/releases/latest), ouvrez-le et glissez `Seahorse.app` dans Applications.
2. Lancez Seahorse. Dans sa fenêtre, collez une URL avec ⌘V ou utilisez le bouton +. Vérifiez que l’élément apparaît dans la bibliothèque.
3. Pour enregistrer depuis d’autres apps, autorisez d’abord l’accessibilité dans les réglages système de macOS. Revenez ensuite dans Réglages → Avancé de Seahorse et vérifiez que la détection de copie est activée. Copiez deux fois le même contenu dans l’intervalle configuré. Seahorse doit rester ouvert.

Si macOS bloque le lancement, vérifiez la provenance et les informations de version avant d’autoriser l’ouverture dans Réglages Système → Confidentialité et sécurité. Ne supprimez pas l’attribut de quarantaine comme étape normale d’installation.

## Fonctions

- **Collecter**：Enregistrez des liens web, des images locales ou distantes et du texte. Les métadonnées des liens peuvent fournir un titre, un favicon et un aperçu.
- **Organiser**：Utilisez catégories, tags, favoris, Smart Collections et corbeille. Parcourez les cartes ou une liste compacte et recherchez vos documents.
- **Lire et entretenir**：Prévisualisez Markdown et vérifiez l’état des liens. Une restriction d’accès ou une erreur réseau peut laisser un lien non confirmé ; elle ne prouve pas qu’il est mort.
- **Utiliser l’AI au besoin**：Utilisez un Agent, analysez des favoris seuls ou par lot et générez des couvertures. Dans Réglages → AI, connectez Codex ou configurez un Provider compatible OpenAI ou Claude. L’analyse automatique est facultative. L’accès aux modèles, les services réseau et les coûts dépendent de votre compte.
- **Conserver une copie**：Choisissez le stockage, importez des favoris de navigateur en HTML ou exportez toute la bibliothèque avec les données JSON et les images locales. Gardez le dossier exporté complet pour la restauration.

## Configuration et données

Réglages → Général contient langue, apparence, stockage, sauvegarde, import et export. Réglages → Avancé contient détection de copie et mises à jour. Réglages → AI contient Provider, analyse et MCP.

La bibliothèque locale utilise `Data` et `Images`. Les métadonnées web, images distantes et requêtes AI utilisent des services réseau. L’AI envoie le contenu pertinent au Provider choisi ; consultez sa politique de données avant activation.

## Versions et limites

La dernière version GitHub vérifiée le 2026-12-01 est **v1.15.1**. Consultez le [journal des modifications](../../../CHANGELOG.md). Ce README concerne macOS ; la présence de sources iOS ne signifie pas qu’un téléchargement iOS est publié.

L’[extension Raycast](../../../raycast-extension/README.md) exige une configuration locale séparée depuis l’espace de travail actuel. Sa présence dans le DMG v1.15.1 n’est pas promise. Les changements locaux ne sont pas nécessairement publiés.

Les traductions du README ne garantissent pas la traduction complète de l’app ou des guides. Cette modification documentaire ne vérifie ni installation, ni performances, ni fiabilité des services AI. Aucun nouveau résultat de mesure n’est annoncé.

## Guides et développement

[Historique](../../../CHANGELOG.md) · [Architecture et code](../../analysis/SUMMARY.md) · [Configurer Raycast](../../../raycast-extension/README.md) · [Signaler un problème](https://github.com/SSBun/Seahorse/issues)

Utilisez un Xcode compatible avec un SDK macOS 15.2 ou ultérieur. Compilez le helper avec Node.js 22.22.2 et npm, puis ouvrez `Seahorse.xcodeproj`. Choisissez le schéma Seahorse et My Mac, définissez votre équipe de signature et compilez. L’empaquetage demande des prérequis supplémentaires ; lisez `scripts/create-dmg.sh` avant exécution.

```bash
cd MCPHelper
npm ci
npm run build
cd ..
open Seahorse.xcodeproj
```

Ces commandes installent les dépendances du helper et compilent TypeScript. Elles n’installent pas l’app macOS et ne créent pas de DMG. Aucune nouvelle compilation de l’app n’a été effectuée pour cette modification documentaire.

<a id="support"></a>

## Soutenir Seahorse

Le projet est configuré pour **GitHub Sponsors** de [SSBun](https://github.com/SSBun). Ce compte n’a pas encore ouvert sa page Sponsors ; le parrainage est donc indisponible. Une fois la configuration terminée par le propriétaire, la destination sera `https://github.com/sponsors/SSBun`. En attendant, vous pouvez signaler des problèmes, proposer des améliorations ou partager le projet.

Le badge CI affiche l’état réel du workflow **Build and Release**. Ce workflow est déclenché par les tags de version ou manuellement ; il ne signifie pas que chaque commit ou PR a été testé.

## Licence et marque

Seahorse est distribué sous [licence MIT](../../../LICENSE). L’utilisation, la modification et la redistribution, y compris commerciales, sont autorisées à condition de conserver les mentions de droit d’auteur et d’autorisation. Les dépendances et contenus tiers conservent leurs propres licences et droits.
