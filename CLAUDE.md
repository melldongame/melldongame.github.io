# CLAUDE.md — 전상철 게임 UI 포트폴리오

이 폴더는 GitHub Pages 사이트 https://melldongame.github.io 의 저장소이자 작업 폴더다.
작업을 시작하기 전에 **README.md** (작업 기록: 구조, 데이터 형식, 변환 규칙, 남은 일, 이력)를 먼저 읽는다.

## 작업 흐름
1. 내용·디자인 수정은 `_source/game-ui-portfolio.html` 에서만 한다. 루트의 `index.html` 은 빌드 결과물이라 직접 고치지 않는다.
2. 수정 후 빌드: `powershell -ExecutionPolicy Bypass -File _source\build.ps1`
   (index.html, og-image.jpg, favicon.svg, images/*/icon.jpg 를 다시 만든다)
3. 로컬 확인: `powershell -ExecutionPolicy Bypass -File _source\tools\serve.ps1 -Root .` → http://localhost:8765 (확인 후 서버 종료)
4. 배포는 사용자가 GitHub Desktop에서 **Commit to main → Push origin** 으로 한다. 끝날 때마다 이 순서를 안내하고, Summary 예시 문구를 준다.
5. 작업을 마치면 README.md 의 "남은 일" 과 "작업 이력" 을 갱신한다.

## 규칙
- 사용자와는 한국어로 대화한다. 사용자는 디자이너라 기술 용어는 쉽게 풀어 쓴다.
- 사용자가 준 코멘트(개요 문구)는 그대로 넣는다. 맞춤법 문제는 먼저 제안하고 승인받은 뒤 고친다.
- 회사는 최신이 위, 회사 안에서도 최신 게임이 앞. 움직이는 연출(GIF·영상)은 상세 페이지 최상단.
- GIF는 원본 프레임 수를 유지한다(줄이면 끊겨 보인다는 피드백). 용량은 해상도로 조절한다.
- 화면 이름·장르를 추측으로 붙였으면 확인을 요청한다.
- Claude 아티팩트 링크(claude.ai/artifact/XA5cXwCNTL2h9FeG4ManwY)는 파일 수 한도로 사용 중단. 다시 게시하지 않는다.
- 원본 자료는 처음 작업한 PC의 바탕화면 `claud\포트폴리오\<번호>_<게임명>`, 아이콘은 `claud\포트폴리오\App_icon` 에 있다. 다른 PC에서는 사용자에게 위치를 물어본다.
- 이미지·GIF·영상 변환 도구는 `_source/tools/` (사용법은 README 5장). ffmpeg·Python은 없을 수 있어 .NET(System.Drawing)과 브라우저로 처리한다.
- git 이 PATH에 없으면 GitHub Desktop 내장 git(`%LOCALAPPDATA%\GitHubDesktop\app-*\resources\app\git\cmd\git.exe`)으로 상태만 확인한다. 커밋·푸시는 사용자가 한다.
