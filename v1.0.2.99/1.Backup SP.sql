
	--- Backup of Stored Procedure with Query

	DECLARE @ProcedureName NVARCHAR(MAX) = 'GetUserDetails';				 -- Name of the existing procedure
	DECLARE @BackupDate NVARCHAR(MAX) =  FORMAT(GETDATE(), 'dd_MM_yyyy');      -- Name of the backup date
	DECLARE @BackupName NVARCHAR(MAX) = 'GetUserDetails_' + @BackupDate;      -- Name of the backup procedure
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
    WHERE Name = N'RetryConfig'
      AND Object_ID = Object_ID(N'unfyd_task_group')
)
BEGIN
    ALTER TABLE unfyd_task_group
    ADD RetryConfig NVARCHAR(MAX) NULL;
END
