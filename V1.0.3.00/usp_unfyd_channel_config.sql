
GO

/****** Object:  StoredProcedure [dbo].[usp_unfyd_channel_config]    Script Date: 16-09-2025 16:48:57 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


/*
EXEC usp_unfyd_channel_config @FLAG='GETCATEGORYKEYS',@CATEGORY='Inbound_Config',@EMAIL='marcomm@unfyd.com', @CHANNELNAME='EMAIL',@PROCESSID='1265'
*/

--exec usp_unfyd_channel_config  
CREATE OR ALTER PROCEDURE [dbo].[usp_unfyd_channel_config]  
(  
@FLAG NVARCHAR(100) = '',  
@ID BIGINT = NULL,  
@CHANNELID INT = NULL,  
@CHANNELNAME NVARCHAR(100) = '',  
@PARENTCONTROLID BIGINT = NULL,  
@ASSIGNEDVALUE NVARCHAR(250) = '',  
@ASSIGNEDPROPERTY NVARCHAR(250) = '',  
@ADDITIONALPROPERTY NVARCHAR(250) = '',  
@DEFAULTVALUE NVARCHAR(250) = '',  
@STATUS BIT = NULL,  
@PROCESSID int = NULL,  
@PRODUCTID int = NULL,  
@LANGUAGECODE NVARCHAR(10) = '',  
@CREATEDBY bigint = NULL,  
@CREATEDON DATETIME = NULL,  
@MODIFIEDBY bigint = NULL,  
@MODIFIEDON DATETIME = NULL,  
@DELETEDBY bigint = NULL,  
@DELETEDON DATETIME = NULL,  
@ISDELETED BIT = NULL,  
@BROWSERNAME nvarchar(100)=  '',  
@BROWSERVALUE nvarchar(100)=  '',  
@PUBLICIP nvarchar(100) = '',  
@PRIVATEIP nvarchar(100) = '',  
@CONFIGKEY NVARCHAR(100) = '',  
@CONFIGVALUE NVARCHAR(MAX) = '',  
@CONFIGTYPE NVARCHAR(100) = '',  
@UNIQUEID  nvarchar(250) = '',
@ENABLECHANNELCONFIG BIT = 0,
@CHANNELSRCNAME  nvarchar(250) = '',
@CHANNELSRCURL nvarchar(250) = '',
@CHANNELSRCID INT = NULL,
@CHANNELPRIORITY INT = NULL,
@PRIORITY INT = NULL,
@ENABLECHANNELSRCPRIORITY BIT = 0,
@BROWSERVERSION nvarchar(100)='',
@IP nvarchar(100) = null,
@ActionValue nvarchar(100) = null,
@PROVIDERNAME varchar(20) = '',
@CATEGORY nvarchar(250) = null,
@EMAIL nvarchar(100) = null,
@ACCOUNTID int = null,
@storeChRefID nvarchar(250) = null

)  
  
AS  
BEGIN  
declare @AUDITREFID nvarchar(200)=''

BEGIN TRANSACTION;
SAVE TRANSACTION unfyd_channel_config;      
BEGIN TRY

IF @FLAG ='GET'  
BEGIN  
     select '' as [Sr No],UB.Id as Actionable,  
  ChannelID,ChannelName,ParentControlId,AssignedValue,AssignedProperty,AdditionalProperty,DefaultValue,  
  Status,ConfigKey,ConfigValue,UB.ProcessId,UB.ProductId,UB.LanguageCode,UniqueId,  
  UM.UserName 'Created By',dbo.fngetdateTimeformat(UB.CreatedOn) 'Created On',UM1.UserName 'Modified By',  
  dbo.fngetdateTimeformat(UB.ModifiedOn) 'Modified On'  
  from unfyd_channel_config UB  WITH (NOLOCK)
  LEFT OUTER JOIN UserMaster UM ON UB.CreatedBy = UM.Id  
  LEFT OUTER JOIN UserMaster UM1 ON UB.ModifiedBy = UM1.Id  
  where UB.IsDeleted = 0 and UB.ProcessId =@PROCESSID and UB.ProductId = @PRODUCTID  
  and (@CHANNELID = null or ChannelID = @CHANNELID)  
  --and (@UNIQUEID = null or UniqueId = @UNIQUEID);  
END  

IF @FLAG = 'CHANNEL'  
BEGIN  
  select * from [ChannelMaster] WITH (NOLOCK)  where Id = @ID;  
END  

IF @FLAG ='EDIT'  
BEGIN  
 Select * from unfyd_channel_config WITH (NOLOCK) where (@CHANNELID = null or ChannelID = @CHANNELID) and (@UNIQUEID = null or ChannelSrcID = @UNIQUEID);  
END 

