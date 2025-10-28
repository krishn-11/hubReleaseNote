IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'Header' 
      AND Object_ID = Object_ID(N'unfyd_link_template_master')
)
BEGIN
    ALTER TABLE unfyd_link_template_master 
    ADD Header NVARCHAR(max) NULL;
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'Footer' 
      AND Object_ID = Object_ID(N'unfyd_link_template_master')
)
BEGIN
    ALTER TABLE unfyd_link_template_master 
    ADD Footer NVARCHAR(max) NULL;
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'Content' 
      AND Object_ID = Object_ID(N'unfyd_link_template_master')
)
BEGIN
    ALTER TABLE unfyd_link_template_master 
    ADD Content NVARCHAR(max) NULL;
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'IsSendAsPdf' 
      AND Object_ID = Object_ID(N'unfyd_link_template_master')
)
BEGIN
    ALTER TABLE unfyd_link_template_master 
    ADD IsSendAsPdf BIT NULL;
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'IsEmailPreferences' 
      AND Object_ID = Object_ID(N'unfyd_link_template_master')
)
BEGIN
    ALTER TABLE unfyd_link_template_master 
    ADD IsEmailPreferences BIT NULL;
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'TemplateId' 
      AND Object_ID = Object_ID(N'unfyd_link_template_master')
)
BEGIN
    ALTER TABLE unfyd_link_template_master 
    ADD TemplateId BIGINT NULL;
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'attachmentType' 
      AND Object_ID = Object_ID(N'unfyd_link_template_master')
)
BEGIN
    ALTER TABLE unfyd_link_template_master 
    ADD attachmentType VARCHAR(10) NULL;
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'AttachmentURL' 
      AND Object_ID = Object_ID(N'unfyd_link_template_master')
)
BEGIN
    ALTER TABLE unfyd_link_template_master 
    ADD AttachmentURL NVARCHAR(max) NULL;
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'Page1' 
      AND Object_ID = Object_ID(N'unfyd_link_template_master')
)
BEGIN
    ALTER TABLE unfyd_link_template_master 
    ADD Page1 NVARCHAR(max) NULL;
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'Page2' 
      AND Object_ID = Object_ID(N'unfyd_link_template_master')
)
BEGIN
    ALTER TABLE unfyd_link_template_master 
    ADD Page2 NVARCHAR(max) NULL;
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'AttachmentEnabled' 
      AND Object_ID = Object_ID(N'unfyd_link_template_master')
)
BEGIN
    ALTER TABLE unfyd_link_template_master 
    ADD AttachmentEnabled BIT NULL;
END;