

CREATE OR ALTER PROCEDURE [dbo].[usp_unfyd_location_map_city] 
(
@ID bigint = NULL,
@ZONEID bigint=NULL,
@STATEID bigint=NULL,
@CITY nvarchar(100)=NULL,
@MAPTO  bigint = Null,
@PROCESSID INT=NULL,
@CREATEDBY  bigint = Null,
@MODIFIEDBY bigint = NULL,
@ISDELETED bit = NULL,
@DELETEDBY  bigint = NULL,
@PUBLICIP nvarchar(100) = NULL,
@PRIVATEIP nvarchar(100) = NULL,
@BROWSERNAME nvarchar(250)= NULL,
@BROWSERVERSION nvarchar(100)= NULL,
@PRODUCTID INT =NULL,
@FLAG NVARCHAR(50) = '',
@PRODUCTJSON nvarchar (Max)=NULL,
@BRANCHID bigint=NULL,
@MULTIID NVARCHAR(MAX) = ''

)
AS
  BEGIN
  Declare @AUDITREFID nvarchar(200)   

  
  BEGIN TRANSACTION;
  SAVE TRANSACTION unfyd_location_map_city;      
  BEGIN TRY

IF @FLAG ='GET'
BEGIN

	select * from   unfyd_location_map_city where isdeleted=0 and StateId=@STATEID and processID=@PROCESSID order by Id desc

END

IF (@FLAG = 'EDIT')
BEGIN   
	select * from unfyd_location_map_city where id=@ID

END



IF @FLAG = 'INSERT' 
BEGIN
 IF NOT EXISTS(SELECT 1 FROM unfyd_location_map_city WHERE ZoneId=@ZONEID and StateID=@STATEID  and City=@CITY  and ProcessId = @PROCESSID)  
    BEGIN
        INSERT INTO unfyd_location_map_city (ZoneId,StateId,City,MapTo,ProcessId, CreatedBy, CreatedOn, IsDeleted, PublicIP, PrivateIP, BrowserName, BrowserVersion)
        VALUES (@ZONEID,@STATEID,@CITY,@MAPTO, @PROCESSID, @CREATEDBY, GETDATE(), 0, @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)	

		 SET @AUDITREFID = NEWID();
			set @ID = SCOPE_IDENTITY();
			BEGIN
					insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
					values('Locationcity','INSERT','New Value',Cast((SELECT * FROM unfyd_location_map_city WITH (NOLOCK) WHERE Id = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@CREATEDBY,GETDATE(),@PUBLICIP,
					@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
				END

        SELECT 'Data added successfully' AS result FROM unfyd_location_map_city WHERE ZoneId=@ZONEID and StateID=@STATEID and City=@CITY and ProcessId = @PROCESSID
    END
ELSE
    BEGIN
        SELECT 'Data already exists' AS result, IsDeleted AS 'Status'  FROM unfyd_location_map_city WHERE ZoneId=@ZONEID and StateID=@STATEID and City=@CITY and ProcessId = @PROCESSID
    END
END

IF @FLAG = 'UPDATE'
BEGIN
            set @AUDITREFID = NEWID();
					IF ISNULL(@Id,'') != ''
						BEGIN
							insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
							values('Locationcity','UPDATE','Old Value',Cast((SELECT * FROM unfyd_location_map_city WITH (NOLOCK) WHERE ID = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
							@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
						END
     
        UPDATE unfyd_location_map_city SET ZoneId=@ZONEID , StateId=@STATEID,City=@CITY,mapTo =@MAPTO, ModifiedBy = @MODIFIEDBY,ModifiedOn = GETDATE()
        WHERE Id = @ID;

		IF ISNULL(@Id,'') != ''
					BEGIN
						insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
						values('Locationcity','UPDATE','New Value',Cast((SELECT * FROM unfyd_location_map_city WITH (NOLOCK) WHERE ID = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
						@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
					END
        SELECT 'Data updated successfully' AS result;
END



IF @FLAG ='DELETE'
BEGIN
	UPDATE unfyd_location_map_city SET IsDeleted = 1,DeletedBy = @DELETEDBY,DeletedOn = GETDATE(),  PublicIP=@PUBLICIP
	WHERE Id = @ID 

	       SET @AUDITREFID = NEWID();
				 IF ISNULL(@Id,'') != ''
					BEGIN
						insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
						values('Locationcity','DELETE','Soft Delete',Cast((SELECT * FROM unfyd_location_map_city WITH (NOLOCK) WHERE Id = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
						@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
					END
	SELECT    'Data deleted successfully' AS result;
END


IF(@FLAG='ACTIVATE')
BEGIN
	IF EXISTS (SELECT 1  FROM unfyd_location_map_city WHERE ZoneId=@ZONEID and StateID=@STATEID and City=@CITY and ProcessId = @PROCESSID) 
	BEGIN
		update unfyd_location_map_city set IsDeleted = 0,PublicIP=@PUBLICIP,
		DeletedBy = @DELETEDBY, DeletedOn = getdate()
		WHERE ZoneId=@ZONEID and StateID=@STATEID and City=@CITY and ProcessId = @PROCESSID

					----------AUDIT-----------
					select @Id = Id from unfyd_location_map_city where ZoneId=@ZONEID and StateID=@STATEID and City=@CITY and ProcessId = @PROCESSID
					SET @AUDITREFID = NEWID();
					IF ISNULL(@ID,'') != ''
					BEGIN
						insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
						values('Locationcity','ACTIVATE','Old Value',Cast((SELECT * FROM unfyd_location_map_city WITH (NOLOCK) WHERE ID = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
						@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
					END 
					----------AUDIT-----------


	
		Select 'Data enabled successfully' as 'result'
	END
END


IF (@FLAG = 'GET_State')
BEGIN   
	select * from unfyd_location_map_city where zoneid=@ZONEID

END

COMMIT TRANSACTION
END TRY
BEGIN CATCH
	PRINT ('Inside Catch');
	PRINT (ERROR_MESSAGE());

	IF @@TRANCOUNT > 0
	BEGIN
		ROLLBACK TRANSACTION unfyd_location_map_city;                    
	END

	COMMIT TRANSACTION
END CATCH



END
GO


