

CREATE OR ALTER PROCEDURE [dbo].[usp_UNFYD_Link_Collab_Action_Mapping]
    @FLAG VARCHAR(100)=null,  -- 'INSERT', 'UPDATE', 'DELETE', 'GET'
    @MAPID INT = NULL,
    @ACTIONID INT = NULL,
    @INTERNAL_ACTION BIT = NULL,
    @EXTERNAL_ACTION BIT = NULL,
    @CREATEDBY VARCHAR(32) = NULL,
    @CREATEDDATE DATETIME = NULL,
    @UPDATEDBY VARCHAR(32) = NULL,
    @UPDATEDDATE DATETIME = NULL,
    @ISDELETED BIT = NULL,
    @ISACTIVE BIT = NULL,
    @DELETEDBY VARCHAR(32) = NULL,
    @DELETEDDATE DATETIME = NULL,
	@ACCOUNTID INT = NULL,
	@PROCESSID INT = NULL,
	@COLLABARTORENABLE BIT = NULL,
	@ALLOWINTERNAL BIT = NULL,
	@PUBLICIP	NVARCHAR(50) = '',
	@PRIVATEIP	NVARCHAR(50) = '',
	@BROWSERNAME	NVARCHAR(100) = '',
	@ID BIGINT = '',
	@BROWSERVERSION NVARCHAR(50) = ''
