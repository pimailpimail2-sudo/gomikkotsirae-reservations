# 고미꽃시래 예약 보드

날짜별 · 시간순 예약 현황을 보여주는 단독 웹 앱입니다.

- 주소: https://pimailpimail2-sudo.github.io/gomikkotsirae-reservations/
- 예약 데이터: `data/reservations.json`

## 예약 추가·수정 (공유 데이터)

`data/reservations.json` 배열에 예약 객체를 추가하고 `main` 브랜치에 push하면
모든 기기에 반영됩니다.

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

## 화면에서 누른 내용

화면에서 `완료`로 바꾸거나 새로 추가한 예약은 그 기기의 브라우저 저장소에만 남습니다.
같은 내용을 모든 기기에 공유하려면 `data/reservations.json`에 반영해 push하세요.

## 파일

- `index.html` — 화면과 동작 전부 (단일 파일, 외부 라이브러리 없음)
- `data/reservations.json` — 예약 목록
- `manifest.webmanifest`, `icon.svg` — 홈 화면에 추가할 때 쓰는 이름·아이콘
- `.nojekyll` — GitHub Pages 정적 서빙용
