
	--- Backup of Stored Procedure with Query

	DECLARE @ProcedureName NVARCHAR(MAX) = 'usp_unfyd_adm_users';				 -- Name of the existing procedure
	DECLARE @BackupDate NVARCHAR(MAX) =  FORMAT(GETDATE(), 'dd_MM_yyyy');      -- Name of the backup date
	DECLARE @BackupName NVARCHAR(MAX) = 'usp_unfyd_adm_users_' + @BackupDate;      -- Name of the backup procedure
	DECLARE @SQL NVARCHAR(MAX);

	-- Retrieve the procedure definition
	SELECT @SQL = OBJECT_DEFINITION(OBJECT_ID(@ProcedureName));

	-- Replace the original procedure name with the backup name
	SET @SQL = REPLACE(@SQL, @ProcedureName, @BackupName);

	-- Execute the new script to create the backup procedure
	EXEC sp_executesql @SQL;



	IF NOT EXISTS (
    SELECT 1
    FROM sys.columns
    WHERE Name = N'MPIN'
      AND Object_ID = Object_ID(N'UserMaster')
	)
	BEGIN
		ALTER TABLE UserMaster
		ADD MPIN NVARCHAR(100) NULL;
	END
