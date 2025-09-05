<!--#include file="../include/config.asp" -->
<%
' 관리자 메인 대시보드
PAGE_TITLE = "대시보드"
ACTIVE_MENU = "dashboard"
%>
<!--#include file="../include/layout_header.asp" -->

  <div class="grid cols-2">
    <div class="card">
      <h3>초대 문자 / 링크 생성</h3>
      <p class="muted">사용자가 채널을 추가하고 동의할 수 있는 링크를 생성합니다.</p>
      <a class="btn primary" href="invite_link.asp">초대 문자 만들기</a>
    </div>

    <div class="card">
      <h3>채널 가입자 관리</h3>
      <p class="muted">회원 목록 조회 및 정보 수정</p>
      <a class="btn" href="members.asp">회원 목록</a>
    </div>

    <div class="card">
      <h3>카카오톡 발송</h3>
      <p class="muted">템플릿 또는 직접입력으로 발송</p>
      <a class="btn" href="send_message.asp">메시지 발송</a>
    </div>

    <div class="card">
      <h3>발송 문자 관리</h3>
      <p class="muted">자주 쓰는 메시지를 템플릿으로 관리</p>
      <a class="btn" href="message_templates.asp">템플릿 관리</a>
    </div>

    <div class="card">
      <h3>발송 로그</h3>
      <p class="muted">최근 발송 현황을 확인</p>
      <a class="btn" href="logs.asp">로그 보기</a>
    </div>
  </div>

<!--#include file="../include/layout_footer.asp" -->
