<%
' 카카오 API 호출 공통

Function HttpRequestJson(method, url, body, authHeader)
  Dim http, payload
  Set http = Server.CreateObject("MSXML2.ServerXMLHTTP.6.0")
  http.open method, url, False
  http.setRequestHeader "Content-Type", "application/json; charset=UTF-8"
  If Len(authHeader) > 0 Then http.setRequestHeader "Authorization", authHeader

  If IsNull(body) Or IsEmpty(body) Then
    payload = ""
  Else
    payload = body
  End If

  On Error Resume Next
  http.send payload
  If Err.Number <> 0 Then
    HttpRequestJson = "{\"error\":\"http_error\",\"message\":\"" & Replace(Err.Description, "\"", "'") & "\"}"
    Err.Clear
    Exit Function
  End If
  On Error GoTo 0

  HttpRequestJson = http.responseText
End Function

' [자리표시자] 채널 메시지 전송: 실제 엔드포인트/파라미터는 카카오 문서로 검증 필요
' 일반적으로 관리자키(KakaoAK) 또는 채널용 토큰 사용
Function Kakao_SendChannelText(uuid, text)
  Dim url, body, auth, res
  url = KAKAO_API_BASE & KAKAO_CHANNEL_MESSAGE_ENDPOINT

  ' 카카오 API 포맷은 문서 확인 필요. 아래는 예시 구조
  body = "{" & _
         "\"receiver_uuids\":[\"" & uuid & "\"]," & _
         "\"template_object\":{\"object_type\":\"text\",\"text\":\"" & Replace(text, "\"", "'") & "\",\"link\":{}}" & _
         "}"

  auth = "KakaoAK " & KAKAO_ADMIN_KEY
  res = HttpRequestJson("POST", url, body, auth)
  Kakao_SendChannelText = res
End Function

' [자리표시자] 채널 관계 확인 (유저가 채널 추가했는지 확인)
Function Kakao_CheckChannelRelation(userAccessToken, channelPublicId)
  Dim url, body, auth
  url = KAKAO_API_BASE & KAKAO_CHANNEL_RELATION_ENDPOINT & "?channel_public_id=" & Server.URLEncode(channelPublicId)
  body = ""
  auth = "Bearer " & userAccessToken
  Kakao_CheckChannelRelation = HttpRequestJson("GET", url, body, auth)
End Function
%>

