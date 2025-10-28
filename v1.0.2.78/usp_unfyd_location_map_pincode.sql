

CREATE OR ALTER PROCEDURE [dbo].[usp_unfyd_location_map_pincode] 
(
@ID bigint = NULL,
@ZONEID bigint =NULL,
@REGIONID bigint =NULL,
@STATEID bigint =NULL,
@CITYID bigint =NULL,
@AREAID bigint=NULL,
@PINCODE bigint=NULL,
@PROCESSID INT=NULL,
@CREATEDBY  bigint = Null,
@MODIFIEDBY bigint = NULL,
@ISDELETED bit = NULL,
@DELETEDBY  bigint = NULL,
@PUBLICIP nvarchar(100) = NULL,
@PRIVATEIP nvarchar(100) = NULL,
@BROWSERNAME nvarchar(250)= NULL,
@BROWSERVERSION nvarchar(100)= NULL,
@PRODUCTID int=NULL,
@FLAG NVARCHAR(50) = '',
@MULTIID NVARCHAR(MAX) = ''

)
AS
  BEGIN
  Declare @AUDITREFID nvarchar(200)   
  BEGIN TRANSACTION;
  SAVE TRANSACTION unfyd_location_map_pincode;      
  BEGIN TRY

IF @FLAG ='GET'
BEGIN
	
	 SELECT ROW_NUMBER() OVER(ORDER BY UH.Id  desc) as 'Sr No',UH.Id as Actionable ,LMZ.ZoneName as 'Zone',LMS.State,LMA.Area,UH.pincode as 'PIN Code',um.[UserName] as 'Created By',
	 dbo.[unfyd_fn_adm_getdatetime](UH.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
	 um1.UserName as 'Modified By',
     dbo.[unfyd_fn_adm_getdatetime](UH.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On]	 
	 from unfyd_location_map_pincode UH	with (nolock)  
	 LEFT OUTER JOIN UserMaster UM 	with (nolock) ON UH.CreatedBy = UM.ID
	 LEFT OUTER JOIN UserMaster UM1	with (nolock)  ON UH.ModifiedBy = UM1.ID
	 Left outer join unfyd_location_map_zone LMZ 	with (nolock) on LMZ.Id = UH.ZoneId
	 Left outer join unfyd_location_map_state LMS	with (nolock)  on LMS.Id = UH.StateId
	 LEFT OUTER JOIN unfyd_location_map_area LMA 	with (nolock) on LMA.Id = UH.AreaId
	 where UH.IsDeleted = 0 and UH.ProcessId =@PROCESSID order by UH.id desc

END

IF (@FLAG = 'EDIT')
BEGIN   

		 SELECT LMZ.Id as 'Zone',LMZ.ZoneName,LMR.ID as 'Region',LMR.State as 'Regionname',LMA.Id as 'Area',LMA.Area as 'Areaname',UH.PinCode as 'PIN Code',
		 LMZ.MapTo as 'map zone',LMC.ZoneId as 'CityZoneId', LMC.StateId as 'CityStateId',LMC.City as 'City',LMC.MapTo as 'CityMapTo'
		 ,LMR.MapTo as 'map region',LMA.MapTo as 'map area', LMA.CityId as 'CityAreaId',UH.CityId as 'PinCodeCityId'
		 from unfyd_location_map_pincode  UH with(noLock)
		 Left outer join unfyd_location_map_zone LMZ  with(noLock) on LMZ.Id = UH.ZoneId
		 Left outer join unfyd_location_map_state LMR with(noLock)  on LMR.Id = UH.StateId
		 Left outer join unfyd_location_map_city LMC with(noLock)  on LMC.Id = UH.CityId
		 LEFT OUTER JOIN unfyd_location_map_area LMA  with(noLock) on LMA.Id = UH.AreaId 
		 --LEFT OUTER JOIN unfyd_location_mst_zone LMZ1 with(noLock) on LMZ1.Id = UH.ZoneId
		 --LEFT OUTER JOIN unfyd_location_mst_region LMR1 with(noLock) on LMR1.Id = UH.RegionId
		 --LEFT OUTER JOIN unfyd_location_mst_area LMA1 with (noLock) on LMA1.Id = UH.AreaId
		 where UH.Id=@ID
END



IF @FLAG = 'INSERT' 
BEGIN
 IF NOT EXISTS(SELECT 1 FROM unfyd_location_map_pincode 	with (nolock) WHERE ZoneId =@ZONEID and StateId =@STATEID and CityId = @CITYID and AreaId=@AREAID and  ProcessId = @PROCESSID)  
    BEGIN
        INSERT INTO unfyd_location_map_pincode (ZoneId,StateId,CityId,AreaId,pincode,ProcessId, CreatedBy, CreatedOn, IsDeleted, PublicIP, PrivateIP, BrowserName, BrowserVersion)
        VALUES (@ZONEID,@STATEID,@CITYID,@AREAID,@PINCODE, @PROCESSID, @CREATEDBY, GETDATE(), 0, @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)	

		 SET @AUDITREFID = NEWID();
			set @ID = SCOPE_IDENTITY();
			BEGIN
					insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
					values('Locationpincode','INSERT','New Value',Cast((SELECT * FROM unfyd_location_map_pincode WITH (NOLOCK) WHERE Id = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@CREATEDBY,GETDATE(),@PUBLICIP,
					@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
				END

        SELECT 'Data added successfully' AS result,@ID as 'ID' FROM unfyd_location_map_pincode	with (nolock)  WHERE ZoneId =@ZONEID  and StateId =@STATEID and CityId = @CITYID and AreaId=@AREAID and  ProcessId = @PROCESSID
    END
ELSE
    BEGIN
        SELECT 'Data already exists' AS result, IsDeleted AS 'Status'  FROM unfyd_location_map_pincode 	with (nolock) WHERE ZoneId =@ZONEID  and StateId =@STATEID and CityId = @CITYID and AreaId=@AREAID and  ProcessId = @PROCESSID
    END
END

IF @FLAG = 'UPDATE'
BEGIN
            set @AUDITREFID = NEWID();
					IF ISNULL(@Id,'') != ''
						BEGIN
							insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
							values('Locationpincode','UPDATE','Old Value',Cast((SELECT * FROM unfyd_location_map_pincode WITH (NOLOCK) WHERE ID = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
							@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
						END
     
        UPDATE unfyd_location_map_pincode SET ZoneId =@ZONEID ,StateId =@STATEID, CityId = @CITYID, AreaId=@AREAID,pincode=@PINCODE, ModifiedBy = @MODIFIEDBY,ModifiedOn = GETDATE()
        WHERE Id = @ID;

		IF ISNULL(@Id,'') != ''
					BEGIN
						insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
						values('Locationpincode','UPDATE','New Value',Cast((SELECT * FROM unfyd_location_map_pincode WITH (NOLOCK) WHERE ID = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
						@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
					END
        SELECT 'Data updated successfully' AS result;
END



--IF @FLAG ='DELETE'
--BEGIN
--IF EXISTS (SELECT 1 FROM unfyd_Branch WITH (NOLOCK) 
--           INNER JOIN unfyd_location_map_pincode WITH (NOLOCK) 
--           ON unfyd_Branch.Pincode = unfyd_location_map_pincode.Pincode 
--           WHERE unfyd_location_map_pincode.Id = @ID AND unfyd_Branch.IsDeleted = 0)
--BEGIN
--    SELECT 'Data is already mapped' AS result;
--END
--ELSE
--BEGIN
--    UPDATE unfyd_location_map_pincode SET IsDeleted = 1, DeletedBy = @DELETEDBY, DeletedOn = GETDATE(), PublicIP = @PUBLICIP WHERE Id = @ID;
--	UPDATE uma SET uma.IsDeleted = 1, uma.DeletedBy = @DELETEDBY, uma.DeletedOn = GETDATE(), uma.PublicIP = @PUBLICIP 
--	FROM unfyd_location_map_area uma INNER JOIN unfyd_location_map_pincode ump WITH (NOLOCK) ON ump.AreaId = uma.Id 
--	WHERE ump.Id = @ID;
--	UPDATE umc SET umc.IsDeleted = 1, umc.DeletedBy = @DELETEDBY, umc.DeletedOn = GETDATE(), umc.PublicIP = @PUBLICIP 
--	FROM unfyd_location_map_city umc INNER JOIN unfyd_location_map_pincode ump WITH (NOLOCK) ON ump.CityId = umc.Id 
--	WHERE ump.Id = @ID;
--	UPDATE ums SET ums.IsDeleted = 1, ums.DeletedBy = @DELETEDBY, ums.DeletedOn = GETDATE(), ums.PublicIP = @PUBLICIP 
--	FROM unfyd_location_map_state ums INNER JOIN unfyd_location_map_pincode ump WITH (NOLOCK) ON ump.StateId = ums.Id 
--	WHERE ump.Id = @ID;

--    SET @AUDITREFID = NEWID();
    
--    IF ISNULL(@ID, '') != ''
--    BEGIN
--        INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
--        VALUES ('Locationpincode', 'DELETE', 'Soft Delete', CAST((SELECT * FROM unfyd_location_map_pincode WITH (NOLOCK) WHERE Id = CAST(@ID AS BIGINT) FOR JSON PATH) AS TEXT), 
--                @AUDITREFID, @DELETEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION);
--    END

--    SELECT 'Data deleted successfully' AS result;
--END

--END


IF @FLAG ='DELETE'
BEGIN
IF EXISTS (SELECT 1 FROM unfyd_Branch WITH (NOLOCK) 
           INNER JOIN unfyd_location_map_pincode WITH (NOLOCK) 
           ON unfyd_Branch.Pincode = unfyd_location_map_pincode.Pincode 
           WHERE unfyd_location_map_pincode.Id = @ID AND unfyd_Branch.IsDeleted = 0)
BEGIN
    SELECT 'Data is already mapped' AS result;
END
ELSE
BEGIN
    UPDATE unfyd_location_map_pincode SET IsDeleted = 1, DeletedBy = @DELETEDBY, DeletedOn = GETDATE(), PublicIP = @PUBLICIP WHERE Id = @ID;
	--UPDATE uma SET uma.IsDeleted = 1, uma.DeletedBy = @DELETEDBY, uma.DeletedOn = GETDATE(), uma.PublicIP = @PUBLICIP 
	--FROM unfyd_location_map_area uma INNER JOIN unfyd_location_map_pincode ump WITH (NOLOCK) ON ump.AreaId = uma.Id 
	--WHERE ump.Id = @ID;
	--UPDATE umc SET umc.IsDeleted = 1, umc.DeletedBy = @DELETEDBY, umc.DeletedOn = GETDATE(), umc.PublicIP = @PUBLICIP 
	--FROM unfyd_location_map_city umc INNER JOIN unfyd_location_map_pincode ump WITH (NOLOCK) ON ump.CityId = umc.Id 
	--WHERE ump.Id = @ID;
	--UPDATE ums SET ums.IsDeleted = 1, ums.DeletedBy = @DELETEDBY, ums.DeletedOn = GETDATE(), ums.PublicIP = @PUBLICIP 
	--FROM unfyd_location_map_state ums INNER JOIN unfyd_location_map_pincode ump WITH (NOLOCK) ON ump.StateId = ums.Id 
	--WHERE ump.Id = @ID;

    SET @AUDITREFID = NEWID();
    
    IF ISNULL(@ID, '') != ''
    BEGIN
        INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
        VALUES ('Locationpincode', 'DELETE', 'Soft Delete', CAST((SELECT * FROM unfyd_location_map_pincode WITH (NOLOCK) WHERE Id = CAST(@ID AS BIGINT) FOR JSON PATH) AS TEXT), 
                @AUDITREFID, @DELETEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION);
    END

    SELECT 'Data deleted successfully' AS result;
END

END


IF(@FLAG='ACTIVATE')
BEGIN
	IF EXISTS (SELECT 1  FROM unfyd_location_map_pincode with (nolock)  WHERE ZoneId =@ZONEID and stateID = @STATEID and cityId =@CITYID and AreaId=@AREAID and  PinCode = @PINCODE) 
	BEGIN
	
		update unfyd_location_map_pincode set IsDeleted = 0,PublicIP=@PUBLICIP,
		DeletedBy = @DELETEDBY, DeletedOn = getdate()
		WHERE ZoneId =@ZONEID and stateID = @STATEID and cityId =@CITYID and AreaId=@AREAID and  PinCode = @PINCODE

		
					----------AUDIT-----------
					select @Id = Id from unfyd_location_map_pincode  WITH (NOLOCK)  where ZoneId =@ZONEID and stateID = @STATEID and cityId =@CITYID and AreaId=@AREAID and  PinCode = @PINCODE
					SET @AUDITREFID = NEWID();
					IF ISNULL(@ID,'') != ''
					print '2'
					BEGIN
						insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
						values('Locationpincode','ACTIVATE','Old Value',Cast((SELECT * FROM unfyd_location_map_pincode WITH (NOLOCK) WHERE ID = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
						@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
					END 
					----------AUDIT-----------
	
		Select 'Data enabled successfully' as 'result'
	END
END



IF @FLAG = 'PINCODE'
BEGIN
	
		select * from unfyd_location_map_pincode	with (nolock) 
		

END

IF @FLAG ='BULK_DELETE'
BEGIN

	  IF ISNULL(@multiid,'') != ''         
	  update unfyd_location_map_pincode set IsDeleted='1', DeletedBy = @DELETEDBY,DeletedOn=getdate() where ID in (select data from [dbo].[FN_SPLIT](@multiid, ','))
		Delete from unfyd_location_map_area where Id in (select data from [dbo].[FN_SPLIT](@multiid, ','))
		Delete from unfyd_location_map_region where Id in (select data from [dbo].[FN_SPLIT](@multiid, ','))
		Delete from unfyd_location_map_zone where Id in (select data from [dbo].[FN_SPLIT](@multiid, ','))
				SET @Id = SCOPE_IDENTITY();

				--------AUDIT-----------
				SET @AUDITREFID = NEWID();
				IF ISNULL(@MULTIID,'') != ''
				BEGIN
					insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
					values('Locationpincode','DELETE','Soft Delete',Cast((SELECT * FROM unfyd_location_map_pincode WITH (NOLOCK) WHERE Id in (SELECT DATA FROM dbo.FN_SPLIT(@multiid,',')) FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
					@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)		
				END 
				------------------------
  

	SELECT    'Data deleted successfully' AS result;
END

IF @FLAG = 'GET_DETAILS_ZONE_BASED'
BEGIN
		select * from unfyd_location_map_pincode 	with (nolock) where ID=@ID

END

IF @FLAG = 'GET_DETAILS_PINCODE'
BEGIN
		select * from unfyd_location_map_pincode 	with (nolock) where AreaId=@AREAID

END



COMMIT TRANSACTION
END TRY
BEGIN CATCH
	PRINT ('Inside Catch');
	PRINT (ERROR_MESSAGE());

	IF @@TRANCOUNT > 0
	BEGIN
		ROLLBACK TRANSACTION unfyd_location_map_pincode;                    
	END

	COMMIT TRANSACTION
END CATCH



END
GO


