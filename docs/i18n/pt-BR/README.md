<div align="center">
  <img src="../../assets/logo.png" width="112" height="112" alt="Seahorse">
  <h1>Seahorse</h1>
  <p><strong>Uma biblioteca do macOS para links, imagens e textos.</strong></p>
  <p>Salve referências durante o trabalho. Encontre-as com categorias, etiquetas e busca.</p>
  <p>
    <a href="https://github.com/SSBun/Seahorse/releases/latest"><img src="https://img.shields.io/github/v/release/SSBun/Seahorse?style=flat-square&amp;color=178b91" alt="GitHub release"></a>
    <img src="https://img.shields.io/badge/macOS-15.2%2B-123b49?style=flat-square&amp;logo=apple" alt="macOS 15.2+">
    <img src="https://img.shields.io/badge/Apple_Silicon-arm64-123b49?style=flat-square" alt="Apple Silicon arm64">
    <a href="https://www.swift.org/"><img src="https://img.shields.io/badge/Swift-5-F05138?style=flat-square&amp;logo=swift&amp;logoColor=white" alt="Swift 5"></a>
    <a href="../../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-178b91?style=flat-square" alt="Licença MIT"></a>
    <a href="https://github.com/SSBun/Seahorse/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/SSBun/Seahorse/build.yml?style=flat-square&amp;label=CI%20%28release%29" alt="Estado do fluxo de compilação de versões"></a>
    <a href="#support"><img src="https://img.shields.io/badge/Sponsor-not%20open%20yet-ea4aaa?style=flat-square&amp;logo=githubsponsors&amp;logoColor=white" alt="GitHub Sponsors ainda não está aberto"></a>
  </p>
  <p><a href="https://github.com/SSBun/Seahorse/releases/latest"><strong>Baixar</strong></a> · <a href="https://ssbun.github.io/Seahorse">Site</a> · <a href="#quick-start">Início rápido</a></p>
  <p><a href="../../../README.md">English</a> · <a href="../../../README_ZH.md">简体中文</a> · <a href="../zh-TW/README.md">繁體中文</a> · <a href="../ja/README.md">日本語</a> · <a href="../ko/README.md">한국어</a> · <a href="../de/README.md">Deutsch</a> · <a href="../fr/README.md">Français</a> · <a href="../es/README.md">Español</a> · <a href="README.md">Português (Brasil)</a> · <a href="../ru/README.md">Русский</a></p>
</div>

![Uma biblioteca do macOS para links, imagens e textos.](../../assets/library.png)

<sub>A biblioteca do Seahorse com prévias de favoritos, categorias e etiquetas.</sub>

<a id="quick-start"></a>

## Instalar e salvar o primeiro item

Requer macOS 15.2 ou posterior. O arquivo da v1.15.1 é arm64 (Apple Silicon). Um instalador Intel não foi verificado.

1. Baixe o DMG em [Releases](https://github.com/SSBun/Seahorse/releases/latest), abra-o e arraste `Seahorse.app` para Applications.
2. Abra o Seahorse. Cole uma URL com ⌘V na janela ou use o botão +. Confira se o item aparece na biblioteca.
3. Para salvar a partir de outros apps, primeiro conceda permissão de acessibilidade nos ajustes do macOS. Depois volte a Ajustes → Avançado no Seahorse e confira se a detecção de cópia está ativada. Copie o mesmo conteúdo duas vezes dentro do intervalo configurado. O Seahorse precisa estar em execução.

Se o macOS bloquear a abertura, confira a origem do download e as informações da versão antes de permitir em Ajustes do Sistema → Privacidade e Segurança. Não remova o atributo de quarentena como etapa normal de instalação.

## Recursos

- **Coletar**：Salve links da web, imagens locais ou remotas e textos. Os metadados dos links podem fornecer título, favicon e prévia.
- **Organizar**：Use categorias, etiquetas, favoritos, Smart Collections e lixeira. Explore cartões ou uma lista compacta e busque materiais salvos.
- **Ler e manter**：Visualize Markdown e confira a integridade dos favoritos. Restrições de acesso ou erros de rede podem deixar um link sem confirmação; não provam que ele está quebrado.
- **Usar AI quando necessário**：Use um Agent, analise favoritos individualmente ou em lote e gere capas. Em Ajustes → AI, conecte o Codex ou configure um Provider compatível com OpenAI ou Claude. A análise automática é opcional. O acesso aos modelos, os serviços de rede e os custos dependem da conta.
- **Manter uma cópia**：Escolha o local de armazenamento, importe favoritos HTML do navegador ou exporte toda a biblioteca com dados JSON e imagens locais. Guarde a pasta completa de exportação para restauração.

## Configuração e dados

Ajustes → Básico contém idioma, aparência, armazenamento, backup, importação e exportação. Ajustes → Avançado contém detecção de cópia e atualizações. Ajustes → AI contém Provider, análise e MCP.

A biblioteca local usa `Data` e `Images`. Metadados da web, imagens remotas e solicitações AI usam serviços de rede. A AI envia conteúdo relevante ao Provider escolhido; leia sua política de dados antes de ativá-la.

## Versões e limites

A versão mais recente do GitHub conferida em 2026-12-01 é **v1.15.1**. Consulte o [histórico de alterações](../../../CHANGELOG.md). Este README trata do app macOS; a existência de código iOS não significa que há um download público para iOS.

A [extensão Raycast](../../../raycast-extension/README.md) exige configuração local separada a partir do espaço de trabalho atual. Sua inclusão no DMG v1.15.1 não é prometida. Mudanças locais não devem ser tratadas como publicadas.

Traduções do README não garantem a localização completa do app ou dos guias. Esta alteração documental não verifica instalação, desempenho ou confiabilidade dos serviços AI. Não há novos resultados de benchmark.

## Guias e desenvolvimento

[Histórico](../../../CHANGELOG.md) · [Arquitetura e código](../../analysis/SUMMARY.md) · [Configurar Raycast](../../../raycast-extension/README.md) · [Relatar problema](https://github.com/SSBun/Seahorse/issues)

Use um Xcode compatível com SDK macOS 15.2 ou posterior. Compile o helper com Node.js 22.22.2 e npm, depois abra `Seahorse.xcodeproj`. Escolha o esquema Seahorse e My Mac, configure sua equipe de assinatura e compile. O empacotamento tem requisitos adicionais; leia `scripts/create-dmg.sh` antes de executar.

```bash
cd MCPHelper
npm ci
npm run build
cd ..
open Seahorse.xcodeproj
```

Estes comandos instalam dependências do helper e compilam TypeScript. Não instalam o app macOS nem criam um DMG. O app não foi recompilado para esta alteração documental.

<a id="support"></a>

## Apoie o Seahorse

O projeto está configurado para **GitHub Sponsors** de [SSBun](https://github.com/SSBun). A conta ainda não abriu sua página Sponsors, então o patrocínio está indisponível no momento. Quando o proprietário concluir a configuração, o destino será `https://github.com/sponsors/SSBun`. Enquanto isso, você pode relatar problemas, contribuir com melhorias ou compartilhar o projeto.

O selo CI mostra o estado real do fluxo **Build and Release**. Esse fluxo roda por tags de versão ou acionamento manual; não significa que todo commit ou PR tenha sido testado.

## Licença e marca

O Seahorse é distribuído sob a [licença MIT](../../../LICENSE). É permitido usar, modificar e distribuir o projeto, inclusive comercialmente, desde que os avisos de direitos autorais e de permissão sejam mantidos. Dependências e materiais de terceiros mantêm suas próprias licenças e direitos.
