<div align="center">
  <img src="../../assets/logo.png" width="112" height="112" alt="Seahorse">
  <h1>Seahorse</h1>
  <p><strong>링크, 이미지, 텍스트를 모으는 macOS 자료함.</strong></p>
  <p>작업 중 참고 자료를 저장하고 카테고리, 태그, 검색으로 다시 찾으세요.</p>
  <p>
    <a href="https://github.com/SSBun/Seahorse/releases/latest"><img src="https://img.shields.io/github/v/release/SSBun/Seahorse?style=flat-square&amp;color=178b91" alt="GitHub release"></a>
    <img src="https://img.shields.io/badge/macOS-15.2%2B-123b49?style=flat-square&amp;logo=apple" alt="macOS 15.2+">
    <img src="https://img.shields.io/badge/Apple_Silicon-arm64-123b49?style=flat-square" alt="Apple Silicon arm64">
    <a href="https://www.swift.org/"><img src="https://img.shields.io/badge/Swift-5-F05138?style=flat-square&amp;logo=swift&amp;logoColor=white" alt="Swift 5"></a>
    <a href="../../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-178b91?style=flat-square" alt="MIT 라이선스"></a>
    <a href="https://github.com/SSBun/Seahorse/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/SSBun/Seahorse/build.yml?style=flat-square&amp;label=CI%20%28release%29" alt="릴리스 빌드 상태"></a>
    <a href="#support"><img src="https://img.shields.io/badge/Sponsor-not%20open%20yet-ea4aaa?style=flat-square&amp;logo=githubsponsors&amp;logoColor=white" alt="GitHub Sponsors 미개설"></a>
  </p>
  <p><a href="https://github.com/SSBun/Seahorse/releases/latest"><strong>다운로드</strong></a> · <a href="https://ssbun.github.io/Seahorse">웹사이트</a> · <a href="#quick-start">시작하기</a></p>
  <p><a href="../../../README.md">English</a> · <a href="../../../README_ZH.md">简体中文</a> · <a href="../zh-TW/README.md">繁體中文</a> · <a href="../ja/README.md">日本語</a> · <a href="README.md">한국어</a> · <a href="../de/README.md">Deutsch</a> · <a href="../fr/README.md">Français</a> · <a href="../es/README.md">Español</a> · <a href="../pt-BR/README.md">Português (Brasil)</a> · <a href="../ru/README.md">Русский</a></p>
</div>

![링크, 이미지, 텍스트를 모으는 macOS 자료함.](../../assets/library.png)

<sub>북마크 미리보기, 카테고리, 태그를 한곳에서 보여 주는 Seahorse 자료함.</sub>

<a id="quick-start"></a>

## 설치하고 첫 자료 저장하기

macOS 15.2 이상이 필요합니다. v1.15.1 배포 파일은 arm64(Apple Silicon)용입니다. Intel 설치 파일은 검증하지 않았습니다.

