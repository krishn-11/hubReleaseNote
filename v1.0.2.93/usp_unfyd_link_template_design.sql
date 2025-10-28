

CREATE OR ALTER PROCEDURE [dbo].[usp_unfyd_link_template_design](
@ID int = NULL,
@TEMPLATENAME nvarchar(200) = '',
@DESCRIPTION  NVARCHAR(MAX) = '',
@TEMPLATETYPE  NVARCHAR(200) = '',
@MESSAGEBODY NVARCHAR(MAX) = '',
@PROCESSID	INT = NULL,
@PRODUCTID	INT = NULL,
@CREATEDBY	BIGINT = NULL,
@MODIFIEDBY	BIGINT = NULL,
@ISDELETED	BIT = NULL,
@DELETEDBY	BIGINT = NULL,
@PUBLICIP	NVARCHAR(50) = '',
@PRIVATEIP	NVARCHAR(50) = '',
@BROWSERNAME	NVARCHAR(100) = '',
@BROWSERVERSION NVARCHAR(50) = '',
@FLAG NVARCHAR(100) = '',
@MULTIID NVARCHAR(max) = '',
@SUBJECT NVARCHAR(200) = '',
@IMAGEURL NVARCHAR(MAX)='',
@PARAMETERS NVARCHAR(MAX)='',
@PARAMETERVALUE NVARCHAR(MAX)='',
@HEADER NVARCHAR(MAX)='',
@FOOTER NVARCHAR(MAX)='',
@CONTENT NVARCHAR(MAX)='',
@PAGE1 NVARCHAR(MAX) = '',
@PAGE2 NVARCHAR(MAX) = ''
)
AS
BEGIN
	BEGIN TRY
		BEGIN TRANSACTION
		Declare @AUDITREFID nvarchar(200);

		IF @FLAG = 'GET'
		BEGIN

			SELECT ROW_NUMBER() OVER(ORDER BY UTD.Id  desc) as 'Sr No' ,UTD.id as Actionable,
			TemplateName as 'Template Name',Subject,Description,TemplateType as 'Template Type',MessageBody as 'Message Body',ImageUrl as 'ImageURL',
			um.[UserName] as 'Created By',
			 dbo.[unfyd_fn_adm_getdatetime](UTD.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
			um1.UserName as 'Modified By',
			 dbo.[unfyd_fn_adm_getdatetime](UTD.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On]
			 from unfyd_link_template_design UTD  With (NOLOCK)
			 left outer join UserMaster UM With (NOLOCK) ON UTD.CreatedBy = UM.Id
			 left outer join UserMaster UM1 With (NOLOCK) ON UTD.ModifiedBy = UM1.Id
			 where UTD.IsDeleted = 0 and UTD.ProcessId = @PROCESSID
			 order by UTD.Id desc
		END

		IF @FLAG = 'GET_SIGNATURE'
		BEGIN

			SELECT UTD.id as TemplateId,
			TemplateName,Subject,Description,TemplateType,MessageBody
			 from unfyd_link_template_design UTD  With (NOLOCK)
			 where UTD.IsDeleted = 0 and UTD.ProcessId = @PROCESSID and TemplateType = 'Signature Template'
			 order by UTD.Id desc
		END

		IF @FLAG = 'INSERT'
        BEGIN
			IF @HEADER IS NOT NULL OR @HEADER <> ''
			BEGIN 
				IF NOT EXISTS(SELECT 1 FROM unfyd_link_template_design WITH (NOLOCK) WHERE TemplateName = @TEMPLATENAME and ProcessId = @PROCESSID)
				BEGIN
					INSERT INTO unfyd_link_template_design (TemplateName, Description, TemplateType, MessageBody, ProcessId, CreatedBy, CreatedOn, IsDeleted, PublicIP, PrivateIP, BrowserName, BrowserVersion,Subject, ImageUrl,Parameters,ParameterValue,Header,Footer,Content)
					VALUES (@TEMPLATENAME, @DESCRIPTION, @TEMPLATETYPE, @MESSAGEBODY, @PROCESSID, @CREATEDBY, GETDATE(), 0, @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION,@SUBJECT, @IMAGEURL,@PARAMETERS,@PARAMETERVALUE,@HEADER,@FOOTER,@CONTENT)

					SET @ID = SCOPE_IDENTITY();
                
					----------AUDIT-----------
					SET @AUDITREFID = NEWID();
					IF ISNULL(@ID, '') != ''
					BEGIN
						INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
						VALUES ('TemplateDesign', 'INSERT', 'New Value', CAST((SELECT * FROM unfyd_link_template_design WITH (NOLOCK) WHERE Id = CAST(@ID AS bigint) FOR JSON PATH) AS TEXT), @AUDITREFID, @CREATEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
					END
					----------AUDIT-----------
                
					SELECT 'Data added successfully' AS result, @ID AS Id;
				END
				ELSE
				BEGIN
					SELECT 'Data already exists' AS result, Id, IsDeleted AS 'Status' FROM unfyd_link_template_design WITH (NOLOCK) WHERE TemplateName = @TEMPLATENAME AND ProcessId = @PROCESSID;
					--UPDATE unfyd_link_template_design 
					--SET TemplateName = @TEMPLATENAME,
					--	Description = @DESCRIPTION,
					--	TemplateType = @TEMPLATETYPE,
					--	Subject = @SUBJECT,
					--	MessageBody = @MESSAGEBODY,
					--	ProcessId = @PROCESSID,
					--	ModifiedBy = @MODIFIEDBY,
					--	ModifiedOn = GETDATE(),
					--	PublicIP = @PUBLICIP,
					--	PrivateIP = @PRIVATEIP,
					--	BrowserName = @BROWSERNAME,
					--	BrowserVersion = @BROWSERVERSION,
					--	Parameters = @PARAMETERS,
					--	ParameterValue= @PARAMETERVALUE,
					--	Header=@HEADER,
					--	Footer=@FOOTER,
					--	Content=@CONTENT
					--WHERE TemplateName = @TEMPLATENAME and Processid= @PROCESSID
				END
			END
			
			ELSE
			BEGIN 
				IF NOT EXISTS(SELECT 1 FROM unfyd_link_template_design WITH (NOLOCK) WHERE TemplateName = @TEMPLATENAME  and ProcessId = @PROCESSID)
				BEGIN
					INSERT INTO unfyd_link_template_design (TemplateName, Description, TemplateType, MessageBody, ProcessId, CreatedBy, CreatedOn, IsDeleted, PublicIP, PrivateIP, BrowserName, BrowserVersion,Subject, ImageUrl,Parameters,ParameterValue)
					VALUES (@TEMPLATENAME, @DESCRIPTION, @TEMPLATETYPE, @MESSAGEBODY, @PROCESSID, @CREATEDBY, GETDATE(), 0, @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION,@SUBJECT, @IMAGEURL,@PARAMETERS,@PARAMETERVALUE)

					SET @ID = SCOPE_IDENTITY();
                
					----------AUDIT-----------
					SET @AUDITREFID = NEWID();
					IF ISNULL(@ID, '') != ''
					BEGIN
						INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
						VALUES ('TemplateDesign', 'INSERT', 'New Value', CAST((SELECT * FROM unfyd_link_template_design WITH (NOLOCK) WHERE Id = CAST(@ID AS bigint) FOR JSON PATH) AS TEXT), @AUDITREFID, @CREATEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
					END
					----------AUDIT-----------
                
					SELECT 'Data added successfully' AS result, @ID AS Id;
				END
				ELSE
				BEGIN
					SELECT 'Data already exists' AS result, Id, IsDeleted AS 'Status' FROM unfyd_link_template_design WITH (NOLOCK) WHERE TemplateName = @TEMPLATENAME  and ProcessId = @PROCESSID;
					--UPDATE unfyd_link_template_design 
					--SET TemplateName = @TEMPLATENAME,
					--	Description = @DESCRIPTION,
					--	TemplateType = @TEMPLATETYPE,
					--	Subject = @SUBJECT,
					--	MessageBody = @MESSAGEBODY,
					--	ProcessId = @PROCESSID,
					--	ModifiedBy = @MODIFIEDBY,
					--	ModifiedOn = GETDATE(),
					--	PublicIP = @PUBLICIP,
					--	PrivateIP = @PRIVATEIP,
					--	BrowserName = @BROWSERNAME,
					--	BrowserVersion = @BROWSERVERSION,
					--	Parameters = @PARAMETERS,
					--	ParameterValue= @PARAMETERVALUE					
					--WHERE TemplateName = @TEMPLATENAME and Processid= @PROCESSID
				END
			END
        END

		IF @FLAG = 'UPDATE'
			BEGIN
				-- Set up a new audit reference ID
				SET @AUDITREFID = NEWID();

				-- Record the old values in the audit table
				----------AUDIT-----------
				IF ISNULL(@ID, '') != ''
				BEGIN
					INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
					VALUES ('TemplateDesign', 'UPDATE', 'Old Value', CAST((SELECT * FROM unfyd_link_template_design WITH (NOLOCK) WHERE Id = CAST(@ID AS bigint) FOR JSON PATH) AS TEXT), @AUDITREFID, @MODIFIEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
				END
				----------AUDIT-----------

				-- Update the record in the unfyd_link_template_design table
				UPDATE unfyd_link_template_design 
				SET TemplateName = @TEMPLATENAME,
					Description = @DESCRIPTION,
					TemplateType = @TEMPLATETYPE,
					Subject = @SUBJECT,
					MessageBody = @MESSAGEBODY,
					ProcessId = @PROCESSID,
					ModifiedBy = @MODIFIEDBY,
					ModifiedOn = GETDATE(),
					PublicIP = @PUBLICIP,
					PrivateIP = @PRIVATEIP,
					BrowserName = @BROWSERNAME,
					BrowserVersion = @BROWSERVERSION,
					Parameters = @PARAMETERS,
					ParameterValue= @PARAMETERVALUE,
					Header=@HEADER,
					Footer=@FOOTER,
					Content=@CONTENT
				WHERE Id = @ID;

				-- Record the new values in the audit table
				IF ISNULL(@ID, '') != ''
				BEGIN
					INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
					VALUES ('TemplateDesign', 'UPDATE', 'New Value', CAST((SELECT * FROM unfyd_link_template_design WITH (NOLOCK) WHERE Id = CAST(@ID AS bigint) FOR JSON PATH) AS TEXT), @AUDITREFID, @MODIFIEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
				END

				-- Return a success message
				SELECT 'Data updated successfully' AS result;
			END

			IF @FLAG = 'EDIT'
				BEGIN
					SELECT * FROM unfyd_link_template_design with(nolock) WHERE IsDeleted = 0 and Id = @ID;
				END


			IF @FLAG ='DELETE'
			BEGIN
				UPDATE unfyd_link_template_design SET IsDeleted = 1,DeletedBy = @DELETEDBY,DeletedOn = GETDATE()
				 WHERE id = @ID 
				 SET @AUDITREFID = NEWID();
								IF ISNULL(@ID,'') != ''
								BEGIN
									insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
									values('TemplateDesign','DELETE','Soft Delete',Cast((SELECT * FROM unfyd_link_template_design WITH (NOLOCK) WHERE Id = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
									@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
								END 
				  SELECT 'Data deleted successfully' AS result;
			END

			IF @FLAG = 'BULK_DELETE'
			BEGIN
				SET @AUDITREFID = NEWID();
					IF ISNULL(@multiid,'') != '' 

				UPDATE unfyd_link_template_design SET IsDeleted = 1,DeletedBy = @DELETEDBY,DeletedOn = GETDATE(),PublicIP = @PUBLICIP
				WHERE id in (SELECT DATA FROM dbo.FN_SPLIT(@MULTIID,','))

					insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
					values('TemplateDesign','BULK DELETE','Soft Delete',Cast((SELECT * FROM unfyd_link_template_design WITH (NOLOCK) WHERE ID IN (SELECT DATA FROM dbo.FN_SPLIT(@multiid,','))FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
					@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)

				SELECT 'Data deleted successfully' as result;
			END

			IF (@FLAG='UPDATE_URL')
			BEGIN 
				UPDATE unfyd_link_template_design SET ImageUrl = @IMAGEURL, ModifiedOn = GETDATE(), PAGE1=@PAGE1, PAGE2=@PAGE2 WHERE  TemplateName=@TEMPLATENAME AND Processid=@PROCESSID
				SELECT 'Data Updated Successfully' AS result
			END

			--IF(@FLAG='ACTIVATE')
			--BEGIN
			--	IF EXISTS (SELECT 1 FROM unfyd_link_template_design With (NOLOCK) WHERE ProcessId = @PROCESSID and TemplateName = @TEMPLATENAME  ) 
			--	BEGIN
			--		update unfyd_link_template_design set  IsDeleted = 0, 	
			--		ModifiedBy=cast(@MODIFIEDBY as int), ModifiedOn=getdate(),PublicIP = @PUBLICIP
			--		where TemplateName = @TEMPLATENAME  and ProcessId = @PROCESSID
			--		set @ID = (select Id from unfyd_link_template_design with (nolock)  where TemplateName = @TEMPLATENAME And ProcessId = @PROCESSID)
			--				----------AUDIT-----------
			--						SET @AUDITREFID = NEWID();
			--						IF ISNULL(@ID,'') != ''
			--						BEGIN
			--							insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
			--							values('TemplateDesign','ACTIVATE','Old Value',Cast((SELECT * FROM unfyd_link_template_design WITH (NOLOCK) WHERE Id = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
			--							@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
			--						END 
			--				----------AUDIT-----------


			--		Select 'Data added successfully' as 'result'
			--	END
			--	ELSE
			--	BEGIN
			--		Select 'Data already enabled' as 'result'
			--	END

			--END 
			IF(@FLAG = 'ACTIVATE')
BEGIN
    IF EXISTS (
        SELECT 1 
        FROM unfyd_link_template_design WITH (NOLOCK) 
        WHERE ProcessId = @PROCESSID 
          AND TemplateName = @TEMPLATENAME
    ) 
    BEGIN
        -- ? Update all matching rows
        UPDATE unfyd_link_template_design
        SET IsDeleted = 0,
            ModifiedBy = CAST(@MODIFIEDBY AS INT),
            ModifiedOn = GETDATE(),
            PublicIP = @PUBLICIP
        WHERE TemplateName = @TEMPLATENAME  
          AND ProcessId = @PROCESSID;

        -- ? Audit all matching rows together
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
                FROM unfyd_link_template_design WITH (NOLOCK)
                WHERE TemplateName = @TEMPLATENAME 
                  AND ProcessId = @PROCESSID
                FOR JSON PATH
            ) AS NVARCHAR(MAX)),  -- ? store JSON of all rows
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
		SELECT ERROR_MESSAGE() AS	ERROR
		ROLLBACK TRANSACTION; 
	END CATCH
END
GO