AS
BEGIN
    SET NOCOUNT ON;
		DECLARE @AUDITREFID NVARCHAR(200)
    -- INSERT Operation
    IF @FLAG = 'INSERT'
    BEGIN
        INSERT INTO UNFYD_Link_Collab_Action_Mapping (ACTIONID, INTERNAL_ACTION, EXTERNAL_ACTION, CREATEDBY, CREATEDDATE, ISDELETED, ISACTIVE,AccountId,ProcessId,CollabaratorEnable,AllowInternal)
        VALUES (@ACTIONID, @INTERNAL_ACTION, @EXTERNAL_ACTION, @CREATEDBY, GETDATE(), 0, 1,@ACCOUNTID,@PROCESSID,@COLLABARTORENABLE,@ALLOWINTERNAL);

        SELECT 'Data added successfully' AS MESSAGE;
    END

    -- UPDATE Operation
    IF @FLAG = 'UPDATE'
    BEGIN
        UPDATE UNFYD_Link_Collab_Action_Mapping
        SET ACTIONID = @ACTIONID,
            INTERNAL_ACTION = @INTERNAL_ACTION,
            EXTERNAL_ACTION = @EXTERNAL_ACTION,
            UPDATEDBY = @UPDATEDBY,
            UPDATEDDATE = GETDATE(),
			AllowInternal = @ALLOWINTERNAL,
			CollabaratorEnable = @COLLABARTORENABLE
        WHERE MAPID = @MAPID;

        SELECT 'Data updated successfully' AS MESSAGE;
    END

	IF @FLAG = 'INSERT_UPDATE_INTERNAL'
    BEGIN
		if not exists (select 1 from unfyd_link_config with(nolock) where Tab_Name = 'Collaborator' and AccountId = @ACCOUNTID and (ConfigName = 'Collaborator_Internal_Actions'
		OR ConfigName = 'Collaborator_Internal_Enabled'))
			begin 
			print 'added'
			DECLARE @ActionIds NVARCHAR(MAX);
			DECLARE @InternalAction NVARCHAR(MAX);
			DECLARE @InCollabaratorEnabled NVARCHAR(MAX);

			SELECT @ActionIds = STRING_AGG(ActionID, ',') 
			FROM UNFYD_Link_Collab_Action_Mapping WITH (NOLOCK) 
			WHERE AccountId = @ACCOUNTID AND AllowInternal = 1;

			print @ActionIds

			SELECT TOP 1 @InternalAction = Internal_Action 
			FROM UNFYD_Link_Collab_Action_Mapping WITH (NOLOCK) 
			WHERE AccountId = @ACCOUNTID AND AllowInternal = 1;
			print @InternalAction

			
				INSERT INTO unfyd_link_config (
					CONFIGNAME, CONFIGVALUE, CONTROLTYPE, STATUS, ACCOUNTID, 
					TAB_NAME, CREATEDBY, PROCESSID, PRODUCTID, 
					PUBLICIP, PRIVATEIP, BROWSERNAME, BROWSERVERSION
				)
				VALUES (
					'Collaborator_Internal_Actions', @ActionIds , 'Input', @InternalAction, @ACCOUNTID, 
					'Collaborator', @CREATEDBY,@PROCESSID, 6, 
					@PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION
				),
			   (
					'Collaborator_Internal_Enabled', @InternalAction , 'Input', @InternalAction, @ACCOUNTID, 
					'Collaborator', @CREATEDBY,@PROCESSID, 6, 
					@PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION
				)
				SET @AUDITREFID = NEWID();
				BEGIN
			INSERT INTO UNFYD_MST_AUDIT (
				MODULENAME, ACTIONTYPE, ACTIONVALUE, JSONDATA, REFID,
				ACTIONBY, ACTIONON, PUBLICIP, PRIVATEIP, BROWSERNAME, BROWSERVERSION
			)
			VALUES (
				'LinkConfigManager', 'INSERT', 'New Value',
				CAST((SELECT * FROM unfyd_link_config WITH (NOLOCK) WHERE Id = @ID FOR JSON PATH) AS TEXT),
				@AUDITREFID, @CREATEDBY, GETDATE(),
				@PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION
			)
		END
				if not exists (select 1 from unfyd_link_config with(nolock) where Tab_Name = 'Collaborator' and AccountId = @ACCOUNTID and ConfigName = 'Collaborator_Enabled')
				begin
				SELECT TOP 1 @InCollabaratorEnabled = CollabaratorEnable 
				FROM UNFYD_Link_Collab_Action_Mapping WITH (NOLOCK) 
				WHERE AccountId = @ACCOUNTID AND AllowInternal = 1;

				print @InCollabaratorEnabled

					INSERT INTO unfyd_link_config (
					CONFIGNAME, CONFIGVALUE, CONTROLTYPE, STATUS, ACCOUNTID, 
					TAB_NAME, CREATEDBY, PROCESSID, PRODUCTID, 
					PUBLICIP, PRIVATEIP, BROWSERNAME, BROWSERVERSION
				)
				VALUES (
					'Collaborator_Enabled', @InCollabaratorEnabled , 'Input', @InCollabaratorEnabled, @ACCOUNTID, 
					'Collaborator', @CREATEDBY,@PROCESSID, 6, 
					@PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION
				)
				end
			end
			else
			begin
			print 'updated'
			DECLARE @UpdatedActionIds NVARCHAR(MAX);
			DECLARE @UpdatedInternalAction NVARCHAR(MAX);
			DECLARE @UpdatedInCollabaratorEnabled NVARCHAR(MAX);

			SELECT @UpdatedActionIds = STRING_AGG(ActionID, ',') 
			FROM UNFYD_Link_Collab_Action_Mapping WITH (NOLOCK) 
			WHERE AccountId = @ACCOUNTID AND AllowInternal = 1;

			SELECT TOP 1 @UpdatedInternalAction = Internal_Action 
			FROM UNFYD_Link_Collab_Action_Mapping WITH (NOLOCK) 
			WHERE AccountId = @ACCOUNTID AND AllowInternal = 1;

			

			update unfyd_link_config set ConfigValue = @UpdatedActionIds,Status = @UpdatedInternalAction, ModifiedBy = @UPDATEDBY, ModifiedOn = GETDATE()
			where ConfigName = 'Collaborator_Internal_Actions' and Tab_Name = 'Collaborator' and AccountId = @ACCOUNTID;
			update unfyd_link_config set ConfigValue = @UpdatedInternalAction, Status = @UpdatedInternalAction,ModifiedBy = @UPDATEDBY, ModifiedOn = GETDATE()
			where ConfigName = 'Collaborator_Internal_Enabled' and Tab_Name = 'Collaborator' and AccountId = @ACCOUNTID;
			if exists (select 1 from unfyd_link_config with(nolock) where Tab_Name = 'Collaborator' and AccountId = @ACCOUNTID and ConfigName = 'Collaborator_Enabled')
				begin
				
				SELECT TOP 1 @UpdatedInCollabaratorEnabled = CollabaratorEnable 
				FROM UNFYD_Link_Collab_Action_Mapping WITH (NOLOCK) 
				WHERE AccountId = @ACCOUNTID AND AllowInternal = 1;
				print @UpdatedInCollabaratorEnabled
					update unfyd_link_config set ConfigValue = @UpdatedInCollabaratorEnabled,Status = @UpdatedInCollabaratorEnabled, ModifiedBy = @UPDATEDBY, ModifiedOn = GETDATE()
			        where ConfigName = 'Collaborator_Enabled' and Tab_Name = 'Collaborator' and AccountId = @ACCOUNTID;
				end
			end

			Select 'Data added succesfully' as results;
	END

	IF @FLAG = 'INSERT_UPDATE_EXTERNAL'
    BEGIN
		if not exists (select 1 from unfyd_link_config with(nolock) where Tab_Name = 'Collaborator' and AccountId = @ACCOUNTID and (ConfigName = 'Collaborator_External_Actions'
		OR ConfigName = 'Collaborator_External_Enabled'))
			begin 
			DECLARE @ExActionIds NVARCHAR(MAX);
			DECLARE @ExInternalAction NVARCHAR(MAX);
			DECLARE @ExCollabaratorEnabled NVARCHAR(MAX);

			SELECT @ExActionIds = STRING_AGG(ActionID, ',') 
			FROM UNFYD_Link_Collab_Action_Mapping WITH (NOLOCK) 
			WHERE AccountId = @ACCOUNTID AND AllowInternal = 0;

			SELECT TOP 1 @ExInternalAction = External_Action 
			FROM UNFYD_Link_Collab_Action_Mapping WITH (NOLOCK) 
			WHERE AccountId = @ACCOUNTID AND AllowInternal = 0;

			SELECT TOP 1 @ExCollabaratorEnabled = CollabaratorEnable 
			FROM UNFYD_Link_Collab_Action_Mapping WITH (NOLOCK) 
			WHERE AccountId = @ACCOUNTID AND AllowInternal = 0;


				INSERT INTO unfyd_link_config (
					CONFIGNAME, CONFIGVALUE, CONTROLTYPE, STATUS, ACCOUNTID, 
					TAB_NAME, CREATEDBY, PROCESSID, PRODUCTID, 
					PUBLICIP, PRIVATEIP, BROWSERNAME, BROWSERVERSION
				)
				VALUES (
					'Collaborator_External_Actions', @ExActionIds , 'Input', @ExInternalAction, @ACCOUNTID, 
					'Collaborator', @CREATEDBY,@PROCESSID, 6, 
					@PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION
				),
			   (
					'Collaborator_External_Enabled', @ExInternalAction , 'Input', @ExInternalAction, @ACCOUNTID, 
					'Collaborator', @CREATEDBY,@PROCESSID, 6, 
					@PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION
				)

				if not exists (select 1 from unfyd_link_config with(nolock) where Tab_Name = 'Collaborator' and AccountId = @ACCOUNTID and ConfigName = 'Collaborator_Enabled')
				begin
					INSERT INTO unfyd_link_config (
					CONFIGNAME, CONFIGVALUE, CONTROLTYPE, STATUS, ACCOUNTID, 
					TAB_NAME, CREATEDBY, PROCESSID, PRODUCTID, 
					PUBLICIP, PRIVATEIP, BROWSERNAME, BROWSERVERSION
				)
				VALUES (
					'Collaborator_Enabled', @ExCollabaratorEnabled , 'Input', @InCollabaratorEnabled, @ACCOUNTID, 
					'Collaborator', @CREATEDBY,@PROCESSID, 6, 
					@PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION
				)
				end
			end
			else
			begin
			DECLARE @UpdatedExActionIds NVARCHAR(MAX);
			DECLARE @UpdatedExInternalAction NVARCHAR(MAX);
			DECLARE @UpdatedExCollabaratorEnabled NVARCHAR(MAX);

			SELECT @UpdatedExActionIds = STRING_AGG(ActionID, ',') 
			FROM UNFYD_Link_Collab_Action_Mapping WITH (NOLOCK) 
			WHERE AccountId = @ACCOUNTID AND AllowInternal = 0;

			SELECT TOP 1 @UpdatedExInternalAction = External_Action 
			FROM UNFYD_Link_Collab_Action_Mapping WITH (NOLOCK) 
			WHERE AccountId = @ACCOUNTID AND AllowInternal = 0;

			SELECT TOP 1 @UpdatedExCollabaratorEnabled = CollabaratorEnable 
			FROM UNFYD_Link_Collab_Action_Mapping WITH (NOLOCK) 
			WHERE AccountId = @ACCOUNTID AND AllowInternal = 0;

			update unfyd_link_config set ConfigValue = @UpdatedExActionIds,Status = @UpdatedInternalAction, ModifiedBy = @UPDATEDBY, ModifiedOn = GETDATE()
			where ConfigName = 'Collaborator_External_Actions' and Tab_Name = 'Collaborator' and AccountId = @ACCOUNTID;
			update unfyd_link_config set ConfigValue = @UpdatedExInternalAction, Status = @UpdatedExInternalAction,ModifiedBy = @UPDATEDBY, ModifiedOn = GETDATE()
			where ConfigName = 'Collaborator_External_Enabled' and Tab_Name = 'Collaborator' and AccountId = @ACCOUNTID;
			if exists (select 1 from unfyd_link_config with(nolock) where Tab_Name = 'Collaborator' and AccountId = @ACCOUNTID and ConfigName = 'Collaborator_Enabled')
				begin
					update unfyd_link_config set ConfigValue = @UpdatedExCollabaratorEnabled,Status = @UpdatedExCollabaratorEnabled, ModifiedBy = @UPDATEDBY, ModifiedOn = GETDATE()
			        where ConfigName = 'Collaborator_Enabled' and Tab_Name = 'Collaborator' and AccountId = @ACCOUNTID;
				end
			end
			Select 'Data added succesfully' as results;
	END

    -- DELETE Operation (Soft Delete)
    IF @FLAG = 'DELETE'
    BEGIN
        UPDATE UNFYD_Link_Collab_Action_Mapping
        SET ISDELETED = 1,
            DELETEDBY = @DELETEDBY,
            DELETEDDATE = GETDATE()
        WHERE MAPID = @MAPID;

        SELECT 'Data deleted successfully' AS MESSAGE;
    END

	IF @FLAG = 'DELETE_COLLAB'
    BEGIN

		DECLARE @ExternalActionIds NVARCHAR(MAX);
		DECLARE @InternalActionIds NVARCHAR(MAX);
        DELETE UNFYD_Link_Collab_Action_Mapping
        WHERE MAPID = @MAPID;
		if (@ALLOWINTERNAL = 0)
		begin
		SELECT @ExternalActionIds = STRING_AGG(ActionID, ',') 
			FROM UNFYD_Link_Collab_Action_Mapping WITH (NOLOCK) 
			WHERE AccountId = @ACCOUNTID AND AllowInternal = 0;

			update unfyd_link_config set ConfigValue = @ExternalActionIds, ModifiedBy = @UPDATEDBY, ModifiedOn = GETDATE()
			where ConfigName = 'Collaborator_External_Actions' and Tab_Name = 'Collaborator' and AccountId = @ACCOUNTID;
		end
		else 
		begin
		SELECT @InternalActionIds = STRING_AGG(ActionID, ',') 
			FROM UNFYD_Link_Collab_Action_Mapping WITH (NOLOCK) 
			WHERE AccountId = @ACCOUNTID AND AllowInternal = 1;

			update unfyd_link_config set ConfigValue = @InternalActionIds, ModifiedBy = @UPDATEDBY, ModifiedOn = GETDATE()
			where ConfigName = 'Collaborator_Internal_Actions' and Tab_Name = 'Collaborator' and AccountId = @ACCOUNTID;
		end

        SELECT 'Data deleted successfully' AS MESSAGE;
    END

	IF @FLAG = 'GET_COLLAB'
    BEGIN
		Select ActionID as 'Key',ActionName as 'Value' from UNFYD_Link_CollaboratorActions where IsDeleted = 0 and IsActive = 1;
	END

	IF @FLAG = 'EDIT'
    BEGIN
		Select ULM.MapId,ULM.ActionId,ULM.Internal_Action,ULM.External_Action,ULM.CollabaratorEnable,ULM.AllowInternal,ULC.ActionName from UNFYD_Link_Collab_Action_Mapping ULM 
		inner join UNFYD_Link_CollaboratorActions ULC on ULM.ActionId = ULC.ActionID
		where ULM.IsDeleted = 0 and ULM.IsActive = 1 and ULM.AccountId = @ACCOUNTID and ULM.ProcessId = @PROCESSID;
	END

    -- GET Operation
    IF @FLAG = 'GET'
    BEGIN
        SELECT MAPID, ACTIONID, INTERNAL_ACTION, EXTERNAL_ACTION, CREATEDBY, CREATEDDATE, UPDATEDBY, UPDATEDDATE, ISDELETED, ISACTIVE, DELETEDBY, DELETEDDATE
        FROM UNFYD_Link_Collab_Action_Mapping
        WHERE (@MAPID IS NULL OR MAPID = @MAPID)
        AND (@ISDELETED IS NULL OR ISDELETED = @ISDELETED)
        AND (@ISACTIVE IS NULL OR ISACTIVE = @ISACTIVE);
    END 


	IF @FLAG = 'UPDATE_INTERNAL_ACTIONS'
    BEGIN
	if(@ALLOWINTERNAL is not null)
	begin
		Update UNFYD_Link_Collab_Action_Mapping set CollabaratorEnable = @COLLABARTORENABLE,Internal_Action = @INTERNAL_ACTION, External_Action = @EXTERNAL_ACTION where AccountId = @ACCOUNTID and ProcessId = @PROCESSID and AllowInternal = @ALLOWINTERNAL; 
		SELECT 'Data Updated Sucessfully' as result;
	end
	else
	begin
	Update UNFYD_Link_Collab_Action_Mapping set CollabaratorEnable = @COLLABARTORENABLE where AccountId = @ACCOUNTID and ProcessId = @PROCESSID; 
	SELECT 'Data Updated Sucessfully' as result;
	end
	
	END
END;
GO


