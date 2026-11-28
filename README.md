# 전상철 게임 UI 포트폴리오 — 작업 기록

- 사이트: https://melldongame.github.io
- 저장소: github.com/melldongame/melldongame.github.io (GitHub Pages, main 브랜치 루트에서 바로 배포)
- 마지막 정리: 2026-11-28
- Claude Code 세션 규칙: `CLAUDE.md` (이 폴더를 연 세션이 자동으로 읽음)

---

## 1. 다른 컴퓨터에서 이어서 작업하기

1. **GitHub Desktop** 설치 후 melldongame 계정으로 로그인
2. `File → Clone repository → melldongame.github.io` 로 내려받기 (기본 위치: `문서\GitHub\melldongame.github.io`)
3. **Claude Code**(데스크톱 앱 Code 탭)에서 **이 폴더를 작업 폴더로 열고** 새 세션 시작
   - 폴더에 있는 `CLAUDE.md` 를 세션이 자동으로 읽어서 작업 방식과 규칙을 알고 시작함
   - 처음 한 번은 이렇게 말하면 확실함: "README.md 작업 기록 읽고 포트폴리오 이어서 작업해줘"
   - 같은 PC에서도, 다른 PC에서도, 새 세션이어도 방법은 같음 (폴더 없이 시작한 세션은 이 기록을 모름)
4. 수정이 끝나면 GitHub Desktop에서 **Commit to main → Push origin** (1~2분 뒤 사이트 반영)

> 작업 전 항상 GitHub Desktop에서 **Fetch / Pull** 을 먼저 눌러 최신 상태로 맞추기. 두 컴퓨터에서 동시에 고치면 충돌이 날 수 있음.

---

## 2. 폴더 구조

```
melldongame.github.io/
├─ index.html            ← 배포용 페이지 (build.ps1 이 자동 생성, 직접 고치지 않기)
├─ og-image.jpg          ← 카톡·메일 링크 미리보기 이미지 (자동 생성)
├─ favicon.svg, .nojekyll
├─ images/
│   ├─ <게임id>/icon.png        ← 앱 아이콘 원본 (512px)
│   ├─ <게임id>/icon.jpg        ← 자동 생성 (320px)
│   ├─ <게임id>/a1.jpg, a1-t.jpg ← 스크린샷 (원본 크기 / 썸네일)
│   ├─ <게임id>/spine/*.gif, fx/*.gif ← 스파인·연출 GIF
│   ├─ <게임id>/*.mp4           ← 영상
│   └─ skills/                  ← Skills 아이콘
├─ CLAUDE.md             ← Claude Code 세션용 규칙 요약
├─ _source/
│   ├─ game-ui-portfolio.html  ← ★ 실제로 고치는 원본 (모든 내용·디자인)
│   ├─ build.ps1               ← 원본 → index.html 생성
│   └─ tools/                  ← 이미지·GIF·영상 변환 도구
└─ README.md (이 문서)
```

**수정 순서:** `_source/game-ui-portfolio.html` 수정 → `build.ps1` 실행 → Commit → Push

```
powershell -ExecutionPolicy Bypass -File _source\build.ps1
```

---

## 3. 페이지 구성

1. 머리글: `UI/UX designer 전상철` · 이메일
2. 소개 (왼쪽 세로선 문구) + 연락처 (이름 / 연락처 / 이메일)
3. Professional Experience — 총 경력 6년 3개월 (주황색), 회사별 담당 업무 + 참여 프로젝트 링크
4. Skills — Photoshop, Unity, Spine, Notion, Claude 카드 (아이콘 + 한 줄 설명)
5. Works — 회사별 앱 아이콘 목록 (마우스 올리면 미리보기 카드)
6. 게임 상세 페이지 (`#게임id`) — 대표 이미지/영상 → 정보 줄 → 개요 → 섹션들

### 회사·게임 순서 (최신이 위, 회사 안에서도 최신 게임이 앞)

