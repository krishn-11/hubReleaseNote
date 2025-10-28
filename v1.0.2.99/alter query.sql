-- 1) Alter ConfigValue column if exists
IF EXISTS (
    SELECT 1
    FROM sys.columns 
    WHERE Name = N'ConfigValue'
      AND Object_ID = Object_ID(N'unfyd_scor_config')
)
BEGIN
    ALTER TABLE unfyd_scor_config 
    ALTER COLUMN ConfigValue VARCHAR(MAX) NULL;
END

-- 2) Add RetryConfig column to unfyd_rpt_api_config if not exists
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns 
    WHERE Name = N'RetryConfig'
      AND Object_ID = Object_ID(N'unfyd_rpt_api_config')
)
BEGIN
    ALTER TABLE unfyd_rpt_api_config 
    ADD RetryConfig NVARCHAR(MAX) NULL;
END

-- 3) Add RetryConfig column to unfyd_common_api_details if not exists
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns 
    WHERE Name = N'RetryConfig'
      AND Object_ID = Object_ID(N'unfyd_common_api_details')
)
BEGIN
    ALTER TABLE unfyd_common_api_details 
    ADD RetryConfig NVARCHAR(MAX) NULL;
END
