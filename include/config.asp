<%@ Language="VBScript" CodePage="65001" %>
<%
' 공통 설정 파일
' 주석은 모두 한글로 작성

' 출력/입력 한글 깨짐 방지 (UTF-8 고정)
Response.Buffer = True
Response.Charset = "utf-8"
Response.CodePage = 65001
Session.CodePage = 65001
Response.AddHeader "Pragma","no-cache"
Response.AddHeader "cache-control", "no-staff"
Response.ContentType = "text/html; charset=utf-8"

' HTTP 메서드 유틸
Function HttpMethod()
  On Error Resume Next
  Dim m: m = Request.ServerVariables("REQUEST_METHOD")
  If IsNull(m) Or IsEmpty(m) Then m = "GET"
  HttpMethod = UCase(CStr(m))
  On Error GoTo 0
End Function

Function IsPost()
  IsPost = (HttpMethod() = "POST")
End Function
Response.Expires  = -1

' [필수] DB 커넥션 문자열 (예: OLE DB 또는 DSN)
' 운영 환경에 맞게 수정하세요.
Const DB_CONN_STRING = "Provider=SQLOLEDB;Data Source=YOUR_SQL_SERVER;Initial Catalog=YOUR_DB;User ID=YOUR_USER;Password=YOUR_PASSWORD;"

' [필수] 카카오 설정값: 실제 값으로 교체 필요
Const KAKAO_ADMIN_KEY = "YOUR_KAKAO_ADMIN_KEY" ' Authorization: KakaoAK {ADMIN_KEY}
Const KAKAO_REST_API_KEY = "YOUR_KAKAO_REST_API_KEY"
Const KAKAO_CHANNEL_PUBLIC_ID = "_YOUR_CHANNEL_ID" ' 예: _AbCdEfG

' 카카오 API 베이스 URL
Const KAKAO_API_BASE = "https://kapi.kakao.com"

' [엔드포인트 주의]
' 실제 카카오톡 채널 메시지/관계확인 API 엔드포인트는 카카오 문서에 따라 정확히 설정하세요.
' 아래 값은 자리표시자이며, 운영 전 반드시 검증/수정 필요.
Const KAKAO_CHANNEL_MESSAGE_ENDPOINT = "/v1/api/talkchannel/message/send" ' 자리표시자
Const KAKAO_CHANNEL_RELATION_ENDPOINT = "/v1/api/talk/channel/relations" ' 자리표시자

' 채널 프로필 URL (친구추가/프로필 접근용)
Function KakaoChannelProfileUrl()
  KakaoChannelProfileUrl = "https://pf.kakao.com/" & KAKAO_CHANNEL_PUBLIC_ID
End Function

' 조인 랜딩 URL (초대 문자 내 링크)
Function JoinLandingUrl(token)
  Dim baseUrl
  baseUrl = Request.ServerVariables("HTTPS")
  If LCase(baseUrl) = "on" Then
    baseUrl = "https://" & Request.ServerVariables("HTTP_HOST")
  Else
    baseUrl = "http://" & Request.ServerVariables("HTTP_HOST")
  End If
  JoinLandingUrl = baseUrl & "/channelManage/join.asp?jt=" & Server.URLEncode(token)
End Function

' SMS 초대 메시지 텍스트 생성
Function BuildInviteSmsText(optionalToken)
  Dim url
  url = JoinLandingUrl(optionalToken)
  BuildInviteSmsText = "안녕하세요! 카카오채널에서 소식 받아보세요. 채널 추가 및 동의: " & url
End Function

' 간단 ADO 상수 정의 (adovbs.inc 없이 최소값만 사용)
Const adCmdStoredProc = 4
Const adParamInput = 1
Const adParamOutput = 2
Const adParamInputOutput = 3
Const adInteger = 3
Const adVarChar = 200
Const adLongVarChar = 201
Const adVarWChar = 202
Const adLongVarWChar = 203
Const adBoolean = 11
Const adDate = 7
Const adDBTimeStamp = 135
Const adGUID = 72
%>