1. [Releases](https://github.com/SSBun/Seahorse/releases/latest)에서 DMG를 받아 열고 `Seahorse.app`을 Applications로 드래그하세요.
2. Seahorse를 실행한 다음 창에서 ⌘V로 URL을 붙여 넣거나 + 버튼으로 항목을 추가하세요. 자료함에 새 항목이 표시되는지 확인하세요.
3. 다른 앱에서 저장하려면 먼저 macOS 시스템 설정에서 손쉬운 사용 권한을 허용하세요. 그런 다음 Seahorse 설정 → 고급으로 돌아가 복사 감지가 켜져 있는지 확인하세요. 설정된 시간 안에 같은 내용을 두 번 복사하세요. Seahorse가 실행 중이어야 합니다.

macOS가 실행을 차단하면 다운로드 출처와 릴리스 정보를 확인한 후 시스템 설정 → 개인정보 보호 및 보안에서 허용하세요. 격리 속성 제거를 일반 설치 단계로 사용하지 마세요.

## 주요 기능

- **수집**：웹 링크, 로컬 또는 원격 이미지, 텍스트를 저장합니다. 링크 메타데이터에서 제목, favicon, 미리보기를 가져올 수 있습니다.
- **정리**：카테고리, 태그, 즐겨찾기, Smart Collections, 휴지통을 사용합니다. 카드나 간결한 목록으로 보고 저장한 자료를 검색합니다.
- **읽기와 관리**：Markdown을 미리 보고 북마크 상태를 확인합니다. 접근 제한이나 네트워크 오류로 확인되지 않은 링크를 끊어진 링크로 단정하지 않습니다.
- **필요할 때 AI 사용**：Agent, 개별 및 일괄 북마크 분석, 표지 생성을 제공합니다. 설정 → AI에서 Codex를 연결하거나 OpenAI 호환 또는 Claude 호환 Provider를 설정하세요. 자동 분석은 선택 사항입니다. 모델 접근 권한, 네트워크 서비스, 비용은 계정에 따라 달라집니다.
- **사본 보관**：저장 위치 선택, 브라우저 북마크 HTML 가져오기, JSON과 로컬 이미지를 포함한 전체 자료함 내보내기가 가능합니다. 복원을 위해 내보낸 폴더 전체를 보관하세요.

## 설정과 데이터

설정 → 기본에는 언어, 모양, 저장 위치, 백업, 가져오기 및 내보내기가 있습니다. 설정 → 고급에는 복사 감지와 업데이트가 있고, 설정 → AI에는 Provider, 분석, MCP가 있습니다.

로컬 자료함은 `Data`와 `Images` 디렉터리를 사용합니다. 웹 메타데이터, 원격 이미지, AI 요청은 네트워크 서비스를 사용합니다. AI는 관련 내용을 선택한 Provider로 전송하므로 활성화 전에 데이터 정책을 확인하세요.

## 버전과 제한

2026-12-01 확인한 GitHub 최신 릴리스는 **v1.15.1**입니다. 공개된 변경은 [변경 기록](../../../CHANGELOG.md)을 참고하세요. 이 README는 macOS 앱을 다룹니다. iOS 소스가 있다고 공개 iOS 다운로드가 있는 것은 아닙니다.

[Raycast 확장](../../../raycast-extension/README.md)은 현재 작업 공간에서 별도 로컬 설정이 필요합니다. v1.15.1 DMG에 포함된다고 보장하지 않습니다. 작업 공간의 변경을 이미 배포된 기능으로 간주하면 안 됩니다.

README 번역이 앱이나 가이드의 완전한 현지화를 보장하지는 않습니다. 이번 문서 변경으로 설치, 성능, AI 서비스의 신뢰성을 검증한 것은 아니며 새 벤치마크도 없습니다.

## 가이드와 개발

[변경 기록](../../../CHANGELOG.md) · [구조 및 코드 안내](../../analysis/SUMMARY.md) · [Raycast 설정](../../../raycast-extension/README.md) · [문제 보고](https://github.com/SSBun/Seahorse/issues)

macOS 15.2 이상 SDK가 포함된 호환 Xcode를 사용하세요. Node.js 22.22.2와 npm으로 helper를 빌드하고 `Seahorse.xcodeproj`를 여세요. Seahorse scheme과 My Mac을 선택하고 서명 팀을 설정한 뒤 빌드하세요. 패키징에는 추가 조건이 있으므로 먼저 `scripts/create-dmg.sh`를 확인하세요.

```bash
cd MCPHelper
npm ci
npm run build
cd ..
open Seahorse.xcodeproj
```

아래 명령은 helper 의존성을 설치하고 TypeScript를 컴파일합니다. macOS 앱 설치나 DMG 생성은 하지 않습니다. 이번 문서 변경에서는 앱을 다시 빌드하지 않았습니다.

<a id="support"></a>

## Seahorse 지원하기

프로젝트는 [SSBun](https://github.com/SSBun)의 **GitHub Sponsors**를 후원 대상으로 설정했습니다. 아직 계정의 Sponsors 페이지가 개설되지 않아 현재는 후원할 수 없습니다. 소유자가 설정을 마치면 후원 주소는 `https://github.com/sponsors/SSBun`이 됩니다. 그전에도 문제 보고, 개선 기여, 프로젝트 공유로 지원할 수 있습니다.

CI 배지는 **Build and Release** 워크플로의 실제 상태를 표시합니다. 이 워크플로는 버전 태그 또는 수동 실행으로 시작되며, 모든 커밋이나 PR에서 테스트를 실행했다는 의미는 아닙니다.

## 라이선스와 브랜드

Seahorse는 [MIT 라이선스](../../../LICENSE)로 제공됩니다. 저작권 고지와 허가 고지를 유지하면 상업적 목적을 포함하여 사용, 수정, 배포할 수 있습니다. 타사 의존성과 자료에는 각각의 라이선스와 권리가 적용됩니다.
