
	--- Backup of Stored Procedure with Query

	DECLARE @ProcedureName NVARCHAR(MAX) = 'usp_unfyd_notification_details';				 -- Name of the existing procedure
	DECLARE @BackupDate NVARCHAR(MAX) =  FORMAT(GETDATE(), 'dd_MM_yyyy');      -- Name of the backup date
	DECLARE @BackupName NVARCHAR(MAX) = 'usp_unfyd_notification_details_' + @BackupDate;      -- Name of the backup procedure
	DECLARE @SQL NVARCHAR(MAX);

	-- Retrieve the procedure definition
	SELECT @SQL = OBJECT_DEFINITION(OBJECT_ID(@ProcedureName));

	-- Replace the original procedure name with the backup name
	SET @SQL = REPLACE(@SQL, @ProcedureName, @BackupName);

	-- Execute the new script to create the backup procedure
	EXEC sp_executesql @SQL;



	
	---Take Backup of Stored Procedure with Query

	DECLARE @ProcedureName3 NVARCHAR(MAX) = 'usp_unfyd_Approval_Temp_Mst';				 -- Name of the existing procedure
	DECLARE @BackupDate3 NVARCHAR(MAX) =  FORMAT(GETDATE(), 'dd_MM_yyyy');      -- Name of the backup date
	DECLARE @BackupName3 NVARCHAR(MAX) = 'usp_unfyd_Approval_Temp_Mst_' + @BackupDate3;      -- Name of the backup procedure
	DECLARE @SQL3 NVARCHAR(MAX);

	-- Retrieve the procedure definition
	SELECT @SQL3 = OBJECT_DEFINITION(OBJECT_ID(@ProcedureName3));

	-- Replace the original procedure name with the backup name
	SET @SQL3 = REPLACE(@SQL3, @ProcedureName3, @BackupName3);

	-- Execute the new script to create the backup procedure
	EXEC sp_executesql @SQL3;



	
	
	---Take Backup of Stored Procedure with Query

	DECLARE @ProcedureName4 NVARCHAR(MAX) = 'usp_unfyd_approvals';				 -- Name of the existing procedure
	DECLARE @BackupDate4 NVARCHAR(MAX) =  FORMAT(GETDATE(), 'dd_MM_yyyy');      -- Name of the backup date
	DECLARE @BackupName4 NVARCHAR(MAX) = 'usp_unfyd_approvals_' + @BackupDate4;      -- Name of the backup procedure
	DECLARE @SQL4 NVARCHAR(MAX);

	-- Retrieve the procedure definition
	SELECT @SQL4 = OBJECT_DEFINITION(OBJECT_ID(@ProcedureName4));

	-- Replace the original procedure name with the backup name
	SET @SQL4 = REPLACE(@SQL4, @ProcedureName4, @BackupName4);

	-- Execute the new script to create the backup procedure
	EXEC sp_executesql @SQL4;
