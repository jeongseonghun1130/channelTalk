/* 저장 프로시저 (보안: 파라미터 사용, 권한 최소화) */

/* 토큰 입력 */
IF OBJECT_ID('dbo.sp_Channel_InsertJoinToken','P') IS NOT NULL DROP PROCEDURE dbo.sp_Channel_InsertJoinToken;
GO
CREATE PROCEDURE dbo.sp_Channel_InsertJoinToken
  @Token  VARCHAR(64),
  @Source VARCHAR(50) = NULL
AS
BEGIN
  SET NOCOUNT ON;
  IF NOT EXISTS (SELECT 1 FROM dbo.ChannelJoinTokens WHERE Token=@Token)
  BEGIN
    INSERT INTO dbo.ChannelJoinTokens(Token, Source) VALUES(@Token, @Source);
  END
END
GO

/* 토큰 조회 */
IF OBJECT_ID('dbo.sp_Channel_GetJoinToken','P') IS NOT NULL DROP PROCEDURE dbo.sp_Channel_GetJoinToken;
GO
CREATE PROCEDURE dbo.sp_Channel_GetJoinToken
  @Token VARCHAR(64)
AS
BEGIN
  SET NOCOUNT ON;
  SELECT Token, Source, CreatedAt, UsedAt FROM dbo.ChannelJoinTokens WHERE Token=@Token;
END
GO

/* 회원 Upsert (기본) */
IF OBJECT_ID('dbo.sp_Channel_UpsertMember','P') IS NOT NULL DROP PROCEDURE dbo.sp_Channel_UpsertMember;
GO
CREATE PROCEDURE dbo.sp_Channel_UpsertMember
  @KakaoUUID        NVARCHAR(64) = NULL,
  @Name             NVARCHAR(100) = NULL,
  @Phone            VARCHAR(20) = NULL,
  @ChannelAdded     BIT = NULL,
  @ConsentMarketing BIT = NULL,
  @JoinToken        VARCHAR(64) = NULL
AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @MemberID INT;

  IF @KakaoUUID IS NOT NULL AND EXISTS(SELECT 1 FROM dbo.ChannelMembers WHERE KakaoUUID=@KakaoUUID)
  BEGIN
    UPDATE dbo.ChannelMembers
      SET Name = COALESCE(@Name, Name),
          Phone = COALESCE(@Phone, Phone),
          ChannelAdded = COALESCE(@ChannelAdded, ChannelAdded),
          ConsentMarketing = COALESCE(@ConsentMarketing, ConsentMarketing),
          JoinToken = COALESCE(@JoinToken, JoinToken),
          UpdatedAt = SYSDATETIME()
    WHERE KakaoUUID=@KakaoUUID;
  END
  ELSE IF @Phone IS NOT NULL AND EXISTS(SELECT 1 FROM dbo.ChannelMembers WHERE Phone=@Phone)
  BEGIN
    UPDATE dbo.ChannelMembers
      SET Name = COALESCE(@Name, Name),
          KakaoUUID = COALESCE(@KakaoUUID, KakaoUUID),
          ChannelAdded = COALESCE(@ChannelAdded, ChannelAdded),
          ConsentMarketing = COALESCE(@ConsentMarketing, ConsentMarketing),
          JoinToken = COALESCE(@JoinToken, JoinToken),
          UpdatedAt = SYSDATETIME()
    WHERE Phone=@Phone;
  END
  ELSE
  BEGIN
    INSERT INTO dbo.ChannelMembers(KakaoUUID, Name, Phone, ChannelAdded, ConsentMarketing, JoinToken)
    VALUES(@KakaoUUID, @Name, @Phone, COALESCE(@ChannelAdded,0), COALESCE(@ConsentMarketing,0), @JoinToken);
  END
END
GO

/* 회원 단건 조회 */
IF OBJECT_ID('dbo.sp_Channel_GetMemberById','P') IS NOT NULL DROP PROCEDURE dbo.sp_Channel_GetMemberById;
GO
CREATE PROCEDURE dbo.sp_Channel_GetMemberById
  @MemberID INT
AS
BEGIN
  SET NOCOUNT ON;
  SELECT MemberID, KakaoUUID, Name, Phone, ChannelAdded, ConsentMarketing, CreatedAt, UpdatedAt
  FROM dbo.ChannelMembers WHERE MemberID=@MemberID;
END
GO