--IF @FLAG ='INSERT'  
--        BEGIN  
--  --IF NOT EXISTS (SELECT 1 FROM unfyd_channel_config WHERE ProcessId = @PROCESSID AND ProductId = @PRODUCTID AND UniqueId = @UNIQUEID)  
--  --BEGIN  
--            INSERT INTO unfyd_channel_config(  
--   ChannelID,ChannelName,ParentControlId,AssignedValue,AssignedProperty,AdditionalProperty,DefaultValue,  
--   Status,ProcessId,ProductId,LanguageCode,CreatedBy,CreatedOn,IsDeleted,BrowserName,BrowserValue,PublicIP,PrivateIP,ConfigKey,ConfigValue,UniqueId,ChannelSrcID,ConfigType)  
--   VALUES(  
--   @CHANNELID,@CHANNELNAME,@PARENTCONTROLID,@ASSIGNEDVALUE,@ASSIGNEDPROPERTY,@ADDITIONALPROPERTY,@DEFAULTVALUE,@STATUS,@PROCESSID,  
--   @PRODUCTID,@LANGUAGECODE,@CREATEDBY,GETDATE(),0,@BROWSERNAME,@BROWSERVALUE,@PUBLICIP,@PRIVATEIP,@CONFIGKEY,@CONFIGVALUE,@UNIQUEID,@CHANNELSRCID,@CONFIGTYPE)  
  
--   --SELECT 'Data added successfully' AS result;  
--   SET @ID = SCOPE_IDENTITY();  
--   SELECT * from unfyd_channel_config where Id = @ID;  
  
--  --END  
--  --ELSE  
--  --BEGIN  
--  -- SELECT 'Data already exists' AS result;  
--  --END                             
--END  

IF @FLAG ='INSERT'  
BEGIN  
IF NOT EXISTS (SELECT 1 FROM unfyd_channel_config WITH (NOLOCK) WHERE ProcessId = @PROCESSID  AND ConfigKey = @CONFIGKEY  AND ChannelSrcID = @CHANNELSRCID)  
BEGIN  
   INSERT INTO unfyd_channel_config(  
   ChannelID,ChannelName,ParentControlId,AssignedValue,AssignedProperty,AdditionalProperty,DefaultValue,  
   Status,ProcessId,ProductId,LanguageCode,CreatedBy,CreatedOn,IsDeleted,BrowserName,BrowserValue,PublicIP,PrivateIP,ConfigKey,ConfigValue,UniqueId,ChannelSrcID,ConfigType,category)  
   VALUES(  
   @CHANNELID,@CHANNELNAME,@PARENTCONTROLID,@ASSIGNEDVALUE,@ASSIGNEDPROPERTY,@ADDITIONALPROPERTY,@DEFAULTVALUE,@STATUS,@PROCESSID,  
   @PRODUCTID,@LANGUAGECODE,@CREATEDBY,GETDATE(),0,@BROWSERNAME,@BROWSERVALUE,@PUBLICIP,@PRIVATEIP,@CONFIGKEY,@CONFIGVALUE,@UNIQUEID,@CHANNELSRCID,@CONFIGTYPE,@CATEGORY)  

			SET @Id = SCOPE_IDENTITY();
			SET @AUDITREFID = NEWID();
		   EXEC [usp_unfyd_channel_config_audit] @FLAG ='INSERT',@CHANNELID = @ChannelID,@AUDITREFID = @AUDITREFID,@Id = @Id,@BROWSERNAME = @BROWSERNAME,
		    @BROWSERVERSION = @BROWSERVERSION,@PUBLICIP =@PUBLICIP,@PRIVATEIP = @PRIVATEIP,@CREATEDBY=@CREATEDBY,@storeChRefID = @storeChRefID
   			
  
  SELECT 'Data added successfully' AS result;  
END  
ELSE  
BEGIN  
	
	 UPDATE unfyd_channel_config SET ConfigValue = @CONFIGVALUE, ModifiedBy = @MODIFIEDBY,ModifiedOn = GETDATE(), IsDeleted = 0
	 WHERE ProcessId = @PROCESSID  AND ConfigKey = @CONFIGKEY  AND ChannelSrcID = @CHANNELSRCID
	 
	 SELECT 'Data Updated successfully' AS result;  
END                             
END 
 

IF @FLAG ='UPDATE'  
BEGIN  

 IF  EXISTS (SELECT 1 FROM unfyd_channel_config WITH (NOLOCK) WHERE Id = @ID)  
 BEGIN  
		 SET @AUDITREFID = NEWID();

          EXEC [usp_unfyd_channel_config_audit] @FLAG ='UPDATEOLDVALUE',@CHANNELID = @CHANNELID,@AUDITREFID = @AUDITREFID,@ID = @ID,@MODIFIEDBY= @MODIFIEDBY,@BROWSERNAME = @BROWSERNAME,
		                   @BROWSERVERSION = @BROWSERVERSION,@PUBLICIP =@PUBLICIP,@PRIVATEIP = @PRIVATEIP,@storeChRefID = @storeChRefID

		  UPDATE unfyd_channel_config SET   
		  ChannelID = @CHANNELID, ChannelName = @CHANNELNAME, ParentControlId = @PARENTCONTROLID, AssignedValue = @ASSIGNEDVALUE,
		  AssignedProperty = @ASSIGNEDPROPERTY, AdditionalProperty = @ADDITIONALPROPERTY, DefaultValue = @DEFAULTVALUE,  
		  Status = @STATUS,ConfigKey = @CONFIGKEY,ConfigValue = @CONFIGVALUE, LanguageCode = @LANGUAGECODE, ModifiedBy = @MODIFIEDBY, ModifiedOn = GETDATE()  
		  WHERE ID = @ID  
		 

               Update unfyd_talk_channelsource_mst set ChannelSourceNames = @CONFIGVALUE where Id = @CHANNELSRCID
                    and (@CONFIGKEY = 'Channel_Source_Name' OR  @CONFIGKEY = 'ChannelSourceName') 

					
	
                 EXEC [usp_unfyd_channel_config_audit] @FLAG ='UPDATENEWVALUE',@CHANNELID = @ChannelID,@AUDITREFID = @AUDITREFID,@ID =@ID,@MODIFIEDBY= @MODIFIEDBY,@BROWSERNAME = @BROWSERNAME,
		                   @BROWSERVERSION = @BROWSERVERSION,@PUBLICIP =@PUBLICIP,@PRIVATEIP = @PRIVATEIP,@storeChRefID=@storeChRefID

				----------AUDIT-----------
				


  
  SELECT 'Data updated successfully' AS result,@AUDITREFID AS AuditRefId;  
 END  
