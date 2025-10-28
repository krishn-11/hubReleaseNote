IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'Reason' 
      AND Object_ID = Object_ID(N'unfyd_adm_login_logout')
)
BEGIN
    ALTER TABLE unfyd_adm_login_logout 
    ADD Reason VARCHAR(200) NULL;
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'IsSuccess' 
      AND Object_ID = Object_ID(N'unfyd_adm_login_logout')
)
BEGIN
    ALTER TABLE unfyd_adm_login_logout 
    ADD IsSuccess BIT NULL;
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'Action' 
      AND Object_ID = Object_ID(N'unfyd_adm_login_logout')
)
BEGIN
    ALTER TABLE unfyd_adm_login_logout 
    ADD Action NVARCHAR(50) NULL;
END;