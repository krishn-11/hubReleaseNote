IF NOT EXISTS (
    SELECT 1
    FROM sys.columns 
    WHERE Name = N'CreatedOn'
      AND Object_ID = Object_ID(N'unfyd_approvals_user_status')
)
BEGIN
    ALTER TABLE unfyd_approvals_user_status 
    ADD CreatedOn DATETIME NULL;
END


