<!--#include file="../include/config.asp" -->
<!--#include file="../include/db.asp" -->
<%
' 발송 로그 간단 조회
Dim rs, errMsg
On Error Resume Next
Set rs = ExecProcRS("sp_Channel_GetMessageLogs", Null)
If Err.Number <> 0 Then errMsg = Err.Description: Err.Clear
On Error GoTo 0
%>
<%
PAGE_TITLE = "발송 로그"
ACTIVE_MENU = "logs"
%>
<!--#include file="../include/layout_header.asp" -->
  <% If Len(errMsg) > 0 Then %>
    <div class="card"><p class="muted">오류: <%= Server.HTMLEncode(errMsg) %></p></div>
  <% End If %>

  <table>
    <tr>
      <th>시간</th>
      <th>회원ID</th>
      <th>상태</th>
      <th>응답코드</th>
      <th>내용</th>
    </tr>
    <% If Not rs Is Nothing Then %>
    <% Do Until rs.EOF %>
      <tr>
        <td><%= rs("SentAt") %></td>
        <td><%= rs("MemberID") %></td>
        <td><%= Server.HTMLEncode(rs("Status")) %></td>
        <td><%= Server.HTMLEncode(rs("KakaoResponseCode")) %></td>
        <td><%= Server.HTMLEncode(rs("MessageContent")) %></td>
      </tr>
    <% rs.MoveNext %>
    <% Loop %>
    <% rs.Close: Set rs = Nothing %>
    <% End If %>
  </table>

<!--#include file="../include/layout_footer.asp" -->
