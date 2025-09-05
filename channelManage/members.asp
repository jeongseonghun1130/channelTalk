<!--#include file="../include/config.asp" -->
<!--#include file="../include/db.asp" -->
<%
' 회원 목록/검색
Dim q, rs
q = Left(Request.QueryString("q"), 100)

On Error Resume Next
Set rs = ExecProcRS("sp_Channel_GetMembers", Array(_
  P("@Search", adVarWChar, adParamInput, 100, q) _
))
If Err.Number <> 0 Then
  errMsg = Err.Description
  Err.Clear
End If
On Error GoTo 0
%>
<%
PAGE_TITLE = "회원관리"
ACTIVE_MENU = "members"
%>
<!--#include file="../include/layout_header.asp" -->
  <div class="card">
    <h3>회원 목록</h3>
    <form method="get" action="members.asp">
    <input type="text" name="q" value="<%= Server.HTMLEncode(q) %>" placeholder="이름/전화/메모">
    <button class="btn" type="submit">검색</button>
    </form>

  <% If Len(errMsg) > 0 Then %>
    <p class="muted">오류: <%= Server.HTMLEncode(errMsg) %></p>
  <% End If %>
  </div>

  <table>
    <tr>
      <th>ID</th>
      <th>이름</th>
      <th>전화</th>
      <th>채널추가</th>
      <th>마케팅동의</th>
      <th>생성일</th>
      <th>수정</th>
    </tr>
    <% If Not rs Is Nothing Then %>
    <% Do Until rs.EOF %>
      <tr>
        <td><%= rs("MemberID") %></td>
        <td><%= Server.HTMLEncode(rs("Name")) %></td>
        <td><%= Server.HTMLEncode(rs("Phone")) %></td>
        <td><%= IIf(rs("ChannelAdded"), "Y", "N") %></td>
        <td><%= IIf(rs("ConsentMarketing"), "Y", "N") %></td>
        <td><%= rs("CreatedAt") %></td>
        <td><a href="member_edit.asp?id=<%= rs("MemberID") %>">수정</a></td>
      </tr>
    <% rs.MoveNext %>
    <% Loop %>
    <% rs.Close: Set rs = Nothing %>
    <% End If %>
  </table>

<!--#include file="../include/layout_footer.asp" -->
