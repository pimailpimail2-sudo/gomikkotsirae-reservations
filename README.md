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

## 사장님 전용 항목 (사장님 폰 전용)

- 예약 수정 창의 `날짜`, `고정 메모 (네이버 요청사항)`, 상단 `확인 · 연락 필요한 예약`은 **사장님 폰에서만** 수정할 수 있습니다. 직원 폰에서는 `🔒 날짜`, `🔒 고정 메모 (네이버 요청사항)`으로 잠깁니다.
- 사장님 폰에서 사장님 전용 비밀 링크(`.../#owner=<토큰>`)를 한 번 열면 그 기기에만 인증이 저장되고(URL 해시는 즉시 지워짐), 이후에는 일반 주소로 열어도 비밀번호 없이 바로 수정할 수 있습니다.
- 다른 기기(직원 폰)에서는 계속 잠겨 있으며, 누르면 `사장님 폰에서만 수정할 수 있어요` 안내만 표시됩니다.
- 예약 **삭제**도 사장님 폰에서만 됩니다. 수정 창 맨 아래 빨간 `🗑️ 이 예약 삭제` → `정말 이 예약을 삭제할까요?` 인라인 확인에서 `영구 삭제`를 누르면 지워지고, 다른 직원 폰에서도 실시간으로 사라집니다. 삭제한 예약은 `public.reservation_deletions`에 기록되어 JSON·로컬 사본에서 되살아나지 않습니다. 직원 폰에는 삭제 버튼이 아예 보이지 않고, anon의 테이블 직접 DELETE도 RLS로 차단됩니다.
- 그 기기의 인증을 지우려면 같은 주소 뒤에 `#owner-reset`을 붙여 한 번 열면 됩니다.
- 예전의 `홀/룸 · 확정 여부`(`seat`)와 `고정 메모 (네이버 요청사항)`(`memo`) 두 칸은 **사장님 전용 `고정 메모 (네이버 요청사항)` 한 칸**으로 합쳤습니다(2026-12-30). 예: `룸확정 단독 돌상설치 · 요청: 아기돌잔치 ... (네이버 #1452331844)`. 홀/룸 확정과 네이버 요청사항을 이 한 칸에 함께 적고, 사장님은 라벨 옆 **`지우기`** 버튼으로 전체를 한 번에 비우고 `지우기 → 저장`을 누르면 카드에서 사라집니다. 직접 고치거나 줄여 쓸 수도 있고, 비어 있으면 카드에 빈 줄이 생기지 않습니다. 직원 폰에는 읽기 전용(`🔒 사장님 전용`)으로만 보이고 고치거나 지울 수 없습니다(Supabase `protect_owner_memo()` 트리거와 `owner_update_reservation` RPC가 `memo`·`seat`를 보호하며, 저장 시 통일된 글은 `memo`에, `seat`는 빈 값으로 저장). 새 네이버 메일 자동 반영분이 `seat`에 값을 넣어 두어도 화면·판정·수정 창에서는 `seat`+`memo`를 중복 없이 합쳐(`mergeOwnerText`) 보여 주고, 사장님이 저장하면 `memo`로 합쳐집니다. 네이버 자동 표기 `홀/룸 (네이버)`는 내용이 없으므로 합칠 때 떨어지고, `네이버 #번호`는 회색으로 낮춰 표시합니다.
- 상단 `확인 · 연락 필요한 예약` 카드는 통합된 **`고정 메모 (네이버 요청사항)`**(`memo`, 아직 안 합쳐진 새 네이버 반영분은 `seat`까지 합쳐서)을 기준으로 판정합니다. ① `미확정`·`확인 필요`·`확인 요망`·`전화해야`·`통화 필요`·`연락 필요`·`비면 변경`·`자리 비면` 같은 확인 대기 문구가 있거나, ② `룸` 요청(`홀/룸 (네이버)` 기본 표기 제외)이 있는데 `확정`이 없으면 카드에 올라옵니다. `룸 확정`처럼 확정 문구로 고치거나 `확인완료`·`통화완료`·`연락완료`·`전화완료`를 넣으면 카드에서 내려갑니다. `직원 메모`(`staffMemo`)는 보지 않습니다.
- 수정 창의 `날짜`(사장님만) · `시간` · `예약자명` · `총 인원` · `고정 메모 (네이버 요청사항)`(사장님만) · `직원 메모` 옆 `🎤` 버튼으로 한국어 음성 입력을 넣을 수 있습니다. (지원하지 않는 브라우저에서는 안내 토스트만 표시)
- 사장님 전용 **`🔔 확인 · 연락 필요로 올리기`** — 일반 예약을 수정 창에서 한 번 누르면 `고정 메모 (네이버 요청사항)` 끝에 `확인 필요`를 붙여 예정 상태로 저장하고 맨 위 `확인 · 연락 필요한 예약`으로 다시 올립니다(확인 완료 후 다시 연락이 안 될 때). 올라온 예약은 `✅ 확인 완료 (일반 목록으로 이동)`로 다시 내립니다. 두 버튼 모두 `owner_update_reservation` RPC(memo)로만 저장되며 직원 폰에는 보이지 않습니다.