END  
 
 
IF @FLAG = 'UPDATE_CHANNELSRC_MST'
	BEGIN

	  SET @AUDITREFID = NEWID();

          EXEC [usp_unfyd_channel_config_audit] @FLAG ='UPDATE_CHANNELSRC_MST_OLDVALUE',@CHANNELID = @CHANNELID,@AUDITREFID = @AUDITREFID,@ID = @ID,@MODIFIEDBY= @MODIFIEDBY,@BROWSERNAME = @BROWSERNAME,
		                   @BROWSERVERSION = @BROWSERVERSION,@PUBLICIP =@PUBLICIP,@PRIVATEIP = @PRIVATEIP


               Update unfyd_talk_channelsource_mst set ChannelSourceNames = @CONFIGVALUE, ModifiedBy = @MODIFIEDBY, ModifiedOn = GETDATE()   where Id = @CHANNELSRCID
                    and (@CONFIGKEY = 'Channel_Source_Name' OR  @CONFIGKEY = 'ChannelSourceName') 

					   EXEC [usp_unfyd_channel_config_audit] @FLAG ='UPDATE_CHANNELSRC_MST_NEWVALUE',@CHANNELID = @ChannelID,@AUDITREFID = @AUDITREFID,@ID =@ID,@MODIFIEDBY= @MODIFIEDBY,@BROWSERNAME = @BROWSERNAME,
		                   @BROWSERVERSION = @BROWSERVERSION,@PUBLICIP =@PUBLICIP,@PRIVATEIP = @PRIVATEIP


					SELECT 'Data Updated successfully' AS result,@AUDITREFID AS AuditRefId; 

	END
 

IF @FLAG ='DELETE'  
BEGIN  
 SET @AUDITREFID = NEWID();
   UPDATE unfyd_channel_config SET IsDeleted = 1,DeletedBy = @DELETEDBY,DeletedOn = GETDATE()  
     WHERE  UniqueId = @UNIQUEID  

          EXEC [usp_unfyd_channel_config_audit] @FLAG ='DELETE',@CHANNELID = @ChannelID,@AUDITREFID = @AUDITREFID,@UNIQUEID = @UNIQUEID,@BROWSERNAME = @BROWSERNAME,
		                   @BROWSERVERSION = @BROWSERVERSION,@PUBLICIP =@PUBLICIP,@PRIVATEIP = @PRIVATEIP,@DELETEDBY = @DELETEDBY


		 	----------AUDIT-----------
  
   SELECT 'Data deleted successfully' AS result;  
