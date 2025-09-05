<!--#include file="../include/config.asp" -->
<!--#include file="../include/db.asp" -->
<%
' 메시지 발송 폼

' 템플릿 목록 로딩
Dim trs, errMsg
On Error Resume Next
Set trs = ExecProcRS("sp_Channel_GetTemplates", Null)
If Err.Number <> 0 Then errMsg = Err.Description: Err.Clear
On Error GoTo 0

' 간단 회원 일부만 표시 (실무에선 페이지네이션 필요)
Dim mrs
On Error Resume Next
Set mrs = ExecProcRS("sp_Channel_GetMembers", Array(P("@Search", adVarWChar, adParamInput, 100, "")))
If Err.Number <> 0 Then errMsg = Err.Description: Err.Clear
On Error GoTo 0
%>
<%
PAGE_TITLE = "메시지 발송"
ACTIVE_MENU = "send"
%>
<!--#include file="../include/layout_header.asp" -->
  <% If Len(errMsg) > 0 Then %>
    <div class="card"><p class="muted">오류: <%= Server.HTMLEncode(errMsg) %></p></div>
  <% End If %>

  <div class="card">
    <h3>발송 내용</h3>
    <form method="post" action="send_message_proc.asp">
      <label>템플릿</label>
      <select name="template_id">
        <option value="">직접입력</option>
        <% If Not trs Is Nothing Then %>
        <% Do Until trs.EOF %>
          <option value="<%= trs("TemplateID") %>"><%= Server.HTMLEncode(trs("Name")) %></option>
        <% trs.MoveNext %>
        <% Loop %>
        <% trs.Close: Set trs = Nothing %>
        <% End If %>
      </select>
      <label>내용</label>
      <textarea name="content" placeholder="메시지 내용을 입력하세요"></textarea>

      <h3>대상 선택</h3>
      <table>
        <tr>
          <th>선택</th>
          <th>ID</th>
          <th>이름</th>
          <th>전화</th>
          <th>채널추가</th>
          <th>동의</th>
        </tr>
        <% If Not mrs Is Nothing Then %>
        <% Do Until mrs.EOF %>
          <tr>
            <td><input type="checkbox" name="member_id" value="<%= mrs("MemberID") %>"></td>
            <td><%= mrs("MemberID") %></td>
            <td><%= Server.HTMLEncode(mrs("Name")) %></td>
            <td><%= Server.HTMLEncode(mrs("Phone")) %></td>
            <td><%= IIf(mrs("ChannelAdded"), "Y", "N") %></td>
            <td><%= IIf(mrs("ConsentMarketing"), "Y", "N") %></td>
          </tr>
        <% mrs.MoveNext %>
        <% Loop %>
        <% mrs.Close: Set mrs = Nothing %>
        <% End If %>
      </table>

      <p><button class="btn primary" type="submit">발송</button></p>
    </form>
  </div>

<!--#include file="../include/layout_footer.asp" -->
