IF NOT EXISTS (
    SELECT 1
    FROM sys.columns 
    WHERE Name = N'AccountId'
      AND Object_ID = Object_ID(N'unfyd_sla')
)
BEGIN
    ALTER TABLE unfyd_sla 
    ADD AccountId INT NULL;
END