END  
 
      
IF @FLAG = 'GET_CHANNEL_DATA'  
BEGIN  
 --SELECT [t].UniqueId,[t].ChannelSrcID,(SELECT COUNT(UniqueId) FROM unfyd_hsm_template WHERE UniqueId = [t].ChannelSrcID And IsDeleted = 0 ) HSMCount ,
 --(SELECT [t1].Id,[t1].ConfigKey, [t1].ConfigValue FROM unfyd_channel_config t1 WHERE ChannelID = @CHANNELID 
 --and t1.UniqueId = [t].UniqueId FOR JSON PATH ) ChannelData  
 --FROM unfyd_channel_config AS [t] where ChannelID = @CHANNELID and IsDeleted = 0  
 --GROUP BY [t].UniqueId,[t].ChannelSrcID

 select @CHANNELNAME = ChannelName from ChannelMaster with (nolock)  where Id = @CHANNELID

 IF UPPER(@CHANNELNAME) = 'WHATSAPP'
 BEGIN
	  SELECT [t].UniqueId,[t].ChannelSrcID,(SELECT COUNT(UniqueId) FROM unfyd_hsm_template with (nolock)  WHERE UniqueId = [t].ChannelSrcID And IsDeleted = 0 ) HSMCount ,
	(SELECT [t1].Id,[t1].ConfigKey, [t1].ConfigValue FROM unfyd_channel_config t1 with (nolock)  WHERE ChannelID = @CHANNELID  
	and t1.UniqueId = [t].UniqueId FOR JSON PATH ) ChannelData,ISNULL(CMT.Priority,0) [Priority]
	FROM unfyd_channel_config AS [t] with (nolock)  INNER JOIN UNFYD_TALK_CHANNELSOURCE_MST CMT ON t.ChannelSrcID = CMT.Id 
	where T.ChannelID = @CHANNELID  and IsDeleted = 0 AND CMT.ChannelSourceStatus = 1 and CMT.ProcessId = @PROCESSID
	GROUP BY [t].UniqueId,[t].ChannelSrcID,CMT.[Priority]

	select ISNULL(EnableChannelConfig,0) EnableChannelConfig,ISNULL(EnableChannelSrcPriority,0) EnableChannelSrcPriority
	from UNFYD_TALK_CHANNEL_PROCESS_MAPPING with (nolock)  where ChannelId = @CHANNELID and ProcessId = @PROCESSID and IsDeleted = 0
 END
 ELSE IF UPPER(@CHANNELNAME) = 'EMAIL'
 BEGIN
	  SELECT [t].UniqueId,[t].ChannelSrcID,(SELECT COUNT(UniqueId) FROM unfyd_email_template with (nolock)  WHERE ChannelSrcID = [t].ChannelSrcID And IsDeleted = 0 ) TemplateCount ,
	(SELECT [t1].Id,[t1].ConfigKey, [t1].ConfigValue FROM unfyd_channel_config t1  with (nolock) WHERE ChannelID = @CHANNELID  
	and t1.ChannelSrcID = [t].ChannelSrcID FOR JSON PATH ) ChannelData,ISNULL(CMT.Priority,0) [Priority]
	FROM unfyd_channel_config AS [t] with (nolock)  INNER JOIN UNFYD_TALK_CHANNELSOURCE_MST CMT ON t.ChannelSrcID = CMT.Id 
	where T.ChannelID = @CHANNELID  and IsDeleted = 0 AND CMT.ChannelSourceStatus = 1 and CMT.ProcessId = @PROCESSID
	GROUP BY [t].UniqueId,[t].ChannelSrcID,CMT.[Priority]

	select ISNULL(EnableChannelConfig,0) EnableChannelConfig,ISNULL(EnableChannelSrcPriority,0) EnableChannelSrcPriority
	from UNFYD_TALK_CHANNEL_PROCESS_MAPPING where ChannelId = @CHANNELID and ProcessId = @PROCESSID and IsDeleted = 0
 END
 ELSE IF UPPER(@CHANNELNAME) = 'Voice'
 BEGIN
	  SELECT [t].UniqueId,[t].ChannelSrcID,(SELECT COUNT(UniqueId) FROM unfyd_voice_template with (nolock)  WHERE ChannelSrcID = [t].ChannelSrcID And IsDeleted = 0 ) TemplateCount ,
	(SELECT [t1].Id,[t1].ConfigKey, [t1].ConfigValue FROM unfyd_channel_config t1 with (nolock)  WHERE ChannelID = @CHANNELID  
	and t1.ChannelSrcID = [t].ChannelSrcID FOR JSON PATH ) ChannelData,ISNULL(CMT.Priority,0) [Priority]
	FROM unfyd_channel_config AS [t]  with (nolock) INNER JOIN UNFYD_TALK_CHANNELSOURCE_MST CMT ON t.ChannelSrcID = CMT.Id 
	where T.ChannelID = @CHANNELID  and IsDeleted = 0 AND CMT.ChannelSourceStatus = 1
	GROUP BY [t].UniqueId,[t].ChannelSrcID,CMT.[Priority]

	select ISNULL(EnableChannelConfig,0) EnableChannelConfig,ISNULL(EnableChannelSrcPriority,0) EnableChannelSrcPriority
	from UNFYD_TALK_CHANNEL_PROCESS_MAPPING where ChannelId = @CHANNELID and ProcessId = @PROCESSID and IsDeleted = 0
 END
 ELSE IF UPPER(@CHANNELNAME) = 'Voice-IVR'
 BEGIN
	  SELECT [t].UniqueId,[t].ChannelSrcID,(SELECT COUNT(UniqueId) FROM UNFYD_IVR_TEMPLATE_MASTER with (nolock)  WHERE ChannelSrcID = [t].ChannelSrcID And IsDeleted = 0 ) TemplateCount ,
	(SELECT [t1].Id,[t1].ConfigKey, [t1].ConfigValue FROM unfyd_channel_config t1  with (nolock) WHERE ChannelID = @CHANNELID  
	and t1.ChannelSrcID = [t].ChannelSrcID FOR JSON PATH ) ChannelData,ISNULL(CMT.Priority,0) [Priority]
	FROM unfyd_channel_config AS [t]  with (nolock) INNER JOIN UNFYD_TALK_CHANNELSOURCE_MST CMT ON t.ChannelSrcID = CMT.Id 
	where T.ChannelID = @CHANNELID  and IsDeleted = 0 AND CMT.ChannelSourceStatus = 1
	GROUP BY [t].UniqueId,[t].ChannelSrcID,CMT.[Priority]

	select ISNULL(EnableChannelConfig,0) EnableChannelConfig,ISNULL(EnableChannelSrcPriority,0) EnableChannelSrcPriority
	from UNFYD_TALK_CHANNEL_PROCESS_MAPPING where ChannelId = @CHANNELID and ProcessId = @PROCESSID and IsDeleted = 0
 END
 ELSE IF UPPER(@CHANNELNAME) = 'SMS'
 BEGIN
	  SELECT [t].UniqueId,[t].ChannelSrcID,(SELECT COUNT(UniqueId) FROM unfyd_sms_template  with (nolock) WHERE ChannelSrcID = [t].ChannelSrcID And IsDeleted = 0 ) TemplateCount ,
	(SELECT [t1].Id,[t1].ConfigKey, [t1].ConfigValue FROM unfyd_channel_config t1  with (nolock) WHERE ChannelID = @CHANNELID  
	and t1.ChannelSrcID = [t].ChannelSrcID FOR JSON PATH ) ChannelData,ISNULL(CMT.Priority,0) [Priority]
	FROM unfyd_channel_config AS [t]  with (nolock) INNER JOIN UNFYD_TALK_CHANNELSOURCE_MST CMT ON t.ChannelSrcID = CMT.Id 
	where T.ChannelID = @CHANNELID  and IsDeleted = 0 AND CMT.ChannelSourceStatus = 1
	GROUP BY [t].UniqueId,[t].ChannelSrcID,CMT.[Priority]

	select ISNULL(EnableChannelConfig,0) EnableChannelConfig,ISNULL(EnableChannelSrcPriority,0) EnableChannelSrcPriority
	from UNFYD_TALK_CHANNEL_PROCESS_MAPPING with (nolock)  where ChannelId = @CHANNELID and ProcessId = @PROCESSID and IsDeleted = 0
 END
 ELSE
 BEGIN
	  SELECT [t].UniqueId,[t].ChannelSrcID,(SELECT COUNT(UniqueId) FROM unfyd_hsm_template with (nolock)  WHERE ChannelSrcID = [t].ChannelSrcID And IsDeleted = 0 ) HSMCount ,
	(SELECT [t1].Id,[t1].ConfigKey, [t1].ConfigValue FROM unfyd_channel_config t1 with (nolock)  WHERE ChannelID = @CHANNELID  
	and t1.ChannelSrcID = [t].ChannelSrcID FOR JSON PATH ) ChannelData,ISNULL(CMT.Priority,0) [Priority] 
	FROM unfyd_channel_config AS [t] with (nolock)  INNER JOIN UNFYD_TALK_CHANNELSOURCE_MST CMT ON t.ChannelSrcID = CMT.Id 
	where T.ChannelID = @CHANNELID  and IsDeleted = 0 AND CMT.ChannelSourceStatus = 1 and CMT.ProcessId = @PROCESSID
	GROUP BY [t].UniqueId,[t].ChannelSrcID,CMT.[Priority]

	select ISNULL(EnableChannelConfig,0) EnableChannelConfig,ISNULL(EnableChannelSrcPriority,0) EnableChannelSrcPriority
	from UNFYD_TALK_CHANNEL_PROCESS_MAPPING  with (nolock) where ChannelId = @CHANNELID and ProcessId = @PROCESSID and IsDeleted = 0
 END
