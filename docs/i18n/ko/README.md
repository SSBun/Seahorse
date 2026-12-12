<div align="center">
  <img src="../../assets/logo.png" width="112" height="112" alt="Seahorse">
  <h1>Seahorse</h1>
  <p><strong>링크, 이미지, 텍스트를 모으는 macOS 자료함.</strong></p>
  <p>작업 중 참고 자료를 저장하고 카테고리, 태그, 검색으로 다시 찾으세요.</p>
  <p>
    <a href="https://github.com/SSBun/Seahorse/releases/latest"><img src="https://img.shields.io/github/v/release/SSBun/Seahorse?style=flat-square&amp;color=178b91" alt="GitHub release"></a>
    <img src="https://img.shields.io/badge/macOS-15.2%2B-123b49?style=flat-square&amp;logo=apple" alt="macOS 15.2+">
    <img src="https://img.shields.io/badge/Apple_Silicon-arm64-123b49?style=flat-square" alt="Apple Silicon arm64">
    <a href="https://www.swift.org/"><img src="https://img.shields.io/badge/Swift-6-F05138?style=flat-square&amp;logo=swift&amp;logoColor=white" alt="Swift 6"></a>
    <a href="../../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-178b91?style=flat-square" alt="MIT 라이선스"></a>
    <a href="https://github.com/SSBun/Seahorse/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/SSBun/Seahorse/build.yml?style=flat-square&amp;label=CI%20%28release%29" alt="릴리스 빌드 상태"></a>
  </p>
  <p><a href="https://github.com/SSBun/Seahorse/releases/latest"><strong>다운로드</strong></a> · <a href="https://ssbun.github.io/Seahorse">웹사이트</a> · <a href="#quick-start">시작하기</a></p>
  <p><a href="../../../README.md">English</a> · <a href="../../../README_ZH.md">简体中文</a> · <a href="../zh-TW/README.md">繁體中文</a> · <a href="../ja/README.md">日本語</a> · <a href="README.md">한국어</a> · <a href="../de/README.md">Deutsch</a> · <a href="../fr/README.md">Français</a> · <a href="../es/README.md">Español</a> · <a href="../pt-BR/README.md">Português (Brasil)</a> · <a href="../ru/README.md">Русский</a></p>
</div>

![링크, 이미지, 텍스트를 모으는 macOS 자료함.](../../assets/library.png)

<sub>북마크 미리보기, 카테고리, 태그를 한곳에서 보여 주는 Seahorse 자료함. 이전 화면이므로 도구 막대 등은 현재 소스와 다를 수 있습니다.</sub>

<a id="quick-start"></a>

## 설치하고 첫 자료 저장하기

macOS 15.2 이상이 필요합니다. v1.17.0 배포 파일은 arm64(Apple Silicon)용입니다. Intel 설치 파일은 검증하지 않았습니다.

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

## 현재 소스의 최근 변경

1.16.0에서 Firebase와 npm 설치 프로그램을 제거했습니다. 메뉴 막대의 우클릭 메뉴는 아이콘 없이 왼쪽에 정렬됩니다. GitHub Releases에서 DMG를 다운로드하거나 앱에서 Sparkle 2로 업데이트를 확인할 수 있습니다. DMG는 Apple 공증을 받지 않았습니다.

- **화면과 언어**: 새 앱 아이콘, 간결한 네이티브 설정 컨트롤, GitHub Star 배지를 제공합니다. 영어, 중국어 간체, 중국어 번체, 일본어, 한국어를 재시작 없이 전환할 수 있습니다.
- **도구 메뉴**: 기본 도구 막대의 ‘도구’에서 일괄 분석, 북마크 링크 확인, 표지 생성을 열 수 있습니다.
- **웹페이지 수동 인증**: 인증이나 로그인이 필요한 페이지는 앱 내 웹 보기에서 직접 처리하세요. ‘이 페이지 사용’을 누르면 불러온 내용을 메타데이터 추출이나 AI 분석에 사용할 수 있습니다. 일부 사이트는 여전히 접근을 거부할 수 있습니다.
- **검색 가능한 내보내기**: 전체 자료함을 내보내면 모바일 화면에 맞는 `index.html`도 생성됩니다. 브라우저에서 북마크를 검색하고 카테고리나 즐겨찾기로 필터링할 수 있습니다. 전체 복원에는 `Data`와 `Images`도 보관해야 합니다.
- **Agent와 MCP**: 내장 Agent로 라이브러리를 검색하고 관리할 수 있습니다. 변경 사항을 적용하기 전에 확인을 요청합니다. 외부 MCP 클라이언트는 자료 생성, 수정, 삭제가 가능하므로 신뢰하는 클라이언트에만 MCP 토큰을 제공하세요.
- **Markdown 메모**: 항목 상세 창에서 메모를 읽고 편집할 수 있습니다.

