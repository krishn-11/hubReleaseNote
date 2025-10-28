
GO

/****** Object:  StoredProcedure [dbo].[usp_unfyd_prompt_category_master]    Script Date: 17-09-2025 11:04:51 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE OR ALTER PROC [dbo].[usp_unfyd_prompt_category_master]
(
@FLAG NVARCHAR(100) = '',
@ID BIGINT = NULL,
@PROCESSID INT = NULL,
@PRODUCTID INT = NULL,
@CATEGORYNAME VARCHAR(100) = NULL,
@KEY VARCHAR(100) = NULL,
@CREATEDBY NVARCHAR(50) = NULL,
@MODIFIEDBY  NVARCHAR(50) = NULL,
@DELETEDBY  NVARCHAR(50) = NULL,
@PUBLICIP NVARCHAR(100) = NULL,
@PRIVATEIP NVARCHAR(100) = NULL,
@BROWSERNAME NVARCHAR(200) = NULL,
@BROWSERVERSION NVARCHAR(100) = NULL,
@IP nvarchar(100) = null
)

AS
BEGIN
Declare @AuditRefId nvarchar(200)  
IF @FLAG = 'GET'
BEGIN

	SELECT ROW_NUMBER() OVER(ORDER BY PCM.Id  desc) as 'Sr No' ,PCM.[Id] as Actionable,PCM.categoryname [Value],PCM.[key] [Key],
um.[UserName] as 'Created By',
 dbo.[unfyd_fn_adm_getdatetime](PCM.createdOn,@PROCESSID,@PRODUCTID) [Created On],
um1.UserName as 'Modified By',
 dbo.[unfyd_fn_adm_getdatetime](PCM.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On]
	 from unfyd_prompt_category_master PCM  With (NOLOCK)
	 left outer join UserMaster UM With (NOLOCK) ON PCM.createdBy = UM.Id
	 left outer join UserMaster UM1 With (NOLOCK) ON PCM.ModifiedBy = UM1.Id
	 where PCM.ProcessId=@PROCESSID 
	    AND ((PCM.ProductId = @PRODUCTID) OR (PCM.ProductId IS NULL AND @PRODUCTID IS NULL)) 
	    AND PCM.IsDeleted = 0 
	 order by PCM.Id desc

END

IF @FLAG = 'GETBYID'
BEGIN

	SELECT ROW_NUMBER() OVER(ORDER BY PCM.Id  desc) as 'Sr No' ,PCM.[key] as Actionable,PCM.categoryname [Name],PCM.[key] [Key],
um.[UserName] as 'Created By',
 dbo.[unfyd_fn_adm_getdatetime](PCM.createdOn,@PROCESSID,@PRODUCTID) [Created On],
um1.UserName as 'Modified By',
 dbo.[unfyd_fn_adm_getdatetime](PCM.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On]
	 from unfyd_prompt_category_master PCM  With (NOLOCK)
	 left outer join UserMaster UM With (NOLOCK) ON PCM.createdBy = UM.Id
	 left outer join UserMaster UM1 With (NOLOCK) ON PCM.ModifiedBy = UM1.Id
	 where PCM.ProcessId=@PROCESSID 
	    AND ((PCM.ProductId = @PRODUCTID) OR (PCM.ProductId IS NULL AND @PRODUCTID IS NULL)) 
		AND PCM.[Id]=@ID
	    AND PCM.IsDeleted = 0 
	 order by PCM.Id desc

END

IF @FLAG = 'GET_PROMPT_CATEGORY'
BEGIN

	SELECT [Key], [CategoryName] as Value from  unfyd_prompt_category_master where ProcessId = @PROCESSID and ProductId = @PRODUCTID and IsDeleted=0
	 order by Id desc

END



    IF @FLAG = 'INSERT'
    BEGIN
		IF not EXISTS (SELECT 1 FROM [unfyd_prompt_category_master] WITH (NOLOCK)  WHERE categoryname = @CATEGORYNAME and [key] = @KEY and Processid = @PROCESSID and ProductId = @PRODUCTID )  
		BEGIN
        INSERT INTO [dbo].[unfyd_prompt_category_master] 
        (
            [categoryname], 
            [key], 
            [ProcessId], 
            [ProductId],
            [CreatedBy],
            [createdOn]
        )
        VALUES 
        (
            @CATEGORYNAME,
            @KEY,
            @PROCESSID,
            @PRODUCTID,
            @CREATEDBY,
            GETDATE()
        );
		SET @Id = SCOPE_IDENTITY();

			----------AUDIT-----------
			SET @AUDITREFID = NEWID();
			IF ISNULL(@Id,'') != ''
			BEGIN
					insert into unfyd_mst_cia_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
					values('PromptCategory','INSERT','New Value',Cast((SELECT * FROM unfyd_prompt_category_master WITH (NOLOCK) WHERE ID = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@CREATEDBY,GETDATE(),@PUBLICIP,
					@IP,@BROWSERNAME,@BROWSERVERSION)
			END 
		SELECT 'Data added successfully' AS result, @Id as Id from [unfyd_prompt_category_master]  WITH (NOLOCK)  Where Id = @Id;  
		END                    
		ELSE                    
		BEGIN
		Select 'Data already exists' as 'result' , 'Data Exists' as resp ,IsDeleted as 'Status' FROM [unfyd_prompt_category_master] WITH (NOLOCK)   WHERE categoryname = @CATEGORYNAME and Processid = @PROCESSID and ProductId = @PRODUCTID ;
		END
    END

	   
    IF @FLAG = 'UPDATE'
    BEGIN
	SET @AUDITREFID = NEWID();

		----------AUDIT-----------
		IF ISNULL(@KEY,'') != ''
		BEGIN
			insert into unfyd_mst_cia_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
			values('PromptCategory','UPDATE','Old Value',Cast((SELECT * FROM unfyd_prompt_category_master  WITH (NOLOCK) WHERE [key] = @KEY FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
			@IP,@BROWSERNAME,@BROWSERVERSION)
		END 
		----------AUDIT-----------

        UPDATE [dbo].[unfyd_prompt_category_master] 
        SET 
            categoryname = @CATEGORYNAME,
            ProcessId = @PROCESSID,
            ProductId = @PRODUCTID,
            ModifiedBy = @MODIFIEDBY,
            ModifiedOn = GETDATE()
        WHERE [Id] = @ID AND ProductId = @PRODUCTID;

		
		----------AUDIT-----------
		IF ISNULL(@Id,'') != ''
		BEGIN
			insert into unfyd_mst_cia_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
			values('PromptCategory','UPDATE','New Value',Cast((SELECT * FROM unfyd_prompt_category_master WITH (NOLOCK) WHERE [key] = @KEY FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
			@IP,@BROWSERNAME,@BROWSERVERSION)
		END 
		----------AUDIT-----------
        
     		SELECT 'Data updated successfully' AS result;   
    END
    
    IF @FLAG = 'DELETE'
    BEGIN
        UPDATE [dbo].[unfyd_prompt_category_master]  
        SET 
            IsDeleted = 1,
            DeletedBy = @DELETEDBY,
            deletedOn = GETDATE()
        WHERE Id = @ID
            AND IsDeleted = 0;
        	SET @AUDITREFID = NEWID();
			IF ISNULL(@KEY,'') != ''
			BEGIN
				insert into unfyd_mst_cia_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
				values('PromptCategory','DELETE','Soft Delete',Cast((SELECT * FROM unfyd_prompt_category_master WITH (NOLOCK) WHERE [key] = @KEY FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
				@IP,@BROWSERNAME,@BROWSERVERSION)
			END 
        -- Return success message
       	Select 'Data deleted successfully' as result 
    END



	
 IF(@FLAG='ACTIVATE')
BEGIN
	IF EXISTS (SELECT 1 FROM [unfyd_prompt_category_master] WITH (NOLOCK) WHERE categoryname = @CATEGORYNAME and Processid = @PROCESSID and ProductId = @PRODUCTID ) 
	BEGIN
		update [unfyd_prompt_category_master] set IsDeleted = 0,
		PublicIP=@PUBLICIP,PrivateIP = @PRIVATEIP,BrowserName=@BROWSERNAME,BrowserVersion=@BROWSERVERSION,
		DeletedBy=cast(@DELETEDBY as int)
		where categoryname = @CATEGORYNAME and Processid = @PROCESSID and ProductId = @PRODUCTID


					----------AUDIT-----------
					select @Id = Id from [unfyd_prompt_category_master]  WITH (NOLOCK)  where categoryname = @CATEGORYNAME and Processid = @PROCESSID and ProductId = @PRODUCTID
					SET @AUDITREFID = NEWID();
					IF ISNULL(@ID,'') != ''
					BEGIN
						insert into unfyd_mst_cia_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
						values('PromptCategory','ACTIVATE','Old Value',Cast((SELECT * FROM [unfyd_prompt_category_master] WITH (NOLOCK) WHERE ID = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
						@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
					END 
					----------AUDIT-----------


		Select 'Data enabled successfully' as 'result'
	END
	ELSE
	BEGIN
		Select 'Data already enabled' as 'result'
	END
END


END





GO