END  
   


IF @FLAG = 'GET_CHANNEL_CONFIG'  
BEGIN  
 select ConfigKey,ConfigValue  from  unfyd_channel_config  WITH (NOLOCK)
END  

IF @FLAG = 'UPDATE_CHANNEL_CONFIG_STATUS'
BEGIN

		select @Id = Id from UNFYD_TALK_CHANNEL_PROCESS_MAPPING WHERE ProcessId = @PROCESSID AND ChannelId = @CHANNELID
 

	UPDATE UNFYD_TALK_CHANNEL_PROCESS_MAPPING SET EnableChannelConfig = @ENABLECHANNELCONFIG, PublicIP = @PUBLICIP,ModifiedBy=@MODIFIEDBY
	WHERE ProcessId = @PROCESSID AND ChannelId = @CHANNELID


END

--IF @FLAG = 'INSERT_CHANNELSOURCE_MST'
--BEGIN
--	IF NOT EXISTS (SELECT 1 FROM UNFYD_TALK_CHANNELSOURCE_MST WITH (NOLOCK) WHERE ChannelSourceNames = @CHANNELSRCNAME and ProcessId = @PROCESSID and ChannelId = @CHANNELID)                     
--			BEGIN
--			   INSERT INTO UNFYD_TALK_CHANNELSOURCE_MST(ProcessId,ChannelId,ChannelSourceNames,ChannelSourceURLs,ChannelSourceStatus,CreatedBy,CreatedOn)  
--			   VALUES(@PROCESSID,@CHANNELID,@CHANNELSRCNAME,@CHANNELSRCURL,1,@CREATEDBY,GETDATE())  
  
--			   --SELECT 'Data added successfully' AS result;  
--			   SET @ID = SCOPE_IDENTITY();  
--			   SELECT *,'success' as 'result' from UNFYD_TALK_CHANNELSOURCE_MST where Id = @ID;  
--			END
--	ELSE      
--			BEGIN      
--			 Select 'Channel Source Name '+@CHANNELSRCNAME + ' already exists' as 'result',ChannelSourceStatus from   UNFYD_TALK_CHANNELSOURCE_MST
--			 WHERE ChannelSourceNames = @CHANNELSRCNAME and ProcessId = @PROCESSID and ChannelId = @CHANNELID
--			END 
--END 


 IF @FLAG = 'INSERT_CHANNELSOURCE_MST'
