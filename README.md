# 고미꽃시래 예약 보드

날짜별 · 시간순 예약 현황을 보여주는 단독 웹 앱입니다.

- 주소: https://pimailpimail2-sudo.github.io/gomikkotsirae-reservations/
- 실시간 저장소: Supabase `public.reservations` (프로젝트 `cezybrsdhwcpaisyxtsp`)
- 예약 데이터(폴백): `data/reservations.json`

## 예약 추가·수정 (공유 데이터)

예약은 화면에서 바꾸면 Supabase에 바로 저장되어 모든 기기에 실시간 반영됩니다.
자동화 스크립트에서 추가할 때는 Supabase REST API로 upsert하거나,
`data/reservations.json` 배열에 예약 객체를 추가하고 push하세요.

```json
{
  "id": "phone_20261228_1200_hong",
  "source": "phone",
  "date": "2026-12-28",
  "time": "12:00",
  "name": "홍길동",
  "pax": 4,
  "paxDetail": "어른 3, 아이 1",
  "seat": "홀 확정",
  "phone": "010-0000-0000",
  "memo": "아기의자 1개",
  "status": "confirmed",
  "updatedAt": 1798117440000
}
```

- `source`: `phone` 또는 `naver`
- `status`: `confirmed`(예정) 또는 `done`(방문완료)
- `updatedAt`: 밀리초 타임스탬프. 같은 `id`가 기기와 JSON 양쪽에 있으면 값이 더 큰 쪽이 표시됩니다.
- `id`는 겹치지 않게 지정하세요. 새 예약은 `phone_날짜_시간_이름` 형식을 권장합니다.

## 실시간 공유 (Supabase)

화면에서 예약을 추가·수정하거나 `완료`로 바꾸면 Supabase `public.reservations` 테이블에
바로 저장되고, 다른 직원 휴대폰 화면에도 실시간(Realtime `postgres_changes` 구독 +
30초 자동 재조회)으로 반영됩니다. `data/reservations.json`은 Supabase에 연결하지 못했을 때의
폴백(초기 시드 기준)으로만 쓰입니다.

- 프로젝트 URL · publishable(anon) 키: `supabase-config.js` (공개용 키만! secret/service_role 키 금지)
- 테이블: `public.reservations` (RLS: anon select/insert/update 허용, delete 불가)
- 자동화에서 REST로 upsert할 때: `POST {SUPABASE_URL}/rest/v1/reservations?on_conflict=id`,
  헤더 `apikey`, `Authorization: Bearer <publishable key>`, `Prefer: resolution=merge-duplicates`

## 배포 구조 (중요)

GitHub Pages는 `gh-pages` 브랜치 루트(`/`)에서 서비스됩니다.
(`main`과 내용은 항상 같지만, Pages 설정이 `gh-pages`를 가리키고 있습니다.)

그래서 **예약을 수정한 뒤에는 `main`과 `gh-pages` 두 브랜치를 모두 푸시해야** 화면에 반영됩니다.
`./push.sh`를 실행하면 두 브랜치를 한 번에 푸시합니다.

반영까지 보통 30초~2분 걸립니다.

## 직원 대화 (실시간)

넓은 화면(680px 이상)에서는 예약 보드 오른쪽에 고정된 대화창이, 좁은 화면에서는 왼쪽 아래 `대화` 버튼(읽지 않은 새 메시지 배지)으로 여는 시트가 표시됩니다.

- 테이블: `public.chat_messages` (`id` bigserial PK, `sender` text, `body` text, `created_at` timestamptz)
- RLS: anon select/insert 허용 (본문 1~500자, 이름 1~30자), update/delete 불가
- 실시간: `postgres_changes`(INSERT) 구독 + 탭 복귀/30초 재조회 폴백, 최근 100개 로드
- 닉네임은 브라우저 `localStorage('chatSender')`에 저장 (첫 전송 시 입력)
- 내용을 비우려면 SQL Editor에서 `delete from public.chat_messages;`

## 파일

- `index.html` — 화면과 동작 전부 (Supabase JS는 CDN에서 로드)
- `supabase-config.js` — Supabase 프로젝트 URL과 publishable(anon) 키
- `data/reservations.json` — 예약 목록 (오프라인 폴백용)
- `manifest.webmanifest`, `icon.svg` — 홈 화면에 추가할 때 쓰는 이름·아이콘
- `.nojekyll` — GitHub Pages 정적 서빙용
- `push.sh` — main과 gh-pages를 함께 푸시하는 스크립트