## 설정과 데이터

설정의 ‘기본’에는 언어, 모양, 저장 위치, 백업, 가져오기 및 내보내기가 있습니다. ‘관리’는 카테고리와 태그, ‘AI’는 Provider, 분석, MCP를 다룹니다. ‘고급’에는 복사 감지, 저장 피드백, 알림이 있으며 ‘정보’에서 업데이트 확인과 변경 기록을 열 수 있습니다.

내보낸 `index.html`에는 북마크 URL과 메모가 포함됩니다. 사이트 아이콘은 Google favicon 서비스에서 불러오므로 파일을 열 때 사이트 도메인이 Google에 전송될 수 있습니다. 공유 전에 내용을 확인하세요.

로컬 자료함은 `Data`와 `Images` 디렉터리를 사용합니다. 웹 메타데이터, 원격 이미지, AI 요청은 네트워크 서비스를 사용합니다. AI는 관련 내용을 선택한 Provider로 전송하므로 활성화 전에 데이터 정책을 확인하세요.

현재 소스 코드에서 Firebase 지원이 제거되었습니다. 자료함은 설정한 저장 위치를 계속 사용하며 전체 내보내기와 복원을 지원합니다.

## 버전과 제한

2026-12-12 확인한 GitHub 최신 릴리스는 [**v1.17.0**](https://github.com/SSBun/Seahorse/releases/tag/v1.17.0)입니다. 공개된 변경은 [변경 기록](../../../CHANGELOG.md)을 참고하세요. 이 README는 macOS 앱을 다룹니다. iOS 소스가 있다고 공개 iOS 다운로드가 있는 것은 아닙니다.

[Raycast 확장](../../../raycast-extension/README.md)은 저장소에서 별도로 설치합니다.

README 번역이 앱이나 가이드의 완전한 현지화를 보장하지는 않습니다. 이번 문서 변경으로 설치, 성능, AI 서비스의 신뢰성을 검증한 것은 아니며 새 벤치마크도 없습니다.

## 가이드와 개발

[변경 기록](../../../CHANGELOG.md) · [구조 및 코드 안내](../../analysis/SUMMARY.md) · [Raycast 설정](../../../raycast-extension/README.md) · [문제 보고](https://github.com/SSBun/Seahorse/issues)

Swift 6.2 이상이 포함된 Xcode 26 이상을 사용하세요. 프로젝트는 Swift 6 언어 모드를 사용하며 macOS 15.2 이상을 지원합니다. Node.js 22.22.2와 npm으로 helper를 빌드하고 `Seahorse.xcodeproj`를 여세요. Seahorse scheme과 My Mac을 선택하고 서명 팀을 설정한 뒤 빌드하세요. 패키징에는 추가 조건이 있으므로 먼저 `scripts/create-dmg.sh`를 확인하세요.

```bash
cd MCPHelper
npm ci
npm run build
cd ..
open Seahorse.xcodeproj
```

아래 명령은 helper 의존성을 설치하고 TypeScript를 컴파일합니다. macOS 앱 설치나 DMG 생성은 하지 않습니다. 이번 문서 변경에서는 앱을 다시 빌드하지 않았습니다.

CI 배지는 **Build and Release** 워크플로의 실제 상태를 표시합니다. 이 워크플로는 버전 태그 또는 수동 실행으로 시작되며, 모든 커밋이나 PR에서 테스트를 실행했다는 의미는 아닙니다.

## 라이선스와 브랜드

Seahorse는 [MIT 라이선스](../../../LICENSE)로 제공됩니다. 저작권 고지와 허가 고지를 유지하면 상업적 목적을 포함하여 사용, 수정, 배포할 수 있습니다. 타사 의존성과 자료에는 각각의 라이선스와 권리가 적용됩니다.