/* 회원 검색 */
IF OBJECT_ID('dbo.sp_Channel_GetMembers','P') IS NOT NULL DROP PROCEDURE dbo.sp_Channel_GetMembers;
GO
CREATE PROCEDURE dbo.sp_Channel_GetMembers
  @Search NVARCHAR(100) = NULL
AS
BEGIN
  SET NOCOUNT ON;
  SELECT TOP(500) MemberID, KakaoUUID, Name, Phone, ChannelAdded, ConsentMarketing, CreatedAt
  FROM dbo.ChannelMembers WITH (NOLOCK)
  WHERE (@Search IS NULL OR @Search = N''
         OR Name LIKE N'%' + @Search + N'%'
         OR Phone LIKE '%' + REPLACE(@Search,'-','') + '%')
  ORDER BY MemberID DESC;
END
GO

/* 회원 수정 */
IF OBJECT_ID('dbo.sp_Channel_UpdateMember','P') IS NOT NULL DROP PROCEDURE dbo.sp_Channel_UpdateMember;
GO
CREATE PROCEDURE dbo.sp_Channel_UpdateMember
  @MemberID INT,
  @Name NVARCHAR(100) = NULL,
  @Phone VARCHAR(20) = NULL,
  @ConsentMarketing BIT = NULL
AS
BEGIN
  SET NOCOUNT ON;
  UPDATE dbo.ChannelMembers
    SET Name = COALESCE(@Name, Name),
        Phone = COALESCE(@Phone, Phone),
        ConsentMarketing = COALESCE(@ConsentMarketing, ConsentMarketing),
        UpdatedAt = SYSDATETIME()
  WHERE MemberID=@MemberID;
END
GO

/* 템플릿 CRUD(간단) */
IF OBJECT_ID('dbo.sp_Channel_AddTemplate','P') IS NOT NULL DROP PROCEDURE dbo.sp_Channel_AddTemplate;
GO
CREATE PROCEDURE dbo.sp_Channel_AddTemplate
  @Name NVARCHAR(100),
  @Content NVARCHAR(MAX)
AS
BEGIN
  SET NOCOUNT ON;
  INSERT INTO dbo.ChannelMessageTemplates(Name, Content) VALUES(@Name, @Content);
END
GO

IF OBJECT_ID('dbo.sp_Channel_GetTemplates','P') IS NOT NULL DROP PROCEDURE dbo.sp_Channel_GetTemplates;
GO
CREATE PROCEDURE dbo.sp_Channel_GetTemplates
AS
BEGIN
  SET NOCOUNT ON;
  SELECT TemplateID, Name, Content, CreatedAt FROM dbo.ChannelMessageTemplates ORDER BY TemplateID DESC;
END
GO

IF OBJECT_ID('dbo.sp_Channel_GetTemplateById','P') IS NOT NULL DROP PROCEDURE dbo.sp_Channel_GetTemplateById;
GO
CREATE PROCEDURE dbo.sp_Channel_GetTemplateById
  @TemplateID INT
AS
BEGIN
  SET NOCOUNT ON;
  SELECT TemplateID, Name, Content FROM dbo.ChannelMessageTemplates WHERE TemplateID=@TemplateID;
END
GO

/* 발송 로그 */
IF OBJECT_ID('dbo.sp_Channel_LogMessage','P') IS NOT NULL DROP PROCEDURE dbo.sp_Channel_LogMessage;
GO
CREATE PROCEDURE dbo.sp_Channel_LogMessage
  @MemberID INT,
  @Content NVARCHAR(MAX),
  @Status VARCHAR(20),
  @ResponseCode VARCHAR(50) = NULL,
  @MessageID VARCHAR(64) = NULL,
  @TemplateID INT = NULL
AS
BEGIN
  SET NOCOUNT ON;
  INSERT INTO dbo.ChannelMessageLogs(MemberID, TemplateID, MessageContent, Status, KakaoResponseCode, KakaoMessageID)
  VALUES(@MemberID, @TemplateID, @Content, @Status, @ResponseCode, @MessageID);
END
GO

IF OBJECT_ID('dbo.sp_Channel_GetMessageLogs','P') IS NOT NULL DROP PROCEDURE dbo.sp_Channel_GetMessageLogs;
GO
CREATE PROCEDURE dbo.sp_Channel_GetMessageLogs
AS
BEGIN
  SET NOCOUNT ON;
  SELECT TOP(500) SentAt, MemberID, Status, KakaoResponseCode, MessageContent
  FROM dbo.ChannelMessageLogs ORDER BY SentAt DESC;
END
GO

