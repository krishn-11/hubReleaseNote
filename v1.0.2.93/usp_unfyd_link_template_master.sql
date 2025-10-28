

CREATE OR ALTER   PROCEDURE [dbo].[usp_unfyd_link_template_master] (
    @ID BIGINT = NULL,
    @TEMPLATENAME NVARCHAR(200) = '',
    @DESCRIPTION NVARCHAR(MAX) = '',
    @ACCOUNTID NVARCHAR(200) = '',
    @IMAGEURL NVARCHAR(200) = '',
    @MESSAGEBODY NVARCHAR(MAX) = '',
    @PROCESSID INT = NULL,
    @CREATEDBY BIGINT = NULL,
    @MODIFIEDBY BIGINT = NULL,
    @ISDELETED BIT = NULL,
    @DELETEDBY BIGINT = NULL,
    @PUBLICIP NVARCHAR(50) = '',
    @PRIVATEIP NVARCHAR(50) = '',
    @BROWSERNAME NVARCHAR(100) = '',
    @BROWSERVERSION NVARCHAR(50) = '',
    @FLAG NVARCHAR(100) = '',
    @MULTIID NVARCHAR(MAX) = '',
	@PRODUCTID  INT = NULL,
	@WRAPPERAPIURL NVARCHAR(MAX) = '',
	@WRAPPERREQUESTFORMAT NVARCHAR(MAX) = '',
	@SUBJECT NVARCHAR(500) = '',
	@CATEGORYTYPE NVARCHAR(100)='',
	@PARAMETERS NVARCHAR(MAX)='',
	@PARAMETERVALUE NVARCHAR(MAX)='',
	@HEADER NVARCHAR(MAX)='',
	@FOOTER NVARCHAR(MAX)='',
	@CONTENT NVARCHAR(MAX)='',
	@TEMPLATEID  BIGINT = NULL,
	@ISSENDASPDF  BIT = NULL,
	@ISEMAILPREFRENCES  BIT = NULL,
	@ATTACHMENTYPES VARCHAR(10)='',
	@ATTACHMENTURL NVARCHAR(MAX)='',
	@PAGE1 NVARCHAR(MAX) = '',
	@PAGE2 NVARCHAR(MAX) = '',
	@ATTACHMENTENABLED  BIT = NULL
	
)
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION
        DECLARE @AUDITREFID NVARCHAR(200);

        IF @FLAG = 'GET'
        BEGIN
            SELECT 
                ROW_NUMBER() OVER(ORDER BY Id DESC) AS 'Sr No',
                Id AS Actionable,
                TemplateName,
                Description,
                --AccountID,
                ImageURL,
                MessageBody
            FROM unfyd_link_template_master
            WHERE IsDeleted = 0 AND Processid = @PROCESSID AND ProductId = @PRODUCTID
            ORDER BY Id DESC;
        END

		If @FLAG = 'GETBYTEMPLATENAME'
		BEGIN
		 SELECT 
                ROW_NUMBER() OVER(ORDER BY Id DESC) AS 'Sr No',
                Id AS Actionable,
                TemplateName,
                Description,
                --AccountID,
                ImageURL,
                MessageBody
            FROM unfyd_link_template_master
            WHERE IsDeleted = 0 AND Processid = 1 AND ProductId = 11 And TemplateName = @TEMPLATENAME
			END

			If @FLAG = 'GETPDFTEMPLATE'
		BEGIN
		 SELECT 
                 Id,
                TemplateName
            FROM unfyd_link_template_master
            WHERE IsDeleted = 0 AND Processid = @PROCESSID AND ProductId = @PRODUCTID And IsSendAsPdf = 1
			END


		IF @FLAG = 'GETLINKTEMPLATES'
        BEGIN
            SELECT 
                Id,
                TemplateName
            FROM unfyd_link_template_master
            WHERE IsDeleted = 0 AND Processid = @PROCESSID AND ProductId = (Select Id from UNFYD_PRODUCTS with(nolock) where ProductName = 'LINK')
            ORDER BY Id DESC;
        END

        IF @FLAG = 'INSERT'
        BEGIN
			
            IF NOT EXISTS (SELECT 1 FROM unfyd_link_template_master WHERE TemplateName = @TEMPLATENAME  AND Processid = @PROCESSID AND ProductId = @PRODUCTID)
            BEGIN
                INSERT INTO unfyd_link_template_master (TemplateName, Description, AccountID, ImageURL, MessageBody, Processid, CreatedBy, CreatedOn, IsDeleted, PublicIP, PrivateIP, BrowserName, BrowserVersion,ProductId,WrapperApiUrl,WrapperRequestFormat,Subject,CategoryType,Parameters,ParameterValue,Header,Footer,Content,TemplateId,IsSendAsPdf,IsEmailPreferences,AttachmentType,AttachmentURL, PAGE1, PAGE2,AttachmentEnabled)
                VALUES (@TEMPLATENAME, @DESCRIPTION, @ACCOUNTID, @IMAGEURL, @MESSAGEBODY, @PROCESSID, @CREATEDBY, GETDATE(), 0, @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION,@PRODUCTID,@WRAPPERAPIURL,@WRAPPERREQUESTFORMAT,@SUBJECT,@CATEGORYTYPE,@PARAMETERS,@PARAMETERVALUE,@HEADER,@FOOTER,@CONTENT,@TEMPLATEID,@ISSENDASPDF,@ISEMAILPREFRENCES,@ATTACHMENTYPES,@ATTACHMENTURL, @PAGE1, @PAGE2,@ATTACHMENTENABLED)

                SET @ID = SCOPE_IDENTITY();
                
                -- Audit
                SET @AUDITREFID = NEWID();
                IF @ID IS NOT NULL
                BEGIN
                    INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
                    VALUES ('LinkTemplates', 'INSERT', 'New Value', CAST((SELECT * FROM unfyd_link_template_master WHERE Id = @ID FOR JSON PATH) AS TEXT), @AUDITREFID, @CREATEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION);
                END

                SELECT 'Data added successfully' AS result, @ID AS Id;
            END
            ELSE
            BEGIN
                SELECT 'Data already exists' AS result, Id,IsDeleted AS 'Status' FROM unfyd_link_template_master WHERE TemplateName = @TEMPLATENAME  AND Processid = @PROCESSID AND ProductId = @PRODUCTID;
		--   UPDATE unfyd_link_template_master
		--		SET TemplateName = @TEMPLATENAME,
		--			Description = @DESCRIPTION,
		--			AccountID = @ACCOUNTID,
		--			ImageURL = @IMAGEURL,
		--			MessageBody = @MESSAGEBODY,
		--			Processid = @PROCESSID,
		--			ModifiedBy = @MODIFIEDBY,
		--			ModifiedOn = GETDATE(),
		--			PublicIP = @PUBLICIP,
		--			PrivateIP = @PRIVATEIP,
		--			BrowserName = @BROWSERNAME,
		--			BrowserVersion = @BROWSERVERSION,
		--			ProductId = @PRODUCTID,
		--			WrapperApiUrl = @WRAPPERAPIURL,
		--			WrapperRequestFormat = @WRAPPERREQUESTFORMAT,
		--			[Subject] = @SUBJECT,
		--			CategoryType =@CATEGORYTYPE,
		--			Parameters = @PARAMETERS,
		--			ParameterValue= @PARAMETERVALUE,
		--			Header=@HEADER,
		--			Footer=@FOOTER,
		--			Content=@CONTENT,
		--			TemplateId = @TEMPLATEID,
		--			IsSendAsPdf = @ISSENDASPDF,
		--			IsEmailPreferences = @ISEMAILPREFRENCES,
		--			AttachmentType = @ATTACHMENTYPES,
		--			AttachmentURL = @ATTACHMENTURL,
		--			AttachmentEnabled = @ATTACHMENTENABLED
					

  --          WHERE TemplateName = @TEMPLATENAME and ProcessId = @PROCESSID AND ProductId = @PRODUCTID

		--SELECT 'Data added successfully' AS result, @ID AS Id;
            END
        END

		IF (@FLAG='UPDATE_URL')
			BEGIN 
				UPDATE unfyd_link_template_master SET ImageUrl = @IMAGEURL, ModifiedOn = GETDATE(), PAGE1=@PAGE1, PAGE2=@PAGE2 	 WHERE  TemplateName=@TEMPLATENAME AND Processid=@PROCESSID
				SELECT 'Data Updated Successfully' AS result
			END

		IF @FLAG = 'EDIT'
        BEGIN
		Select * from unfyd_link_template_master where Id = @ID;
		END

        IF @FLAG = 'UPDATE'
        BEGIN
            SET @AUDITREFID = NEWID();

            -- Audit Old Value
            IF @ID IS NOT NULL
            BEGIN
                INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
                VALUES ('LinkTemplates', 'UPDATE', 'Old Value', CAST((SELECT * FROM unfyd_link_template_master WHERE Id = @ID FOR JSON PATH) AS TEXT), @AUDITREFID, @MODIFIEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION);
            END

            UPDATE unfyd_link_template_master
            SET TemplateName = @TEMPLATENAME,
                Description = @DESCRIPTION,
                AccountID = @ACCOUNTID,
                ImageURL = @IMAGEURL,
                MessageBody = @MESSAGEBODY,
                Processid = @PROCESSID,
                ModifiedBy = @MODIFIEDBY,
                ModifiedOn = GETDATE(),
                PublicIP = @PUBLICIP,
                PrivateIP = @PRIVATEIP,
                BrowserName = @BROWSERNAME,
                BrowserVersion = @BROWSERVERSION,
				ProductId = @PRODUCTID,
				WrapperApiUrl = @WRAPPERAPIURL,
			    WrapperRequestFormat = @WRAPPERREQUESTFORMAT,
			    [Subject] = @SUBJECT,
				CategoryType =@CATEGORYTYPE,
				Parameters = @PARAMETERS,
				ParameterValue= @PARAMETERVALUE,
				Header=@HEADER,
				Footer=@FOOTER,
				Content=@CONTENT,
				TemplateId = @TEMPLATEID,
				IsSendAsPdf = @ISSENDASPDF,
				IsEmailPreferences = @ISEMAILPREFRENCES,
				AttachmentType = @ATTACHMENTYPES,
				AttachmentURL = @ATTACHMENTURL,
				AttachmentEnabled = @ATTACHMENTENABLED
            WHERE Id = @ID;

            -- Audit New Value
            IF @ID IS NOT NULL
            BEGIN
                INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
                VALUES ('LinkTemplates', 'UPDATE', 'New Value', CAST((SELECT * FROM unfyd_link_template_master WHERE Id = @ID FOR JSON PATH) AS TEXT), @AUDITREFID, @MODIFIEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION);
            END

            SELECT 'Data updated successfully' AS result, @ID AS Id;
        END

        IF @FLAG = 'DELETE'
        BEGIN
		DECLARE @ConfigValue NVARCHAR(MAX);

		-- Get TemplateName
		SELECT @TemplateName = TemplateName
		FROM unfyd_link_template_master WITH (NOLOCK)
		WHERE Id = @Id AND IsDeleted = 0;

		PRINT 'TemplateName: ' + @TemplateName;

		-- Get ConfigValue and remove spaces
		SELECT @ConfigValue = STRING_AGG(ConfigValue, ',')
		FROM unfyd_link_config WITH (NOLOCK)
		WHERE Tab_Name = 'Templates' AND ProcessId = @PROCESSID AND ConfigName = 'TemplateArray';

		SET @ConfigValue = REPLACE(@ConfigValue, ' ', '');
		PRINT 'ConfigValue: ' + @ConfigValue;

		-- Check if TemplateName exists in ConfigValue
		IF EXISTS (
			SELECT 1
			FROM STRING_SPLIT(@ConfigValue, ',')
			WHERE value = REPLACE(@TemplateName, ' ', '')  -- compare with space-removed TemplateName
		)
		BEGIN
			PRINT 'true'
			SELECT 'Data mapped in link config manager' AS result;
		END
		ELSE
		BEGIN
			UPDATE unfyd_link_template_master 
					SET IsDeleted = 1, DeletedBy = @DELETEDBY, DeletedOn = GETDATE()
					WHERE Id = @ID;

					SET @AUDITREFID = NEWID();
					IF @ID IS NOT NULL
					BEGIN
						INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
						VALUES ('LinkTemplates', 'DELETE', 'Soft Delete', CAST((SELECT * FROM unfyd_link_template_master WHERE Id = @ID FOR JSON PATH) AS TEXT), @AUDITREFID, @DELETEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION);
					END

					SELECT 'Data deleted successfully' AS result;
		END

        END

        IF @FLAG = 'BULK_DELETE'
        BEGIN
            SET @AUDITREFID = NEWID();

            IF @MULTIID IS NOT NULL
            BEGIN
                UPDATE unfyd_link_template_master
                SET IsDeleted = 1, DeletedBy = @DELETEDBY, DeletedOn = GETDATE()
                WHERE Id IN (SELECT DATA FROM dbo.FN_SPLIT(@MULTIID, ','));

               
                SELECT 'Data deleted successfully' AS result;
            END
        END

		

        IF @FLAG = 'GET_PARAMETERS'
        BEGIN

			WITH ExtractCurlyBraces AS (
				-- Anchor query: Extract the first match
				SELECT 
					MessageBody,
					CAST(CHARINDEX('{{', MessageBody) AS INT) AS StartPos,
					CAST(CHARINDEX('}}', MessageBody) AS INT) AS EndPos,
					CAST(SUBSTRING(MessageBody, CHARINDEX('{{', MessageBody), CHARINDEX('}}', MessageBody) - CHARINDEX('{{', MessageBody) + 2) AS VARCHAR(MAX)) AS Parameter
				FROM 
					unfyd_link_template_master
				WHERE 
					ProductId = @PRODUCTID AND Id = @ID AND Processid = @PROCESSID 
    
				UNION ALL

				-- Recursive query: Extract the next match
				SELECT 
					ec.MessageBody,
					CAST(CHARINDEX('{{', ec.MessageBody, ec.EndPos + 2) AS INT) AS StartPos,
					CAST(CHARINDEX('}}', ec.MessageBody, ec.EndPos + 2) AS INT) AS EndPos,
					CAST(SUBSTRING(ec.MessageBody, CHARINDEX('{{', ec.MessageBody, ec.EndPos + 2), CHARINDEX('}}', ec.MessageBody, ec.EndPos + 2) - CHARINDEX('{{', ec.MessageBody, ec.EndPos + 2) + 2) AS VARCHAR(MAX)) AS Parameter
				FROM 
					ExtractCurlyBraces ec
				WHERE 
					CHARINDEX('{{', ec.MessageBody, ec.EndPos + 2) > 0
					AND CHARINDEX('}}', ec.MessageBody, ec.EndPos + 2) > 0
			)
			SELECT 
				Parameter
			FROM 
				ExtractCurlyBraces
			WHERE 
				Parameter IS NOT NULL;



	END

		IF @FLAG = 'GET_FOR_PITCH'
        BEGIN
		Select * from unfyd_link_template_master where Id = @ID;

					WITH ExtractCurlyBraces AS (
				-- Anchor query: Extract the first match
				SELECT 
					MessageBody,
					CAST(CHARINDEX('{{', MessageBody) AS INT) AS StartPos,
					CAST(CHARINDEX('}}', MessageBody) AS INT) AS EndPos,
					CAST(SUBSTRING(MessageBody, CHARINDEX('{{', MessageBody), CHARINDEX('}}', MessageBody) - CHARINDEX('{{', MessageBody) + 2) AS VARCHAR(MAX)) AS Parameter
				FROM 
					unfyd_link_template_master
				WHERE 
					ProductId = @PRODUCTID AND Id = @ID AND Processid = @PROCESSID 
    
				UNION ALL

				-- Recursive query: Extract the next match
				SELECT 
					ec.MessageBody,
					CAST(CHARINDEX('{{', ec.MessageBody, ec.EndPos + 2) AS INT) AS StartPos,
					CAST(CHARINDEX('}}', ec.MessageBody, ec.EndPos + 2) AS INT) AS EndPos,
					CAST(SUBSTRING(ec.MessageBody, CHARINDEX('{{', ec.MessageBody, ec.EndPos + 2), CHARINDEX('}}', ec.MessageBody, ec.EndPos + 2) - CHARINDEX('{{', ec.MessageBody, ec.EndPos + 2) + 2) AS VARCHAR(MAX)) AS Parameter
				FROM 
					ExtractCurlyBraces ec
				WHERE 
					CHARINDEX('{{', ec.MessageBody, ec.EndPos + 2) > 0
					AND CHARINDEX('}}', ec.MessageBody, ec.EndPos + 2) > 0
			)
			SELECT 
				Parameter
			FROM 
				ExtractCurlyBraces
			WHERE 
				Parameter IS NOT NULL;
		END

		IF @FLAG = 'GET_ALL_FOR_PITCH_BY_ID'
		BEGIN
			SELECT 
				ROW_NUMBER() OVER(ORDER BY ultm.Id DESC) AS [Sr No],
				ultm.Id AS Actionable,
				ultm.TemplateName,
				ultm.Description,
				ultm.Subject,
				ultm.ImageURL,
				ultm.MessageBody,
				ultm.IsSendAsPdf,
				ultm.AttachmentType,
				ultm.AttachmentURL,
				ultm.Processid,
				ultm.PublicIP,
				ultm.PrivateIP,
				ultm.BrowserName,
				ultm.BrowserVersion,
				ultm.WrapperApiUrl AS Apiurl,
				ultm.WrapperRequestFormat AS RequestFormat,
				ultm.Parameters AS Parameters,
				dbo.unfyd_fn_get_template_param(ultm.MessageBody, @PRODUCTID) AS Parameters2,
				(select FileName,UploadURL,Extension  from unfyd_file_upload with(nolock) where IsDeleted = 0 and TemplateId = ultm.Id FOR JSON PATH) as UploadedFile
			FROM unfyd_link_template_master ultm WITH (NOLOCK)
			WHERE ultm.IsDeleted = 0 
			  AND ultm.Processid = @PROCESSID 
			  AND ultm.ProductId = @PRODUCTID
			  AND ultm.Id = @ID
			ORDER BY ultm.Id DESC;
		END

        IF @FLAG = 'GET_ALL_FOR_PITCH'
		BEGIN
			SELECT 
				ROW_NUMBER() OVER(ORDER BY ultm.Id DESC) AS [Sr No],
				ultm.Id AS Actionable,
				ultm.TemplateName,
				ultm.Description,
				ultm.Subject,
				ultm.ImageURL,
				ultm.MessageBody,
				ultm.IsSendAsPdf,
				ultm.AttachmentType,
				ultm.AttachmentURL,
				ultm.TemplateId as AttachmentTemplateId,
				ultm.Processid,
				ultm.PublicIP,
				ultm.PrivateIP,
				ultm.BrowserName,
				ultm.BrowserVersion,
				ultm.WrapperApiUrl AS Apiurl,
				ultm.WrapperRequestFormat AS RequestFormat,
				ultm.Parameters AS Parameters,
				dbo.unfyd_fn_get_template_param(ultm.MessageBody, @PRODUCTID) AS Parameters2,
				(select FileName,UploadURL,Extension from unfyd_file_upload with(nolock) where IsDeleted = 0 and TemplateId = ultm.Id FOR JSON PATH) as UploadedFile
			FROM unfyd_link_template_master ultm WITH (NOLOCK)
			WHERE ultm.IsDeleted = 0 
			  AND ultm.Processid = @PROCESSID 
			  AND ultm.ProductId = @PRODUCTID
			  AND ISNULL(ultm.IsSendAsPdf,0) = 0
			ORDER BY ultm.Id DESC;
		END

		IF @FLAG = 'GETEVENTTEMPLATES'
        BEGIN
            select distinct uen.EventName, uac.TemplateId
			from unfyd_Email_Notification_Account_Config uac with(nolock)
			left join unfyd_Email_Notification uen with(nolock) on uen.Id = uac.EventId
			where uac.ProcessId = @PROCESSID and uac.IsDeleted = 0
        END


		IF(@FLAG = 'ACTIVATE')
