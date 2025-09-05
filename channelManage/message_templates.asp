<!--#include file="../include/config.asp" -->
<!--#include file="../include/db.asp" -->
<%
' 템플릿 목록/추가

Dim errMsg
If IsPost() Then
  Dim tname, tcontent
  tname = Left(Request.Form("name"), 100)
  tcontent = Left(Request.Form("content"), 2000)
  If Len(tname) = 0 Or Len(tcontent) = 0 Then
    errMsg = "템플릿명과 내용은 필수입니다."
  Else
    On Error Resume Next
    Call ExecProcNonQuery("sp_Channel_AddTemplate", Array(_
      P("@Name", adVarWChar, adParamInput, 100, tname), _
      P("@Content", adLongVarWChar, adParamInput, 4000, tcontent) _
    ))
    If Err.Number <> 0 Then errMsg = Err.Description: Err.Clear
    On Error GoTo 0
  End If
End If

Dim rs
Set rs = ExecProcRS("sp_Channel_GetTemplates", Null)
%>
<%
PAGE_TITLE = "템플릿 관리"
ACTIVE_MENU = "templates"
%>
<!--#include file="../include/layout_header.asp" -->
  <% If Len(errMsg) > 0 Then %>
    <div class="card"><p class="muted">오류: <%= Server.HTMLEncode(errMsg) %></p></div>
  <% End If %>

  <div class="card">
    <h3>발송 템플릿</h3>
    <form method="post">
      <label>템플릿명</label>
      <input type="text" name="name" maxlength="100" placeholder="예: 공지-점검">
      <label>내용</label>
      <textarea name="content" rows="5" placeholder="템플릿 메시지"></textarea>
      <button class="btn primary" type="submit">추가</button>
    </form>
  </div>

  <table>
    <tr>
      <th>ID</th>
      <th>이름</th>
      <th>내용</th>
      <th>생성일</th>
    </tr>
    <% If Not rs Is Nothing Then %>
    <% Do Until rs.EOF %>
      <tr>
        <td><%= rs("TemplateID") %></td>
        <td><%= Server.HTMLEncode(rs("Name")) %></td>
        <td><pre style="white-space:pre-wrap;margin:0"><%= Server.HTMLEncode(rs("Content")) %></pre></td>
        <td><%= rs("CreatedAt") %></td>
      </tr>
    <% rs.MoveNext %>
    <% Loop %>
    <% rs.Close: Set rs = Nothing %>
    <% End If %>
  </table>

<!--#include file="../include/layout_footer.asp" -->
