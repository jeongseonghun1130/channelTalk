<%
' DB 관련 공통 함수

Function GetDBConnection()
  Dim conn
  Set conn = Server.CreateObject("ADODB.Connection")
  conn.Open DB_CONN_STRING
  Set GetDBConnection = conn
End Function

' 안전한 저장 프로시저 호출 (Recordset 반환)
Function ExecProcRS(procName, params)
  Dim conn, cmd, rs, i, p, prm
  Set conn = GetDBConnection()
  Set cmd = Server.CreateObject("ADODB.Command")
  Set cmd.ActiveConnection = conn
  cmd.CommandType = adCmdStoredProc
  cmd.CommandText = procName

  If IsArray(params) Then
    For i = 0 To UBound(params)
      p = params(i)
      Set prm = cmd.CreateParameter(p(0), p(1), p(2), p(3), p(4))
      cmd.Parameters.Append prm
    Next
  End If

  Set rs = cmd.Execute()
  Set ExecProcRS = rs

  ' 연결은 호출자에서 rs 닫을 때 같이 해제됨 (MARS 환경 아닐 경우 주의)
End Function

' 안전한 저장 프로시저 호출 (비쿼리)
Function ExecProcNonQuery(procName, params)
  Dim conn, cmd, i, p, prm
  Set conn = GetDBConnection()
  Set cmd = Server.CreateObject("ADODB.Command")
  Set cmd.ActiveConnection = conn
  cmd.CommandType = adCmdStoredProc
  cmd.CommandText = procName

  If IsArray(params) Then
    For i = 0 To UBound(params)
      p = params(i)
      Set prm = cmd.CreateParameter(p(0), p(1), p(2), p(3), p(4))
      cmd.Parameters.Append prm
    Next
  End If

  cmd.Execute
  conn.Close
  Set conn = Nothing
End Function

' 파라미터 유틸 생성기: 이름,형,방향,길이,값
Function P(name, typ, dir, size, val)
  Dim a(4)
  a(0) = name: a(1) = typ: a(2) = dir: a(3) = size: a(4) = val
  P = a
End Function
%>

