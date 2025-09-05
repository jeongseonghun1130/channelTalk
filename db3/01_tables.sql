/*
  카카오 채널 연동용 테이블 생성 스크립트
  실제 배포 전 스키마/인덱스/권한 검토 필요
*/

IF OBJECT_ID('dbo.ChannelMembers','U') IS NULL
BEGIN
  CREATE TABLE dbo.ChannelMembers (
    MemberID           INT IDENTITY(1,1) PRIMARY KEY,
    KakaoUUID          NVARCHAR(64) NULL,
    Name               NVARCHAR(100) NULL,
    Phone              VARCHAR(20) NULL,
    ChannelAdded       BIT NOT NULL DEFAULT(0),
    ConsentMarketing   BIT NOT NULL DEFAULT(0),
    JoinToken          VARCHAR(64) NULL,
    CreatedAt          DATETIME2(0) NOT NULL DEFAULT(SYSDATETIME()),
    UpdatedAt          DATETIME2(0) NOT NULL DEFAULT(SYSDATETIME())
  );
  CREATE INDEX IX_ChannelMembers_KakaoUUID ON dbo.ChannelMembers(KakaoUUID);
  CREATE INDEX IX_ChannelMembers_Phone ON dbo.ChannelMembers(Phone);
END
GO

IF OBJECT_ID('dbo.ChannelJoinTokens','U') IS NULL
BEGIN
  CREATE TABLE dbo.ChannelJoinTokens (
    Token      VARCHAR(64) NOT NULL PRIMARY KEY,
    Source     VARCHAR(50) NULL,
    CreatedAt  DATETIME2(0) NOT NULL DEFAULT(SYSDATETIME()),
    UsedAt     DATETIME2(0) NULL
  );
END
GO

IF OBJECT_ID('dbo.ChannelMessageTemplates','U') IS NULL
BEGIN
  CREATE TABLE dbo.ChannelMessageTemplates (
    TemplateID  INT IDENTITY(1,1) PRIMARY KEY,
    Name        NVARCHAR(100) NOT NULL,
    Content     NVARCHAR(MAX) NOT NULL,
    CreatedAt   DATETIME2(0) NOT NULL DEFAULT(SYSDATETIME()),
    UpdatedAt   DATETIME2(0) NOT NULL DEFAULT(SYSDATETIME())
  );
  CREATE UNIQUE INDEX UX_ChannelMessageTemplates_Name ON dbo.ChannelMessageTemplates(Name);
END
GO

IF OBJECT_ID('dbo.ChannelMessageLogs','U') IS NULL
BEGIN
  CREATE TABLE dbo.ChannelMessageLogs (
    LogID            BIGINT IDENTITY(1,1) PRIMARY KEY,
    MemberID         INT NOT NULL,
    TemplateID       INT NULL,
    MessageContent   NVARCHAR(MAX) NOT NULL,
    Status           VARCHAR(20) NOT NULL,
    KakaoResponseCode VARCHAR(50) NULL,
    KakaoMessageID   VARCHAR(64) NULL,
    SentAt           DATETIME2(0) NOT NULL DEFAULT(SYSDATETIME()),
    CONSTRAINT FK_ChannelMessageLogs_Member FOREIGN KEY(MemberID) REFERENCES dbo.ChannelMembers(MemberID)
  );
  CREATE INDEX IX_ChannelMessageLogs_SentAt ON dbo.ChannelMessageLogs(SentAt DESC);
END
GO

