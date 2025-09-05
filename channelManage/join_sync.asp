<!--#include file="../include/config.asp" -->
<!--#include file="../include/db.asp" -->
<!--#include file="../include/kakao_api.asp" -->
<%
' 실제로는 카카오 OAuth 인증 코드 플로우가 필요합니다.
' 여기서는 자리표시자로 액세스 토큰을 외부 또는 세션에서 받았다고 가정합니다.

Dim jt, userAccessToken
jt = Left(Request.Form("jt"), 100)

' TODO: 카카오 OAuth 완료 후 access_token을 세션/DB에서 획득해야 함
userAccessToken = Session("kakao_access_token")

If Len(userAccessToken) = 0 Then
  ' 데모용 안내
  msg = "액세스 토큰이 없습니다. 카카오 로그인 플로우를 먼저 구성하세요."
Else
  Dim relJson
  relJson = Kakao_CheckChannelRelation(userAccessToken, KAKAO_CHANNEL_PUBLIC_ID)
  ' TODO: relJson 파싱하여 채널추가 상태 및 uuid 확보 후 회원 Upsert 수행
  ' 보안/개인정보 동의 항목 수집은 카카오 동의 항목 설정 필요
End If
%>
<%
PAGE_TITLE = "연동 처리"
ACTIVE_MENU = "invite"
%>
<!--#include file="../include/layout_header.asp" -->
  <div class="card">
    <h3>연동 처리</h3>
    <% If Len(msg) > 0 Then %>
      <p><%= Server.HTMLEncode(msg) %></p>
    <% Else %>
      <p>연동 요청을 처리했습니다. 관리자에게 문의하세요.</p>
    <% End If %>
    <p><a class="btn" href="index.asp">관리자 홈</a></p>
  </div>
<!--#include file="../include/layout_footer.asp" -->