| 회사 | 기간 | 게임 (id) |
|---|---|---|
| 개인작업물 | — | 포커 랜덤 아레나 (`poker-random-arena`), Pixel Tank (`pixel-tank`) |
| GAKE | 2024 – 2026 | 마린생존기 (`marine-survival`), 마린이 너무 강함 (`marine-too-strong`), 입구 틀어 막기 (`block-the-gate`), 매드 트럭 (`mad-truck`), Pixel Knight (`pixel-knight`), 깜짝 디펜스 (`surprise-defense`), 고양이 요새 (`cat-fortress`) |
| Act Seven | 2023 – 2024 | 갓쳐 (`gotcha`), 드래곤 슬레이어 키우기 (`dragon-slayer`), 이터널 히어로즈 (`eternal-heroes`), 소녀총사 키우기 (`sonyeo-chongsa`) |
| Studio B Side | 2020 – 2022 | COUNTER SIDE (`counter-side`) |

---

## 4. 원본 파일 데이터 구조 (`_source/game-ui-portfolio.html` 의 `<script>` 안)

- `profile` — 소개 문구(`intro`), 연락처(`contacts`), 총 경력(`total`), Skills(`skills`)
- `companies` — 회사 이름, 기간(`period`), 게임 순서(`ids`), 경력 사항 문구(`notes`). 기간이 빈 회사(개인작업물)는 경력 사항에 안 나옴
- `projects` — 게임 하나당 하나

```js
{
  id: "marine-survival", title: "마린생존기",
  genre: "방치형 RPG", role: "...", year: "", tools: "", status: "",   // 빈 값은 화면에서 숨김
  summary: "개요 한 줄",
  icon: "images/<id>/icon.jpg",
  dir: "images/<id>/",
  strip: ["a1", "a3", "promo.mp4", "b4", "c5"],  // 맨 위 대표 띠 (세로 게임). .gif/.mp4 도 가능
  cover: "...jpg", video: "...mp4",               // 가로 게임 대표 이미지/영상 (strip 대신)
  sections: [ { title: "UI / UX", groups: [ ... ] } ]
}
```

섹션 안 그룹 종류:
- 기본(스크린샷 격자): `{ title, cols: 5, ratio: "1080 / 2400", items: [{ f: "a1", name: "타이틀" }] }`
- 스파인: `{ kind: "spine", cols: 4, items: [{ name, anims: [["IDLE", "spine/x.gif"], ["ATK", "spine/y.gif"]] }] }` — 버튼으로 동작 전환
- 연출 GIF: `{ kind: "spine", fx: true, stageRatio: "9 / 16", items: [{ name, anims: [["GIF", "fx/x.gif"]] }] }` — 어두운 카드, 클릭 시 크게
- 영상: `{ kind: "video", src: "promo.mp4", poster: "a1-t.jpg", note }` — 소리 포함 재생

---

## 5. 새 게임 추가하는 법

원본은 바탕화면 `claud\포트폴리오\<번호>_<게임명>` 폴더, 아이콘은 `claud\포트폴리오\App_icon` 에 넣는 방식으로 작업해 왔음. (**원본 폴더는 처음 작업한 PC에만 있음** — 다른 PC에서 새 게임을 넣으려면 원본을 그 PC로 옮겨야 함)

1. 아이콘 → `images/<id>/icon.png`
2. 스크린샷 변환 (세로 1080w + 썸네일 480w, 가로는 `-FullW 1600 -ThumbW 800`)
   ```
   powershell -ExecutionPolicy Bypass -File _source\tools\import-portrait.ps1 -Src "<원본폴더>" -Out "images\<id>"
   ```
   파일 이름 끝이 `_A_1`, `_A-1`, `_1` 형태면 자동으로 `a1`, `s1` 같은 id가 붙음. 다른 이름이면 임시 폴더에 `Name_A_1.png` 식으로 복사 후 변환
3. 한눈에 보기: `tools\sheet.ps1 -Dir <폴더> -Out <jpg> -Cols 9 -CellW 175`
4. `projects` 에 항목 추가, `companies` 의 `ids` 에 순서대로 넣기
5. `build.ps1` 실행 → 로컬 확인 → Commit → Push

