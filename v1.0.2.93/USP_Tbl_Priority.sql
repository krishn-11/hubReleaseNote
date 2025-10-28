

CREATE OR ALTER PROCEDURE [dbo].[USP_Tbl_Priority]
	@FLAG VARCHAR(20),
	@ID INT = NULL,
	@PRIORITYID INT = NULL,
	@PRIORITYNAME VARCHAR(20) = NULL,
	@SEVERITY VARCHAR(5) = NULL,
	@SLABREACHTIME NVARCHAR(200) = NULL,
	@UNIT VARCHAR(5) = NULL,
	@ACCOUNTID BIGINT = NULL,
	@CREATEDBY VARCHAR(24) = NULL,
	@MODIFIEDBY VARCHAR(24) = NULL,
	@CREATEDDATE DATETIME = NULL,
	@UPDATEDBY VARCHAR(24) = NULL,
	@UPDATEDDATE DATETIME = NULL,
	@ISACTIVE BIT = NULL,
	@ISDELETED BIT = NULL,
	@DELETEDBY VARCHAR(24) = NULL,
	@DELETEDDATE DATETIME = NULL,
	@PUBLICIP NVARCHAR(100) = NULL,
	@PRIVATEIP NVARCHAR(100) = NULL,
	@BROWSERNAME NVARCHAR(250) = NULL,
	@BROWSERVERSION NVARCHAR(100) = NULL,
	@PROCESSID INT = NULL
AS
BEGIN
	DECLARE @AUDITREFID NVARCHAR(200)
	SET NOCOUNT ON;

	IF @FLAG = 'INSERT'
	BEGIN
		INSERT INTO Tbl_Priority (
			PriorityName, Severity, SLABreachTime, AccountId,
			CreatedBy, CreatedDate, IsActive, IsDeleted,Unit
		)
		VALUES (
			@PRIORITYNAME, @SEVERITY, @SLABREACHTIME, @ACCOUNTID,
			@CREATEDBY, GETDATE(), @ISACTIVE, 0,@UNIT
		)

		SET @ID = SCOPE_IDENTITY();
		SET @AUDITREFID = NEWID();

		IF ISNULL(@PRIORITYID, '') != ''
		BEGIN
			INSERT INTO unfyd_mst_audit (
				ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy,
				ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion
			)
			VALUES (
				'LinkConfigManager', 'INSERT', 'New Value',
				CAST((SELECT * FROM Tbl_Priority WITH (NOLOCK) WHERE PriorityID = @PRIORITYID FOR JSON PATH) AS TEXT),
				@AUDITREFID, @UPDATEDBY, GETDATE(), @PUBLICIP,
				@PRIVATEIP, @BROWSERNAME, @BROWSERVERSION
			)
		END
	END

	IF @FLAG = 'UPDATE'
	BEGIN
		SET @AUDITREFID = NEWID();

		-- AUDIT OLD VALUE
		IF ISNULL(@PRIORITYID, '') != ''
		BEGIN
			INSERT INTO unfyd_mst_audit (
				ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy,
				ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion
			)
			VALUES (
				'LinkConfigManager', 'UPDATE', 'Old Value',
				CAST((SELECT * FROM Tbl_Priority WITH (NOLOCK) WHERE PriorityID = @PRIORITYID FOR JSON PATH) AS TEXT),
				@AUDITREFID, @UPDATEDBY, GETDATE(), @PUBLICIP,
				@PRIVATEIP, @BROWSERNAME, @BROWSERVERSION
			)
		END

		-- ACTUAL UPDATE
		UPDATE Tbl_Priority
		SET 
			PriorityName = @PRIORITYNAME,
			Severity = @SEVERITY,
			SLABreachTime = @SLABREACHTIME,
			AccountId = @ACCOUNTID,
			UpdatedBy = @MODIFIEDBY,
			UpdatedDate = GETDATE(),
			Unit = @UNIT,
			IsActive = @ISACTIVE
		WHERE PriorityID = @PRIORITYID AND IsDeleted = 0

		-- AUDIT NEW VALUE
		IF ISNULL(@PRIORITYID, '') != ''
		BEGIN
			INSERT INTO unfyd_mst_audit (
				ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy,
				ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion
			)
			VALUES (
				'LinkConfigManager', 'UPDATE', 'New Value',
				CAST((SELECT * FROM Tbl_Priority WITH (NOLOCK) WHERE PriorityID = @PRIORITYID FOR JSON PATH) AS TEXT),
				@AUDITREFID, @CREATEDBY, GETDATE(), @PUBLICIP,
				@PRIVATEIP, @BROWSERNAME, @BROWSERVERSION
			)
		END
	END

	IF @FLAG = 'DELETE'
	BEGIN
		UPDATE Tbl_Priority
		SET 
			IsDeleted = 1,
			DeletedBy = @DELETEDBY,
			DeletedDate = GETDATE()
		WHERE PriorityID = @PRIORITYID

		SET @AUDITREFID = NEWID();

		IF ISNULL(@PRIORITYID, '') != ''
		BEGIN
			INSERT INTO unfyd_mst_audit (
				ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy,
				ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion
			)
			VALUES (
				'LinkConfigManager', 'Soft DELETE', 'Old Value',
				CAST((SELECT * FROM Tbl_Priority WITH (NOLOCK) WHERE PriorityID = @PRIORITYID FOR JSON PATH) AS TEXT),
				@AUDITREFID, @DELETEDBY, GETDATE(), @PUBLICIP,
				@PRIVATEIP, @BROWSERNAME, @BROWSERVERSION
			)
		END
	END

	IF @FLAG = 'GET'
	BEGIN
		SELECT * FROM Tbl_Priority WITH (NOLOCK)
		WHERE IsDeleted = 0 AND (@ACCOUNTID IS NULL OR AccountId = @ACCOUNTID)
	END

	IF @FLAG = 'EDIT'
	BEGIN
		SELECT * FROM Tbl_Priority WITH (NOLOCK)
		WHERE IsDeleted = 0 AND AccountId = @ACCOUNTID;
	END

	IF @FLAG = 'GETBYID'
	BEGIN
		SELECT * FROM Tbl_Priority WITH (NOLOCK)
		WHERE PriorityID = @PRIORITYID AND IsDeleted = 0
	END

	IF @FLAG = 'ACTIVATE'
	BEGIN
		UPDATE Tbl_Priority
		SET 
			IsActive = 1,
			UpdatedBy = @UPDATEDBY,
			UpdatedDate = GETDATE()
		WHERE PriorityID = @PRIORITYID AND IsDeleted = 0
	END
END
GO