BEGIN
	IF NOT EXISTS (SELECT 1 FROM UNFYD_TALK_CHANNELSOURCE_MST WITH (NOLOCK) WHERE ChannelSourceNames = @CHANNELSRCNAME and ProcessId = @PROCESSID and ChannelId = @CHANNELID)                     
			BEGIN
			   INSERT INTO UNFYD_TALK_CHANNELSOURCE_MST(ProcessId,ChannelId,ChannelSourceNames,ChannelSourceURLs,ChannelSourceStatus,CreatedBy,CreatedOn,PublicIP,BrowserVersion,BrowserName)  
			   VALUES(@PROCESSID,@CHANNELID,@CHANNELSRCNAME,@CHANNELSRCURL,1,@CREATEDBY,GETDATE(),@PUBLICIP,@BROWSERVERSION,@BROWSERNAME)  
     
	     	SET @Id = SCOPE_IDENTITY();
			SET @AUDITREFID = NEWID();
		   EXEC [usp_unfyd_channel_config_audit] @FLAG ='INSERT_CHANNELSOURCE_MST',@CHANNELID = @ChannelID,@AUDITREFID = @AUDITREFID,@Id = @Id,@BROWSERNAME = @BROWSERNAME,
		                   @BROWSERVERSION = @BROWSERVERSION,@PUBLICIP =@PUBLICIP,@PRIVATEIP = @PRIVATEIP,@CREATEDBY=@CREATEDBY
   			
			   SELECT *,'success' as 'result',ChannelSourceStatus as 'ChannelSourceStatus',  @AUDITREFID AS AuditRefId from UNFYD_TALK_CHANNELSOURCE_MST where Id = @ID;  
			END
	ELSE      
			BEGIN      
			 Select 'Channel Source Name '+@CHANNELSRCNAME + ' already exists' as 'result',ChannelSourceStatus from   UNFYD_TALK_CHANNELSOURCE_MST
			 WHERE ChannelSourceNames = @CHANNELSRCNAME and ProcessId = @PROCESSID and ChannelId = @CHANNELID
			END 
END

IF @FLAG = 'SET_CHANNEL_PRIORITY'
BEGIN

--DELETE FROM unfyd_mst_audit
--WHERE CAST(ActionOn AS DATE) = CAST(GETDATE() AS DATE)
--  AND ModuleName = 'ChannelConfiguration';
	UPDATE UNFYD_TALK_CHANNEL_PROCESS_MAPPING SET ChannelPriority = @CHANNELPRIORITY
	WHERE ProcessId = @PROCESSID AND ChannelId = @CHANNELID

	SELECT 'Priority set successfully'  as result;
END 

IF @FLAG = 'DELETE_CHANNELSOURCE_MST'
BEGIN
		  
SET @AUDITREFID = NEWID();
			
		
	    update UNFYD_TALK_CHANNELSOURCE_MST set ChannelSourceStatus = 0,DeletedBy=@DELETEDBY,DeletedOn=GETDATE() where Id = @CHANNELSRCID	
		EXEC [usp_unfyd_channel_config_audit] @FLAG ='DELETECHANNELSOURCE',@CHANNELID = @ChannelID,@AUDITREFID = @AUDITREFID,@CHANNELSRCID = @CHANNELSRCID,@BROWSERNAME = @BROWSERNAME,
		 @BROWSERVERSION = @BROWSERVERSION,@PUBLICIP =@PUBLICIP,@PRIVATEIP = @PRIVATEIP,@DELETEDBY = @DELETEDBY,@storeChRefID= @AUDITREFID
	   

		
		update unfyd_channel_config set IsDeleted = 1 where ChannelSrcID = @CHANNELSRCID	

		update unfyd_hsm_template set IsDeleted = 1 where UniqueId = @CHANNELSRCID


		update unfyd_email_template set IsDeleted = 1 where UniqueId = @CHANNELSRCID
			
		
END
  
IF @FLAG = 'GET_CHANNEL_API'  
BEGIN  
--select [t].ChannelSrcID,'{' + STRING_AGG('''' + t.ConfigKey + ''':''' + t.ConfigValue + '''',',') + '}' ChannelConfigData
--FROM unfyd_channel_config AS [t] where ChannelID = @CHANNELID  and  IsDeleted = 0  and ProcessId = @PROCESSID
--group by [t].UniqueId,[t].ChannelSrcID

select [t].ChannelSrcID,'{' + STRING_AGG('''' + t.ConfigKey + ''':''' + t.ConfigValue + '''',',') + '}' ChannelConfigData
FROM unfyd_channel_config AS [t] WITH (NOLOCK) INNER JOIN UNFYD_TALK_CHANNELSOURCE_MST CMT ON t.ChannelSrcID = CMT.Id 
where CMT.ChannelID = @CHANNELID  and  CMT.ChannelSourceStatus = 1  and CMT.ChannelSourceNames = @CHANNELSRCNAME and t.IsDeleted =0 --and CMT.ProcessId = @PROCESSID
group by [t].UniqueId,[t].ChannelSrcID

END  

IF @FLAG = 'GET_USERDEFINED_KEYS'  
BEGIN  

 select * from unfyd_channel_config WITH (NOLOCK)  where ConfigType = 'User defined' and ChannelSrcID = @CHANNELSRCID and ProcessId= @PROCESSID And IsDeleted = 0

END  

IF @FLAG ='DELETE_USERDEFINED_KEYS'  
BEGIN  
 UPDATE unfyd_channel_config SET IsDeleted = 1,DeletedBy = @DELETEDBY,DeletedOn = GETDATE()  
  WHERE  Id = @ID  


  
  
   SELECT 'Data deleted successfully' AS result;  
