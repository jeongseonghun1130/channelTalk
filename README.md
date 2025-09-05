Kakao Channel Admin (Classic ASP)
================================

카카오채널 회원 관리, 초대 링크 생성, 메시지 발송, 템플릿/로그 관리 기능을 Classic ASP + MSSQL(스토어드프로시저)로 구현한 예시입니다.

기능 요약
--------
- 초대 링크/문자: 토큰 기반 랜딩 URL 생성, SMS 텍스트 제공 (`channelManage/invite_link.asp:1`)
- 가입 처리 랜딩: 토큰 검증 + 채널 추가 안내 + 연동 스텁 (`channelManage/join.asp:1`, `channelManage/join_sync.asp:1`)
- 카카오톡 발송: 가입자 선택 후 템플릿/직접입력 발송 + 로그 (`channelManage/send_message.asp:1`, `channelManage/send_message_proc.asp:1`)
- 고객관리: 회원 검색/수정 (`channelManage/members.asp:1`, `channelManage/member_edit.asp:1`)
- 템플릿: 등록/목록 (`channelManage/message_templates.asp:1`)
- 로그: 최근 발송 내역 조회 (`channelManage/logs.asp:1`)

UI는 공통 레이아웃/다크 테마로 전면 교체되어 있습니다.

디렉터리 구조
------------
- `include/`
  - `config.asp`: DB 커넥션, 카카오 키/엔드포인트, URL 헬퍼
  - `db.asp`: ADO 커넥션/파라미터화 SP 래퍼
  - `kakao_api.asp`: HTTP JSON 호출 + 채널 메시지/관계 확인 스텁
  - `style.css`: 궁급톡 톤의 다크 UI 스타일
  - `layout_header.asp`, `layout_footer.asp`: 공통 레이아웃
- `channelManage/`
  - `index.asp`: 대시보드
  - `invite_link.asp`, `join.asp`, `join_sync.asp`
  - `members.asp`, `member_edit.asp`
  - `send_message.asp`, `send_message_proc.asp`
  - `message_templates.asp`, `logs.asp`
- `db3/`
  - `01_tables.sql`, `02_procedures.sql`

사전 요구사항
-----------
- IIS + Classic ASP 활성화
- SQL Server(MSSQL) 인스턴스
- 카카오 개발자 콘솔 앱, 카카오톡 채널 연결

설치/설정
-------
1) 데이터베이스 스키마/프로시저 배포
- 순서대로 실행: `db3/01_tables.sql` → `db3/02_procedures.sql`

2) 설정 업데이트
- `include/config.asp:1`
  - `DB_CONN_STRING` 운영 환경 값으로 교체
  - `KAKAO_ADMIN_KEY`, `KAKAO_REST_API_KEY`, `KAKAO_CHANNEL_PUBLIC_ID` 실제 값 입력
  - `KAKAO_CHANNEL_MESSAGE_ENDPOINT`, `KAKAO_CHANNEL_RELATION_ENDPOINT`를 카카오 문서 기준으로 정확히 설정(현재는 자리표시자)

3) 관리자 경로 보호
- `channelManage/` 폴더에 IIS 인증/인가 또는 세션 기반 접근제어 적용

4) 카카오 OAuth 연동(필수)
- `join_sync.asp:1`는 스텁입니다. 아래를 구현하세요:
  - Redirect URI 등록(카카오 콘솔) → `auth_callback.asp` 구현
  - code → access_token 교환 후 `Session("kakao_access_token")` 저장
  - `include/kakao_api.asp`의 관계 확인 API로 채널 추가/동의 상태 조회
  - 사용자 UUID 확보 후 `sp_Channel_UpsertMember` 호출로 `ChannelAdded=1`, `KakaoUUID` 저장

중요 참고(알림톡 vs 채널 메시지)
-----------------------------
- 알림톡은 카카오 비즈메시지(대행사 API) 상품으로, 본 샘플의 채널 1:1 메시지 Open API와 다릅니다.
- 알림톡이 목적이면 대행사 API 스펙으로 발송부를 교체해야 합니다(템플릿 사전심사 등).

보안
--
- 모든 DB 접근은 저장 프로시저 + 파라미터 사용
- 입력값 길이 제한/HTML 이스케이프 적용
- 관리자 경로 접근 제어 필수
- 운영 배포 시 HTTPS 강제, 관리자 키/시크릿은 안전한 저장소에 보관

커스터마이즈
---------
- 디자인 색상: `include/style.css:1`의 CSS 변수 수정
- 메뉴/타이틀: 각 페이지 상단 `PAGE_TITLE`, `ACTIVE_MENU` 설정 후 공통 레이아웃 include

TODO 제안
-------
- OAuth 플로우 완성 및 UUID 저장
- 카카오 응답 JSON 파싱하여 실제 `MessageID/Code` 로깅
- 회원/발송 목록 페이지네이션, 검색 필터 강화
- 대행사 알림톡 연동 선택지 제공(스위처)

