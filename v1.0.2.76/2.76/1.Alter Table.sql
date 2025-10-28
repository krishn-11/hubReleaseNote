


IF NOT EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'unfyd_notification_details'
      AND COLUMN_NAME = 'ApprovalId'
)
BEGIN
    ALTER TABLE unfyd_notification_details ADD ApprovalId BIGINT NULL;
END

IF NOT EXISTS (
    SELECT 1
    FROM sys.columns 
    WHERE Name = N'LevelSequence'
      AND Object_ID = Object_ID(N'unfyd_approvals_user_status')
)
BEGIN
    ALTER TABLE unfyd_approvals_user_status ADD LevelSequence INT NULL;
END


IF EXISTS (
    SELECT 1
    FROM sys.columns 
    WHERE Name = N'Department'
      AND Object_ID = Object_ID(N'unfyd_approval_levels')
)
BEGIN
    ALTER TABLE unfyd_approval_levels ALTER COLUMN Department NVARCHAR(MAX) NULL;
END



IF NOT EXISTS (
    SELECT 1
    FROM sys.columns 
    WHERE Name = N'LevelName'
      AND Object_ID = Object_ID(N'unfyd_approval_levels')
)
BEGIN
    ALTER TABLE unfyd_approval_levels ADD LevelName NVARCHAR(1000) NULL;
END


IF EXISTS (
    SELECT 1
    FROM sys.columns 
    WHERE Name = N'Team'
      AND Object_ID = Object_ID(N'unfyd_approval_levels')
)
BEGIN
    ALTER TABLE unfyd_approval_levels ALTER COLUMN Team NVARCHAR(MAX) NULL;
END


IF NOT EXISTS (
    SELECT 1
    FROM sys.columns 
    WHERE Name = N'IsDefaultLang'
      AND Object_ID = Object_ID(N'unfyd_user_lang_mapping')
)
BEGIN
    ALTER TABLE unfyd_user_lang_mapping ADD IsDefaultLang BIT NULL;
END
