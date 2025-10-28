

CREATE OR ALTER PROCEDURE [dbo].[usp_unfyd_user_product_mapping] 
(
@ID bigint = NULL,
@PRODUCTID bigint=NULL,
@USERID bigint=NULL,
@ROLEID bigint=NULL,
@ACCESSCONTROLID bigint=NULL,
@STATUS bit=NULL,
@CREATEDBY  BIGINT = NULL,
@MODIFIEDBY  BIGINT = NULL,
@DELETEDBY  BIGINT = NULL,
@PUBLICIP nvarchar(100) = NULL,
@PRIVATEIP nvarchar(100) = NULL,
@BROWSERNAME nvarchar(100)= NULL,
@BROWSERVERSION nvarchar(100)= NULL,
@FLAG NVARCHAR(100) = '',
@ADMINACCESS NVARCHAR(50) = '',
@LANGUAGECODE NVARCHAR(200) = '',
@ALLOWMOBILEAPP bit=NULL,
@UNIQUEID nvarchar(50)=null,
@PROCESSID int=null
)
AS
  BEGIN

  Declare @AuditRefId nvarchar(200)    

IF @FLAG ='GET'
BEGIN
	 select UH.Id as Actionable ,ProductId,UserId,RoleId,AccessControlId,AdminAccess,
	um.[UserName] as 'Created By',CASE WHEN CAST(UH.CreatedOn AS date) = CAST('1900-01-01' as date) THEN '' ELSE dbo.fngetdateTimeformat(UH.CreatedOn) END  as 'Created On' ,
    um1.UserName as 'Modified By',CASE WHEN CAST(UH.ModifiedOn AS date) = CAST('1900-01-01' as date) THEN '' ELSE dbo.fngetdateTimeformat(UH.ModifiedOn) END  as 'Modified On' 
	from unfyd_user_product_mapping UH  WITH (NOLOCK)
	 LEFT OUTER JOIN UserMaster UM ON UH.CreatedBy = UM.ID
	 LEFT OUTER JOIN UserMaster UM1 ON UH.ModifiedBy = UM1.ID
	 where UH.IsDeleted = 0;
END

IF @FLAG ='EDIT'
BEGIN
     select * from unfyd_user_product_mapping  WITH (NOLOCK) where IsDeleted = 0 and Id = @ID;
END
      
