<!--#include file="../include/config.asp" -->
<!--#include file="../include/db.asp" -->
<%
' 회원 수정 (간단 필드만)
Dim id, rs, errMsg
id = CLng(0 & Request.QueryString("id"))

If IsPost() Then
  Dim name, phone, consent
  name = Left(Request.Form("name"), 100)
  phone = Left(Request.Form("phone"), 20)
  consent = (Request.Form("consent") = "1")

  On Error Resume Next
  Call ExecProcNonQuery("sp_Channel_UpdateMember", Array(_
    P("@MemberID", adInteger, adParamInput, 4, id), _
    P("@Name", adVarWChar, adParamInput, 100, name), _
    P("@Phone", adVarChar, adParamInput, 20, phone), _
    P("@ConsentMarketing", adBoolean, adParamInput, 1, consent) _
  ))
  If Err.Number <> 0 Then errMsg = Err.Description: Err.Clear
  On Error GoTo 0
End If

On Error Resume Next
Set rs = ExecProcRS("sp_Channel_GetMemberById", Array(_
  P("@MemberID", adInteger, adParamInput, 4, id) _
))
If Err.Number <> 0 Then
  errMsg = Err.Description
  Err.Clear
End If
On Error GoTo 0

Dim nameVal, phoneVal, consentVal
If Not rs Is Nothing Then
  If Not rs.EOF Then
    nameVal = rs("Name")
    phoneVal = rs("Phone")
    consentVal = rs("ConsentMarketing")
  End If
  rs.Close: Set rs = Nothing
End If
%>
<%
PAGE_TITLE = "회원 수정"
ACTIVE_MENU = "members"
%>
<!--#include file="../include/layout_header.asp" -->
  <div class="card">
    <h3>회원 수정</h3>
    <% If Len(errMsg) > 0 Then %>
      <p class="muted">오류: <%= Server.HTMLEncode(errMsg) %></p>
    <% End If %>
    <form method="post">
    <label>이름</label>
    <input type="text" name="name" maxlength="100" value="<%= Server.HTMLEncode(nameVal) %>">
    <label>전화</label>
    <input type="text" name="phone" maxlength="20" value="<%= Server.HTMLEncode(phoneVal) %>">
    <label><input type="checkbox" name="consent" value="1" <%= IIf(consentVal, "checked", "") %>> 마케팅 동의</label>
    <button class="btn primary" type="submit">저장</button>
    </form>
  </div>
<!--#include file="../include/layout_footer.asp" -->