## 좌석 배치도 (17자리) · 90분 잠금

진행 중(`confirmed`)인 예약 카드마다 예약 내용 아래에 17자리 좌석 배치도가 펼쳐집니다. 사장님·직원 모두 탭해서 자리를 고를 수 있고(여러 자리 선택 가능), 완료·취소 카드는 `배정 자리:` 요약 칩만 접혀 있다가 `좌석 보기`로 펼칩니다.

- 배치(왼쪽 → 오른쪽, 위 → 아래): 왼쪽 방 블록 열1 `룸4·룸5·룸6` / 열2 `룸1·룸2`, 가운데 `8·7` / `9-1·9-2·9-3` / `9-1 아래 10`, 오른쪽 `6·5` / `4·3·2` / `2 아래 1`.
- **90분 잠금**: 같은 날짜에 다른 취소되지 않은 예약이 같은 자리를 맡고 있고 시간 차이가 90분 미만(`Math.abs(otherMin - curMin) < 90`)이면 잠금(회색 점선 + 🔒)으로 표시되고 선택할 수 없습니다. 정확히 90분 뒤(예: 12:00 ↔ 13:30)는 다시 선택 가능합니다. 잠긴 자리를 누르면 `12:00 김민수님 사용 중 (90분 잠금)` 토스트가 뜹니다.
- **DB 변경 없음**: 자리 배정은 `staffMemo` 맨 앞의 `[자리:룸1,룸2] ` 접두사로 저장합니다. 카드·수정 팝업에서는 접두사를 빼고 보여 주며, 수정 팝업에서 직원 메모를 고쳐 저장해도 접두사는 그대로 보존됩니다. 기존 `staffMemo` 글자는 자리 선택/해제 시에도 그대로 남습니다.
- 자동화에서 `staffMemo`를 덮어쓸 일이 있으면 `[자리:...]` 접두사를 지우지 마세요(현재 자동 반영 스크립트는 `staffMemo`를 건드리지 않습니다).
- 왼쪽/오른쪽 스와이프 날짜 이동은 좌석 배치도·요약 칩 안에서 시작한 터치를 무시합니다.

## 휴대폰 뒤로가기(이전) 버튼으로 팝업 닫기 (저장 없음)

- 예약 수정·예약 추가 시트, 달력, 방문완료/예정 되돌리기 확인 창, 삭제 2차 확인 칸, 모바일 대화 시트, 대화 사진 라이트박스는 열릴 때마다 브라우저 히스토리에 한 칸씩 쌓입니다(`history.pushState`, 표시용 state `__gmModal`, 주소와 `#owner=` 해시는 그대로 둠).
- 그 상태에서 휴대폰 이전(뒤로가기) 버튼을 누르면 **저장하지 않고** 맨 위에 열린 팝업 하나만 닫히며 원래 보던 날짜·목록·스크롤로 돌아옵니다. 입력칸에 뭘 적어 두었어도 Supabase 저장(POST/PATCH/DELETE/RPC)이나 화면 목록 변경은 일어나지 않습니다.
- 확인 창처럼 다른 팝업 위에 겹쳐 열린 팝업은 뒤로가기 한 번에 맨 위 것만 먼저 닫히고, 한 번 더 누르면 아래 팝업이 닫힙니다.
- `닫기`·`저장`·배경 클릭 등으로 정상 종료하면 쌓아 둔 히스토리 칸을 `history.go(-n)`으로 함께 정리해, 나중에 뒤로가기를 눌렀을 때 아무 일도 안 일어나는 유령 칸이 남지 않습니다.
- 열린 팝업이 없을 때의 뒤로가기는 원래처럼 이전 페이지로 나갑니다.

