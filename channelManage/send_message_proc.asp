<!--#include file="../include/config.asp" -->
<!--#include file="../include/db.asp" -->
<!--#include file="../include/kakao_api.asp" -->
<%
' 메시지 발송 처리
Dim templateId, content
templateId = CLng(0 & Request.Form("template_id"))
content = Left(Request.Form("content"), 1000)

' 템플릿 선택 시 내용 불러오기
If templateId > 0 And Len(content) = 0 Then
  Dim trs
  Set trs = ExecProcRS("sp_Channel_GetTemplateById", Array(P("@TemplateID", adInteger, adParamInput, 4, templateId)))
  If Not trs Is Nothing Then
    If Not trs.EOF Then content = trs("Content")
    trs.Close: Set trs = Nothing
  End If
End If

If Len(content) = 0 Then
  msg = "메시지 내용이 비어있습니다."
End If

' 선택 회원 목록 수집
Dim ids, i
ids = Request.Form.GetValues("member_id")
If IsArray(ids) Then
  ' OK
ElseIf Len(Request.Form("member_id")) > 0 Then
  ReDim ids(0): ids(0) = Request.Form("member_id")
Else
  msg = "대상 회원을 선택하세요."
End If

Dim sentCount: sentCount = 0
Dim failCount: failCount = 0

If Len(msg) = 0 Then
  For i = 0 To UBound(ids)
    Dim mid: mid = CLng(0 & ids(i))
    Dim mrs, uuid
    Set mrs = ExecProcRS("sp_Channel_GetMemberById", Array(P("@MemberID", adInteger, adParamInput, 4, mid)))
    If Not mrs Is Nothing Then
      If Not mrs.EOF Then
        uuid = mrs("KakaoUUID")
        If Len(uuid) > 0 And (mrs("ChannelAdded") = True) Then
          Dim resJson
          resJson = Kakao_SendChannelText(uuid, content)
          ' 간단 성공 판정: 실제는 JSON 파싱 필요
          If InStr(1, resJson, "error", vbTextCompare) > 0 Then
            failCount = failCount + 1
            Call ExecProcNonQuery("sp_Channel_LogMessage", Array(_
              P("@MemberID", adInteger, adParamInput, 4, mid), _
              P("@Content", adVarWChar, adParamInput, 2000, content), _
              P("@Status", adVarChar, adParamInput, 20, "FAIL"), _
              P("@ResponseCode", adVarChar, adParamInput, 50, "API_ERROR"), _
              P("@MessageID", adVarChar, adParamInput, 64, "") _
            ))
          Else
            sentCount = sentCount + 1
            Call ExecProcNonQuery("sp_Channel_LogMessage", Array(_
              P("@MemberID", adInteger, adParamInput, 4, mid), _
              P("@Content", adVarWChar, adParamInput, 2000, content), _
              P("@Status", adVarChar, adParamInput, 20, "SENT"), _
              P("@ResponseCode", adVarChar, adParamInput, 50, "OK"), _
              P("@MessageID", adVarChar, adParamInput, 64, "") _
            ))
          End If
        Else
          failCount = failCount + 1
          Call ExecProcNonQuery("sp_Channel_LogMessage", Array(_
            P("@MemberID", adInteger, adParamInput, 4, mid), _
            P("@Content", adVarWChar, adParamInput, 2000, content), _
            P("@Status", adVarChar, adParamInput, 20, "SKIPPED"), _
            P("@ResponseCode", adVarChar, adParamInput, 50, "NO_UUID"), _
            P("@MessageID", adVarChar, adParamInput, 64, "") _
          ))
        End If
      End If
      mrs.Close: Set mrs = Nothing
    End If
  Next
End If
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="utf-8">
  <title>발송 결과</title>
</head>
<body>
  <h2>발송 결과</h2>
  <% If Len(msg) > 0 Then %>
    <p><%= Server.HTMLEncode(msg) %></p>
  <% Else %>
    <p>성공: <%= sentCount %>건, 실패/스킵: <%= failCount %>건</p>
  <% End If %>
  <p><a href="send_message.asp">← 발송으로 돌아가기</a></p>
</body>
</html>