BEGIN
    IF EXISTS (
        SELECT 1 
        FROM unfyd_link_template_master WITH (NOLOCK) 
        WHERE TemplateName = @TEMPLATENAME 
          AND IsDeleted = 1     -- ?? Look for deleted templates
          AND ProcessId = @PROCESSID 
          AND ProductId = @PRODUCTID
    ) 
    BEGIN
        -- Activate (set back to 0)
        UPDATE unfyd_link_template_master
        SET IsDeleted = 0,
            ModifiedBy = CAST(@MODIFIEDBY AS INT),
            ModifiedOn = GETDATE(),
            PublicIP = @PUBLICIP
        WHERE TemplateName = @TEMPLATENAME 
          AND IsDeleted = 1
          AND ProcessId = @PROCESSID 
          AND ProductId = @PRODUCTID;

        -- Audit after update
        INSERT INTO unfyd_mst_audit
        (
            ModuleName,
            ActionType,
            ActionValue,
            JsonData,
            RefID,
            ActionBy,
            ActionOn,
            PublicIP,
            PrivateIP,
            BrowserName,
            BrowserVersion
        )
        VALUES
        (
            'TemplateDesign',
            'ACTIVATE',
            'Old Value',
            CAST((
                SELECT *
                FROM unfyd_link_template_master WITH (NOLOCK)
                WHERE TemplateName = @TEMPLATENAME 
                  AND ProcessId = @PROCESSID 
                  AND ProductId = @PRODUCTID
                FOR JSON PATH
            ) AS NVARCHAR(MAX)),
            NEWID(),
            @MODIFIEDBY,
            GETDATE(),
            @PUBLICIP,
            @PRIVATEIP,
            @BROWSERNAME,
            @BROWSERVERSION
        );

        SELECT 'Data added successfully' AS result;
    END
    ELSE
    BEGIN
        SELECT 'Data already enabled' AS result;
    END
END


        COMMIT TRANSACTION
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS ERROR;
        ROLLBACK TRANSACTION;
    END CATCH
END;
GO


