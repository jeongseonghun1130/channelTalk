<!--#include file="../include/config.asp" -->
<!--#include file="../include/db.asp" -->
<%
' 초대 문자/링크 생성 페이지

' 안전한 토큰 생성 (GUID 기반)
Function NewToken()
  Dim g
  g = CreateObject("Scriptlet.TypeLib").GUID ' {XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX}
  g = Replace(g, "{", "")
  g = Replace(g, "}", "")
  g = Replace(g, "-", "")
  NewToken = g
End Function

Dim token, source
If IsPost() Then
  source = Left(Request.Form("source"), 50)
  token = NewToken()

  ' 토큰 저장 (사전 생성된 저장프로시저 사용 가정)
  On Error Resume Next
  Call ExecProcNonQuery("sp_Channel_InsertJoinToken", Array(_
    P("@Token", adVarChar, adParamInput, 64, token), _
    P("@Source", adVarChar, adParamInput, 50, source)) _
  )
  If Err.Number <> 0 Then
    errMsg = Err.Description
    Err.Clear
  End If
  On Error GoTo 0
End If

Dim inviteText, landingUrl
If Len(token) > 0 Then
  landingUrl = JoinLandingUrl(token)
  inviteText = BuildInviteSmsText(token)
End If
%>
<%
PAGE_TITLE = "초대/링크 생성"
ACTIVE_MENU = "invite"
%>
<!--#include file="../include/layout_header.asp" -->

  <div class="card">
    <h3>초대 문자/링크 생성</h3>
    <form method="post">
      <div class="row">
        <label>소스(캠페인명/메모)</label>
      <input type="text" name="source" maxlength="50" placeholder="예: 9월뉴스레터">
      </div>
    <button class="btn primary" type="submit">링크 생성</button>
    </form>

  <% If Len(token) > 0 Then %>
    <div class="card">
      <h3>생성 결과</h3>
      <p>랜딩 URL: <code><%= Server.HTMLEncode(landingUrl) %></code></p>
      <p>채널 프로필: <a href="<%= KakaoChannelProfileUrl() %>" target="_blank"><%= KakaoChannelProfileUrl() %></a></p>
      <div class="row">
        <label>문자 텍스트</label>
        <textarea rows="4" readonly><%= inviteText %></textarea>
      </div>
    </div>
  <% End If %>

  <% If Len(errMsg) > 0 Then %>
    <div class="card" style="border-color:#6b1d1d">
      <p class="muted">오류: <%= Server.HTMLEncode(errMsg) %></p>
    </div>
  <% End If %>

<!--#include file="../include/layout_footer.asp" -->