### GIF (스파인·연출)
- **프레임은 원본 그대로 유지** (줄이면 끊겨 보임 — 사용자 요청으로 전부 원본 프레임으로 맞춤)
- 크기: 캐릭터 스파인 높이 420px, 몬스터 360~400px, 화면 연출 높이 540px
- 변환: `tools\GifResize.cs` (PowerShell에서 `Add-Type -Path ... -ReferencedAssemblies System.Drawing` 후 `[GifResize]::Run(src, dst, scale, 1)`)
- 이미 작은 GIF는 원본 그대로 사용

### 영상
- 브라우저 재생 가능한 H.264 mp4면 그대로 사용 (예: 마린생존기 promo 12.6MB)
- 너무 크면 `tools\video-encode.html` + `tools\serve-upload.ps1` 로 브라우저에서 1280×720 재인코딩 (포커 랜덤 아레나 72MB → 9.1MB). 소리는 빠짐

### 로컬 미리보기
```
powershell -ExecutionPolicy Bypass -File _source\tools\serve.ps1 -Root .
```
→ 브라우저에서 http://localhost:8765

---

## 6. 사용자 선호·작업 규칙

- 코멘트(개요)는 사용자가 준 문장 그대로 넣음. 예: `UI / UX / UI 연출 / 광고 , 스토어배너`
- 움직이는 연출 GIF·영상은 상세 페이지 **최상단**에 배치
- 화면 이름은 캡처를 보고 붙인 추측이 많음 → 새로 붙인 이름은 확인 요청하기
- 캡처에서 여백이 있는 아이콘은 잘라서 사용
- 맞춤법 오류는 제안 후 승인받고 수정
- Claude 아티팩트 링크는 파일 수 한도(511개)로 **사용 중단** — GitHub만 업데이트

---

## 7. 남은 일 / 확인 필요

- [ ] Unity 공식 앱 아이콘 (지금은 직접 그린 큐브 마크 `images/skills/unity.svg`)
- [ ] 광고·스토어 배너 이미지 — 고양이 요새(10장) 외 대부분 없음
- [ ] 장르 확인: 마린생존기, Pixel Knight, Pixel Tank (모두 "방치형 RPG"로 임시 입력)
- [ ] 화면 이름 확인 (특히 깜짝 디펜스 캐릭터명, 고양이 요새 캐릭터·몬스터명)
- [ ] 경력 사항 직책 (현재 비어 있음)
- [ ] Skills — Notion 설명 짧게 다듬을지
- [ ] 하단 `© 2026 Jeon Sang Cheol`, 브라우저 탭 제목, 링크 미리보기 이미지는 아직 영문 이름

---

## 8. 작업 이력 (요약)

- 11-09 미니멀 포트폴리오 시작, 구글플레이식 앱 아이콘 목록 구조로 변경
- 11-15 GitHub Pages 배포 (melldongame.github.io), 이미지 최적화·링크 미리보기
- 11-15~17 COUNTER SIDE, Act Seven 4종, 갓쳐, 고양이 요새(스파인), 깜짝 디펜스, 매드 트럭, 입구 틀어 막기, 마린이 너무 강함, 포커 랜덤 아레나 상세 추가
- 11-18 HOLZ → 개인작업물, Pixel Knight 추가, GIF 전부 원본 프레임으로 재변환
- 11-18~19 소개·연락처·경력 사항·총 경력·Skills 앞단 추가, 포커 랜덤 아레나 대표 영상, Pixel Tank 추가
- 11-20 마린생존기 추가 (홍보 영상 최상단), GitHub 단독 운영으로 전환
- 11-21 원본·빌드 도구를 저장소 `_source/` 로 옮기고 이 작업 기록 작성
- 11-28 `CLAUDE.md` 추가 — 어느 세션에서 열어도 작업 규칙을 자동으로 읽도록 함
