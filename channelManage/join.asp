<!--#include file="../include/config.asp" -->
<!--#include file="../include/db.asp" -->
<%
' 초대 링크 랜딩 페이지: 토큰을 검증하고, 채널 추가 유도 및 로그인/동의 안내

Dim jt, rs
jt = Left(Request.QueryString("jt"), 100)

If Len(jt) > 0 Then
  On Error Resume Next
  Set rs = ExecProcRS("sp_Channel_GetJoinToken", Array(_
    P("@Token", adVarChar, adParamInput, 64, jt) _
  ))
  If Err.Number <> 0 Then
    errMsg = Err.Description
    Err.Clear
  End If
  On Error GoTo 0
End If

Dim validToken
validToken = False
If Not rs Is Nothing Then
  If Not rs.EOF Then validToken = True
  rs.Close: Set rs = Nothing
End If
%>
<%
PAGE_TITLE = "채널 가입 안내"
ACTIVE_MENU = "invite"
%>
<!--#include file="../include/layout_header.asp" -->

  <div class="card">
    <h3>카카오채널 소식 받기</h3>

  <% If Len(errMsg) > 0 Then %>
    <p style="color:#c00">오류: <%= Server.HTMLEncode(errMsg) %></p>
  <% End If %>

  <% If Not validToken Then %>
    <p>유효하지 않은 접근입니다. 관리자에게 문의해 주세요.</p>
  <% Else %>
    <ol>
      <li>아래 버튼으로 채널 프로필을 열고 <b>채널 추가</b>를 눌러 주세요.</li>
      <li>돌아와서 <b>동의/연동</b>을 진행하면 맞춤 소식을 받아볼 수 있습니다.</li>
    </ol>

    <p>
      <a class="btn accent" href="<%= KakaoChannelProfileUrl() %>" target="_blank">채널 프로필 열기</a>
    </p>
  </div>

  <div class="card">
    <h3>동의 및 연동</h3>
    <p class="muted">카카오 로그인 후 채널 관계 확인을 진행합니다. 실제 연동은 카카오 개발자 콘솔에 등록된 도메인/리다이렉트가 필요합니다.</p>
    <form method="post" action="join_sync.asp">
      <input type="hidden" name="jt" value="<%= Server.HTMLEncode(jt) %>">
      <button type="submit" class="btn primary">카카오 로그인/연동 진행</button>
    </form>
  <% End If %>

<!--#include file="../include/layout_footer.asp" -->
