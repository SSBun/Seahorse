<div align="center">
  <img src="../../assets/logo.png" width="112" height="112" alt="Seahorse">
  <h1>Seahorse</h1>
  <p><strong>Uma biblioteca do macOS para links, imagens e textos.</strong></p>
  <p>Salve referências durante o trabalho. Encontre-as com categorias, etiquetas e busca.</p>
  <p>
    <a href="https://github.com/SSBun/Seahorse/releases/latest"><img src="https://img.shields.io/github/v/release/SSBun/Seahorse?style=flat-square&amp;color=178b91" alt="GitHub release"></a>
    <img src="https://img.shields.io/badge/macOS-15.2%2B-123b49?style=flat-square&amp;logo=apple" alt="macOS 15.2+">
    <img src="https://img.shields.io/badge/Apple_Silicon-arm64-123b49?style=flat-square" alt="Apple Silicon arm64">
    <a href="https://www.swift.org/"><img src="https://img.shields.io/badge/Swift-6-F05138?style=flat-square&amp;logo=swift&amp;logoColor=white" alt="Swift 6"></a>
    <a href="../../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-178b91?style=flat-square" alt="Licença MIT"></a>
    <a href="https://github.com/SSBun/Seahorse/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/SSBun/Seahorse/build.yml?style=flat-square&amp;label=CI%20%28release%29" alt="Estado do fluxo de compilação de versões"></a>
  </p>
  <p><a href="https://github.com/SSBun/Seahorse/releases/latest"><strong>Baixar</strong></a> · <a href="https://ssbun.github.io/Seahorse">Site</a> · <a href="#quick-start">Início rápido</a></p>
  <p><a href="../../../README.md">English</a> · <a href="../../../README_ZH.md">简体中文</a> · <a href="../zh-TW/README.md">繁體中文</a> · <a href="../ja/README.md">日本語</a> · <a href="../ko/README.md">한국어</a> · <a href="../de/README.md">Deutsch</a> · <a href="../fr/README.md">Français</a> · <a href="../es/README.md">Español</a> · <a href="README.md">Português (Brasil)</a> · <a href="../ru/README.md">Русский</a></p>
</div>

![Uma biblioteca do macOS para links, imagens e textos.](../../assets/library.png)

<sub>A biblioteca do Seahorse com prévias de favoritos, categorias e etiquetas. Esta captura anterior pode diferir da interface e da barra de ferramentas atuais.</sub>

<a id="quick-start"></a>

## Instalar e salvar o primeiro item

Requer macOS 15.2 ou posterior. O arquivo da v1.17.0 é arm64 (Apple Silicon). Um instalador Intel não foi verificado.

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

## Novidades do código-fonte atual

A versão 1.16.0 remove o Firebase e o instalador npm. O menu de contexto da barra de menus agora fica alinhado à esquerda e sem ícones. Baixe o DMG pelo GitHub Releases ou verifique atualizações no app com o Sparkle 2. O DMG não foi notarizado pela Apple.

- **Interface e idiomas**: novo ícone, ajustes nativos compactos e selo GitHub Star. Alterne entre inglês, chinês simplificado, chinês tradicional, japonês e coreano sem reiniciar.
- **Menu de ferramentas**: **Tools**, na barra principal, reúne análise em lote, verificação de links e geração de capas.
- **Verificação manual de sites**: conclua por conta própria as verificações ou o login na visualização web do app. **Use this page** permite usar o conteúdo carregado nos metadados ou na análise AI. Alguns sites ainda podem negar acesso.
- **Exportação com busca**: uma exportação completa também cria um `index.html` adaptado a telas móveis. Busque favoritos no navegador e filtre por categoria ou itens favoritos. Mantenha `Data` e `Images` para restaurar toda a biblioteca.
- **Agent e MCP**: o Agent integrado pode pesquisar e gerenciar a biblioteca. Alterações exigem confirmação. Clientes MCP externos podem criar, alterar e excluir dados; forneça o token MCP apenas a clientes de confiança.
- **Notas Markdown**: leia e edite notas na janela de detalhes de um item.

## Configuração e dados

Nos ajustes, **Basic** contém idioma, aparência, armazenamento, backup e importação/exportação. **Organization** gerencia categorias e etiquetas. **AI** contém Provider, análise e MCP. **Advanced** contém detecção de cópia, retorno ao salvar e notificações. **About** oferece verificação de atualizações e histórico de alterações.

O `index.html` exportado contém URLs e notas dos favoritos. Ele carrega ícones pelo serviço favicon do Google, portanto sua abertura pode enviar os domínios dos sites ao Google. Revise o conteúdo antes de compartilhar.

A biblioteca local usa `Data` e `Images`. Metadados da web, imagens remotas e solicitações AI usam serviços de rede. A AI envia conteúdo relevante ao Provider escolhido; leia sua política de dados antes de ativá-la.

O suporte ao Firebase foi removido do código-fonte atual. A biblioteca continua usando o local de armazenamento escolhido e pode ser exportada e restaurada por completo.

## Versões e limites

A versão mais recente do GitHub conferida em 2026-12-12 é [**v1.17.0**](https://github.com/SSBun/Seahorse/releases/tag/v1.17.0). Consulte o [histórico de alterações](../../../CHANGELOG.md). Este README trata do app macOS; a existência de código iOS não significa que há um download público para iOS.

A [extensão Raycast](../../../raycast-extension/README.md) é instalada separadamente a partir do repositório.

Traduções do README não garantem a localização completa do app ou dos guias. Esta alteração documental não verifica instalação, desempenho ou confiabilidade dos serviços AI. Não há novos resultados de benchmark.

## Guias e desenvolvimento

[Histórico](../../../CHANGELOG.md) · [Arquitetura e código](../../analysis/SUMMARY.md) · [Configurar Raycast](../../../raycast-extension/README.md) · [Relatar problema](https://github.com/SSBun/Seahorse/issues)

Use Xcode 26 ou posterior com Swift 6.2 ou posterior. O projeto usa o modo de linguagem Swift 6 e suporta macOS 15.2 ou posterior. Compile o helper com Node.js 22.22.2 e npm, depois abra `Seahorse.xcodeproj`. Escolha o esquema Seahorse e My Mac, configure sua equipe de assinatura e compile. O empacotamento tem requisitos adicionais; leia `scripts/create-dmg.sh` antes de executar.

```bash
cd MCPHelper
npm ci
npm run build
cd ..
open Seahorse.xcodeproj
```

Estes comandos instalam dependências do helper e compilam TypeScript. Não instalam o app macOS nem criam um DMG. O app não foi recompilado para esta alteração documental.

O selo CI mostra o estado real do fluxo **Build and Release**. Esse fluxo roda por tags de versão ou acionamento manual; não significa que todo commit ou PR tenha sido testado.

## Licença e marca

O Seahorse é distribuído sob a [licença MIT](../../../LICENSE). É permitido usar, modificar e distribuir o projeto, inclusive comercialmente, desde que os avisos de direitos autorais e de permissão sejam mantidos. Dependências e materiais de terceiros mantêm suas próprias licenças e direitos.