## 배포 구조 (중요)

GitHub Pages는 `gh-pages` 브랜치 루트(`/`)에서 서비스됩니다.
(`main`과 내용은 항상 같지만, Pages 설정이 `gh-pages`를 가리키고 있습니다.)

그래서 **예약을 수정한 뒤에는 `main`과 `gh-pages` 두 브랜치를 모두 푸시해야** 화면에 반영됩니다.
`./push.sh`를 실행하면 두 브랜치를 한 번에 푸시합니다.

반영까지 보통 30초~2분 걸립니다.

## 고미꽃시래 대화 (실시간)

넓은 화면(680px 이상)에서는 예약 보드 오른쪽에 고정된 대화창이(보드 3/4 : 대화 1/4 비율), 좁은 화면에서는 왼쪽 아래 `대화` 버튼(읽지 않은 새 메시지 배지)으로 여는 시트가 표시됩니다.

- 테이블: `public.chat_messages` (`id` bigserial PK, `sender` text, `body` text, `image_url` text, `created_at` timestamptz)
- RLS: anon select/insert 허용 (이름 1~30자, 본문 1~500자 또는 사진+본문 0~500자), update/delete 불가
- 실시간: `postgres_changes`(INSERT) 구독 + 탭 복귀/30초 재조회 폴백, 최근 100개 로드
- 닉네임은 브라우저 `localStorage('chatSender')`에 저장 (첫 전송 시 입력)
- 사진: 입력창 왼쪽 `📷` 버튼 → 긴 변 1280px·JPEG 품질 0.78로 자동 축소 → Storage 공개 버킷 `chat-images`에 업로드 후 `image_url`과 함께 메시지 저장. 썸네일을 누르면 전체화면 확대(라이트박스).
- 알림음: 헤더의 `🔔`/`🔕` 버튼(`localStorage('chatSound')`, 기본 켜짐). 다른 사람이 보낸 새 메시지가 도착하면 `assets/siraeda.mp3`를 재생하고, 본인이 보낸 메시지에는 울리지 않습니다.
- 내용을 비우려면 SQL Editor에서 `delete from public.chat_messages;`

### 읽음 수

- 테이블: `public.chat_reads` (`client_id` text PK, `sender` text, `last_read_id` bigint, `updated_at` timestamptz)
- 기기마다 `localStorage('chatClientId')` UUID를 하나 만들고, 대화창이 실제로 보일 때(넓은 화면 또는 시트 열림 + 탭 활성) 가장 최근 메시지 id까지 읽음으로 upsert합니다.
- RLS: anon select/insert/update 허용(본인 행 upsert), delete 불가. Realtime `postgres_changes(*)` 구독 + 30초/탭 복귀 재조회.
- `last_read_id`가 그 메시지 id 이상인 기기 수를 세어 각 메시지 시간 옆에 `읽음 N`(앰버색)으로 표시합니다.

## 사진 저장소 (Supabase Storage)

- 버킷: `chat-images` (public, 파일당 최대 5MB, `image/*`만 허용)
- RLS(`storage.objects`): anon select / insert만 허용(bucket_id = 'chat-images'), update/delete 정책 없음 → 삭제 불가
- 공개 URL 형식: `https://cezybrsdhwcpaisyxtsp.supabase.co/storage/v1/object/public/chat-images/{파일명}`

## 파일

- `index.html` — 화면과 동작 전부 (Supabase JS는 CDN에서 로드)
- `supabase-config.js` — Supabase 프로젝트 URL과 publishable(anon) 키
- `data/reservations.json` — 예약 목록 (오프라인 폴백용)
- `manifest.webmanifest`, `icon.svg` — 홈 화면에 추가할 때 쓰는 이름·아이콘
- `.nojekyll` — GitHub Pages 정적 서빙용
- `push.sh` — main과 gh-pages를 함께 푸시하는 스크립트