END  

IF @FLAG = 'SET_DEFAULT_CHANNELSOURCE'
BEGIN
	select @CHANNELSRCNAME = ChannelSourceNames from UNFYD_TALK_CHANNELSOURCE_MST WITH (NOLOCK) where Id = @ID
	
	UPDATE UNFYD_TALK_CHANNELSOURCE_MST SET IsDefault = 1 where Id = @ID
	--UPDATE UNFYD_TALK_CHANNELSOURCE_MST SET IsDefault = 0 where Id != @ID

	select @CHANNELSRCNAME +' have been set as default channelsource' as result
END

IF(@FLAG='ACTIVATE_CHANNELSOURCE')
BEGIN
SET @AUDITREFID = NEWID();

	IF EXISTS (SELECT 1  FROM UNFYD_TALK_CHANNELSOURCE_MST  with(nolock) WHERE ChannelSourceNames = @CHANNELSRCNAME and ProcessId = @PROCESSID and ChannelId = @CHANNELID) 
	BEGIN
		update UNFYD_TALK_CHANNELSOURCE_MST set ChannelSourceStatus = 1,
		DeletedBy=@DELETEDBY, DeletedOn=getdate()
		where ChannelSourceNames = @CHANNELSRCNAME and ProcessId = @PROCESSID and ChannelId = @CHANNELID

		--SET @CHANNELSRCID = SCOPE_IDENTITY();
		select @CHANNELSRCID = Id from UNFYD_TALK_CHANNELSOURCE_MST WITH (NOLOCK) where ChannelSourceNames = @CHANNELSRCNAME and ProcessId = @PROCESSID and ChannelId = @CHANNELID
		
         SET @AUDITREFID = NEWID();
		 EXEC [usp_unfyd_channel_config_audit] @FLAG ='ACTIVATE_CHANNELSOURCE',@CHANNELID = @ChannelID,@AUDITREFID = @AUDITREFID,@CHANNELSRCID =@CHANNELSRCID ,@BROWSERNAME = @BROWSERNAME,
		                   @BROWSERVERSION = @BROWSERVERSION,@PUBLICIP =@PUBLICIP,@PRIVATEIP = @PRIVATEIP,@DELETEDBY = @DELETEDBY,@MODIFIEDBY= @MODIFIEDBY,@storeChRefID= @AUDITREFID

		

		update unfyd_channel_config set IsDeleted = 0,ModifiedBy=@MODIFIEDBY, ModifiedOn=getdate() 
		where ChannelSrcID = @CHANNELSRCID	

		update unfyd_hsm_template set IsDeleted = 0 where UniqueId = @CHANNELSRCID
		update unfyd_email_template set IsDeleted = 0 where UniqueId = @CHANNELSRCID
		
		Select 'Channelsource enabled successfully' as 'result'
	END
END

IF @FLAG = 'SET_CHANNEL_SRC_PRIORITY'
BEGIN
	UPDATE UNFYD_TALK_CHANNELSOURCE_MST SET [Priority] = @PRIORITY
	WHERE ProcessId = @PROCESSID AND ChannelId = @CHANNELID and Id = @CHANNELSRCID

	SELECT @ID = Id FROM UNFYD_TALK_CHANNELSOURCE_MST  with(nolock)  WHERE [Priority] = @PRIORITY
	AND ProcessId = @PROCESSID AND ChannelId = @CHANNELID and Id = @CHANNELSRCID
	
	SELECT 'Priority set successfully'  as result,@ID as Id;
END 

IF @FLAG = 'ENABLE_CHANNEL_SRC_PRIORITY'
BEGIN
	UPDATE UNFYD_TALK_CHANNEL_PROCESS_MAPPING SET [EnableChannelSrcPriority] = @ENABLECHANNELSRCPRIORITY
	WHERE ProcessId = @PROCESSID AND ChannelId = @CHANNELID

	SELECT @ID =  Id FROM UNFYD_TALK_CHANNEL_PROCESS_MAPPING  with(nolock)  WHERE [EnableChannelSrcPriority] = @ENABLECHANNELSRCPRIORITY
	and ProcessId = @PROCESSID AND ChannelId = @CHANNELID

	SELECT 'Status updated for channel src priority'  as result,@ID as Id;
END

IF @FLAG = 'GET_CHANNEL_NAME'
BEGIN
	select ChannelName,dbo.UNFYD_GET_CHANNEL_ICON(channelName) ChannelIcon from ChannelMaster with (NOLOCK) where id = @CHANNELID
END

IF @FLAG = 'GET_CHANNELSOURCE_NAME'
BEGIN
	select ChannelSourceNames from UNFYD_TALK_CHANNELSOURCE_MST with (NOLOCK) where ChannelId = @CHANNELID and id = @CHANNELSRCID
END

IF @FLAG = 'REMOVE_DEFAULT_CHANNELSOURCE'
BEGIN
	select @CHANNELSRCNAME = ChannelSourceNames from UNFYD_TALK_CHANNELSOURCE_MST WITH (NOLOCK) where Id = @ID
	
	UPDATE UNFYD_TALK_CHANNELSOURCE_MST SET IsDefault = 0 where Id = @ID

	select @CHANNELSRCNAME +' have been set as default channelsource' as result
