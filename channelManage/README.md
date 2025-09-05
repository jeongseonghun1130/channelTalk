# Admin Pages

페이지 개요
- `index.asp`: 대시보드
- `invite_link.asp`: 초대 토큰/랜딩 URL 생성 + SMS 텍스트
- `join.asp`: 토큰 검증, 채널 추가 안내
- `join_sync.asp`: 카카오 OAuth/관계확인 스텁(액세스 토큰/UUID 처리 필요)
- `members.asp`: 회원 검색/목록
- `member_edit.asp`: 회원 수정
- `send_message.asp`: 템플릿/내용 작성 + 대상 선택
- `send_message_proc.asp`: 발송 처리 + 로그 기록
- `message_templates.asp`: 템플릿 관리
- `logs.asp`: 발송 로그 목록

레이아웃 사용법
- 각 페이지 상단에서 `PAGE_TITLE`, `ACTIVE_MENU` 설정 후
- `<!--#include file="../include/layout_header.asp" -->`
- 본문 출력
- `<!--#include file="../include/layout_footer.asp" -->`

