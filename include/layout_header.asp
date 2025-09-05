<%
' 페이지별 제목/활성메뉴 값 기본 설정
If IsEmpty(PAGE_TITLE) Then PAGE_TITLE = "채널 관리자"
If IsEmpty(ACTIVE_MENU) Then ACTIVE_MENU = "dashboard"

' 활성 클래스 유틸
Function ActiveClass(key)
  If LCase(ACTIVE_MENU) = LCase(key) Then
    ActiveClass = "active"
  Else
    ActiveClass = ""
  End If
End Function
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><%= Server.HTMLEncode(PAGE_TITLE) %> · 궁급톡</title>
  <link rel="stylesheet" href="../include/style.css">
</head>
<body class="layout theme-gunggeub">
  <aside class="sidebar" id="sidebar">
    <div class="logo">
      <span class="logo-badge">궁급톡</span>
      <span class="logo-title">ADMIN</span>
    </div>
    <nav class="nav">
      <a class="<%= ActiveClass("dashboard") %>" href="index.asp">대시보드</a>
      <a class="<%= ActiveClass("invite") %>" href="invite_link.asp">초대/링크</a>
      <a class="<%= ActiveClass("members") %>" href="members.asp">회원관리</a>
      <a class="<%= ActiveClass("send") %>" href="send_message.asp">메시지 발송</a>
      <a class="<%= ActiveClass("templates") %>" href="message_templates.asp">템플릿</a>
      <a class="<%= ActiveClass("logs") %>" href="logs.asp">발송 로그</a>
    </nav>
  </aside>
  <main class="main">
    <div class="topbar">
      <h1><%= Server.HTMLEncode(PAGE_TITLE) %></h1>
      <div class="actions">
        <a class="btn accent" target="_blank" href="<%= KakaoChannelProfileUrl() %>">채널프로필</a>
        <button class="btn" type="button" onclick="document.getElementById('sidebar').classList.toggle('open')">메뉴</button>
      </div>
    </div>
    <section class="content">