END
 
 
IF @FLAG = 'GET_CHANNELSOURCE_MOBILE'
BEGIN
	 select ConfigValue as 'MobileNumber' from unfyd_channel_config  with(nolock) where ConfigKey = 'contactnumber' and ChannelSrcID = @CHANNELSRCID
and CHANNELID = @CHANNELID
END


IF @FLAG = 'GET_CHANNEL_DATA_LINK'  
BEGIN

 select @CHANNELNAME = ChannelName from ChannelMaster  with(nolock) where Id = @CHANNELID

 IF UPPER(@CHANNELNAME) = 'EMAIL'
 BEGIN
		declare @ConfigKeyHead nvarchar(max)
		select @ConfigKeyHead=STRING_AGG(CAST('['+configkey+']' as nvarchar(max)),',') from (select distinct configkey,channelname from unfyd_channel_config  with(nolock) )tbl where channelname='Email'
		print @ConfigKeyHead
		DECLARE @SqlStatement NVARCHAR(MAX)
		  SET @SqlStatement = N'
			SELECT * FROM (
			  SELECT 
		 channelName,
				cast([UniqueId] as varchar(30)) as UniqueId,
				[ConfigKey],
				[ConfigValue]
			  FROM unfyd_channel_config where channelname='''+@CHANNELNAME+''' and UniqueId=
			  --'''+@UNIQUEID+'''
			  ''EMAIL16220241632''
			   and ProcessId =' + CAST(@PROCESSID AS NVARCHAR(10)) + ' and ProductId = ' + CAST(@PRODUCTID AS NVARCHAR(10)) + '
			) configuration
			PIVOT (
			  max([ConfigValue])
			  FOR [ConfigKey]
			  IN (
				'+@ConfigKeyHead+'
			  )
			) AS PivotTable
		  ';
		  print @SqlStatement
		  EXEC(@SqlStatement)
	END
ELSE
	BEGIN
		select 'Enter Email ChannelId'
	END
END

IF @FLAG = 'GET_DEFAULT_CONFIG_DATA'
BEGIN
	SELECT @CHANNELNAME = ChannelName FROM ChannelMaster  with(nolock)  WHERE Id = @CHANNELID

	IF @CHANNELNAME = 'WHATSAPP' OR @CHANNELNAME = 'VOICE'
	BEGIN
		SELECT * FROM unfyd_channel_default_config  with(nolock) where ChannelId = @CHANNELID and ProviderName = @PROVIDERNAME
	END
	ELSE
	BEGIN
		SELECT * FROM unfyd_channel_default_config  with(nolock) where ChannelId = @CHANNELID
	END
END	

IF @FLAG = 'GETCATEGORYKEYS'
BEGIN 

SELECT uc2.ConfigKey,ConfigValue  
 FROM unfyd_channel_config uc2 WITH (NOLOCK)   
 LEFT JOIN Unfyd_Link_ConfigAccMaping ulc WITH (NOLOCK)  
 ON ulc.ConfigKey = uc2.ConfigKey  
 WHERE ulc.ConfigCategoryName = @CATEGORY and ChannelSrcID IN (  
   
 select csm.ID as SubCategoryID from [UNFYD_TALK_CHANNELSOURCE_MST] CSM WITH(NOLOCK)  inner join ChannelMaster cm with(nolock) on csm.ChannelId=cm.Id inner join unfyd_accounts_mapping uam with(nolock) on uam.ChannelSource=csm.ChannelSourceNames where uam.
Email= @EMAIL and cm.ChannelName = @CHANNELNAME   
--and uam.AccountID=@ACCOUNTID   
and csm.ProcessId=@PROCESSID  
group by csm.Id  
)  
and uc2.ConfigKey not in ('email_case_default_type_id','email_case_default_channel_id')  
 union   
 select 'email_case_default_type_id' as ConfigKey,'6' as configvalue  
 union   
 select 'email_case_default_channel_id' as ConfigKey,'34' as configvalue  
	--SELECT * 
	--FROM unfyd_channel_config uc2 WITH (NOLOCK) 
	--LEFT JOIN Unfyd_Link_ConfigAccMaping ulc WITH (NOLOCK)
	--ON ulc.ConfigKey = uc2.ConfigKey
	--WHERE ulc.ConfigCategoryName = @CATEGORY and ChannelSrcID IN (
	--	SELECT Top 1 ucc.ChannelSrcID
	--FROM unfyd_accounts_mapping uam WITH (NOLOCK)
	--LEFT JOIN unfyd_channel_config ucc WITH (NOLOCK)
	--	ON uam.Email = ucc.ConfigValue  -- ? Email & ConfigValue Match
	--LEFT JOIN unfyd_accounts ua WITH (NOLOCK) ON ua.AccountID = uam.AccountID 
	--WHERE 
	--	uam.Email = @EMAIL 
	--	AND uam.AccountID = @ACCOUNTID
	--	AND ua.ProcessId = ucc.ProcessId     
	--)

END

COMMIT TRANSACTION
END TRY
BEGIN CATCH
	PRINT ('Inside Catch');
	PRINT (ERROR_MESSAGE());

	IF @@TRANCOUNT > 0
	BEGIN
		ROLLBACK TRANSACTION unfyd_channel_config;                    
	END

	COMMIT TRANSACTION
END CATCH




END 

  
  
GO


