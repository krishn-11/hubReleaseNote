IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'docid' 
      AND Object_ID = Object_ID(N'unfyd_notification_details')
)
BEGIN
    ALTER TABLE unfyd_notification_details 
    ADD docid BIGINT NULL;
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'IsRead' 
      AND Object_ID = Object_ID(N'unfyd_notification_details')
)
BEGIN
    ALTER TABLE unfyd_notification_details 
    ADD IsRead BIT NULL;
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'ModifiedOnServer' 
      AND Object_ID = Object_ID(N'unfyd_notification_details')
)
BEGIN
    ALTER TABLE unfyd_notification_details 
    ADD ModifiedOnServer DATETIME NULL;
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'ApprovalId' 
      AND Object_ID = Object_ID(N'unfyd_notification_details')
)
BEGIN
    ALTER TABLE unfyd_notification_details 
    ADD ApprovalId BIGINT NULL;
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'Sequence' 
      AND Object_ID = Object_ID(N'unfyd_approvals_user_status')
)
BEGIN
    ALTER TABLE unfyd_approvals_user_status 
    ADD Sequence INT NULL;
END;