IF @FLAG ='INSERT' 
BEGIN
	IF NOT EXISTS (SELECT 1 FROM unfyd_user_product_mapping WITH (NOLOCK) WHERE  ProductId = @PRODUCTID and UserId=@USERID and RoleId = @ROLEID)
		BEGIN
            INSERT INTO unfyd_user_product_mapping(ProductId,UserId,RoleId,AccessControlId,AllowMobileApp,status,CreatedBy,CreatedOn,IsDeleted,PublicIP,PrivateIP,BrowserName,BrowserVersion,LanguageCode)
			VALUES(@PRODUCTID,@USERID,@ROLEID,@AccessControlId,@ALLOWMOBILEAPP,1,@CREATEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@LANGUAGECODE)	

								
					SET @Id = SCOPE_IDENTITY();
					----------AUDIT-----------
					SET @AUDITREFID = NEWID();
					IF ISNULL(@Id,'') != ''
					BEGIN
							insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
							values('UserRolesPermission','INSERT','New Value',Cast((SELECT PM.Name as 'RoleName',UAC.ControlName,Up.ProductName,ucpm.* FROM unfyd_user_product_mapping ucpm WITH (NOLOCK) 
							left outer join ProfileMaster PM WITH (NOLOCK) on  PM.Id = ucpm.RoleId
							left outer join unfyd_access_controls UAC WITH (NOLOCK) on  UAC.Id = ucpm.AccessControlId
							left outer join UNFYD_PRODUCTS UP WITH (NOLOCK) on  UP.Id = ucpm.ProductId
							WHERE ucpm.Id = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@CREATEDBY,GETDATE(),@PUBLICIP,
							@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
					END 
					----------AUDIT-----------

			
			IF ISNULL(@ADMINACCESS,'')  != ''
			BEGIN
																	
										----------AUDIT-----------
										select @ID = Id from unfyd_user_product_mapping where RoleId = @ROLEID AND UserId = @USERID AND  AccessControlId = @AccessControlId AND AdminAccess = 1
										IF ISNULL(@ID,'') != ''
										BEGIN
											insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
											values('UserRolesPermission','DELETE','Soft Delete',Cast((SELECT PM.Name as 'RoleName',UAC.ControlName,Up.ProductName,ucpm.* FROM unfyd_user_product_mapping ucpm WITH (NOLOCK) 
											left outer join ProfileMaster PM WITH (NOLOCK) on  PM.Id = ucpm.RoleId
											left outer join unfyd_access_controls UAC WITH (NOLOCK) on  UAC.Id = ucpm.AccessControlId
											left outer join UNFYD_PRODUCTS UP WITH (NOLOCK) on  UP.Id = ucpm.ProductId
											WHERE ucpm.Id = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
											@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)				
										END 
										--------------------------
				DELETE FROM unfyd_user_product_mapping WHERE 
				RoleId = @ROLEID AND UserId = @USERID AND  AccessControlId = @AccessControlId AND AdminAccess = 1

				INSERT INTO unfyd_user_product_mapping(ProductId,UserId,RoleId,AccessControlId,AllowMobileApp,AdminAccess,status,CreatedBy,CreatedOn,IsDeleted,PublicIP,PrivateIP,BrowserName,BrowserVersion,LanguageCode)
				SELECT data,@USERID,@ROLEID,@AccessControlId,@ALLOWMOBILEAPP,1,1,@CREATEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@LANGUAGECODE
				FROM dbo.fn_split(@ADMINACCESS,',')

							----------AUDIT-----------
							IF ISNULL(@USERID,'') != ''
							BEGIN
									insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
									values('UserRolesPermission','INSERT','New Value',Cast((SELECT PM.Name as 'RoleName',UAC.ControlName,Up.ProductName,ucpm.* FROM unfyd_user_product_mapping ucpm WITH (NOLOCK) 
									left outer join ProfileMaster PM WITH (NOLOCK) on  PM.Id = ucpm.RoleId
									left outer join unfyd_access_controls UAC WITH (NOLOCK) on  UAC.Id = ucpm.AccessControlId
									left outer join UNFYD_PRODUCTS UP WITH (NOLOCK) on  UP.Id = ucpm.ProductId
									WHERE ucpm.UserId = CAST(@USERID as bigint) FOR JSON PATH) as text),@AUDITREFID,@CREATEDBY,GETDATE(),@PUBLICIP,
									@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
							END 
							----------AUDIT-----------
			END
			ELSE
			BEGIN

										----------AUDIT-----------
										select @ID = Id from unfyd_user_product_mapping where RoleId = @ROLEID AND UserId = @USERID AND  AccessControlId = @AccessControlId AND AdminAccess = 1
										IF ISNULL(@ID,'') != ''
										BEGIN
											insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
											values('UserRolesPermission','DELETE','Soft Delete',Cast((SELECT PM.Name as 'RoleName',UAC.ControlName,Up.ProductName,ucpm.* FROM unfyd_user_product_mapping ucpm WITH (NOLOCK) 
											left outer join ProfileMaster PM WITH (NOLOCK) on  PM.Id = ucpm.RoleId
											left outer join unfyd_access_controls UAC WITH (NOLOCK) on  UAC.Id = ucpm.AccessControlId
											left outer join UNFYD_PRODUCTS UP WITH (NOLOCK) on  UP.Id = ucpm.ProductId
											WHERE ucpm.Id = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
											@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)				
										END 
										--------------------------

				DELETE FROM unfyd_user_product_mapping WHERE 
				RoleId = @ROLEID AND UserId = @USERID AND  AccessControlId = @AccessControlId AND AdminAccess = 1
			END

			SELECT    'Data added successfully' AS result;
		END
		ELSE
		BEGIN
			SELECT    'Data already exists' AS result 
		END
END

IF @FLAG ='UPDATE' 
BEGIN
	IF  EXISTS (SELECT 1 FROM unfyd_user_product_mapping WHERE Id = @ID)
	BEGIN

		SET @AUDITREFID = NEWID();

				----------AUDIT-----------
				IF ISNULL(@ID,'') != ''
				BEGIN
					insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
					values('UserRolesPermission','UPDATE','Old Value',Cast((SELECT * FROM unfyd_user_product_mapping  WITH (NOLOCK) WHERE Id = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
					@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
				END 
				----------AUDIT-----------

		UPDATE unfyd_user_product_mapping SET ProductId=@PRODUCTID,UserId=@USERID,RoleId=@ROLEID,AccessControlId=@AccessControlId,AllowMobileApp = @ALLOWMOBILEAPP,status=1,ModifiedBy=@MODIFIEDBY,ModifiedOn=getdate(),LanguageCode=@LANGUAGECODE
		WHERE  id= @ID

				----------AUDIT-----------
				IF ISNULL(@Id,'') != ''
				BEGIN
					insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
					values('UserRolesPermission','UPDATE','New Value',Cast((SELECT * FROM unfyd_user_product_mapping WITH (NOLOCK) WHERE Id = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
					@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
				END 
				----------AUDIT-----------

	--	select @ROLEID = RoleId,@USERID = UserId,@AccessControlId = AccessControlId  from unfyd_user_product_mapping where id = @ID
		IF ISNULL(@ADMINACCESS,'')  != ''
		BEGIN
			select @ROLEID = RoleId,@USERID = UserId,@AccessControlId = AccessControlId 
			from unfyd_user_product_mapping where id = @ID

			DELETE FROM unfyd_user_product_mapping WHERE 
			RoleId = @ROLEID AND UserId = @USERID AND  AccessControlId = @AccessControlId AND AdminAccess = 1

			INSERT INTO unfyd_user_product_mapping(ProductId,UserId,RoleId,AccessControlId,AllowMobileApp,AdminAccess,status,CreatedBy,CreatedOn,IsDeleted,PublicIP,PrivateIP,BrowserName,BrowserVersion,LanguageCode)
			SELECT data,@USERID,@ROLEID,@AccessControlId,@ALLOWMOBILEAPP,1,1,@CREATEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@LANGUAGECODE
			FROM dbo.fn_split(@ADMINACCESS,',')
		END
		ELSE
		BEGIN
			DELETE FROM unfyd_user_product_mapping WHERE 
			RoleId = @ROLEID AND UserId = @USERID AND  AccessControlId = @AccessControlId AND AdminAccess = 1
		END

		SELECT 'Data updated successfully' AS result;
	END
	
END

IF @FLAG ='DELETE'
BEGIN
	Delete from unfyd_user_product_mapping WHERE ID = @ID 

	SELECT    'Data deleted successfully' AS result;
END

IF @FLAG = 'GET_USER_PRODUCT'
BEGIN
 
   SELECT @ADMINACCESS = STRING_AGG(ProductId,',') FROM unfyd_user_product_mapping WITH (NOLOCK) WHERE UserId = @USERID and AdminAccess = 1
	SELECT upm.Id,upm.ProductId,upm.UserId,upm.RoleId,upm.AccessControlId,upm.Status,@ADMINACCESS AS AdminAccess,upm.LanguageCode,upm.AllowMobileApp,
	upm.DeletedOn,upm.DeletedBy,upm.CreatedOn,upm.CreatedBy,upm.ModifiedBy,upm.ModifiedOn,upm.PublicIP,upm.PrivateIP,upm.BrowserName,upm.BrowserVersion,
    (SELECT ulm.Id, ulm.UserId,ulm.AccessControlId,ulm.AccountId,ulm.AccountName,ulm.IsDefault,ulm.ProductId FROM unfyd_user_link_acc_map ulm WITH (NOLOCK) 
        WHERE ulm.UserId = @USERID FOR JSON PATH ) AS LinkedAccounts FROM unfyd_user_product_mapping upm WITH (NOLOCK)
				WHERE upm.UserId = @USERID AND ISNULL(upm.AdminAccess, '') = '';

END

IF @FLAG = 'DELETE_PRODUCT_MAPPING'
BEGIN	
	SELECT * FROM unfyd_user_product_mapping WHERE UserId = @USERID AND ProductId = @PRODUCTID
END

IF @FLAG = 'ROLES'
BEGIN	
	SELECT * FROM ProfileMaster WITH(NOLOCK)
END


IF @FLAG = 'ACCESSCONTROLNAME'
BEGIN	
	SELECT Id, ControlName FROM unfyd_access_controls WITH(NOLOCK) where ProcessId = @PROCESSID;
END

END



GO


