-- Add CreatedOn column if not exists
IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = N'CreatedOn' 
      AND Object_ID = Object_ID(N'dbo.unfyd_approvals_user_status')
)
BEGIN
    ALTER TABLE dbo.unfyd_approvals_user_status 
    ADD CreatedOn DATETIME NULL;
END
GO

-- Add ApprovalStatus to Holidaylist
IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = N'ApprovalStatus' 
      AND Object_ID = Object_ID(N'dbo.Holidaylist')
)
BEGIN
    ALTER TABLE dbo.Holidaylist 
    ADD ApprovalStatus NVARCHAR(100) NULL;
END
GO

-- Add ApprovalStatus to unfyd_shift
IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = N'ApprovalStatus' 
      AND Object_ID = Object_ID(N'dbo.unfyd_shift')
)
BEGIN
    ALTER TABLE dbo.unfyd_shift 
    ADD ApprovalStatus NVARCHAR(100) NULL;
END
GO

-- Add ApprovalStatus to SkillMaster
IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = N'ApprovalStatus' 
      AND Object_ID = Object_ID(N'dbo.SkillMaster')
)
BEGIN
    ALTER TABLE dbo.SkillMaster 
    ADD ApprovalStatus NVARCHAR(100) NULL;
END
GO

-- Add ApprovalStatus to unfyd_scor_template
IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = N'ApprovalStatus' 
      AND Object_ID = Object_ID(N'dbo.unfyd_scor_template')
)
BEGIN
    ALTER TABLE dbo.unfyd_scor_template 
    ADD ApprovalStatus NVARCHAR(100) NULL;
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = N'AnalysisPromptId' 
      AND Object_ID = Object_ID(N'dbo.unfyd_scor_template')
)
BEGIN
    ALTER TABLE dbo.unfyd_scor_template 
    ADD AnalysisPromptId INT NULL;
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = N'AnalysisPromptName' 
      AND Object_ID = Object_ID(N'dbo.unfyd_scor_template')
)
BEGIN
    ALTER TABLE dbo.unfyd_scor_template 
    ADD AnalysisPromptName NVARCHAR(200) NULL;
END
GO

-- Add ApprovalStatus to Group_Master
IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = N'ApprovalStatus' 
      AND Object_ID = Object_ID(N'dbo.Group_Master')
)
BEGIN
    ALTER TABLE dbo.Group_Master 
    ADD ApprovalStatus NVARCHAR(100) NULL;
END
GO

-- Alter column OldId to BIGINT NULL (only if column exists)
IF EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = N'OldId' 
      AND Object_ID = Object_ID(N'dbo.unfyd_Approval_Temp_Mst')
)
BEGIN
    ALTER TABLE dbo.unfyd_Approval_Temp_Mst 
    ALTER COLUMN OldId BIGINT NULL;
END
GO
