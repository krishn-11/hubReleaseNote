IF NOT EXISTS (
    SELECT 1 
    FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_NAME = 'unfyd_api_retry_config' 
      AND COLUMN_NAME = 'RoutingOrchestartionID'
)
BEGIN
    ALTER TABLE [unfyd_api_retry_config] 
    ADD [RoutingOrchestartionID] INT NULL;
END


IF NOT EXISTS (
    SELECT 1 
    FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_NAME = 'unfyd_api_console2' 
      AND COLUMN_NAME = 'RoutingOrchestartionID'
)
BEGIN
    ALTER TABLE [unfyd_api_console2] 
    ADD [RoutingOrchestartionID] INT NULL;
END
