


CREATE Or ALTER     PROCEDURE [dbo].[usp_unfyd_mst_audit]      
@FLAG VARCHAR(50)='',                   
@MODULENAME	nvarchar(50) = null,           
@ACTIONVALUE	nvarchar(100) = null,           
@OLDVALUE	text = null,           
@NEWVALUE	text = null,           
@REFID	nvarchar(200) = null,           
@ACTIONBY	Bigint = null,           
@ACTIONON	Datetime = null,           
@PRIVATEIP nvarchar(20) = null,            
@PUBLICIP NVARCHAR(20) = NULL,  
@BROWSERNAME nvarchar(50)= NULL,    
@BROWSERVERSION nvarchar(50) = NULL,   
@ACTIONTYPE varchar(MAX)='',
@ID bigint =  NULL,
@MULTIID NVARCHAR(MAX) = '',
@JSONDATA NVARCHAR(MAX) = '',          
@FROMDT	Datetime = null,           
@TODT	Datetime = null,
@UNIQUEID nvarchar(50) = null,
@PARENTMODULE nvarchar(100) = null
AS                
BEGIN                
DECLARE @PROCESSID INT = NULL
Declare @AUDITREFID nvarchar(200)                   
IF(@FLAG='GET')                
BEGIN                

select * from unfyd_mst_audit
       
END    

IF(@FLAG='GET_DATA')                
BEGIN  

SELECT top(10) UB.Id,UB.RefID,UB.ActionOn,UB.ActionValue,UB.ActionType,UM.UserName as 'ActionBy', UB.ModuleName,  UB.JsonData,  UB.PublicIP, UB.PrivateIP, UB.BrowserName, UB.BrowserVersion
FROM unfyd_mst_audit UB with (nolock)
LEFT OUTER JOIN UserMaster(NoLock) UM ON UB.ActionBy = UM.Id
where ModuleName = @MODULENAME AND ActionType IN (SELECT Value FROM STRING_SPLIT(@ACTIONTYPE, ','))order by id desc
     
END  

--IF(@FLAG='INSERT')
--	 SET @AUDITREFID = NEWID();
--	BEGIN                

--	insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
--						values(@ModuleName,@ActionType,@ActionValue,@JsonData,@AUDITREFID,@ActionBy,GETDATE(),@PUBLICIP,
--						@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
       
--	END 


IF(@FLAG='EDIT')                
BEGIN                

SELECT * from [unfyd_mst_audit] where  Id=@ID 
    
END 

	IF(@FLAG='GET_AUDIT_DATA')                
	BEGIN  
	Declare @PRODUCTID INT = NULL
	if(@MODULENAME = 'Users')
	BEGIN
	print 1
	select @PRODUCTID = Id from UNFYD_PRODUCTS where ProductName = 'HUB ADMIN'
	  ;WITH CTE AS (
      SELECT UB.Id,UB.RefID AS Actionable,UB.ActionType as Action,UM.UserName [Action By],dbo.[unfyd_fn_adm_getdatetime](UB.ActionOn,@PROCESSID,@PRODUCTID) [Action On] ,
	  UB.PublicIP, UB.PrivateIP, UB.BrowserName, UB.BrowserVersion,UB.UNIQUEID, ROW_NUMBER() OVER (ORDER BY UB.Id DESC) AS rn
      FROM unfyd_mst_audit UB 
      LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON UB.ActionBy = UM.Id
      WHERE 
           (UB.ModuleName = @MODULENAME OR  UB.ParentModule = 'Users')
            AND UB.ActionType IN (SELECT Value FROM STRING_SPLIT(@ACTIONTYPE, ','))
            AND CAST(UB.ActionOn AS DATE) BETWEEN CAST(@FROMDT AS DATE) AND CAST(@TODT AS DATE)
		)
      SELECT TOP(100) Id, Actionable,Action,[Action By],[Action On],PublicIP,PrivateIP,BrowserName,BrowserVersion,UNIQUEID
      FROM CTE ORDER BY  Id DESC
	END
	ELSE
	BEGIN
	print 2
	select @PRODUCTID = Id from UNFYD_PRODUCTS where ProductName = 'HUB ADMIN'
	  ;WITH CTE AS (
      SELECT UB.Id,UB.RefID AS Actionable,UB.ActionType as Action,UM.UserName [Action By],dbo.[unfyd_fn_adm_getdatetime](UB.ActionOn,@PROCESSID,@PRODUCTID) [Action On] ,
	  UB.PublicIP, UB.PrivateIP, UB.BrowserName, UB.BrowserVersion,UB.UNIQUEID, ROW_NUMBER() OVER (PARTITION BY UB.RefID ORDER BY UB.Id DESC) AS rn
      FROM unfyd_mst_audit UB 
      LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON UB.ActionBy = UM.Id
      WHERE 
           UB.ModuleName = @MODULENAME
            AND UB.ActionType IN (SELECT Value FROM STRING_SPLIT(@ACTIONTYPE, ','))
            AND CAST(UB.ActionOn AS DATE) BETWEEN CAST(@FROMDT AS DATE) AND CAST(@TODT AS DATE)
		)
      SELECT TOP(100) Id, Actionable,Action,[Action By],[Action On],PublicIP,PrivateIP,BrowserName,BrowserVersion,UNIQUEID
      FROM CTE WHERE rn = 1 AND Actionable IS NOT NULL AND [Action By] IS NOT NULL ORDER BY  Id DESC
	END
       
	END 


     IF(@FLAG='GET_MUDULE_DATA')                
	BEGIN 
	 SET @PROCESSID  = 1
	 Declare @DATEPRODUCTID INT = NULL
	 select @DATEPRODUCTID = Id from UNFYD_PRODUCTS where ProductName = 'HUB ADMIN'

	-- select @JSONDATA =  CONCAT('[',STRING_AGG(JSON_MODIFY(REPLACE(REPLACE(CONVERT(nvarchar(max),JsonData),'[',''),']',''),'$.ActionValue',''+ActionValue+''),','),']')
	-- from unfyd_mst_audit with(nolock) where ModuleName = @MODULENAME   and RefID = @REFID  
	-- print @JSONDATA

	--SELECT @JSONDATA = 
	--	'[' + STRING_AGG(
	--		REPLACE(REPLACE(CAST(JsonData AS VARCHAR(MAX)), '[', ''), ']', ''), 	--		','
	--	) + ']'
	--FROM unfyd_mst_audit
	--WHERE ModuleName = @MODULENAME 
	--  AND UniqueId = @REFID;
	-- print @JSONDATA

--	IF @moduleName = 'ChannelConfiguration'
--	BEGIN
--	print 'hi'
--	 SELECT @JSONDATA = 
--        '[' + STRING_AGG(
--            JSON_MODIFY(
--                SUBSTRING(CAST(JsonData AS VARCHAR(MAX)), 2, LEN(CAST(JsonData AS VARCHAR(MAX))) - 2),
--                '$.ActionValue',
--                ActionValue
--            ),
--            ','
--        ) + ']'
--	FROM unfyd_mst_audit WITH (NOLOCK)
--	WHERE (UniqueId = @RefID OR RefID = @RefID)
--	--SELECT   @JSONDATA AS TEST

--END
--ELSE
--BEGIN
--PRINT 'ONE'
--    SELECT @JSONDATA = CONCAT(
--        '[',
--        STRING_AGG(
--            JSON_MODIFY(
--                REPLACE(REPLACE(CONVERT(NVARCHAR(MAX), JsonData), '[', ''), ']', ''),
--                '$.ActionValue',
--                '' + ActionValue + ''
--            ),
--            ','
--        ),
--        ']'
--    )
--    FROM unfyd_mst_audit WITH (NOLOCK)
--    WHERE ModuleName = @moduleName 
--      AND RefID = @RefID;

--    PRINT @JSONDATA;
--END

	 
	IF @moduleName = 'ChannelConfiguration'
--BEGIN
--    SELECT @JSONDATA = 
--        '[' + STRING_AGG(
--            CASE 
--                WHEN ActionType = 'DELETE' and ActionType = 'ACTIVATE' THEN 
--                    -- Directly use JsonData for DELETE (assumed already formatted properly)
--                    JSON_MODIFY(
--                        REPLACE(REPLACE(CAST(JsonData AS NVARCHAR(MAX)), '[', ''), ']', ''),
--                        '$.ActionValue',
--                        ActionValue
--                    )
--                ELSE
--                    JSON_MODIFY(
--                        REPLACE(REPLACE(CAST(JsonData AS NVARCHAR(MAX)), '[', ''), ']', ''),
--                        '$.ActionValue',
--                        ActionValue
--                    )
--            END,
--            ','
--        ) + ']'
--    FROM unfyd_mst_audit WITH (NOLOCK)
--    WHERE (UniqueId = @RefID OR RefID = @RefID)
--END
BEGIN
    SELECT @JSONDATA = 
        '[' + STRING_AGG(
            CASE 
                WHEN ActionType IN ('DELETE', 'ACTIVATE') THEN 
                    -- For DELETE/ACTIVATE, use JSON_MODIFY on cleaned JSON
                    JSON_MODIFY(
                        REPLACE(REPLACE(CAST(JsonData AS NVARCHAR(MAX)), '[', ''), ']', ''),
                        '$.ActionValue',
                        ActionValue
                    )
                ELSE
                    -- Same logic for INSERT/UPDATE (can customize if needed)
                    JSON_MODIFY(
                        REPLACE(REPLACE(CAST(JsonData AS NVARCHAR(MAX)), '[', ''), ']', ''),
                        '$.ActionValue',
                        ActionValue
                    )
            END,
            ','
        ) + ']'
    FROM unfyd_mst_audit WITH (NOLOCK)
    WHERE (UniqueId = @RefID OR RefID = @RefID)
	print @JSONDATA
END

ELSE
BEGIN
    SELECT @JSONDATA = 
        '[' + STRING_AGG(
            JSON_MODIFY(
                REPLACE(REPLACE(CAST(JsonData AS NVARCHAR(MAX)), '[', ''), ']', ''),
                '$.ActionValue',
                ActionValue
            ),
            ','
        ) + ']'
    FROM unfyd_mst_audit WITH (NOLOCK)
    WHERE ModuleName = @moduleName 
      AND RefID = @RefID
END

	 
	 select @UNIQUEID = UNIQUEID from unfyd_mst_audit with(nolock) where ModuleName = @MODULENAME   and RefID = @REFID 

	
	  IF UPPER(@MODULENAME) = 'SERVICEAREACLUSTER'  
		  BEGIN	 
			SELECT * INTO #TEMP104 from openjson (@JSONDATA) WITH (
				 Id Bigint '$.Id',
				Name nvarchar(500) '$.Name',
				Description nvarchar(500) '$.Description',
				ZoneId nvarchar(100) '$.ZoneId',
				StateId nvarchar(100) '$.StateId',
				CityId nvarchar(100) '$.CityId',
				AreaId nvarchar(100) '$.AreaId',
				PinCodeId nvarchar(100) '$.PinCodeId',
				ProcessId int '$.Processid',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',
				ModifiedBy bigint '$.ModifiedBy',
				ModifiedOn datetime'$.ModifiedOn',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy');	
				print @JSONDATA
				 SELECT ROW_NUMBER() OVER(ORDER BY UH.Id  desc) as 'Sr No',UH.ActionValue as 'Action Value',Name,Description,ZoneId,StateId,CityId,AreaId,PinCodeId
				, um.[UserName] as 'Created By',
				 dbo.[unfyd_fn_adm_getdatetime](UH.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				 um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UH.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],				 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UH.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				 from #TEMP104 UH WITH (NOLOCK)
				 LEFT OUTER JOIN UserMaster UM ON UH.CreatedBy = UM.ID
				 LEFT OUTER JOIN UserMaster UM1 ON UH.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON UH.DeletedBy = UM2.ID
				 where  UH.ProcessId = @PROCESSID   order by UH.id desc
				 drop table #TEMP104
		 END

	   IF UPPER(@MODULENAME) = 'SFTP-FTP'  
		  BEGIN	 
			SELECT * INTO #TEMP103 from openjson (@JSONDATA) WITH (
				 SFTPMasterID int '$.SFTPMasterID',
				SFTPCode varchar(500) '$.SFTPCode',
				HostName varchar(200) '$.HostName',
				SFTPType varchar(100) '$.SFTPType',
				PortNo varchar(100) '$.PortNo',
				UserName varchar(100) '$.UserName',
				Password varchar(100) '$.Password',
				SourceFolderPath varchar(100) '$.SourceFolderPath',
				ProcessedFolderPath varchar(100) '$.ProcessedFolderPath',
				FileNamePattern varchar(100) '$.FileNamePattern',
				FileType varchar(100) '$.FileType',
				FileName varchar(100) '$.FileName',
				SheetName varchar(100) '$.SheetName',
				TempLocation INT '$.TempLocation',
				LocalFolderPath varchar(100) '$.LocalFolderPath',
				tableDetails nvarchar(100) '$.tableDetails',
				tableMapping nvarchar(100) '$.tableMapping',
				SourceTableName varchar(100) '$.SourceTableName',
				TargetTableName varchar(100) '$.TargetTableName',
				UniqueColumns varchar(100) '$.UniqueColumns',
				ParentCode varchar(100) '$.ParentCode',
				SFTPName varchar(100) '$.SFTPName',
				SFTPDesc nvarchar(100) '$.SFTPDesc',
				IsFilePattern BIT '$.IsFilePattern'
				);		
				 SELECT ROW_NUMBER() OVER(ORDER BY UH.Id  desc) as 'Sr No',UH.ActionValue as 'Action Value',SFTPCode,HostName,SFTPType,PortNo,UserName,Password,SourceFolderPath,ProcessedFolderPath,
				 FileNamePattern,FileType,FileName,SheetName,TempLocation,LocalFolderPath,tableDetails,tableMapping,SourceTableName,TargetTableName,UniqueColumns,ParentCode,SFTPName,
				 SFTPDesc,IsFilePattern
				
				 from #TEMP103 UH WITH (NOLOCK)
				 drop table #TEMP103
		 END
	  IF UPPER(@MODULENAME) = 'SEEKLOB'  
		  BEGIN	 
			SELECT * INTO #TEMP102 from openjson (@JSONDATA) WITH (
				 Id Bigint '$.Id',
				lobname nvarchar(500) '$.lobname',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',
				ModifiedBy bigint '$.ModifiedBy',
				ModifiedOn datetime'$.ModifiedOn',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy');		
				 SELECT ROW_NUMBER() OVER(ORDER BY UH.Id  desc) as 'Sr No',UH.ActionValue as 'Action Value',lobname
				, um.[UserName] as 'Created By',
				 dbo.[unfyd_fn_adm_getdatetime](UH.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				 um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UH.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],				 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UH.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				 from #TEMP102 UH WITH (NOLOCK)
				 LEFT OUTER JOIN UserMaster UM ON UH.CreatedBy = UM.ID
				 LEFT OUTER JOIN UserMaster UM1 ON UH.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON UH.DeletedBy = UM2.ID
				 where  UH.ProcessId = @PROCESSID   order by UH.id desc
				 drop table #TEMP102
		 END
	  IF UPPER(@MODULENAME) = 'EMAIL-PREFERENCE'  
		  BEGIN	 
			SELECT * INTO #TEMP101 from openjson (@JSONDATA) WITH (
				 Id Bigint '$.Id',
				Name nvarchar(500) '$.Name',
				Header nvarchar(500)  '$.Header',
				Description nvarchar(500) '$.Description',
				Footer nvarchar(500) '$.Footer',
				UnsubscribeFromAll BIT '$.UnsubscribeFromAll',
				Promotional BIT '$.Promotional',
				Newsletter BIT '$.Newsletter',
				ProductAnnouncements BIT '$.ProductAnnouncements',
				EventInvites BIT '$.EventInvites',
				Surveys BIT '$.Surveys',
				HTMLPreview nvarchar(500) '$.HTMLPreview',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',
				ModifiedBy bigint '$.ModifiedBy',
				ModifiedOn datetime'$.ModifiedOn',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy');		
				 SELECT ROW_NUMBER() OVER(ORDER BY UH.Id  desc) as 'Sr No',UH.ActionValue as 'Action Value',Name,Header,Description,Footer,UnsubscribeFromAll,Promotional,
				Newsletter,ProductAnnouncements,EventInvites,Surveys,HTMLPreview, um.[UserName] as 'Created By',
				 dbo.[unfyd_fn_adm_getdatetime](UH.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				 um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UH.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],				 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UH.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				 from #TEMP101 UH WITH (NOLOCK)
				 LEFT OUTER JOIN UserMaster UM ON UH.CreatedBy = UM.ID
				 LEFT OUTER JOIN UserMaster UM1 ON UH.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON UH.DeletedBy = UM2.ID
				 where  UH.ProcessId = @PROCESSID   order by UH.id desc
				 drop table #TEMP101
		 END
	  IF UPPER(@MODULENAME) = 'APPROVALPROCESS'
	BEGIN
  
    SELECT *
    INTO #TEMP100
    FROM OPENJSON(@JSONDATA)
    WITH (
        Id                            BIGINT        '$.Id',
        Name                          NVARCHAR(500) '$.Name',
        Description                   NVARCHAR(MAX) '$.Description',
        PermissibleActionsApproval    VARCHAR(100)  '$.PermissibleActionsApproval',
        PermissibleReapprovalAttempts INT           '$.PermissibleReapprovalAttempts',
        SendForReapproval             VARCHAR(100)  '$.SendForReapproval',
        ProductId                     INT           '$.ProductId',
        ProcessId                     INT           '$.Processid',          -- match lowercase 'd'
        CreatedBy                     BIGINT        '$.CreatedBy',
        CreatedOn                     DATETIME      '$.CreatedOn',
		DeletedOn   DATETIME      '$.DeletedOn',
		ModifiedBy bigint '$.ModifiedBy',
		ModifiedOn datetime'$.ModifiedOn',
		DeletedBy bigint '$.DeletedBy',
        ActionValue                   NVARCHAR(500) '$.ActionValue'
    );

    SELECT
        ROW_NUMBER() OVER (ORDER BY pm.Id DESC)                         AS [Sr No],
        pm.ActionValue                                                AS [Action Value],
        pm.Name,
        pm.Description,
        pm.PermissibleActionsApproval,
        pm.PermissibleReapprovalAttempts,
        pm.SendForReapproval,
        P.ProductName                                                 AS [Product],
		um.UserName as 'Created By',dbo.[unfyd_fn_adm_getdatetime](pm.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
		um1.UserName as 'Modified By',dbo.[unfyd_fn_adm_getdatetime](pm.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],			 
		um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](pm.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]

    FROM 
        #TEMP100 pm
        LEFT JOIN UserMaster um   ON um.Id = pm.CreatedBy
        INNER JOIN UNFYD_PRODUCTS P ON P.Id = pm.ProductId                  
		 left outer join [UserMaster] um1 on um1.[Id]=pm.ModifiedBy  
		LEFT OUTER JOIN UserMaster UM2 ON um.DeletedBy = UM2.ID   
    WHERE 
        pm.ProcessId = @PROCESSID;

    DROP TABLE #TEMP100;
END
      IF UPPER(@MODULENAME) = 'CONFIG-MANAGER-APPROVER'
	BEGIN 
    DROP TABLE IF EXISTS #CONFIGMANAGERAPPTEMP;

    SELECT * 
    INTO #CONFIGMANAGERAPPTEMP
    FROM OPENJSON (@JSONDATA)
    WITH (
        Id VARCHAR(50) '$.Id',
        ActionValue varchar(100) '$.ActionValue',
        AllowMakeApprover BIT '$.AllowMakeApprover',
        IsActive BIT '$.IsActive',
        DepartmentId BIGINT '$.DepartmentId',
        ProcessId INT '$.processId',
        IsDeleted BIT '$.IsDeleted'
    );

    SELECT 
        ROW_NUMBER() OVER(ORDER BY op.Id DESC) AS [Sr No],
        op.ActionValue AS [Action Value],
        op.Id,
        op.AllowMakeApprover,
        op.IsActive,
        ud.DepartmentName, 
        op.ProcessId,
        op.IsDeleted
    FROM #CONFIGMANAGERAPPTEMP op
    LEFT OUTER JOIN unfyd_Department ud ON ud.Id = op.DepartmentId;
END
	  IF UPPER(@MODULENAME) = 'CONFIG-MANAGER-COLLABORATOR'
BEGIN 
    DROP TABLE IF EXISTS #CONFIGMANAGERAPPTEMP1;

    SELECT * 
    INTO #CONFIGMANAGERAPPTEMP1
    FROM OPENJSON (@JSONDATA)
    WITH (
        Id VARCHAR(50) '$.Id',
        ActionValue varchar(100) '$.ActionValue',
        Collabarator nvarchar(200) '$.Collabarator',
        IsActive BIT '$.IsActive',
        DepartmentId BIGINT '$.DepartmentId',
        Action BIT '$.Action',
        ProcessId INT '$.processId',
        IsDeleted BIT '$.IsDeleted'
    );

    SELECT 
        ROW_NUMBER() OVER(ORDER BY op.Id DESC) AS [Sr No],
        op.ActionValue AS [Action Value],
        op.Id,
        op.Collabarator,
        op.IsActive,
        ud.DepartmentName,
        op.Action,
        op.ProcessId,
        op.IsDeleted
    FROM #CONFIGMANAGERAPPTEMP1 op
    LEFT OUTER JOIN unfyd_Department ud ON ud.Id = op.DepartmentId;
END
	  IF UPPER(@MODULENAME) = 'POLL - OPTION'
	BEGIN 
			DROP TABLE IF EXISTS #POLLOPTIONTEMP
			SELECT * INTO #POLLOPTIONTEMP
			FROM OPENJSON (@JSONDATA)
			WITH (
				Id VARCHAR(50) '$.Id',
				ActionValue varchar(100) '$.ActionValue',
				QuestionID VARCHAR(50) '$.QuestionID',
				Value VARCHAR(500) '$.Value',
				OptionType VARCHAR(500) '$.OptionType',
				ProcessId INT '$.processId',
				OptionSequence VARCHAR(20) '$.OptionSequence',
				IsDeleted BIT '$.IsDeleted'
			);
			select 
				ROW_NUMBER() OVER(ORDER BY op.Id  desc) as 'Sr No',
				op.ActionValue as [Action Value],
				Id,
				QuestionID ,
				[Value] ,
				OptionType ,
				ProcessId ,
				OptionSequence ,
				IsDeleted 
			from #POLLOPTIONTEMP op
	END
	  IF UPPER(@MODULENAME) = 'POLL - COHORT'
	BEGIN 
		DROP TABLE IF EXISTS #POLLCOHORTTEMP
		SELECT * INTO #POLLCOHORTTEMP
		FROM OPENJSON (@JSONDATA)
		WITH (
			ID VARCHAR(50) '$.ID',
			ActionValue varchar(100) '$.ActionValue',
			ProcessId INT '$.processId',
			CohortName VARCHAR(255) '$.CohortName',
			CohortDescription VARCHAR(500) '$.CohortDescription',
			IsMultiplePages BIT '$.IsMultiplePages',
			IsStatic BIT '$.IsStatic',
			CreatedBy VARCHAR(50) '$.CreatedBy',
			CreatedOn VARCHAR(50) '$.CreatedOn',
			ModifiedBy VARCHAR(50) '$.ModifiedBy',
			ModifiedOn VARCHAR(50) '$.ModifiedOn',
			DisplayFormat VARCHAR(50) '$.DisplayFormat',
			TIMESETTINGS VARCHAR(50) '$.TIMESETTINGS',
			IsDeleted BIT '$.IsDeleted'
		);

		SELECT 
			ROW_NUMBER() OVER(ORDER BY Id  desc) as 'Sr No',
			actionvalue as 'Action Value',
			ProcessId ,
			CohortName ,
			CohortDescription ,
			IsMultiplePages ,
			IsStatic ,
			CreatedBy ,
			dbo.[unfyd_fn_adm_getdatetime](CreatedOn,1,11) [Created On],
			ModifiedBy ,
			dbo.[unfyd_fn_adm_getdatetime](ModifiedOn,1,11) [Created On],
			DisplayFormat ,
			TIMESETTINGS ,
			IsDeleted 
		FROM #POLLCOHORTTEMP



	END
	  IF UPPER(@MODULENAME) = 'POLL - QUESTION'
	BEGIN
		DROP TABLE IF EXISTS #POLLQUESTIONTEMP
		SELECT * INTO #POLLQUESTIONTEMP 
			FROM OPENJSON (@JSONDATA)
			WITH (
				ID VARCHAR(50) '$.ID',
				ActionValue varchar(100) '$.ActionValue',
				Question VARCHAR(500) '$.Question',
				Category VARCHAR(50) '$.Category',
				Subcategory VARCHAR(50) '$.Subcategory',
				Code VARCHAR(100) '$.Code',
				Description VARCHAR(500) '$.Description',
				List VARCHAR(50) '$.List',
				CreatedBy VARCHAR(50) '$.CreatedBy',
				CreatedOn DATETIME '$.CreatedOn',
				ModifiedBy VARCHAR(50) '$.ModifiedBy',
				ModifiedOn VARCHAR(50) '$.ModifiedOn',
				ProcessId INT '$.processId',
				ERRORMESSAGE VARCHAR(500) '$.ERRORMESSAGE',
				IsDeleted BIT '$.IsDeleted'
			);


			SELECT 
				ROW_NUMBER() OVER(ORDER BY Id  desc) as 'Sr No',
				ActionValue as 'Action Value',
				ID,
				Question,
				Category
				Subcategory,
				Code,
				Description,
				List,
				CreatedBy,
				dbo.[unfyd_fn_adm_getdatetime](CreatedOn,1,11) [Created On],
				dbo.[unfyd_fn_adm_getdatetime](ModifiedOn,1,11) [Modified On],
				ModifiedBy,
				processId,
				ERRORMESSAGE,
				IsDeleted from #POLLQUESTIONTEMP
	END
	  IF UPPER(@MODULENAME) = 'POLL'  
		  BEGIN	
			DROP TABLE IF EXISTS #POLLTEMP
			SELECT * INTO #POLLTEMP FROM OPENJSON (@JSONDATA)
			WITH (
				ID VARCHAR(50) '$.ID',
				PollName NVARCHAR(500) '$.PollName',
				Category NVARCHAR(500) '$.Category',
				Languages NVARCHAR(MAX) '$.Languages',
				Header NVARCHAR(MAX) '$.Header',
				ThemesID VARCHAR(50) '$.ThemesID',
				CohortID VARCHAR(50) '$.CohortID',
				ProcessId INT '$.ProcessId',
				CreatedBy VARCHAR(50) '$.CreatedBy',
				ModifiedBy VARCHAR(50) '$.ModifiedBy',
				ModifiedOn VARCHAR(50) '$.ModifiedOn',
				CreatedOn VARCHAR(50) '$.CreatedOn',
				ExpiryDate VARCHAR(50) '$.ExpiryDate',
				SendCount INT '$.SendCount',
				PollStatus NVARCHAR(100) '$.PollStatus',
				AutoSave BIT '$.AutoSave',
				PollTemplate NVARCHAR(MAX) '$.PollTemplate',
				SubmitConfTemplate NVARCHAR(MAX) '$.SubmitConfTemplate',
				AlreadySubmitTemplate NVARCHAR(MAX) '$.AlreadySubmitTemplate',
				PollExpTemplate NVARCHAR(MAX) '$.PollExpTemplate',
				SessionExpTemplate NVARCHAR(MAX) '$.SessionExpTemplate',
				ExpiryDateTime DATETIME '$.ExpiryDateTime',
				ExpiryType NVARCHAR(100) '$.ExpiryType',
				SessionTimeout VARCHAR(50) '$.SessionTimeout',
				ExpiryDuration VARCHAR(50) '$.ExpiryDuration',
				EmailTemplate NVARCHAR(MAX) '$.EmailTemplate',
				IsDeleted BIT '$.IsDeleted',
				ActionValue NVARCHAR(500) '$.ActionValue',
				CreatedUserId int '$.CreatedUserId'
			);

			SELECT 
				ROW_NUMBER() OVER(ORDER BY UH.ID DESC) AS 'Sr No',
				UH.*
			FROM #POLLTEMP UH WITH (NOLOCK)
			DROP TABLE #POLLTEMP;
		 END
	  IF UPPER(@MODULENAME) = 'HIERARCHY'  
		  BEGIN	 
			SELECT * INTO #TEMP from openjson (@JSONDATA) WITH (
				 Id Bigint '$.Id',
				Title nvarchar(500) '$.Title',
				Level nvarchar(500)  '$.Level',
				ProcessId int '$.ProcessId',
				ProductId int '$.ProductId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',
				ModifiedBy bigint '$.ModifiedBy',
				ModifiedOn datetime'$.ModifiedOn',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy');		
				 SELECT ROW_NUMBER() OVER(ORDER BY UH.Id  desc) as 'Sr No',UH.ActionValue as 'Action Value',Title,Level,um.[UserName] as 'Created By',
				 dbo.[unfyd_fn_adm_getdatetime](UH.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				 um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UH.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],				 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UH.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				 from #TEMP UH WITH (NOLOCK)
				 LEFT OUTER JOIN UserMaster UM ON UH.CreatedBy = UM.ID
				 LEFT OUTER JOIN UserMaster UM1 ON UH.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON UH.DeletedBy = UM2.ID
				 where  UH.ProcessId = @PROCESSID   order by UH.id desc
				 drop table #TEMP
		 END

	  IF UPPER(@MODULENAME) = 'BROADCAST'  
		 BEGIN	 
			SELECT * INTO #TEMP1 from openjson (@JSONDATA) WITH (
				 Id Bigint '$.Id',
				Category varchar(500) '$.Category',
				Header varchar(500)  '$.Header',
				Message nvarchar(500)  '$.Message',
				Priority varchar(500)  '$.Priority',
				StartDate datetime '$.StartDate',
				EndDate datetime '$.EndDate',
				ProductId int '$.ProductId',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',
				ModifiedBy bigint '$.ModifiedBy',
				ModifiedOn datetime'$.ModifiedOn',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy');
				 SELECT ROW_NUMBER() OVER(ORDER BY pm.Id  desc) as 'Sr No',pm.ActionValue as 'Action Value', Category,P.ProductName as 'Product',Header, 
				  dbo.fn_parsehtml(Message) as 'Message' ,Priority,
				  dbo.[unfyd_fn_adm_getdate](StartDate,@PROCESSID,@DATEPRODUCTID) 'Start Date',
				 dbo.[unfyd_fn_adm_getdate](EndDate,@PROCESSID,@DATEPRODUCTID) 'End Date',
				 um.UserName as 'Created By',dbo.[unfyd_fn_adm_getdatetime](pm.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				 um1.UserName as 'Modified By',dbo.[unfyd_fn_adm_getdatetime](pm.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],			 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](pm.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				  from #TEMP1 pm                    
				  left outer join [UserMaster] um on um.[Id]=pm.CreatedBy  
				  INNER JOIN UNFYD_PRODUCTS P ON pm.ProductId = P.Id                    
				  left outer join [UserMaster] um1 on um1.[Id]=pm.ModifiedBy  
				 LEFT OUTER JOIN UserMaster UM2 ON pm.DeletedBy = UM2.ID                  
				  where pm.ProcessId = @PROCESSID 
				 drop table #TEMP1
		 END
	  
	  IF UPPER(@MODULENAME) = 'BUSINESSORCHESTRATION'  
		 BEGIN	 
			SELECT * INTO #TEMP2 from openjson (@JSONDATA) WITH (
				 Id Bigint '$.Id',
				ChannelSource nvarchar(500)  '$.ChannelSource',
				ProductId int '$.ProductId',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',
				ModifiedBy bigint '$.ModifiedBy',
				ModifiedOn datetime'$.ModifiedOn',  
				Channel nvarchar(500)  '$.Channel',
				Description nvarchar(500)  '$.Description',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				RuleName varchar(500) '$.RuleName'				);
				 SELECT ROW_NUMBER() OVER(ORDER BY UBO.Id  desc) as 'Sr No',UBO.ActionValue as 'Action Value',  RuleName as 'Rule Name',
				 PM.ProductName as 'Product',UBO.Description as 'Description',
				 UM.UserName [Created By],dbo.[unfyd_fn_adm_getdatetime](UBO.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				UM1.UserName [Modified By],dbo.[unfyd_fn_adm_getdatetime](UBO.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],			 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UBO.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP2 UBO     
				LEFT OUTER JOIN UserMaster UM ON UM.Id  = UBO.CreatedBy  
				  INNER JOIN UNFYD_PRODUCTS PM ON UBO.ProductId = PM.Id            
				LEFT OUTER JOIN UserMaster UM1 ON UM1.Id = UBO.ModifiedBy 
				 LEFT OUTER JOIN UserMaster UM2 ON UBO.DeletedBy = UM2.ID
				where  UBO.ProcessId = @PROCESSID  order by UBO.ID desc  
	 
				 drop table #TEMP2
		 END
	  IF UPPER(@MODULENAME) = 'CONTACTCENTERLOCATION'   
		  BEGIN	 
			SELECT * INTO #TEMP3 from openjson (@JSONDATA) WITH (
				 Id Bigint '$.Id',
				CCLocation nvarchar(500) '$.CCLocation',
				Description nvarchar(500)  '$.Description',
				ProcessId int '$.ProcessId',
				ProductId int '$.ProductId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn' );
				SELECT ROW_NUMBER() OVER(ORDER BY UCL.Id  desc) as 'Sr No',UCL.ActionValue as 'Action Value',CCLocation [Location],Description,
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UCL.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UCL.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],			 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UCL.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP3 UCL WITH (NOLOCK)
				LEFT OUTER JOIN UserMaster UM ON UCL.CreatedBy = UM.ID
				LEFT OUTER JOIN UserMaster UM1 ON UCL.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON UCL.DeletedBy = UM2.ID
				where UCL.ProcessId =@PROCESSID 
				 drop table #TEMP3
		 END
      IF UPPER(@MODULENAME) = 'HUBMODULES'    
		  BEGIN	 
			SELECT * INTO #TEMP4 from openjson (@JSONDATA) WITH (
				 Id Bigint '$.Id',
				Module nvarchar(200) '$.Module',
				DisplayName nvarchar(200)  '$.DisplayName',
				ModuleURL nvarchar(500)  '$.ModuleURL',
				ModuleGroupping nvarchar(200) '$.ModuleGroupping',
				Icon nvarchar(500)  '$.Icon',
				Description nvarchar(500)  '$.Description',
				ProcessId int '$.ProcessId',
				ProductId int '$.ProductId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn',
				Sequence bit '$.Sequence' );
				 SELECT ROW_NUMBER() OVER(ORDER BY UFM.Id  desc) as 'Sr No',UFM.ActionValue as 'Action Value',Module,DisplayName [Display Name],
				 ModuleURL [Module URL],Icon [Icon],[Description],Sequence, ModuleGroupping [Category],
				 UM.UserName [Created By], dbo.[unfyd_fn_adm_getdatetime](UFM.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				UM1.UserName [Modified By],dbo.[unfyd_fn_adm_getdatetime](UFM.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UFM.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				FROM #TEMP4 UFM WITH (NOLOCK)
				LEFT OUTER JOIN UserMaster UM ON UFM.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON UFM.ModifiedBy = UM1.Id				
				 LEFT OUTER JOIN UserMaster UM2 ON UFM.DeletedBy = UM2.ID
				WHERE UFM.ProcessId = @PROCESSID 
				and  ISNULL(UFM.ModuleGroupping,'') != ''
				 drop table #TEMP4
		 END
	  IF UPPER(@MODULENAME) = 'PRIVILEGE'    
		  BEGIN	 
			SELECT * INTO #TEMP5 from openjson (@JSONDATA) WITH (
				 Id Bigint '$.Id',
				ControlName nvarchar(200) '$.ControlName',
				Description nvarchar(500)  '$.Description',
				ProcessId int '$.ProcessId',
				ProductId int '$.ProductId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');
				SELECT  UH.ActionValue as 'Action Value', UH.ControlName [Control Name],UH.Description,
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UH.CreatedOn,@PROCESSID,@DATEPRODUCTID) 'Created On',
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UH.ModifiedOn,@PROCESSID,@DATEPRODUCTID) 'Modified On',							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UH.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				FROM #TEMP5 UH
				 LEFT OUTER JOIN UserMaster UM ON UH.CreatedBy = UM.ID
				 LEFT OUTER JOIN UserMaster UM1 ON UH.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON UH.DeletedBy = UM2.ID
				--WHERE UH.ProcessId = @PROCESSID 
				 drop table #TEMP5
		 END
	  IF UPPER(@MODULENAME) = 'PRODUCTS'   
	  BEGIN	 
		SELECT * INTO #TEMP6 from openjson (@JSONDATA) WITH (
		     Id Bigint '$.Id',
	        Name nvarchar(400) '$.Name',
	        Description nvarchar(500)  '$.Description',
	        CategoryId int '$.CategoryId',
	        ProductGroupId int '$.ProductGroupId',
	        SubCategoryId int '$.SubCategoryId',
	        BuyNowButtonText nvarchar(500)  '$.BuyNowButtonText',
	        BuyNowURL nvarchar(500)  '$.BuyNowURL',
	        LaunchDate datetime '$.LaunchDate',
	        ExpiryDate datetime '$.ExpiryDate',
	        CustProductImg nvarchar(500)  '$.CustProductImg',
	        ProcessId int '$.ProcessId',
	        ProductId int '$.ProductId',
	        CreatedBy bigint '$.CreatedBy',
	        CreatedOn datetime '$.CreatedOn',	        
			ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
	        ModifiedOn datetime'$.ModifiedOn',
	        IsBuyNowButton bit '$.IsBuyNowButton' );
			SELECT ROW_NUMBER() OVER(ORDER BY UCP.Id  desc) as 'Sr No' ,UCP.ActionValue as 'Action Value',UCPG.CustProduct [Product Group],UCPC.Category [Category],UCPS.SubCategory [Sub Category],
			Name ,UCP.CustProductImg as 'Image' ,dbo.fn_parsehtml(UCP.Description) as 'Message' ,
			case when IsBuyNowButton = 1 then 'True' else 'False' end as 'Buy Now Button',
			BuyNowButtonText 'Buy Now Button Text',BuyNowURL 'Buy Now URL', 
			dbo.[unfyd_fn_adm_getdate](LaunchDate,@PROCESSID,@DATEPRODUCTID) 'Launch Date',
			dbo.[unfyd_fn_adm_getdate](ExpiryDate,@PROCESSID,@DATEPRODUCTID) 'Expiry Date',
			um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UCP.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UCP.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UCP.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
			 from #TEMP6 UCP  With (NOLOCK)
			 left outer join UserMaster UM ON UCP.CreatedBy = UM.Id
			 left outer join UserMaster UM1 ON UCP.ModifiedBy = UM1.Id
			 inner join unfyd_product_grp UCPG ON UCP.ProductGroupId = UCPG.Id
			 left outer join unfyd_product_category UCPC on UCP.CategoryId = UCPC.Id
			 left outer join unfyd_product_subcategory UCPS on UCP.SubCategoryId = UCPS.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UCP.DeletedBy = UM2.ID
			 WHERE UCP.ProcessId = @PROCESSID 
			  order by UCP.Id desc
					 drop table #TEMP6
	    END
	  IF UPPER(@MODULENAME) = 'RM-MAPPING'  
		  BEGIN	 
			SELECT * INTO #TEMP7 from openjson (@JSONDATA) WITH (
				 Id Bigint '$.Id',
				CustomerUID nvarchar(100) '$.CustomerUID',
				AgentID varchar(100)  '$.AgentID',
				PrimaryAgent varchar(100)  '$.PrimaryAgent',
				SecondaryAgent varchar(100)  '$.SecondaryAgent',
				TertiaryAgent varchar(100)  '$.TertiaryAgent',
				Skill varchar(100)  '$.Skill',
				PrimarySkill varchar(100)  '$.PrimarySkill',
				SecondarySkill varchar(100)  '$.SecondarySkill',
				TertiarySkill varchar(100)  '$.TertiarySkill',
				ChannelId nvarchar(500)  '$.ChannelId',
				ProcessId int '$.ProcessId',
				ProductId int '$.ProductId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn' );
				select ROW_NUMBER() over (order by RM.Id desc)as 'Sr No',RM.ActionValue as 'Action Value',dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',CustomerUID as 'UID',AGENT1.UserName as 'RM 1' ,AGENT2.UserName as 'RM 2',AGENT3.UserName as 'RM 3',AGENT4.UserName as 'RM 4',
				SM1.SkillName as 'RM POOL 1',SM2.SkillName as 'RM POOL 2',SM3.SkillName as 'RM POOL 3',SM4.SkillName as 'RM POOL 4',
				um.UserName as 'Created By', dbo.[unfyd_fn_adm_getdatetime](RM.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](RM.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](RM.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP7 RM 
					left outer join UserMaster UM on RM.CreatedBy = UM.Id
					left outer join UserMaster UM1 on RM.ModifiedBy = UM1.Id
				    LEFT OUTER JOIN UserMaster UM2 ON RM.DeletedBy = UM2.ID
					left outer join UserMaster AGENT1 on RM.AgentID = AGENT1.Id
					left outer join UserMaster AGENT2 on RM.PrimaryAgent = AGENT2.Id
					left outer join UserMaster AGENT3 on RM.SecondaryAgent = AGENT3.Id
					left outer join UserMaster AGENT4 on RM.TertiaryAgent = AGENT4.Id
					left outer join SkillMaster SM1 on RM.Skill = SM1.Id
					left outer join SkillMaster SM2 on RM.PrimarySkill = SM2.Id
					left outer join SkillMaster SM3 on RM.SecondarySkill = SM3.Id
					left outer join SkillMaster SM4 on RM.TertiarySkill = SM4.Id
					LEFT OUTER JOIN ChannelMaster CM ON RM.ChannelId = CM.Id
					where RM.ProcessId = @PROCESSID
						 drop table #TEMP7
		 END
	  IF UPPER(@MODULENAME) = 'BUILDER'   
	  BEGIN	 
		SELECT * INTO #TEMP8 from openjson (@JSONDATA) WITH (
		     Id Bigint '$.Id',
	        Name nvarchar(400) '$.Name',
	        SPName nvarchar(500)  '$.SPName',
	        ReportOptions nvarchar(500)  '$.ReportOptions',
	        ProcessId int '$.ProcessId',
	        ProductId int '$.ProductId',
	        CreatedBy bigint '$.CreatedBy',
	        CreatedOn datetime '$.CreatedOn',	        
			ModifiedBy bigint '$.ModifiedBy',
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',
	        ModifiedOn datetime'$.ModifiedOn' );
			SELECT ROW_NUMBER() OVER(ORDER BY URB.Id  desc) as 'Sr No',URB.ActionValue as 'Action Value', Name ,SPName as 'SP Name',ReportOptions as 'Report Options',UM.UserName [Created By],
			dbo.[unfyd_fn_adm_getdatetime](URB.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			UM1.UserName [Modified By],dbo.[unfyd_fn_adm_getdatetime](URB.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](URB.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On] from #TEMP8 URB   
			LEFT OUTER JOIN UserMaster UM ON UM.Id  = URB.CreatedBy      
			LEFT OUTER JOIN UserMaster UM1 ON UM1.Id = URB.ModifiedBy 
				 LEFT OUTER JOIN UserMaster UM2 ON URB.DeletedBy = UM2.ID
			where URB.ProcessId = @PROCESSID  order by URB.ID desc     
						 drop table #TEMP8
		 END
	  IF UPPER(@MODULENAME) = 'SCHEDULE'     
		  BEGIN	 
			SELECT * INTO #TEMP9 from openjson (@JSONDATA) WITH (
				 Id Bigint '$.Id',
				ScheduleName nvarchar(200) '$.ScheduleName',
				FrequencyType varchar(200)  '$.FrequencyType',
				Summary nvarchar(600)  '$.Summary',
				StartDate date '$.StartDate',
				EndDate date '$.EndDate',
				Description nvarchar(500)  '$.Description',
				ProcessId int '$.ProcessId',
				ProductId int '$.ProductId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				SELECT ROW_NUMBER() OVER(ORDER BY sa.Id  desc) as 'Sr No',sa.ActionValue as 'Action Value',sa.ScheduleName  as 'Schedule Name',sa.FrequencyType as 'Occurs',sa.Summary as 'Description',
				dbo.[unfyd_fn_adm_getdatetime](sa.StartDate,@PROCESSID,@DATEPRODUCTID) [Start Date],
				dbo.[unfyd_fn_adm_getdatetime](sa.EndDate,@PROCESSID,@DATEPRODUCTID) [End Date], um.[UserName] as 'Created By',
				dbo.[unfyd_fn_adm_getdatetime](sa.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On], um1.UserName as 'Modified By',
				dbo.[unfyd_fn_adm_getdatetime](sa.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](sa.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP9 sa
				left outer join [UserMaster] um on um.[Id]=sa.CreatedBy                    
				  left outer join [UserMaster] um1 on um1.[Id]=sa.ModifiedBy 
				 LEFT OUTER JOIN UserMaster UM2 ON sa.DeletedBy = UM2.ID   
				where sa.ProcessId=@PROCESSID order by sa.Id desc

				 drop table #TEMP9
		 END
	  IF UPPER(@MODULENAME) = 'SCHEDULER'      
	  BEGIN	 
		SELECT * INTO #TEMP10 from openjson (@JSONDATA) WITH (
		    Id Bigint '$.Id',
	        SchedulerName nvarchar(200) '$.SchedulerName',
	        ScheduleType varchar(20)  '$.ScheduleType',
	        ReportName nvarchar(200)  '$.ReportName',
	        StartDateTime datetime '$.StartDateTime',
	        EndDateTime datetime '$.EndDateTime',
	        SchedulerDesc nvarchar(500)  '$.SchedulerDesc',
	        EmailAccountId nvarchar(200) '$.EmailAccountId',
	        SendId nvarchar(200) '$.SendId',
	        StartType varchar(20)  '$.StartType',
	        TemplateId int  '$.TemplateId',
	        ProcessId int '$.ProcessId',
	        ProductId int '$.ProductId',
	        CreatedBy bigint '$.CreatedBy',
	        CreatedOn datetime '$.CreatedOn',	        
			ModifiedBy bigint '$.ModifiedBy',
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',
	        ModifiedOn datetime'$.ModifiedOn');
			SELECT ROW_NUMBER() OVER(ORDER BY SCR.Id  desc) as 'Sr No',SCR.ActionValue as 'Action Value',ScheduleType as 'Schedule Type',PM.ProductName as 'Product',
			SchedulerName as 'Scheduler Name',SchedulerDesc as 'Scheduler Desc',ReportName as 'Report Name',
			 EmailAccountId as 'Email Account Id',SendId as 'Send Id', UET.TemplateName 'Template Name', StartType as 'Start Type',
			 dbo.[unfyd_fn_adm_getdatetime](SCR.StartDateTime,@PROCESSID,@DATEPRODUCTID) [Start Date],
			 dbo.[unfyd_fn_adm_getdatetime](SCR.EndDateTime,@PROCESSID,@DATEPRODUCTID) [End Date], um.[UserName] as 'Created By',
			 dbo.[unfyd_fn_adm_getdatetime](SCR.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On], um1.UserName as 'Modified By',
			 dbo.[unfyd_fn_adm_getdatetime](SCR.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](SCR.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
			 from #TEMP10 SCR 
			 LEFT OUTER JOIN unfyd_email_template UET ON SCR.TemplateId = UET.Id
			 LEFT OUTER JOIN UserMaster UM ON SCR.CreatedBy = UM.ID 
				 LEFT OUTER JOIN UserMaster UM2 ON SCR.DeletedBy = UM2.ID
			 INNER JOIN UNFYD_PRODUCTS PM ON SCR.ProductId = PM.Id  
			 LEFT OUTER JOIN UserMaster UM1 ON SCR.ModifiedBy = UM1.ID
			 where SCR.ProcessId = @PROCESSID order by SCR.id desc
			 drop table #TEMP10
	 END
	  IF UPPER(@MODULENAME) = 'SCORECARDTEMPLATE'      
	  BEGIN	 
		SELECT * INTO #TEMP11 from openjson (@JSONDATA) WITH (
		    Id Bigint '$.Id',
	        TemplateName nvarchar(200) '$.TemplateName',
	        RatingType varchar(20)  '$.RatingType',
	        TemplateDesc nvarchar(500)  '$.TemplateDesc',
	        SummaryForm nvarchar(500) '$.SummaryForm',
	        ChannelId int  '$.ChannelId',
	        Processid int '$.Processid',
	        CreatedBy bigint '$.CreatedBy',
	        CreatedOn datetime '$.CreatedOn',	        
			ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
	        ModifiedOn datetime'$.ModifiedOn');	
			SELECT ROW_NUMBER() OVER(ORDER BY ST.Id  desc) as 'Sr No',ST.ActionValue as 'Action Value',dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel' ,
			TemplateName as 'Template Name',TemplateDesc as 'Description',ST.SummaryForm,
			um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](ST.CreatedOn,@PROCESSID,@DATEPRODUCTID) 'Created On',
			um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](ST.ModifiedOn,@PROCESSID,@DATEPRODUCTID) 'Modified On' ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](ST.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
			from #TEMP11 ST with (nolock)
			LEFT OUTER JOIN UserMaster UM ON ST.CreatedBy = UM.ID
			LEFT OUTER JOIN UserMaster UM1 ON ST.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON ST.DeletedBy = UM2.ID
			LEFT OUTER JOIN ChannelMaster CM ON ST.ChannelId = CM.Id  
			where  ST.Processid = @PROCESSID;
			 drop table #TEMP11
	   END
	  IF UPPER(@MODULENAME) = 'SLA'      
		  BEGIN	 
			SELECT * INTO #TEMP12 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				SLAName nvarchar(200) '$.SLAName',
				SLAPriority varchar(50)  '$.SLAPriority',
				RequestType varchar(50)  '$.RequestType',
				SLAType varchar(50)  '$.SLAType',
				SLADesc nvarchar(500)  '$.SLADesc',
				ChannelId int  '$.ChannelId',
				ProcessId int '$.ProcessId',
				ProductId int '$.ProductId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				SELECT ROW_NUMBER() OVER(ORDER BY sla.Id  desc) as 'Sr No',sla.ActionValue as 'Action Value',sla.SLAName as 'SLA Name',PM.ProductName as 'Product',dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel' ,
				sla.SLADesc as 'Description',sla.SLAPriority as 'Priority',sla.RequestType as 'Request Type',sla.SLAType as 'SLA Type',
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](sla.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](sla.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](sla.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP12 sla with (nolock)
				left outer join [UserMaster] um on um.[Id]=sla.CreatedBy
			     INNER JOIN UNFYD_PRODUCTS PM ON sla.ProductId = PM.Id  
				 LEFT OUTER JOIN UserMaster UM2 ON sla.DeletedBy = UM2.ID                    
				  left outer join [UserMaster] um1 on um1.[Id]=sla.ModifiedBy    
				  LEFT OUTER JOIN ChannelMaster CM ON sla.ChannelId = CM.Id  
				where sla.Processid=@PROCESSID
				 drop table #TEMP12
		 END
	  IF UPPER(@MODULENAME) = 'SKILLS'      
		  BEGIN	 	
			SELECT * INTO #TEMP13 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				SkillName nvarchar(200) '$.SkillName',
				SkillStatus bit  '$.SkillStatus',
				SkillDesc nvarchar(500)  '$.SkillDesc',
				Processid int '$.Processid',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');	
				SELECT ROW_NUMBER() OVER(ORDER BY sm.Id  desc) as 'Sr No',sm.ActionValue as 'Action Value' ,SkillName 'Skill Name',SkillDesc [Skill Description],
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](sm.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](sm.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](sm.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				FROM #TEMP13 sm WITH (NOLOCK)                        
				left join [UserMaster] um on um.[Id]=sm.CreatedBy                            
				left join [UserMaster] um1 on um1.[Id]=sm.ModifiedBy
				 LEFT OUTER JOIN UserMaster UM2 ON sm.DeletedBy = UM2.ID                            
				left join [ProcessMaster] pm on pm.ProcessId = sm.Processid            
				where  sm.Processid = @PROCESSID 
				 drop table #TEMP13
		 END
	  IF UPPER(@MODULENAME) = 'USERGROUP'      
		  BEGIN	 	
			SELECT * INTO #TEMP14 from openjson (@JSONDATA) WITH (
				GroupID Bigint '$.GroupID',
				GroupName nvarchar(200) '$.GroupName',
				GroupDesc nvarchar(500)  '$.GroupDesc',
				Processid int '$.Processid',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');	
				select @PRODUCTID = Id from UNFYD_PRODUCTS where ProductName = 'HUB ADMIN'
				  SELECT ROW_NUMBER() OVER(ORDER BY UB.GroupID  desc) as 'Sr No',UB.ActionValue as 'Action Value',
				 GroupName[Group Name],GroupDesc [Group Description],UM.UserName 'Created By',
				 dbo.[unfyd_fn_adm_getdatetime](UB.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],	 UM1.UserName 'Modified By',
				 dbo.[unfyd_fn_adm_getdatetime](UB.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UB.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				 from #TEMP14 UB WITH (NOLOCK)
				 LEFT OUTER JOIN UserMaster UM ON UB.CreatedBy = UM.Id
				 LEFT OUTER JOIN UserMaster UM1 ON UB.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UB.DeletedBy = UM2.ID
				 where  UB.ProcessId =@PROCESSID ; 
				 drop table #TEMP14
		 END
	  IF UPPER(@MODULENAME) = 'ALERTMESSAGE'      
	  BEGIN	 	
		SELECT * INTO #TEMP15 from openjson (@JSONDATA) WITH (
		    Id Bigint '$.Id',
	        LanguageCode nvarchar(200) '$.LanguageCode',
	        AlertMsg nvarchar(500)  '$.AlertMsg',
	        AlertMsgType nvarchar(500)  '$.AlertMsgType',
	        AlertMsgSubType nvarchar(500)  '$.AlertMsgSubType',
	        ButtonCategory nvarchar(50)  '$.ButtonCategory',
	        AlertMsgDuration nvarchar(100)  '$.AlertMsgDuration',
	        MsgHead nvarchar(200)  '$.MsgHead',
	        MsgBody nvarchar(max)  '$.MsgBody',
	        ButtonType nvarchar(500)  '$.ButtonType',
	        ProcessId int '$.ProcessId',
	        ProductId int '$.ProductId',
	        CreatedBy bigint '$.CreatedBy',
	        CreatedOn datetime '$.CreatedOn',	        
			ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
	        ModifiedOn datetime'$.ModifiedOn');	
			  select   ROW_NUMBER() OVER (ORDER BY amsg.Id DESC) as 'Sr No',amsg.ActionValue as 'Action Value', AlertMsg 'Alert Message', PM.ProductName as 'Product',AlertMsgType 'Message Type',
			  AlertMsgSubType 'Message Sub Type',amsg.LanguageCode 'Language Code', ButtonCategory 'Button Category',
			 AlertMsgDuration 'Alert Message Duration' ,MsgHead 'Message Head', MsgBody 'Message Body',ButtonType 'Button Type',
			 um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](amsg.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](amsg.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](amsg.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
			 from #TEMP15 amsg WITH (NOLOCK)
			 LEFT OUTER JOIN UserMaster UM ON amsg.CreatedBy = UM.Id
				INNER JOIN UNFYD_PRODUCTS PM ON amsg.ProductId = PM.Id 
			 LEFT OUTER JOIN UserMaster UM1 ON amsg.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON amsg.DeletedBy = UM2.ID
			 where amsg.ProcessId = @PROCESSID 
				 drop table #TEMP15
	 END
	  IF UPPER(@MODULENAME) = 'BLACKLIST'    
	  BEGIN	 	
		SELECT * INTO #TEMP16 from openjson (@JSONDATA) WITH (
		    Id Bigint '$.id',
	        Status bit '$.Status',
	        Channel bigint  '$.Channel',
	        ChannelSource bigint  '$.ChannelSource',
	        ChannelValue nvarchar(500)  '$.ChannelValue',
	        ProductId int '$.ProductId',
	        ProcessId int '$.ProcessId',
	        CreatedBy bigint '$.CreatedBy',
	        CreatedOn datetime '$.CreatedOn',	        
			ModifiedBy bigint '$.ModifiedBy',
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',
	        ModifiedOn datetime'$.ModifiedOn');	
		 select   ROW_NUMBER() OVER (ORDER BY UBL.Id DESC) as 'Sr No',UBL.ActionValue as 'Action Value',dbo.UNFYD_GET_CHANNEL_ICON(CM.channelName) Channel, ChannelValue as 'Customer ID',
		  PM.ProductName as 'Product',
		 um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UBL.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
		um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UBL.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
		um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UBL.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
		from #TEMP16 UBL
		left outer join UserMaster UM on UBL.CreatedBy = UM.ID
		INNER JOIN UNFYD_PRODUCTS PM ON UBL.ProductId = PM.Id 
		LEFT OUTER JOIN UserMaster UM2 ON UBL.DeletedBy = UM2.ID
		left outer join UserMaster UM1 on UBL.ModifiedBy = UM1.ID
		LEFT outer jOIN ChannelMaster CM ON CM.Id = UBL.Channel
		where UBL.ProcessId = @ProcessId 
				 drop table #TEMP16
	 END
	  IF UPPER(@MODULENAME) = 'BLOCKIPADD'   
	  BEGIN	 	
		SELECT * INTO #TEMP17 from openjson (@JSONDATA) WITH (
		    Id Bigint '$.Id',
	        FromIP nvarchar(500)  '$.FromIP',
	        ToIP nvarchar(500)  '$.ToIP',
	        ProcessId int '$.ProcessId',
	        ProductId int '$.ProductId',
	        CreatedBy bigint '$.CreatedBy',
	        CreatedOn datetime '$.CreatedOn',	        
			ModifiedBy bigint '$.ModifiedBy',
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',
	        ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY UBIP.Id  desc) as 'Sr No',UBIP.ActionValue as 'Action Value',FromIP [From],ToIP [To],  PM.ProductName as 'Product',
			um.[UserName] as 'Created By',	dbo.[unfyd_fn_adm_getdatetime](UBIP.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			um1.UserName as 'Modified By',	dbo.[unfyd_fn_adm_getdatetime](UBIP.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UBIP.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
		    from #TEMP17 UBIP
			LEFT OUTER JOIN UserMaster UM ON UBIP.CreatedBy = UM.ID
		    INNER JOIN UNFYD_PRODUCTS PM ON UBIP.ProductId = PM.Id 
			LEFT OUTER JOIN UserMaster UM2 ON UBIP.DeletedBy = UM2.ID
			LEFT OUTER JOIN UserMaster UM1 ON UBIP.ModifiedBy = UM1.ID
			where UBIP.ProcessId =@PROCESSID 
				 drop table #TEMP17
	 END
	  IF UPPER(@MODULENAME) = 'BLOCKLOCATION'    
		  BEGIN	 	
			SELECT * INTO #TEMP18 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				Region nvarchar(500)  '$.Region',
				State nvarchar(500)  '$.State',
				ProcessId int '$.ProcessId',
	            ProductId int '$.ProductId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');	
				SELECT ROW_NUMBER() OVER(ORDER BY UBLO.Id  desc) as 'Sr No',UBLO.ActionValue as 'Action Value',s.StateName State,d.DistrictName Region,  PM.ProductName as 'Product',
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UBLO.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UBLO.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On],							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UBLO.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP18  UBLO
				LEFT OUTER JOIN UserMaster UM ON UBLO.CreatedBy = UM.ID
				LEFT OUTER JOIN UserMaster UM1 ON UBLO.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON UBLO.DeletedBy = UM2.ID
		        INNER JOIN UNFYD_PRODUCTS PM ON UBLO.ProductId = PM.Id 
				LEFT outer jOIN [state] s ON s.StateId = UBLO.State
				left outer join district d on DistrictId =  UBLO.Region
				where UBLO.ProcessId =@PROCESSID 
					 drop table #TEMP18
		 END
	  IF UPPER(@MODULENAME) = 'GENERALSETTINGS'   
		  BEGIN	 	
			SELECT * INTO #TEMP19 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ConfigName nvarchar(500)  '$.ConfigName',
				ConfigValue nvarchar(500)  '$.ConfigValue',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');	
				SELECT ROW_NUMBER() OVER(ORDER BY UGS.Id  desc) as 'Sr No',UGS.ActionValue as 'Action Value',UGS.ConfigName,UGS.ConfigValue,
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UGS.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UGS.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On],							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UGS.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP19  UGS
				LEFT OUTER JOIN UserMaster UM ON UGS.CreatedBy = UM.ID
				LEFT OUTER JOIN UserMaster UM1 ON UGS.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON UGS.DeletedBy = UM2.ID
				where UGS.ProcessId =@PROCESSID 
					 drop table #TEMP19
		 END
	  IF UPPER(@MODULENAME) = 'LOCALIZATION'      
		  BEGIN	 	
			SELECT * INTO #TEMP20 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ParentControlId Bigint '$.ParentControlId',
				LanguageCode nvarchar(200) '$.LanguageCode',
				ModuleName nvarchar(500)  '$.ModuleName',
				AssignedValue nvarchar(500)  '$.AssignedValue',
				AssignedProperty nvarchar(500)  '$.AssignedProperty',
				AdditionalProperty nvarchar(500)  '$.AdditionalProperty',
				AdditionalPropertyValue nvarchar(200)  '$.AdditionalPropertyValue',
				DefaultValue nvarchar(500)  '$.DefaultValue',
	            ProductId int '$.ProductId',
				ProductName nvarchar(500)  '$.ProductName',
				ConfigKey nvarchar(500)  '$.ConfigKey',
				ConfigValue nvarchar(500)  '$.ConfigValue',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');	
				   select   ROW_NUMBER() OVER (ORDER BY SL.Id DESC) as 'Sr No',SL.ActionValue as 'Action Value',SL.ModuleName 'Module Name',  PM.ProductName as 'Product',UL.ModuleName [Parent Module Name],SL.AssignedValue 'Assigned Value',
				   SL.AdditionalPropertyValue'Additional Property Value', SL.DefaultValue 'Default Value', SL.ProductName,SL.AssignedProperty 'Assigned Property',
				   SL.AdditionalProperty'Additional Property', SL.LanguageCode,SL.ConfigKey,SL.ConfigValue,
				  um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](SL.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
		    		um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](SL.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](SL.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]   
				  from #TEMP20 SL WITH (NOLOCK)  
				  LEFT OUTER JOIN UserMaster UM ON SL.CreatedBy = UM.ID  
				  LEFT OUTER JOIN UserMaster UM1 ON SL.ModifiedBy = UM1.ID 
				 LEFT OUTER JOIN UserMaster UM2 ON SL.DeletedBy = UM2.ID 
		        INNER JOIN UNFYD_PRODUCTS PM ON SL.ProductId = PM.Id 
				  LEFT OUTER JOIN unfyd_localization UL ON SL.ParentControlId = UL.Id  
				  where SL.ProcessId = @PROCESSID  
					 drop table #TEMP20
		 END
	  IF UPPER(@MODULENAME) = 'MASKINGRULE'     
	  BEGIN	 	
		SELECT * INTO #TEMP21 from openjson (@JSONDATA) WITH (
		    Id Bigint '$.Id',
		    Status Bit '$.Status',
            RuleName varchar(200) '$.RuleName',
	        Description nvarchar(500)  '$.Description',
	        Regex nvarchar(500)  '$.Regex',
	        MaskChar nvarchar(500)  '$.MaskChar',
	        StartIndex int  '$.StartIndex',
	        EndIndex int '$.EndIndex',
	        ProcessId int '$.ProcessId',
	        CreatedBy bigint '$.CreatedBy',
	        CreatedOn datetime '$.CreatedOn',	        
			ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
	        ModifiedOn datetime'$.ModifiedOn');	
			   SELECT ROW_NUMBER() OVER(ORDER BY UMR.Id  desc) as 'Sr No',UMR.ActionValue as 'Action Value' ,RuleName 'Rule Name' ,Description,Regex,MaskChar 'Mask Char',
			   StartIndex 'Start Index',EndIndex 'End Index',
			 um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UMR.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UMR.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UMR.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On],   
		case when Status = 1 then 'Active' else 'Inactive' end as Status from #TEMP21 UMR 
		LEFT OUTER JOIN UserMaster UM ON UMR.CreatedBy = UM.Id
		LEFT OUTER JOIN UserMaster UM1 ON UMR.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UMR.DeletedBy = UM2.ID
		WHERE  UMR.ProcessId = @PROCESSID
				 drop table #TEMP21
	 END
	  IF UPPER(@MODULENAME) = 'CANNEDMESSAGES'      
		  BEGIN	 	
			SELECT * INTO #TEMP22 from openjson (@JSONDATA) WITH (
				Id int '$.Id',
				ParentId int '$.ParentId',
				ApprovalStatus nvarchar(40) '$.ApprovalStatus',
				channel varchar(500) '$.ChannelCategory',
				LanguageCode nvarchar(500)  '$.LanguageCode',
				Message nvarchar(500)  '$.Message',
				MessageName nvarchar(500)  '$.MessageName',
				CollectionName nvarchar(500)  '$.CollectionName',
				AgentId bigint  '$.AgentId',
				shortcode nvarchar(500)  '$.shortcode',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');
				SELECT ROW_NUMBER() OVER(ORDER BY CMM.Id  desc) as 'Sr No' ,CMM.ActionValue as 'Action Value',CollectionName,	channel as 'Channel',
				CMM.LanguageCode, [MessageName] as 'Article Name',[Message] as Name,shortcode as 'Short code',um0.UserName AgentId,ApprovalStatus,
				  um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](CMM.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				 um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](CMM.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](CMM.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On] 
				FROM #TEMP22 CMM  WITH (NOLOCK)
				left outer join UserMaster um0  WITH (NOLOCK) on CMM.AgentId = um0.Id
				LEFT OUTER JOIN UserMaster UM ON CMM.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON CMM.ModifiedBy = UM1.Id 
				 LEFT OUTER JOIN UserMaster UM2 ON CMM.DeletedBy = UM2.ID 
				--left outer join ChannelMaster cm on cm.Id in ( select data from dbo.FN_SPLIT(CMM.channel,',')) 
				where CMM.ProcessId = @PROCESSID 
					 drop table #TEMP22
		   END
	  IF UPPER(@MODULENAME) = 'HOLIDAYS'      
	  BEGIN	 	
		SELECT * INTO #TEMP23 from openjson (@JSONDATA) WITH (
		    Id int '$.Id',
	        Holiday datetime '$.Holiday',
		    IsFixedHoliday bit '$.IsFixedHoliday',
		    Status bit '$.Status',
	        Autoresponse nvarchar(500)  '$.Autoresponse',
	        ChannelId nvarchar(500)  '$.ChannelId',
	        LocationId bigint  '$.LocationId',
	        Description nvarchar(500)  '$.Description',
	        ProcessId int '$.ProcessId',
	        CreatedBy bigint '$.CreatedBy',
	        CreatedOn datetime '$.CreatedOn',	        
			ModifiedBy bigint '$.ModifiedBy',
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',
	        ModifiedOn datetime'$.ModifiedOn');
			SELECT ROW_NUMBER() OVER(ORDER BY hm.Id  desc) as 'Sr No' ,hm.ActionValue as 'Action Value',dbo.UNFYD_GET_CHANNEL_ICON(CM.channelName) Channel, 
			CASE  WHEN hm.IsFixedHoliday = 1 THEN CONVERT(VARCHAR(6), Holiday, 106)   ELSE CONVERT(VARCHAR(20), Holiday, 106)   END Holiday       
			,CASE   WHEN hm.IsFixedHoliday = 1   THEN 'Fixed'     ELSE 'Seasonal'   END AS 'Holiday Type'       
			,replace(replace(hm.Description, CHAR(13), ''), CHAR(10), '') AS 'Holiday Name'    
			,replace(replace(Autoresponse, CHAR(13), ''), CHAR(10), '') AS 'Auto Response'    
			,um.UserName AS [Created By], dbo.[unfyd_fn_adm_getdatetime](hm.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],  
			um1.UserName AS [Modified By], dbo.[unfyd_fn_adm_getdatetime](hm.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](hm.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
		   FROM #TEMP23 hm  WITH (NOLOCK)    
		   LEFT OUTER JOIN [UserMaster] um ON um.[Id] = hm.CreatedBy      
		   LEFT OUTER JOIN [UserMaster] um1 ON um1.[Id] = hm.ModifiedBy
				 LEFT OUTER JOIN UserMaster UM2 ON hm.DeletedBy = UM2.ID
		   LEFT OUTER JOIN LocationDetails LD ON hm.LocationId = LD.Id    
		   LEFT OUTER JOIN ChannelMaster CM ON hm.ChannelId = CM.Id    
		   WHERE hm.ProcessId = @PROCESSID 
				 drop table #TEMP23
	 END
	  IF UPPER(@MODULENAME) = 'BREAKNOTREADYREASONCODES'   
		  BEGIN	 	
			SELECT * INTO #TEMP24 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				SystemData bit '$.SystemData',
				NotReadyKey nvarchar(200)  '$.NotReadyKey',
				NotReadyValue nvarchar(200)  '$.NotReadyValue',
				NotReadyDescription nvarchar(500)  '$.NotReadyDescription',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				select ROW_NUMBER() OVER(ORDER BY nm.Id  desc) as 'Sr No',nm.ActionValue as 'Action Value',NotReadyKey [Reason Code Key],NotReadyValue [Reason Code],NotReadyDescription [Description] ,SystemData,
				dbo.[unfyd_fn_adm_getdatetime](nm.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],	um.[UserName] as 'Created By', 
				dbo.[unfyd_fn_adm_getdatetime](nm.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],  um1.UserName as 'Modified By',							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](nm.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]                  
				from #TEMP24 nm   WITH (NOLOCK)               
				left outer join [UserMaster] um on um.[Id]=nm.CreatedBy                              
				left outer join [UserMaster] um1 on um1.[Id]=nm.ModifiedBy
				 LEFT OUTER JOIN UserMaster UM2 ON nm.DeletedBy = UM2.ID                     
				where nm.ProcessId = @PROCESSID  
					 drop table #TEMP24
		  END
	  IF UPPER(@MODULENAME) = 'QUICKLINKS'   
	   BEGIN	 	
		SELECT * INTO #TEMP25 from openjson (@JSONDATA) WITH (
		    id Bigint '$.id',
	        UrlName nvarchar(200)  '$.UrlName',
	        Type nvarchar(200)  '$.Type',
	        UrlDesc nvarchar(500)  '$.UrlDesc',
	        ProcessId int '$.ProcessId',
	        CreatedBy bigint '$.CreatedBy',
	        CreatedOn datetime '$.CreatedOn',	        
			ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
	        ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY pm.id  desc) as 'Sr No',pm.ActionValue as 'Action Value',UrlName as 'URL',Type,UrlDesc as 'Description',
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](pm.createdOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			 um1.UserName as 'Modified By' ,dbo.[unfyd_fn_adm_getdatetime](pm.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On], 						 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](pm.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
			from #TEMP25 pm  WITH (NOLOCK)
		    left outer join [UserMaster] um on um.[Id]=pm.CreatedBy                    
		    left outer join [UserMaster] um1 on um1.[Id]=pm.ModifiedBy
				 LEFT OUTER JOIN UserMaster UM2 ON pm.DeletedBy = UM2.ID    
		    where  pm.ProcessId = @PROCESSID  
				 drop table #TEMP25
	   END
	  IF UPPER(@MODULENAME) = 'TASKGROUP'    
	  BEGIN	 
		SELECT * INTO #TEMP26 from openjson (@JSONDATA) WITH (
		     Id Bigint '$.Id',
	        Name nvarchar(400) '$.Name',
	        Description nvarchar(500)  '$.Description',
	        AssignTo nvarchar(500) '$.AssignTo',
	        ApplyFilter nvarchar(500) '$.ApplyFilter',
	        RouteType varchar(50) '$.RouteType',
	        SortCondition nvarchar(max)  '$.SortCondition',
	        SortConditionOrder bit  '$.SortConditionOrder',
	        TaskGroupFields nvarchar(max)  '$.TaskGroupFields',
	        RechurnRule nvarchar(max)  '$.RechurnRule',
	        StartDate datetime '$.StartDate',
	        ExpiryDate datetime '$.ExpiryDate',
	        ProcessId int '$.ProcessId',
	        ProductId int '$.ProductId',
	        CreatedBy bigint '$.CreatedBy',
	        CreatedOn datetime '$.CreatedOn',	        
			ModifiedBy bigint '$.ModifiedBy',
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',
	        ModifiedOn datetime'$.ModifiedOn');			
	 	 	SELECT ROW_NUMBER() OVER(ORDER BY UTG.Id  desc) as 'Sr No',UTG.ActionValue as 'Action Value',Name as 'Task Name',Description,
			dbo.[unfyd_fn_adm_getdatetime](UTG.StartDate,@PROCESSID,@DATEPRODUCTID) [Start Date],
	  		 dbo.[unfyd_fn_adm_getdatetime](UTG.ExpiryDate,@PROCESSID,@DATEPRODUCTID) [Expiry Time],
             AssignTo as 'User Group',ApplyFilter as 'Filter Condition', Routetype as 'Route Type',
			 SortCondition as 'Sort Condition',SortConditionOrder as 'Sort Condition Order',TaskGroupFields as 'Task Group Fields', RechurnRule as 'Rechurn Rule',
			 um.[UserName] as 'Created By',	 dbo.[unfyd_fn_adm_getdatetime](UTG.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			 um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UTG.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UTG.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]	                       
			 from #TEMP26 UTG 
			 LEFT OUTER JOIN UserMaster UM ON UTG.CreatedBy = UM.ID
			 LEFT OUTER JOIN UserMaster UM1 ON UTG.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON UTG.DeletedBy = UM2.ID
			 where  UTG.ProcessId =@PROCESSID
					 drop table #TEMP26
	 END
	  IF UPPER(@MODULENAME) = 'TASK'   
	  BEGIN	 	
		SELECT * INTO #TEMP27 from openjson (@JSONDATA) WITH (
		    Id Bigint '$.Id',
		    TaskGroupId Bigint '$.TaskGroupId',
	        CampaignId nvarchar(200)  '$.CampaignId',
	        Value nvarchar(500)  '$.Value',
	        Status varchar(50)  '$.Status',
	        ProcessId int '$.ProcessId',
	        CreatedBy bigint '$.CreatedBy',
	        CreatedOn datetime '$.CreatedOn',	        
			ModifiedBy bigint '$.ModifiedBy',
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',
	        ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY UTC.Id  desc) as 'Sr No',UTC.ActionValue as 'Action Value',CampaignId as 'Campaign Id',
			TaskGroupId as 'Task Group Id',Value,Status,
			UM.UserName [Created By],dbo.[unfyd_fn_adm_getdatetime](UTC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			UM1.UserName [Modified By],dbo.[unfyd_fn_adm_getdatetime](UTC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UTC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
			 from #TEMP27 UTC
			 LEFT OUTER JOIN UserMaster UM ON UTC.CreatedBy = UM.Id
			 LEFT OUTER JOIN UserMaster UM1 ON UTC.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UTC.DeletedBy = UM2.ID
			 where UTC.ProcessId =@PROCESSID 
					 drop table #TEMP27
		 END
	  IF UPPER(@MODULENAME) = 'GREETINGS'    
		  BEGIN	 	
			SELECT * INTO #TEMP28 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ImageName nvarchar(400)  '$.ImageName',
				ImageURL nvarchar(max)  '$.ImageURL',
				Caption nvarchar(500)  '$.Caption',
				ProcessId int '$.ProcessId',
	            ProductId int '$.ProductId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				SELECT ROW_NUMBER() OVER(ORDER BY UGT.Id  desc) as 'Sr No',UGT.ActionValue as 'Action Value',ImageName,ImageURL,  PM.ProductName as 'Product',Caption,
				UM.UserName [Created By],dbo.[unfyd_fn_adm_getdatetime](UGT.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			   UM1.UserName [Modified By],dbo.[unfyd_fn_adm_getdatetime](UGT.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UGT.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				 from #TEMP28 UGT
				 LEFT OUTER JOIN UserMaster UM ON UGT.CreatedBy = UM.ID
				 LEFT OUTER JOIN UserMaster UM1 ON UGT.ModifiedBy = UM1.ID 
				 LEFT OUTER JOIN UserMaster UM2 ON UGT.DeletedBy = UM2.ID
		        INNER JOIN UNFYD_PRODUCTS PM ON UGT.ProductId = PM.Id 
				 where  UGT.ProcessId =@PROCESSID 
					 drop table #TEMP28
		 END
	 
	 
	 
	  IF UPPER(@MODULENAME) = 'GREETING-CATEGORY'    
		  BEGIN	 	
			SELECT * INTO #TEMP110 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				Category nvarchar(400)  '$.Category',
				UploadURL nvarchar(max)  '$.UploadURL',
				ProcessId int '$.ProcessId',
	            ProductId int '$.ProductId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				SELECT ROW_NUMBER() OVER(ORDER BY UGT.Id  desc) as 'Sr No',UGT.ActionValue as 'Action Value',Category,UploadURL,  PM.ProductName as 'Product',
				UM.UserName [Created By],dbo.[unfyd_fn_adm_getdatetime](UGT.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			   UM1.UserName [Modified By],dbo.[unfyd_fn_adm_getdatetime](UGT.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UGT.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				 from #TEMP110 UGT
				 LEFT OUTER JOIN UserMaster UM ON UGT.CreatedBy = UM.ID
				 LEFT OUTER JOIN UserMaster UM1 ON UGT.ModifiedBy = UM1.ID 
				 LEFT OUTER JOIN UserMaster UM2 ON UGT.DeletedBy = UM2.ID
		        INNER JOIN UNFYD_PRODUCTS PM ON UGT.ProductId = PM.Id 
				 where  UGT.ProcessId =@PROCESSID 
					 drop table #TEMP110
		 END
	
	
	IF UPPER(@MODULENAME) = 'DOCUMENTS-CATEGORY'    
		  BEGIN	 	
			SELECT * INTO #TEMP111 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				Category nvarchar(400)  '$.Category',
				UploadURL nvarchar(max)  '$.UploadURL',
				Caption nvarchar(500) '$.Caption',
				ProcessId int '$.ProcessId',
	            ProductId int '$.ProductId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				SELECT ROW_NUMBER() OVER(ORDER BY UGT.Id  desc) as 'Sr No',UGT.ActionValue as 'Action Value',Category,UploadURL,  PM.ProductName as 'Product',Caption,
				UM.UserName [Created By],dbo.[unfyd_fn_adm_getdatetime](UGT.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			   UM1.UserName [Modified By],dbo.[unfyd_fn_adm_getdatetime](UGT.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UGT.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				 from #TEMP111 UGT
				 LEFT OUTER JOIN UserMaster UM ON UGT.CreatedBy = UM.ID
				 LEFT OUTER JOIN UserMaster UM1 ON UGT.ModifiedBy = UM1.ID 
				 LEFT OUTER JOIN UserMaster UM2 ON UGT.DeletedBy = UM2.ID
		        INNER JOIN UNFYD_PRODUCTS PM ON UGT.ProductId = PM.Id 
				 where  UGT.ProcessId =@PROCESSID 
					 drop table #TEMP111
		 END
	

	IF UPPER(@MODULENAME) = 'DOCUMENTS-SUBCATEGORY'    
		  BEGIN	 	
			SELECT * INTO #TEMP112 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				CategoryId bigint '$.CategoryId',
				SubCategory nvarchar(500) '$.SubCategory',
				UploadURL nvarchar(max)  '$.UploadURL',
				Caption nvarchar(500) '$.Caption',
				ProcessId int '$.ProcessId',
	            ProductId int '$.ProductId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				SELECT ROW_NUMBER() OVER(ORDER BY UGT.Id  desc) as 'Sr No',UGT.ActionValue as 'Action Value',CategoryId,SubCategory,UploadURL,  PM.ProductName as 'Product',Caption,
				UM.UserName [Created By],dbo.[unfyd_fn_adm_getdatetime](UGT.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			   UM1.UserName [Modified By],dbo.[unfyd_fn_adm_getdatetime](UGT.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UGT.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				 from #TEMP112 UGT
				 LEFT OUTER JOIN UserMaster UM ON UGT.CreatedBy = UM.ID
				 LEFT OUTER JOIN UserMaster UM1 ON UGT.ModifiedBy = UM1.ID 
				 LEFT OUTER JOIN UserMaster UM2 ON UGT.DeletedBy = UM2.ID
				
		        INNER JOIN UNFYD_PRODUCTS PM ON UGT.ProductId = PM.Id 
				 where  UGT.ProcessId =@PROCESSID 
					 drop table #TEMP112
		 END
	
	
	 IF UPPER(@MODULENAME) = 'NOTIFICATION'     
		  BEGIN	 	
			SELECT * INTO #TEMP29 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				Name nvarchar(400)  '$.Name',
				NotificationGrp nvarchar(40)  '$.NotificationGrp',
				CategoryId bigint  '$.CategoryId',
				EventsId bigint  '$.EventsId',
				ProcessId int '$.ProcessId',
	            ProductId int '$.ProductId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				SELECT ROW_NUMBER() OVER(ORDER BY uno.Id  desc) as 'Sr No',uno.ActionValue as 'Action Value',uno.[Name], uno.NotificationGrp as 'Notification Group',
				 PM.ProductName as 'Product',unc.Category 'Category', une.EventName 'Feature and Events',
				UM.UserName [Created By], dbo.[unfyd_fn_adm_getdatetime](uno.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				UM1.UserName [Modified By],dbo.[unfyd_fn_adm_getdatetime](uno.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](uno.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP29 uno 
				left outer join unfyd_notification_category unc on unc.Id = uno.CategoryId
				left outer join unfyd_notification_events une on une.Id = uno.EventsId
				left outer join UserMaster UM on UM.Id = uno.CreatedBy
		        INNER JOIN UNFYD_PRODUCTS PM ON uno.ProductId = PM.Id 
				left outer join UserMaster UM1 on UM1.Id = uno.ModifiedBy
				 LEFT OUTER JOIN UserMaster UM2 ON uno.DeletedBy = UM2.ID
				WHERE  uno.ProcessId = @PROCESSID
					 drop table #TEMP29
			END
	  IF UPPER(@MODULENAME) = 'HSM-TEMPLATE' 
		  BEGIN	 	
			SELECT * INTO #TEMP30 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				TemplateName nvarchar(400)  '$.TemplateName',
				NameSpace nvarchar(400)  '$.NameSpace',
				MsgHeader nvarchar(40)  '$.MsgHeader',
				Body nvarchar(max)  '$.Body',
				Parameters nvarchar(max)  '$.Parameters',
				Footer nvarchar(500)  '$.Footer',
				Action nvarchar(50)  '$.Action',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');
				SELECT ROW_NUMBER() OVER(ORDER BY uht.Id  desc) as 'Sr No',UHT.ActionValue as 'Action Value',TemplateName 'Template Name',NameSpace 'Name Space',
				MsgHeader 'Message header', dbo.fn_parsehtml(Body) as 'Body',
				'['+Parameters+']' 'Parameters',Footer 'Footer',Action 'Action',
			  UM.UserName [Created By],dbo.[unfyd_fn_adm_getdatetime](UHT.CreatedOn,@PROCESSID,@DATEPRODUCTID) 'Created On',
			  UM1.UserName [Modified By],dbo.[unfyd_fn_adm_getdatetime](UHT.ModifiedOn,@PROCESSID,@DATEPRODUCTID) 'Modified On' ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UHT.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
			  from #TEMP30 UHT WITH (NOLOCK)
			  LEFT OUTER JOIN UserMaster UM ON UHT.CreatedBy = UM.Id
			  LEFT OUTER JOIN UserMaster UM1 ON UHT.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UHT.DeletedBy = UM2.ID
			  where  UHT.ProcessId = @PROCESSID  
					 drop table #TEMP30
			 END
	  IF UPPER(@MODULENAME) = 'EMAIL-TEMPLATE' 
		  BEGIN	 	
			SELECT * INTO #TEMP31 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				TemplateName nvarchar(400)  '$.TemplateName',
				TemplateType nvarchar(400)  '$.TemplateType',
				Description nvarchar(40)  '$.Description',
				Body nvarchar(max)  '$.Body',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');
				SELECT ROW_NUMBER() OVER(ORDER BY ET.Id  desc) as 'Sr No',ET.ActionValue as 'Action Value',TemplateName 'Template Name',
				Description,TemplateType,
				  um.[UserName] as 'Created By', um1.UserName as 'Modified By',
				  dbo.[unfyd_fn_adm_getdatetime](ET.CreatedOn,@PROCESSID,@DATEPRODUCTID) 'CreatedOn',
				 dbo.[unfyd_fn_adm_getdatetime](ET.ModifiedOn,@PROCESSID,@DATEPRODUCTID) 'ModifiedOn' ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](ET.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				 from #TEMP31 ET 
				 LEFT OUTER JOIN UserMaster UM ON ET.CreatedBy = UM.ID
				 LEFT OUTER JOIN UserMaster UM1 ON ET.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON ET.DeletedBy = UM2.ID
				 where ET.ProcessId =@PROCESSID 
					 drop table #TEMP31
			 END
	  IF UPPER(@MODULENAME) = 'SMS TEMPLATE' 
		  BEGIN	 	
			SELECT * INTO #TEMP32 from openjson (@JSONDATA) WITH (
		     Id Bigint '$.Id',
	        TemplateName nvarchar(400)  '$.TemplateName',
			Header nvarchar(400)  '$.Header',
			TemplateId nvarchar(40)  '$.TemplateId',
			TemplateMessage nvarchar(max)  '$.TemplateMessage',
	        ProcessId int '$.ProcessId',
	        CreatedBy bigint '$.CreatedBy',
	        CreatedOn datetime '$.CreatedOn',	        
			ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
	        ModifiedOn datetime'$.ModifiedOn');
			SELECT ROW_NUMBER() OVER(ORDER BY UST.Id  desc) as 'Sr No',UST.ActionValue as 'Action Value',TemplateName 'Template Name',
			UST.Header 'Message header', TemplateId 'Template Id',dbo.fn_parsehtml(TemplateMessage) as 'Body',
				  um.[UserName] as 'Created By', 
				  dbo.[unfyd_fn_adm_getdatetime](UST.CreatedOn,@PROCESSID,@DATEPRODUCTID) 'Created On',um1.UserName as 'Modified By',
				dbo.[unfyd_fn_adm_getdatetime](UST.ModifiedOn,@PROCESSID,@DATEPRODUCTID) 'Modified On' ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UST.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
			from #TEMP32 UST 
				LEFT OUTER JOIN UserMaster UM ON UST.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON UST.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UST.DeletedBy = UM2.ID
				where  UST.ProcessId = @PROCESSID  
				 drop table #TEMP32
	   END
	  IF UPPER(@MODULENAME) = 'VOICE-TEMPLATE' 
		  BEGIN	 	
			SELECT * INTO #TEMP33 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				TemplateName nvarchar(400)  '$.TemplateName',
				MsgHeader nvarchar(40)  '$.MsgHeader',
				Body nvarchar(max)  '$.Body',
				ParameterValue nvarchar(max)  '$.Parameters',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');
				SELECT ROW_NUMBER() OVER(ORDER BY UVT.Id  desc) as 'Sr No',UVT.ActionValue as 'Action Value',TemplateName ,
				MsgHeader 'Message header',dbo.fn_parsehtml(Body) as 'Body',UVT.ParameterValue 'Parameters ',
				UM.UserName 'Created By', dbo.[unfyd_fn_adm_getdatetime](UVT.CreatedOn,@PROCESSID,@DATEPRODUCTID) 'Created On', 
				UM1.UserName 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UVT.ModifiedOn,@PROCESSID,@DATEPRODUCTID) 'Modified On' ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UVT.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP33 UVT WITH (NOLOCK)
				  LEFT OUTER JOIN UserMaster UM ON UVT.CreatedBy = UM.Id
				  LEFT OUTER JOIN UserMaster UM1 ON UVT.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UVT.DeletedBy = UM2.ID
				  where  UVT.ProcessId = @PROCESSID 
					 drop table #TEMP33
		 END
	  IF UPPER(@MODULENAME) = 'VOICE-IVR-TEMPLATE' 
		  BEGIN	 	
			SELECT * INTO #TEMP34 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ServiceProvider nvarchar(400)  '$.ServiceProvider',
				CallFlowID nvarchar(400)  '$.CallFlowID',
				TemplateMessage nvarchar(max)  '$.TemplateMessage',
				DTMFJSON nvarchar(max)  '$.DTMFJSON',
				TemplateID nvarchar(400)  '$.TemplateID',
				NoOfParameters int  '$.NoOfParameters',
				DTMFOptions int  '$.DTMFOptions',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime '$.ModifiedOn');
				 SELECT ROW_NUMBER() OVER(ORDER BY TM.Id  desc) as 'Sr No',TM.ActionValue as 'Action Value',ServiceProvider as 'Service Provider', CallFlowID as 'Call Flow ID',
				 TemplateID as 'Template ID', TemplateMessage as 'Template Message', NoOfParameters as 'No Of Parameters',DTMFOptions as 'DTMF Options',
				DTMFJSON as 'DTMF JSON', 
				UM.UserName 'Created By', dbo.[unfyd_fn_adm_getdatetime](TM.CreatedOn,@PROCESSID,@DATEPRODUCTID) 'Created On', 
				UM1.UserName 'Modified By', dbo.[unfyd_fn_adm_getdatetime](TM.ModifiedOn,@PROCESSID,@DATEPRODUCTID) 'Modified On' ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](TM.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP34 TM
				left join [UserMaster] um on um.[Id]=TM.CreatedBy                            
				left join [UserMaster] um1 on um1.[Id]=TM.ModifiedBy
				 LEFT OUTER JOIN UserMaster UM2 ON TM.DeletedBy = UM2.ID
				where  TM.ProcessId =@PROCESSID
					 drop table #TEMP34
		 END
	  IF UPPER(@MODULENAME) = 'DOCUMENTS'   
		  BEGIN	 	
			SELECT * INTO #TEMP35 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ImageName nvarchar(400)  '$.ImageName',
				ImageURL nvarchar(max)  '$.ImageURL',
				Caption nvarchar(500)  '$.Caption',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				SELECT ROW_NUMBER() OVER(ORDER BY UDO.Id  desc) as 'Sr No',UDO.ActionValue as 'Action Value',ImageName,ImageURL,Caption,
				UM.UserName [Created By],dbo.[unfyd_fn_adm_getdatetime](UDO.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			   UM1.UserName [Modified By],dbo.[unfyd_fn_adm_getdatetime](UDO.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UDO.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On] 
				 from #TEMP35 UDO
				 LEFT OUTER JOIN UserMaster UM ON UDO.CreatedBy = UM.ID
				 LEFT OUTER JOIN UserMaster UM1 ON UDO.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON UDO.DeletedBy = UM2.ID
				 where  UDO.ProcessId =@PROCESSID 
					 drop table #TEMP35
		 END
	  IF UPPER(@MODULENAME) = 'EVENT'    
		  BEGIN	 	
			SELECT * INTO #TEMP36 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				Category nvarchar(400)  '$.Category',
				Description nvarchar(500)  '$.Description',
				ProcessId int '$.ProcessId',
	            ProductId int '$.ProductId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				SELECT ROW_NUMBER() OVER(ORDER BY unc.Id ) as 'Sr No',unc.ActionValue as 'Action Value', PM.ProductName as 'Product',unc.Category,unc.Description,
				UM.UserName [Created By], dbo.[unfyd_fn_adm_getdatetime](unc.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				UM1.UserName [Modified By] , dbo.[unfyd_fn_adm_getdatetime](unc.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](unc.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP36 unc
				LEFT OUTER JOIN UserMaster UM ON UM.Id  = unc.CreatedBy      
				LEFT OUTER JOIN UserMaster UM1 ON UM1.Id = unc.ModifiedBy 
				 LEFT OUTER JOIN UserMaster UM2 ON unc.DeletedBy = UM2.ID
		        INNER JOIN UNFYD_PRODUCTS PM ON unc.ProductId = PM.Id    
				WHERE  unc.ProcessId = @PROCESSID
					drop table #TEMP36
		 END
	  IF UPPER(@MODULENAME) = 'PRODUCTGROUP'    
		  BEGIN	 	
			SELECT * INTO #TEMP37 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				CustProduct nvarchar(400)  '$.CustProduct',
				Description nvarchar(500)  '$.Description',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				select ROW_NUMBER() OVER (ORDER BY UHF.Id DESC) as 'Sr No',UHF.ActionValue as 'Action Value',CustProduct 'Group Name',Description,
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UHF.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UHF.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UHF.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP37 UHF
				LEFT OUTER JOIN UserMaster UM ON UHF.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON UHF.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UHF.DeletedBy = UM2.ID
				where UHF.ProcessId =@PROCESSID
					drop table #TEMP37
		 END
	  IF UPPER(@MODULENAME) = 'PRODUCTCATEGORY'     
		  BEGIN	 	
			SELECT * INTO #TEMP38 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				Category nvarchar(400)  '$.Category',
				Description nvarchar(500)  '$.Description',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				select ROW_NUMBER() OVER (ORDER BY UPC.Id DESC) as 'Sr No',UPC.ActionValue as 'Action Value',[Category] 'Category Name',Description,
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UPC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UPC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UPC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP38 UPC
				LEFT OUTER JOIN UserMaster UM ON UPC.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON UPC.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UPC.DeletedBy = UM2.ID
				where UPC.ProcessId =@PROCESSID
					drop table #TEMP38
		 END
	  IF UPPER(@MODULENAME) = 'PRODUCTSUBCATEGORY'     
		  BEGIN	 	
			SELECT * INTO #TEMP39 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				SubCategory nvarchar(400)  '$.SubCategory',
				Description nvarchar(500)  '$.Description',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				select ROW_NUMBER() OVER (ORDER BY UPSC.Id DESC) as 'Sr No',UPSC.ActionValue as 'Action Value',[SubCategory] as 'Sub Category Name',Description,
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UPSC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UPSC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UPSC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP39 UPSC
				LEFT OUTER JOIN UserMaster UM ON UPSC.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON UPSC.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UPSC.DeletedBy = UM2.ID
				where UPSC.ProcessId =@PROCESSID
					drop table #TEMP39
		 END
	 
	 --IF UPPER(@MODULENAME) = 'CHANNELCONFIGURATION'  
		--  BEGIN	 	
		--	SELECT * INTO #TEMP40 from openjson (@JSONDATA) WITH (
		--		Id Bigint '$.Id',
		--		ChannelID Bigint '$.ChannelID',
		--		ChannelSrcID Bigint '$.ChannelSrcID',
		--		UniqueId nvarchar(400) '$.UniqueId',
		--		ConfigKey nvarchar(400)  '$.ConfigKey',
		--		ConfigValue nvarchar(400)  '$.ConfigValue',
		--		ChannelName nvarchar(400)  '$.ChannelName',
		--		ProcessId int '$.ProcessId',
		--		CreatedBy bigint '$.CreatedBy',
		--		CreatedOn datetime '$.CreatedOn',				
		--		ModifiedBy bigint '$.ModifiedBy',
		--		ActionValue  nvarchar(500) '$.ActionValue',
		--		DeletedOn datetime '$.DeletedOn',
		--		DeletedBy Bigint '$.DeletedBy',
		--		ModifiedOn datetime'$.ModifiedOn');	
			
		--		select ROW_NUMBER() OVER (ORDER BY UWC.Id DESC) as 'Sr No',UWC.ActionValue as 'Action Value', dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
		--		UWC.ChannelName as 'Channel Name',UWC.ConfigKey as 'Config Key', UWC.ConfigValue as 'Config Value',
		--		UWC.ChannelSrcID as 'Channel Source ID',UWC.UniqueId as 'Unique Id',
		--		um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UWC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
		--		um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UWC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
		--		 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UWC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
		--		from #TEMP40 UWC
		--		INNER JOIN ChannelMaster CM ON UWC.ChannelID = CM.Id 
		--		LEFT OUTER JOIN UserMaster UM ON UWC.CreatedBy = UM.Id
		--		 LEFT OUTER JOIN UserMaster UM2 ON UWC.DeletedBy = UM2.ID
		--		LEFT OUTER JOIN UserMaster UM1 ON UWC.ModifiedBy = UM1.Id
		--		where UWC.ProcessId =@PROCESSID
		--			drop table #TEMP40
		-- END
	 
--	IF UPPER(@MODULENAME) = 'CHANNELCONFIGURATION'  
--BEGIN	
--	SELECT * INTO #TEMP40 
--	FROM OPENJSON(@JSONDATA) 
--	WITH (
--		Id BIGINT '$.Id',
--		ChannelID BIGINT '$.ChannelID',
--		ChannelSrcID BIGINT '$.ChannelSrcID',
--		ChannelSourceNames NVARCHAR(400) '$.ChannelSourceNames',
--		UniqueId NVARCHAR(400) '$.UniqueId',
--		ConfigKey NVARCHAR(400) '$.ConfigKey',
--		ConfigValue NVARCHAR(400) '$.ConfigValue',
--		ChannelName NVARCHAR(400) '$.ChannelName',
--		ProcessId INT '$.ProcessId',
--		CreatedBy BIGINT '$.CreatedBy',
--		CreatedOn DATETIME '$.CreatedOn',
--		ModifiedBy BIGINT '$.ModifiedBy',
--		ActionValue NVARCHAR(500) '$.ActionValue',
--		DeletedOn DATETIME '$.DeletedOn',
--		DeletedBy BIGINT '$.DeletedBy',
--		ModifiedOn DATETIME '$.ModifiedOn'
--	);

--	-- SELECT for DELETE only
--	IF EXISTS (SELECT 1 FROM #TEMP40 WHERE ActionValue = 'Soft Delete' OR ActionValue = 'DELETE')
--	BEGIN
--		SELECT 
--			ROW_NUMBER() OVER (ORDER BY UWC.Id DESC) AS 'Sr No',
--			UWC.ActionValue AS 'Action Value',
--			dbo.UNFYD_GET_CHANNEL_ICON(CM.ChannelName) AS 'Channel',
--			UWC.ChannelName AS 'Channel Name',
--			UWC.ChannelSourceNames AS 'ChannelSourceNames',
--			UM.UserName AS 'Created By',
--			dbo.unfyd_fn_adm_getdatetime(UWC.CreatedOn, @PROCESSID, @DATEPRODUCTID) AS [Created On],
--			UM1.UserName AS 'Modified By',
--			dbo.unfyd_fn_adm_getdatetime(UWC.ModifiedOn, @PROCESSID, @DATEPRODUCTID) AS [Modified On],
--			UM2.UserName AS 'Deleted By',
--			dbo.unfyd_fn_adm_getdatetime(UWC.DeletedOn, @PROCESSID, @DATEPRODUCTID) AS [Deleted On]
--		FROM #TEMP40 UWC
--		INNER JOIN ChannelMaster CM ON UWC.ChannelID = CM.Id 
--		LEFT JOIN UserMaster UM ON UWC.CreatedBy = UM.Id
--		LEFT JOIN UserMaster UM1 ON UWC.ModifiedBy = UM1.Id
--		LEFT JOIN UserMaster UM2 ON UWC.DeletedBy = UM2.Id
--		WHERE UWC.ProcessId = @PROCESSID;
--	END
--	-- SELECT for INSERT / UPDATE
--	ELSE
--	BEGIN
--		SELECT 
--			ROW_NUMBER() OVER (ORDER BY UWC.Id DESC) AS 'Sr No',
--			UWC.ActionValue AS 'Action Value',
--			dbo.UNFYD_GET_CHANNEL_ICON(CM.ChannelName) AS 'Channel',
--			UWC.ChannelName AS 'Channel Name',
--			UWC.ConfigKey AS 'Config Key',
--			UWC.ConfigValue AS 'Config Value',
--			UWC.ChannelSourceNames AS 'ChannelSourceNames',
--			UWC.ChannelSrcID AS 'Channel Source ID',
--			UWC.UniqueId AS 'Unique Id',
--			UM.UserName AS 'Created By',
--			dbo.unfyd_fn_adm_getdatetime(UWC.CreatedOn, @PROCESSID, @DATEPRODUCTID) AS [Created On],
--			UM1.UserName AS 'Modified By',
--			dbo.unfyd_fn_adm_getdatetime(UWC.ModifiedOn, @PROCESSID, @DATEPRODUCTID) AS [Modified On],
--			UM2.UserName AS 'Deleted By',
--			dbo.unfyd_fn_adm_getdatetime(UWC.DeletedOn, @PROCESSID, @DATEPRODUCTID) AS [Deleted On]
--		FROM #TEMP40 UWC
--		INNER JOIN ChannelMaster CM ON UWC.ChannelID = CM.Id 
--		LEFT JOIN UserMaster UM ON UWC.CreatedBy = UM.Id
--		LEFT JOIN UserMaster UM1 ON UWC.ModifiedBy = UM1.Id
--		LEFT JOIN UserMaster UM2 ON UWC.DeletedBy = UM2.Id
--		LEFT JOIN UNFYD_TALK_CHANNELSOURCE_MST CMT ON UWC.ChannelSrcID = CMT.Id
--		WHERE UWC.ProcessId = @PROCESSID;
--	END

--	DROP TABLE #TEMP40;
--END



--IF UPPER(@MODULENAME) = 'CHANNELCONFIGURATION'  
--BEGIN	
--	SELECT * INTO #TEMP40 
--	FROM OPENJSON(@JSONDATA) 
--	WITH (
--		Id BIGINT '$.Id',
--		ChannelID BIGINT '$.ChannelID',
--		-- Removed ChannelSrcID
--		ChannelSourceNames NVARCHAR(400) '$.ChannelSourceNames',
--		UniqueId NVARCHAR(400) '$.UniqueId',
--		ConfigKey NVARCHAR(400) '$.ConfigKey',
--		ConfigValue NVARCHAR(400) '$.ConfigValue',
--		ChannelName NVARCHAR(400) '$.ChannelName',
--		ProcessId INT '$.ProcessId',
--		CreatedBy BIGINT '$.CreatedBy',
--		CreatedOn DATETIME '$.CreatedOn',
--		ModifiedBy BIGINT '$.ModifiedBy',
--		ActionValue NVARCHAR(500) '$.ActionValue',
--		DeletedOn DATETIME '$.DeletedOn',
--		DeletedBy BIGINT '$.DeletedBy',
--		ModifiedOn DATETIME '$.ModifiedOn'
--	);

--	-- SELECT for DELETE only
--	IF EXISTS (SELECT 1 FROM #TEMP40 WHERE ActionValue = 'Soft Delete' OR ActionValue = 'DELETE' OR ActionValue = 'ACTIVATE')
--	BEGIN
--		SELECT 
--			ROW_NUMBER() OVER (ORDER BY UWC.Id DESC) AS 'Sr No',
--			UWC.ActionValue AS 'Action Value',
--			dbo.UNFYD_GET_CHANNEL_ICON(CM.ChannelName) AS 'Channel',
--			UWC.ChannelName AS 'Channel Name',
--			CMT.ChannelSourceNames AS 'Channel Source Name',
--			UM.UserName AS 'Created By',
--			dbo.unfyd_fn_adm_getdatetime(UWC.CreatedOn, @PROCESSID, @DATEPRODUCTID) AS [Created On],
--			UM1.UserName AS 'Modified By',
--			dbo.unfyd_fn_adm_getdatetime(UWC.ModifiedOn, @PROCESSID, @DATEPRODUCTID) AS [Modified On],
--			UM2.UserName AS 'Deleted By',
--			dbo.unfyd_fn_adm_getdatetime(UWC.DeletedOn, @PROCESSID, @DATEPRODUCTID) AS [Deleted On]
--		FROM #TEMP40 UWC
--		INNER JOIN ChannelMaster CM ON UWC.ChannelID = CM.Id 
--		LEFT JOIN UserMaster UM ON UWC.CreatedBy = UM.Id
--		LEFT JOIN UserMaster UM1 ON UWC.ModifiedBy = UM1.Id
--		LEFT JOIN UserMaster UM2 ON UWC.DeletedBy = UM2.Id
--		LEFT JOIN UNFYD_TALK_CHANNELSOURCE_MST CMT ON CAST(UWC.UniqueId AS BIGINT) = CMT.Id
--		WHERE UWC.ProcessId = @PROCESSID;
--	END
--	-- SELECT for INSERT / UPDATE
--	ELSE
--	BEGIN
--		SELECT 
--			ROW_NUMBER() OVER (ORDER BY UWC.Id DESC) AS 'Sr No',
--			UWC.ActionValue AS 'Action Value',
--			dbo.UNFYD_GET_CHANNEL_ICON(CM.ChannelName) AS 'Channel',
--			UWC.ChannelName AS 'Channel Name',
--			UWC.ConfigKey AS 'Config Key',
--			UWC.ConfigValue AS 'Config Value',
--		--	CMT.ChannelSourceNames AS 'Channel Source Name',
--			UWC.UniqueId AS 'Unique Id',
--			UM.UserName AS 'Created By',
--			dbo.unfyd_fn_adm_getdatetime(UWC.CreatedOn, @PROCESSID, @DATEPRODUCTID) AS [Created On],
--			UM1.UserName AS 'Modified By',
--			dbo.unfyd_fn_adm_getdatetime(UWC.ModifiedOn, @PROCESSID, @DATEPRODUCTID) AS [Modified On],
--			UM2.UserName AS 'Deleted By',
--			dbo.unfyd_fn_adm_getdatetime(UWC.DeletedOn, @PROCESSID, @DATEPRODUCTID) AS [Deleted On]
--		FROM #TEMP40 UWC
--		INNER JOIN ChannelMaster CM ON UWC.ChannelID = CM.Id 
--		LEFT JOIN UserMaster UM ON UWC.CreatedBy = UM.Id
--		LEFT JOIN UserMaster UM1 ON UWC.ModifiedBy = UM1.Id
--		LEFT JOIN UserMaster UM2 ON UWC.DeletedBy = UM2.Id
--		--LEFT JOIN UNFYD_TALK_CHANNELSOURCE_MST CMT ON CAST(UWC.UniqueId AS BIGINT) = CMT.Id
--		WHERE UWC.ProcessId = @PROCESSID;
--	END

--	DROP TABLE #TEMP40;
--END

IF UPPER(@MODULENAME) = 'CHANNELCONFIGURATION'  
BEGIN	
	SELECT * INTO #TEMP40 
	FROM OPENJSON(@JSONDATA) 
	WITH (
		Id BIGINT '$.Id',
		ChannelID BIGINT '$.ChannelID',
		ChannelSourceNames NVARCHAR(400) '$.ChannelSourceNames',
		UniqueId NVARCHAR(400) '$.UniqueId',
		ConfigKey NVARCHAR(400) '$.ConfigKey',
		ConfigValue NVARCHAR(400) '$.ConfigValue',
		ChannelName NVARCHAR(400) '$.ChannelName',
		ProcessId INT '$.ProcessId',
		CreatedBy BIGINT '$.CreatedBy',
		CreatedOn DATETIME '$.CreatedOn',
		ModifiedBy BIGINT '$.ModifiedBy',
		ActionValue NVARCHAR(500) '$.ActionValue',
		DeletedOn DATETIME '$.DeletedOn',
		DeletedBy BIGINT '$.DeletedBy',
		ModifiedOn DATETIME '$.ModifiedOn'
	);

	-- ? DELETE block
	IF EXISTS (SELECT 1 FROM #TEMP40 WHERE ActionValue = 'Soft Delete' OR ActionValue = 'DELETE')
	BEGIN
		SELECT 
			ROW_NUMBER() OVER (ORDER BY UWC.Id DESC) AS 'Sr No',
			UWC.ActionValue AS 'Action Value',
			dbo.UNFYD_GET_CHANNEL_ICON(UWC.ChannelName) AS 'Channel',
			UWC.ChannelName AS 'Channel Name',
			UWC.ChannelSourceNames AS 'Channel Source Name',
			UM.UserName AS 'Created By',
			dbo.unfyd_fn_adm_getdatetime(UWC.CreatedOn, @PROCESSID, @DATEPRODUCTID) AS [Created On],
			UM1.UserName AS 'Modified By',
			dbo.unfyd_fn_adm_getdatetime(UWC.ModifiedOn, @PROCESSID, @DATEPRODUCTID) AS [Modified On],
			UM2.UserName AS 'Deleted By',
			dbo.unfyd_fn_adm_getdatetime(UWC.DeletedOn, @PROCESSID, @DATEPRODUCTID) AS [Deleted On]
		FROM #TEMP40 UWC
		INNER JOIN ChannelMaster CM ON UWC.ChannelID = CM.Id 
		LEFT JOIN UserMaster UM ON UWC.CreatedBy = UM.Id
		LEFT JOIN UserMaster UM1 ON UWC.ModifiedBy = UM1.Id
		LEFT JOIN UserMaster UM2 ON UWC.DeletedBy = UM2.Id
		WHERE UWC.ProcessId = @PROCESSID;
	END

	-- ? ACTIVATE block
	ELSE IF EXISTS (SELECT 1 FROM #TEMP40 WHERE ActionValue = 'ACTIVATE')
	BEGIN
		SELECT 
			ROW_NUMBER() OVER (ORDER BY UWC.Id DESC) AS 'Sr No',
			UWC.ActionValue AS 'Action Value',
			dbo.UNFYD_GET_CHANNEL_ICON(UWC.ChannelName) AS 'Channel',
			UWC.ChannelName AS 'Channel Name',
			UWC.ChannelSourceNames AS 'Channel Source Name',
			UM.UserName AS 'Created By',
			dbo.unfyd_fn_adm_getdatetime(UWC.CreatedOn, @PROCESSID, @DATEPRODUCTID) AS [Created On],
			UM1.UserName AS 'Modified By',
			dbo.unfyd_fn_adm_getdatetime(UWC.ModifiedOn, @PROCESSID, @DATEPRODUCTID) AS [Modified On],
			UM2.UserName AS 'Deleted By',
			dbo.unfyd_fn_adm_getdatetime(UWC.DeletedOn, @PROCESSID, @DATEPRODUCTID) AS [Deleted On]
		FROM #TEMP40 UWC
		INNER JOIN ChannelMaster CM ON UWC.ChannelID = CM.Id 
		LEFT JOIN UserMaster UM ON UWC.CreatedBy = UM.Id
		LEFT JOIN UserMaster UM1 ON UWC.ModifiedBy = UM1.Id
		LEFT JOIN UserMaster UM2 ON UWC.DeletedBy = UM2.Id
		WHERE UWC.ProcessId = @PROCESSID;
	END

	-- ? INSERT / UPDATE block
	ELSE
	BEGIN
		SELECT 
			ROW_NUMBER() OVER (ORDER BY UWC.Id DESC) AS 'Sr No',
			UWC.ActionValue AS 'Action Value',
			dbo.UNFYD_GET_CHANNEL_ICON(CM.ChannelName) AS 'Channel',
			UWC.ChannelName AS 'Channel Name',
			UWC.ConfigKey AS 'Config Key',
			UWC.ConfigValue AS 'Config Value',
			UWC.ChannelSourceNames AS 'Channel Source Name',
			UWC.UniqueId AS 'Unique Id',
			UM.UserName AS 'Created By',
			dbo.unfyd_fn_adm_getdatetime(UWC.CreatedOn, @PROCESSID, @DATEPRODUCTID) AS [Created On],
			UM1.UserName AS 'Modified By',
			dbo.unfyd_fn_adm_getdatetime(UWC.ModifiedOn, @PROCESSID, @DATEPRODUCTID) AS [Modified On],
			UM2.UserName AS 'Deleted By',
			dbo.unfyd_fn_adm_getdatetime(UWC.DeletedOn, @PROCESSID, @DATEPRODUCTID) AS [Deleted On]
		FROM #TEMP40 UWC
		INNER JOIN ChannelMaster CM ON UWC.ChannelID = CM.Id 
		LEFT JOIN UserMaster UM ON UWC.CreatedBy = UM.Id
		LEFT JOIN UserMaster UM1 ON UWC.ModifiedBy = UM1.Id
		LEFT JOIN UserMaster UM2 ON UWC.DeletedBy = UM2.Id
		WHERE UWC.ProcessId = @PROCESSID;
	END

	DROP TABLE #TEMP40;
END

	 IF UPPER(@MODULENAME) = 'EMAILCONFIGURATION'  
        BEGIN	 	
            SELECT * INTO #TEMP41 from openjson (@JSONDATA) WITH (
                Id Bigint '$.Id',
				ChannelID Bigint '$.ChannelID',
                ChannelSrcID Bigint '$.ChannelSrcID',
                UniqueId nvarchar(400) '$.UniqueId',
                ConfigKey nvarchar(400)  '$.ConfigKey',
                ConfigValue nvarchar(400)  '$.ConfigValue',
                ChannelName nvarchar(400)  '$.ChannelName',
                ProcessId int '$.ProcessId',
                CreatedBy bigint '$.CreatedBy',
                CreatedOn datetime '$.CreatedOn',                
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
                ModifiedOn datetime'$.ModifiedOn');			
                select ROW_NUMBER() OVER (ORDER BY UEC.Id DESC) as 'Sr No',UEC.ActionValue as 'Action Value', dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
				UEC.ChannelName as 'Channel Name',UEC.ConfigKey as 'Config Key', UEC.ConfigValue as 'Config Value',
				UEC.ChannelSrcID as 'Channel Source ID',UEC.UniqueId as 'Unique Id',
                um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UEC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
                um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UEC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UEC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
                from #TEMP41 UEC
				INNER JOIN ChannelMaster CM ON UEC.ChannelID = CM.Id 
                LEFT OUTER JOIN UserMaster UM ON UEC.CreatedBy = UM.Id
                LEFT OUTER JOIN UserMaster UM1 ON UEC.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UEC.DeletedBy = UM2.ID
                where UEC.ProcessId =@PROCESSID
                    drop table #TEMP41
        END
      IF UPPER(@MODULENAME) = 'OFFLINEDAYS'  
		BEGIN	 	
			SELECT * INTO #TEMP42 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ChannelId Bigint '$.ChannelId',
				OfflineDay nvarchar(400) '$.OfflineDay',
				AllDay bit '$.AllDay',
				FirstDay bit '$.FirstDay',
				SecondDay bit '$.SecondDay',
				ThirdDay bit '$.ThirdDay',
				FourthDay bit '$.FourthDay',
				FifthDay bit '$.FifthDay',
				SixDay bit '$.SixDay',
				OfflineMessage nvarchar(400)  '$.OfflineMessage',
				LanguageCode nvarchar(400)  '$.LanguageCode',
				ChannelName nvarchar(400)  '$.ChannelName',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DELETEDON',
				DeletedBy Bigint '$.DELETEDBY',
				ModifiedOn datetime'$.ModifiedOn');	
				SELECT ROW_NUMBER() OVER(ORDER BY OD.Id ) as 'Sr No',OD.ActionValue as 'Action Value',OD.OfflineDay [Day],
				case when AllDay = 1 then 'All '+offlineday 
				else STUFF(
				case when FirstDay = 1 then '-First' else '' end + 
				case when SecondDay = 1 then '-Second' else '' end + 
				case when ThirdDay = 1 then '-Third' else '' end + 
				case when FourthDay = 1 then '-Fourth' else '' end +
				case when FifthDay = 1 then '-Fifth' else '' end ,1,1,'') end  [Offline Week],
				dbo.UNFYD_GET_CHANNEL_ICON(CM.channelName) Channel, OD.OfflineMessage [Auto Response],
				UM.UserName [Created By], dbo.[unfyd_fn_adm_getdatetime](OD.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				UM1.UserName [Modified By],dbo.[unfyd_fn_adm_getdatetime](OD.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](OD.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				FROM #TEMP42 OD   WITH (NOLOCK)        
				LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON OD.CreatedBy = UM.Id  
				LEFT OUTER JOIN UserMaster UM1 WITH (NOLOCK) ON OD.ModifiedBy = UM1.Id 
				LEFT OUTER JOIN UserMaster UM2 ON OD.DeletedBy = UM2.ID   
		   LEFT OUTER JOIN ChannelMaster CM ON OD.ChannelId = CM.Id    
				WHERE OD.ProcessId = @PROCESSID 
				drop table #TEMP42
		END
	  IF UPPER(@MODULENAME) = 'ONLINEHOURS'  
		BEGIN	 	
			SELECT * INTO #TEMP43 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ChannelId Bigint '$.ChannelId',
				OfflineHrsDay nvarchar(400) '$.OfflineHrsDay',
				OfflineStartTime nvarchar(400) '$.OfflineStartTime',
				OfflineEndTime nvarchar(400) '$.OfflineEndTime',
				OfflineMessage nvarchar(400)  '$.OfflineMessage',
				ChannelName nvarchar(400)  '$.ChannelName',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');	
				SELECT ROW_NUMBER() OVER(ORDER BY OH.Id ) as 'Sr No',OH.ActionValue as 'Action Value',OfflineHrsDay  [Day] ,OfflineStartTime + '-' + OfflineEndTime [Start & End Time] 
			   ,OH.OfflineMessage [Auto Response]  ,dbo.UNFYD_GET_CHANNEL_ICON(CM.channelName) Channel
			   ,UM.UserName [Created By] ,dbo.[unfyd_fn_adm_getdatetime](OH.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			   UM1.UserName [Modified By] ,dbo.[unfyd_fn_adm_getdatetime](OH.ModifiedOn,@PROCESSID,@DATEPRODUCTID)[Modified On]  ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](OH.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
			  FROM #TEMP43 OH   WITH (NOLOCK) 
			  LEFT OUTER JOIN UserMaster UM ON OH.CreatedBy = UM.Id  
			  LEFT OUTER JOIN UserMaster UM1 ON OH.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON OH.DeletedBy = UM2.ID     
		   LEFT OUTER JOIN ChannelMaster CM ON OH.ChannelId = CM.Id    
			  WHERE OH.ProcessId = @PROCESSID 
			   ORDER BY       
				 CASE      
					  WHEN OfflineHrsDay = 'Sunday' THEN 1      
					  WHEN OfflineHrsDay = 'Monday' THEN 2      
					  WHEN OfflineHrsDay = 'Tuesday' THEN 3      
					  WHEN OfflineHrsDay = 'Wednesday' THEN 4      
					  WHEN OfflineHrsDay = 'Thursday' THEN 5      
					  WHEN OfflineHrsDay = 'Friday' THEN 6      
					  WHEN OfflineHrsDay = 'Saturday' THEN 7      
				 END ASC 
				drop table #TEMP43
		END
	  IF UPPER(@MODULENAME) = 'APPSETTINGS' 
		BEGIN	 	
			SELECT * INTO #TEMP44 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ParentControlId Bigint '$.ParentControlId',
				LabelName nvarchar(400) '$.LabelName',
				ConfigKey nvarchar(400) '$.ConfigKey',
				Status bit '$.Status',
				ProductId Bigint  '$.ProductId',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');	
				SELECT ROW_NUMBER() OVER(ORDER BY UAS.Id ) as 'Sr No',UAS.ActionValue as 'Action Value',LabelName as 'Label Name',ConfigKey as 'Config Key'  ,
				ParentControlId as 'Parent Control Id',PM.ProductName as 'Product', Status
			   ,UM.UserName [Created By] ,dbo.[unfyd_fn_adm_getdatetime](UAS.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			   UM1.UserName [Modified By] ,dbo.[unfyd_fn_adm_getdatetime](UAS.ModifiedOn,@PROCESSID,@DATEPRODUCTID)[Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UAS.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On] 
			  FROM #TEMP44 UAS   WITH (NOLOCK) 
			  LEFT OUTER JOIN UserMaster UM ON UAS.CreatedBy = UM.Id 
				INNER JOIN UNFYD_PRODUCTS PM ON UAS.ProductId = PM.Id 
				 LEFT OUTER JOIN UserMaster UM2 ON UAS.DeletedBy = UM2.ID
			  LEFT OUTER JOIN UserMaster UM1 ON UAS.ModifiedBy = UM1.Id  
			  WHERE UAS.ProcessId = @PROCESSID 
		   
				drop table #TEMP44
		END
	  IF UPPER(@MODULENAME) = 'SECURITYANDCOMPLIANCE'
		BEGIN	 	
			SELECT * INTO #TEMP45 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				DisplayName nvarchar(400) '$.DisplayName',
				ConfigKey nvarchar(400) '$.ConfigKey',
				ConfigValue nvarchar(400) '$.ConfigValue',
				Status bit '$.Status',
				ProductName nvarchar(400)  '$.ProductName',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');	
				SELECT ROW_NUMBER() OVER(ORDER BY USC.Id ) as 'Sr No',USC.ActionValue as 'Action Value',DisplayName as 'Display Name',ConfigKey as 'Config Key'  ,
				ConfigValue 'Config Value',ProductName, Status
			   ,UM.UserName [Created By] ,dbo.[unfyd_fn_adm_getdatetime](USC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			   UM1.UserName [Modified By] ,dbo.[unfyd_fn_adm_getdatetime](USC.ModifiedOn,@PROCESSID,@DATEPRODUCTID)[Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](USC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On] 
			  FROM #TEMP45 USC  
			  LEFT OUTER JOIN UserMaster UM ON USC.CreatedBy = UM.Id  
			  LEFT OUTER JOIN UserMaster UM1 ON USC.ModifiedBy = UM1.Id 
				 LEFT OUTER JOIN UserMaster UM2 ON USC.DeletedBy = UM2.ID 
			  WHERE USC.ProcessId = @PROCESSID 		   
            drop table #TEMP45
      END

      IF UPPER(@MODULENAME) = 'BRANDING'
		BEGIN	 	
			SELECT * INTO #TEMP46 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				product nvarchar(400) '$.product',
				loginheaderimg nvarchar(max) '$.loginheaderimg',
				loginImgStatus bit '$.loginImgStatus',
				loginheadertext nvarchar(max) '$.loginheadertext',
				loginheadertextStatus bit '$.loginheadertextStatus',
				bannerimg nvarchar(max) '$.bannerimg',
				copyrighttext nvarchar(max) '$.copyrighttext',
				copyrighttextStatus bit '$.copyrighttextStatus',
				copyrighturl nvarchar(max) '$.copyrighturl',
				copyrighturlStatus bit '$.copyrighturlStatus',
				headerimg nvarchar(max) '$.headerimg',
				headerImgStatus bit '$.headerImgStatus',
				headertext nvarchar(max) '$.headertext',
				headertextStatus bit '$.headertextStatus',
				footertext nvarchar(max) '$.footertext',
				footertextStatus bit '$.footertextStatus',
				footerurl nvarchar(max) '$.footerurl',
				footerurlStatus bit '$.footerurlStatus',
				ProductId Bigint'$.ProductId',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');	
				SELECT ROW_NUMBER() OVER(ORDER BY UB.Id ) as 'Sr No',UB.ActionValue as 'Action Value',product as 'Product Name ',loginheaderimg as 'Login Header Image'  ,
				loginImgStatus 'Login Image Status',loginheadertext as 'Login Header Text',loginheadertextStatus as 'Login Header Text Status',
				bannerimg as 'Banner Image',copyrighttext as 'CopyRight Text', copyrighttextStatus as 'CopyRight Text Status',
				copyrighturl as 'CopyRight Url',copyrighturlStatus as 'CopyRight Url Status',headerimg as 'Header Image', headerImgStatus as 'Header Image Status ',
				headertext as ' Header Text',headertextStatus as ' Header Text Status',footertext as ' Footer Text',footertextStatus as ' Footer Text Status',
				footerurl as 'Footer Url',footerurlStatus as 'Footer Url Status'
			   ,UM.UserName [Created By] ,dbo.[unfyd_fn_adm_getdatetime](UB.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			   UM1.UserName [Modified By] ,dbo.[unfyd_fn_adm_getdatetime](UB.ModifiedOn,@PROCESSID,@DATEPRODUCTID)[Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UB.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On] 
			  FROM #TEMP46 UB 
			  LEFT OUTER JOIN UserMaster UM ON UB.CreatedBy = UM.Id  
			  LEFT OUTER JOIN UserMaster UM1 ON UB.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UB.DeletedBy = UM2.ID  
			  WHERE UB.ProcessId = @PROCESSID 		   
            drop table #TEMP46
      END
	  IF UPPER(@MODULENAME) = 'SPAMCONTROL'
		BEGIN	 	
			SELECT * INTO #TEMP47 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				RuleType nvarchar(400) '$.RuleType',
				RuleName nvarchar(400) '$.RuleName',
				Action nvarchar(400) '$.Action',
				Status bit '$.Status',
				ProductId Bigint  '$.ProductId',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');	
				SELECT ROW_NUMBER() OVER(ORDER BY SC.Id  desc) as 'Sr No',SC.ActionValue as 'Action Value',RuleType [Rule Type], RuleName [Rule Name] ,PM.ProductName as 'Product',Action as 'Action Name', 
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](SC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](SC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](SC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
					from #TEMP47 SC
				LEFT OUTER JOIN UserMaster UM ON SC.CreatedBy = UM.ID
				LEFT OUTER JOIN UserMaster UM1 ON SC.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON SC.DeletedBy = UM2.ID 
		        INNER JOIN UNFYD_PRODUCTS PM ON SC.ProductId = PM.Id    
				where SC.ProcessId =@PROCESSID 	   
			drop table #TEMP47
		END
	  IF UPPER(@MODULENAME) = 'FEATURECONTROLS' 
			BEGIN	 	
				SELECT * INTO #TEMP48 from openjson (@JSONDATA) WITH (
					Id Bigint '$.Id',
					ParentControlId Bigint '$.ParentControlId',
					AccessControlId Bigint '$.AccessControlId',
					ModuleName nvarchar(400) '$.ModuleName',
					ConfigKey nvarchar(400) '$.ConfigKey',
					ConfigValue nvarchar(400) '$.ConfigValue',
					Status bit '$.Status',
					ProductName nvarchar(400)  '$.ProductName',
					ProcessId int '$.ProcessId',
					CreatedBy bigint '$.CreatedBy',
					CreatedOn datetime '$.CreatedOn',					
					ModifiedBy bigint '$.ModifiedBy',
					ActionValue  nvarchar(500) '$.ActionValue',
					DeletedOn datetime '$.DeletedOn',
					DeletedBy Bigint '$.DeletedBy',
					ModifiedOn datetime'$.ModifiedOn');	
					SELECT ROW_NUMBER() OVER(ORDER BY FC.Id  desc) as 'Sr No',FC.ActionValue as 'Action Value', AccessControlId as 'Access Control Id', ModuleName as 'Module Name',
					ProductName as 'Product Name',
					ConfigKey as 'Config Key', ConfigValue 'Config Value',ParentControlId as 'Parent Control Id' ,Status,
					um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](FC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
					um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](FC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](FC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
					 from #TEMP48 FC
					LEFT OUTER JOIN UserMaster UM ON FC.CreatedBy = UM.ID
					LEFT OUTER JOIN UserMaster UM1 ON FC.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON FC.DeletedBy = UM2.ID
					where FC.ProcessId =@PROCESSID 	   
				drop table #TEMP48
		   END
  	  IF UPPER(@MODULENAME) = 'ACCESSCONTROL'    
		  BEGIN	 
			SELECT * INTO #TEMP49 from openjson (@JSONDATA) WITH (
				 Id Bigint '$.Id',
				ControlName nvarchar(200) '$.ControlName',
				Description nvarchar(500)  '$.Description',
				ProcessId int '$.ProcessId',
				ProductId int '$.ProductId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');
				SELECT ROW_NUMBER() OVER(ORDER BY UH.Id  desc) as 'Sr No',UH.ActionValue as 'Action Value', UH.ControlName [Control Name],UH.ControlName,PM.ProductName as 'Product',
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UH.CreatedOn,@PROCESSID,@DATEPRODUCTID) 'Created On',
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UH.ModifiedOn,@PROCESSID,@DATEPRODUCTID) 'Modified On',							 
			     um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UH.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				FROM #TEMP49 UH
				 LEFT OUTER JOIN UserMaster UM ON UH.CreatedBy = UM.ID
				 LEFT OUTER JOIN UserMaster UM1 ON UH.ModifiedBy = UM1.ID
				INNER JOIN UNFYD_PRODUCTS PM ON UH.ProductId = PM.Id 
				 LEFT OUTER JOIN UserMaster UM2 ON UH.DeletedBy = UM2.ID
				WHERE UH.ProcessId = @PROCESSID 
				 drop table #TEMP49
		 END
	  IF UPPER(@MODULENAME) = 'CONFIGMANAGER' 
		BEGIN	 	
			SELECT * INTO #TEMP50 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				LanguageCode nvarchar(400) '$.LanguageCode',
				ConfigName nvarchar(400) '$.ConfigName',
				SubCategory nvarchar(400)  '$.SubCategory',
				ConfigValue nvarchar(400) '$.ConfigValue',
				ChannelId int  '$.ChannelId',
				ProductId Bigint  '$.ProductId',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				ModifiedOn datetime'$.ModifiedOn');	
				SELECT ROW_NUMBER() OVER(ORDER BY ad.Id  desc) as 'Sr No',ad.ActionValue,  dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
				PM.ProductName as 'Product' ,ad.ConfigName as'Config Name',ad.ConfigValue as 'Config Value',ad.SubCategory,ad.LanguageCode,
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](ad.CreatedOn,@PROCESSID,@DATEPRODUCTID) 'Created On',
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](ad.ModifiedOn,@PROCESSID,@DATEPRODUCTID) 'Modified On'
				FROM #TEMP50 ad  WITH (NOLOCK) 
				INNER JOIN ChannelMaster CM ON ad.ChannelId = CM.Id 
				INNER JOIN UNFYD_PRODUCTS PM ON ad.ProductId = PM.Id
				LEFT OUTER JOIN UserMaster UM ON ad.CreatedBy = UM.Id  
				LEFT OUTER JOIN UserMaster UM1 ON ad.ModifiedBy = UM1.Id 
				where ad.ProcessId = @PROCESSID 	   
			drop table #TEMP50
		END
	  




--  IF UPPER(@MODULENAME) = 'CONFIGMANAGER' 
--BEGIN	 
--	SELECT * INTO #TEMP133 from openjson (@JSONDATA) WITH (
--		Id Bigint '$.Id',
--		ConfigName nvarchar(400) '$.ConfigName',
--		ControlType nvarchar(100) '$.ControlType',
--		Status bit '$.Status',
--		ProcessId int '$.ProcessId',
--		CreatedBy bigint '$.CreatedBy',
--		CreatedOn datetime '$.CreatedOn',
--		IsDeleted bit '$.IsDeleted',
--		PublicIP nvarchar(100) '$.PublicIP',
--		PrivateIP nvarchar(100) '$.PrivateIP',
--		BrowserName nvarchar(200) '$.BrowserName',
--		BrowserVersion nvarchar(100) '$.BrowserVersion'
		
--	);	
	
--	SELECT 
--		ROW_NUMBER() OVER(ORDER BY ad.Id DESC) as 'Sr No',
--		ad.ConfigName as 'Config Name',
--		ad.ControlType as 'Control Type',
--		CASE WHEN ad.Status = 1 THEN 'Active' ELSE 'Inactive' END as 'Status',
--		ad.PublicIP as 'Public IP',
--		ad.PrivateIP as 'Private IP',
--		ad.BrowserName as 'Browser',
--		ad.BrowserVersion as 'Browser Version',
		
--		um.[UserName] as 'Created By', 
--		dbo.[unfyd_fn_adm_getdatetime](ad.CreatedOn,@PROCESSID,@DATEPRODUCTID) 'Created On',
--		ad.IsDeleted as 'Is Deleted'
--	FROM #TEMP133 ad WITH (NOLOCK) 
--	LEFT OUTER JOIN UserMaster UM ON ad.CreatedBy = UM.Id  
--	WHERE ad.ProcessId = @PROCESSID 	   
	
--	DROP TABLE #TEMP133
--END
	  	
--		IF UPPER(@MODULENAME) = 'CONFIGMANAGER' 
--BEGIN	 
--    SELECT * 
--    INTO #TEMP50 
--    FROM OPENJSON(@JSONDATA, '$') 
--    WITH (
--        Id BIGINT '$.Id',
--        ConfigID INT '$.ConfigID',
--        ConfigName NVARCHAR(400) '$.ConfigName',
--        ConfigValue NVARCHAR(400) '$.ConfigValue',
--        ConfigStatus BIT '$.ConfigStatus',
--        CreatedOn DATETIME '$.CreatedOn',
--        CreatedBy BIGINT '$.CreatedBy',
--        ModifiedOn DATETIME '$.ModifiedOn',
--        ModifiedBy BIGINT '$.ModifiedBy',
--        controltype NVARCHAR(100) '$.controltype',
--        ProcessId INT '$.ProcessId',
--        ChannelId INT '$.ChannelId',
--        ProductId BIGINT '$.ProductId',
--        Category NVARCHAR(200) '$.Category',
--        SubCategory NVARCHAR(200) '$.SubCategory',
--        AppName NVARCHAR(200) '$.AppName',
--        Description NVARCHAR(500) '$.Description',
--        LanguageCode NVARCHAR(50) '$.LanguageCode',
--        Editable BIT '$.Editable',
--        SystemIP NVARCHAR(100) '$.SystemIP',
--        ImageEnable BIT '$.ImageEnable',
--        ImageHostPath NVARCHAR(500) '$.ImageHostPath',
--        Keydisplaystatus BIT '$.Keydisplaystatus',
--        DisplayName NVARCHAR(200) '$.DisplayName'
--    );	
	
--    SELECT 
--        ROW_NUMBER() OVER (ORDER BY ad.Id DESC) AS [Sr No],
--        ad.ConfigName AS [Config Name],
--        ad.ConfigValue AS [Config Value],
--        CASE WHEN ad.ConfigStatus = 1 THEN 'Active' ELSE 'Inactive' END AS [Status],
--        dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) AS [Channel],
--        PM.ProductName AS [Product],
--        um.[UserName] AS [Created By], 
--        dbo.[unfyd_fn_adm_getdatetime](ad.CreatedOn, @PROCESSID, @DATEPRODUCTID) AS [Created On],
--        um1.UserName AS [Modified By], 
--        dbo.[unfyd_fn_adm_getdatetime](ad.ModifiedOn, @PROCESSID, @DATEPRODUCTID) AS [Modified On]
--    FROM #TEMP50 ad WITH (NOLOCK) 
--    INNER JOIN ChannelMaster CM ON ad.ChannelId = CM.Id 
--    INNER JOIN UNFYD_PRODUCTS PM ON ad.ProductId = PM.Id
--    LEFT JOIN UserMaster UM ON ad.CreatedBy = UM.Id  
--    LEFT JOIN UserMaster UM1 ON ad.ModifiedBy = UM1.Id 
--    WHERE ad.ProcessId = @PROCESSID;	   
	
--    DROP TABLE #TEMP50;
--END

	  
	  IF UPPER(@MODULENAME) = 'LINKCONFIGMANAGER' 
BEGIN	 
	SELECT * INTO #TEMP132 from openjson (@JSONDATA) WITH (
		Id Bigint '$.Id',
		ConfigName nvarchar(400) '$.ConfigName',
		ControlType nvarchar(100) '$.ControlType',
		Status bit '$.Status',
		ProcessId int '$.ProcessId',
		CreatedBy bigint '$.CreatedBy',
		CreatedOn datetime '$.CreatedOn',
		IsDeleted bit '$.IsDeleted',
		PublicIP nvarchar(100) '$.PublicIP',
		PrivateIP nvarchar(100) '$.PrivateIP',
		BrowserName nvarchar(200) '$.BrowserName',
		BrowserVersion nvarchar(100) '$.BrowserVersion',
		AccountID nvarchar(100) '$.AccountID',
		Tab_Name nvarchar(200) '$.Tab_Name'
	);	
	
	SELECT 
		ROW_NUMBER() OVER(ORDER BY ad.Id DESC) as 'Sr No',
		ad.ConfigName as 'Config Name',
		ad.ControlType as 'Control Type',
		CASE WHEN ad.Status = 1 THEN 'Active' ELSE 'Inactive' END as 'Status',
		ad.PublicIP as 'Public IP',
		ad.PrivateIP as 'Private IP',
		ad.BrowserName as 'Browser',
		ad.BrowserVersion as 'Browser Version',
		ad.AccountID as 'Account ID',
		ad.Tab_Name as 'Tab Name',
		um.[UserName] as 'Created By', 
		dbo.[unfyd_fn_adm_getdatetime](ad.CreatedOn,@PROCESSID,@DATEPRODUCTID) 'Created On',
		ad.IsDeleted as 'Is Deleted'
	FROM #TEMP132 ad WITH (NOLOCK) 
	LEFT OUTER JOIN UserMaster UM ON ad.CreatedBy = UM.Id  
	WHERE ad.ProcessId = @PROCESSID 	   
	
	DROP TABLE #TEMP132
END
	  
	  
	  IF UPPER(@MODULENAME) = 'FEATURES'  
		  BEGIN	 	
			SELECT * INTO #TEMP51 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				CategoryId nvarchar(400)  '$.CategoryId',
				Description nvarchar(500)  '$.Description',
				EventName nvarchar(500)  '$.EventName',
				ProcessId int '$.ProcessId',
				ProductId int '$.ProductId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				SELECT ROW_NUMBER() OVER(ORDER BY une.Id ) as 'Sr No',une.ActionValue as 'Action Value',PM.ProductName as 'Product',unc.Category, EventName as 'Event Name',une.Description,
			   UM.UserName [Created By], dbo.[unfyd_fn_adm_getdatetime](une.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			 UM1.UserName [Modified By] ,  dbo.[unfyd_fn_adm_getdatetime](une.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](une.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
			 from #TEMP51 une
			 LEFT OUTER JOIN UserMaster UM ON UM.Id  = une.CreatedBy      
			 LEFT OUTER JOIN UserMaster UM1 ON UM1.Id = une.ModifiedBy
				INNER JOIN UNFYD_PRODUCTS PM ON une.ProductId = PM.Id 
			 left outer join unfyd_notification_category unc on unc.id = une.CategoryId
				 LEFT OUTER JOIN UserMaster UM2 ON une.DeletedBy = UM2.ID 
			 WHERE une.ProcessId = @PROCESSID
					drop table #TEMP51
		 END
	  IF UPPER(@MODULENAME) = 'SYSTEM'  
		  BEGIN	 	
			SELECT * INTO #TEMP52 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				CategoryId nvarchar(400)  '$.CategoryId',
				Description nvarchar(500)  '$.Description',
				SystemField nvarchar(500)  '$.SystemField',
				ProcessId int '$.ProcessId',
				ProductId int '$.ProductId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY unf.Id ) as 'Sr No',unf.ActionValue as 'Action Value',unc.Category,SystemField as 'System Field',PM.ProductName as 'Product',unf.Description,
			UM.UserName [Created By], dbo.[unfyd_fn_adm_getdatetime](unf.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			UM1.UserName [Modified By] , dbo.[unfyd_fn_adm_getdatetime](unf.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](unf.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
			  FROM #TEMP52  unf
			  LEFT OUTER JOIN UserMaster UM ON UM.Id  = unf.CreatedBy 
				INNER JOIN UNFYD_PRODUCTS PM ON unf.ProductId = PM.Id      
			  LEFT OUTER JOIN UserMaster UM1 ON UM1.Id = unf.ModifiedBy
				 LEFT OUTER JOIN UserMaster UM2 ON unf.DeletedBy = UM2.ID 
			  left outer join unfyd_notification_category unc on unc.id = unf.CategoryId
			  WHERE unf.ProcessId = @PROCESSID
					drop table #TEMP52
		 END
	  IF UPPER(@MODULENAME) = 'APPROVALS' 
		BEGIN	 	
			SELECT * INTO #TEMP53 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ModuleName nvarchar(400) '$.ModuleName',
				Category nvarchar(400) '$.Category',
				Language nvarchar(400) '$.Language',
				ApprovalStatus nvarchar(400) '$.ApprovalStatus',
				RequestedBy  nvarchar(400) '$.RequestedBy',
				Remarks nvarchar(400)  '$.Remarks',
				RequestedName nvarchar(400)  '$.RequestedName',
				ActivateType nvarchar(400)  '$.ActivateType',
				RequestedOn datetime  '$.RequestedOn',
				ProductId Bigint  '$.ProductId',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');	
				SELECT ROW_NUMBER() OVER(ORDER BY UP.Id ) as 'Sr No',UP.ActionValue as 'Action Value',ModuleName,Category,[Language],PM.ProductName as 'Product',ApprovalStatus [Status],ActivateType [Activate Type],
				RequestedName [Requested By], dbo.[unfyd_fn_adm_getdatetime](RequestedOn,@PROCESSID,@DATEPRODUCTID) [Requested On],
				UM.UserName [Created By], dbo.[unfyd_fn_adm_getdatetime](UP.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				UM1.UserName [Modified By] , dbo.[unfyd_fn_adm_getdatetime](UP.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On]    
				from #TEMP53  UP
				LEFT OUTER JOIN UserMaster UM ON UM.Id  = UP.CreatedBy 
				INNER JOIN UNFYD_PRODUCTS PM ON UP.ProductId = PM.Id       
				LEFT OUTER JOIN UserMaster UM1 ON UM1.Id = UP.ModifiedBy
				where UP.ProcessId = @PROCESSID    
			drop table #TEMP53
		END
	  IF UPPER(@MODULENAME) = 'ADMINCONFIG' 
		BEGIN	 	
			SELECT * INTO #TEMP54 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ConfigName nvarchar(400) '$.ConfigName',
				ConfigValue nvarchar(400) '$.ConfigValue',
				ControlType nvarchar(400) '$.ControlType',
				Category nvarchar(400) '$.Category',
				Description  nvarchar(400) '$.Description',
				AppName nvarchar(400)  '$.AppName',
				ConfigStatus bit  '$.ConfigStatus',
				ProductId Bigint  '$.ProductId',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');	
				SELECT ROW_NUMBER() OVER(ORDER BY ADM.Id ) as 'Sr No',ADM.ActionValue as 'Action Value',ConfigName 'Config Name',ConfigValue 'Config Value',Description,
				ConfigStatus 'Config Status',Category,
				UM.UserName [Created By], dbo.[unfyd_fn_adm_getdatetime](ADM.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				UM1.UserName [Modified By] , dbo.[unfyd_fn_adm_getdatetime](ADM.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](ADM.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				FROM #TEMP54 ADM 
				LEFT OUTER JOIN UserMaster UM ON ADM.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON ADM.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON ADM.DeletedBy = UM2.ID 
				where ADM.ProcessId = @PROCESSID    
			drop table #TEMP54
		END
	  IF UPPER(@MODULENAME) = 'LABELS' 
		BEGIN	 	
			SELECT * INTO #TEMP55 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ParentModule nvarchar(400) '$.ParentModule',
				ModuleName nvarchar(400) '$.ModuleName',
				LabelName nvarchar(400) '$.LabelName',
				Category nvarchar(400) '$.Category',
				[key]  nvarchar(400) '$.Key',
				Language nvarchar(400)  '$.Language',
				ProductId Bigint  '$.ProductId',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');	
				SELECT ROW_NUMBER() OVER(ORDER BY uv.Id ) as 'Sr No',uv.ActionValue as 'Action Value',ParentModule [Category],ModuleName [Module Name],LabelName [Label Name],
				[key] ,ProductId [Product Id], uv.ProcessId [Process Id],[Language], 
				UM.UserName [Created By], dbo.[unfyd_fn_adm_getdatetime](uv.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				UM1.UserName [Modified By] , dbo.[unfyd_fn_adm_getdatetime](uv.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](uv.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
               from #TEMP55 uv 
				LEFT OUTER JOIN UserMaster UM ON uv.CreatedBy = UM.ID
				LEFT OUTER JOIN UserMaster UM1 ON uv.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON uv.DeletedBy = UM2.ID 
				where uv.ProcessId =@PROCESSID   
					drop table #TEMP55
		END
	  IF UPPER(@MODULENAME) = 'DATACOLLECTIONFORMS' 
			BEGIN	 	
				SELECT * INTO #TEMP56 from openjson (@JSONDATA) WITH (
					Id Bigint '$.Id',
					FormType nvarchar(400) '$.FormType',
				    FormCategory nvarchar(400) '$.FormCategory',
					Name nvarchar(400) '$.Name',
					Description nvarchar(400) '$.Description',
					ControlType nvarchar(400) '$.ControlType',
					Mandatory bit '$.Mandatory',
					PlaceHolder nvarchar(400)  '$.PlaceHolder',
					ProductId Bigint  '$.ProductId',
					ProcessId int '$.ProcessId',
					CreatedBy bigint '$.CreatedBy',
					CreatedOn datetime '$.CreatedOn',					
					ModifiedBy bigint '$.ModifiedBy',
					ActionValue  nvarchar(500) '$.ActionValue',
					DeletedOn datetime '$.DeletedOn',
					DeletedBy Bigint '$.DeletedBy',
					ModifiedOn datetime'$.ModifiedOn');	
					SELECT ROW_NUMBER() OVER(ORDER BY UDC.Id  desc) as 'Sr No',UDC.ActionValue as 'Action Value',FormCategory as 'Form Category', FormType as 'Form Type',PM.ProductName as 'Product', Name ,Description,
					ControlType as 'Control Type',PlaceHolder as 'Place Holder', Mandatory ,
					um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UDC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
					um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UDC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UDC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
					 from #TEMP56 UDC
					LEFT OUTER JOIN UserMaster UM ON UDC.CreatedBy = UM.ID 
				    INNER JOIN UNFYD_PRODUCTS PM ON UDC.ProductId = PM.Id  
					LEFT OUTER JOIN UserMaster UM1 ON UDC.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON UDC.DeletedBy = UM2.ID 
					where UDC.ProcessId =@PROCESSID 	   
				drop table #TEMP56
		   END
	  IF UPPER(@MODULENAME) = 'VKYC-PREQUISITE'  
		BEGIN	 	
			SELECT * INTO #TEMP57 from openjson (@JSONDATA) WITH (
				Id Bigint '$.PREQUISITEID',
				LanguageCode nvarchar(400) '$.LANGUAGECODE',
				PrequisiteName nvarchar(400) '$.PREQUISITENAME',
				ChannelId int  '$.CHANNELID',
				ProductId Bigint  '$.PRODUCTID',
				ProcessId int '$.PROCESSID',
				CreatedBy bigint '$.CREATEDBY',
				CreatedOn datetime '$.CREATEDON',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DELETEDBY',
				ModifiedOn datetime'$.MODIFIEDON');	
				SELECT ROW_NUMBER() OVER(ORDER BY VP.Id  desc) as 'Sr No',VP.ActionValue as 'Action Value',  dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
				PM.ProductName as 'Product' ,VP.PrequisiteName as'Prequisite Name',VP.LanguageCode,
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](VP.CreatedOn,@PROCESSID,@DATEPRODUCTID) 'Created On',
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](VP.ModifiedOn,@PROCESSID,@DATEPRODUCTID) 'Modified On',							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](VP.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				FROM #TEMP57 VP  WITH (NOLOCK) 
				INNER JOIN ChannelMaster CM ON VP.ChannelId = CM.Id 
				INNER JOIN UNFYD_PRODUCTS PM ON VP.ProductId = PM.Id
				LEFT OUTER JOIN UserMaster UM ON VP.CreatedBy = UM.Id  
				LEFT OUTER JOIN UserMaster UM1 ON VP.ModifiedBy = UM1.Id 
				 LEFT OUTER JOIN UserMaster UM2 ON VP.DeletedBy = UM2.ID  
				where VP.ProcessId = @PROCESSID 	   
			drop table #TEMP57
		END
	  IF UPPER(@MODULENAME) = 'VKYC-CHECKLIST'   
		BEGIN	 	
			SELECT * INTO #TEMP58 from openjson (@JSONDATA) WITH (
				Id Bigint '$.CHECKLISTID',
				LanguageCode nvarchar(400) '$.LANGUAGECODE',
				QuestionType nvarchar(400) '$.QUESTIONTYPE',
				AgentQuestion nvarchar(400)  '$.AGENTQUESTION',
				CUSTOMERQUESTION nvarchar(400) '$.CUSTOMERQUESTION',
				ChannelId int  '$.CHANNELID',
				ProductId Bigint  '$.PRODUCTID',
				ProcessId int '$.PROCESSID',
				CreatedBy bigint '$.CREATEDBY',
				CreatedOn datetime '$.CREATEDON',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DELETEDBY',
				ModifiedOn datetime'$.MODIFIEDON');	
				SELECT ROW_NUMBER() OVER(ORDER BY VC.Id  desc) as 'Sr No',VC.ActionValue as 'Action Value',  dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
				PM.ProductName as 'Product' ,VC.LanguageCode,VC.QuestionType as'Question Type',VC.AgentQuestion as'Agent Question',VC.CUSTOMERQUESTION as'Customer Question',
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](VC.CreatedOn,@PROCESSID,@DATEPRODUCTID) 'Created On',
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](VC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) 'Modified On',							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](VC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				FROM #TEMP58 VC  WITH (NOLOCK) 
				INNER JOIN ChannelMaster CM ON VC.ChannelId = CM.Id 
				INNER JOIN UNFYD_PRODUCTS PM ON VC.ProductId = PM.Id
				LEFT OUTER JOIN UserMaster UM ON VC.CreatedBy = UM.Id  
				LEFT OUTER JOIN UserMaster UM1 ON VC.ModifiedBy = UM1.Id 
				 LEFT OUTER JOIN UserMaster UM2 ON VC.DeletedBy = UM2.ID   
				where VC.ProcessId = @PROCESSID 	   
			drop table #TEMP58
		END
      IF UPPER(@MODULENAME) = 'SMS'  
		  BEGIN	 	
			SELECT * INTO #TEMP59 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ChannelID Bigint '$.ChannelID',
				ChannelSrcID Bigint '$.ChannelSrcID',
				UniqueId nvarchar(400) '$.UniqueId',
				ConfigKey nvarchar(400)  '$.ConfigKey',
				ConfigValue nvarchar(400)  '$.ConfigValue',
				ChannelName nvarchar(400)  '$.ChannelName',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				select ROW_NUMBER() OVER (ORDER BY USC.Id DESC) as 'Sr No',USC.ActionValue as 'Action Value',dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
				CM.ChannelName as 'Channel Name',USC.ConfigKey as 'Config Key', USC.ConfigValue as 'Config Value',
				USC.ChannelSrcID as 'Channel Source ID',USC.UniqueId as 'Unique Id',
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](USC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](USC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](USC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) 'Modified On'
				from #TEMP59 USC
				INNER JOIN ChannelMaster CM ON USC.ChannelID = CM.Id 
				LEFT OUTER JOIN UserMaster UM ON USC.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON USC.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON USC.DeletedBy = UM2.ID  
				where USC.ProcessId =@PROCESSID
					drop table #TEMP59
		 END
	  IF UPPER(@MODULENAME) = 'VOICECONFIGURATION'  
		  BEGIN	 	
			SELECT * INTO #TEMP60 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ChannelID Bigint '$.ChannelID',
				ChannelSrcID Bigint '$.ChannelSrcID',
				UniqueId nvarchar(400) '$.UniqueId',
				ConfigKey nvarchar(400)  '$.ConfigKey',
				ConfigValue nvarchar(400)  '$.ConfigValue',
				ChannelName nvarchar(400)  '$.ChannelName',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				select ROW_NUMBER() OVER (ORDER BY UVC.Id DESC) as 'Sr No',UVC.ActionValue as 'Action Value',dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
				CM.ChannelName as 'Channel Name',UVC.ConfigKey as 'Config Key', UVC.ConfigValue as 'Config Value',
				UVC.ChannelSrcID as 'Channel Source ID',UVC.UniqueId as 'Unique Id',
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UVC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UVC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UVC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP60 UVC
				INNER JOIN ChannelMaster CM ON UVC.ChannelID = CM.Id 
				LEFT OUTER JOIN UserMaster UM ON UVC.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON UVC.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UVC.DeletedBy = UM2.ID  
				where UVC.ProcessId =@PROCESSID
					drop table #TEMP60
		 END
      IF UPPER(@MODULENAME) = 'FACEBOOKCONFIGURATION'   
		  BEGIN	 	
			SELECT * INTO #TEMP61 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ChannelID Bigint '$.ChannelID',
				ChannelSrcID Bigint '$.ChannelSrcID',
				UniqueId nvarchar(400) '$.UniqueId',
				ConfigKey nvarchar(400)  '$.ConfigKey',
				ConfigValue nvarchar(400)  '$.ConfigValue',
				ChannelName nvarchar(400)  '$.ChannelName',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				select ROW_NUMBER() OVER (ORDER BY UFC.Id DESC) as 'Sr No',UFC.ActionValue as 'Action Value',dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
				CM.ChannelName as 'Channel Name',UFC.ConfigKey as 'Config Key', UFC.ConfigValue as 'Config Value',
				UFC.ChannelSrcID as 'Channel Source ID',UFC.UniqueId as 'Unique Id',
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UFC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UFC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UFC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP61 UFC
				INNER JOIN ChannelMaster CM ON UFC.ChannelID = CM.Id 
				LEFT OUTER JOIN UserMaster UM ON UFC.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON UFC.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UFC.DeletedBy = UM2.ID  
				where UFC.ProcessId =@PROCESSID
					drop table #TEMP61
		 END
      IF UPPER(@MODULENAME) = 'FACEBOOKCHAT'    
		  BEGIN	 	
			SELECT * INTO #TEMP62 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ChannelID Bigint '$.ChannelID',
				ChannelSrcID Bigint '$.ChannelSrcID',
				UniqueId nvarchar(400) '$.UniqueId',
				ConfigKey nvarchar(400)  '$.ConfigKey',
				ConfigValue nvarchar(400)  '$.ConfigValue',
				ChannelName nvarchar(400)  '$.ChannelName',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				select ROW_NUMBER() OVER (ORDER BY UFCC.Id DESC) as 'Sr No',UFCC.ActionValue as 'Action Value',dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
				CM.ChannelName as 'Channel Name',UFCC.ConfigKey as 'Config Key', UFCC.ConfigValue as 'Config Value',
				UFCC.ChannelSrcID as 'Channel Source ID',UFCC.UniqueId as 'Unique Id',
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UFCC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UFCC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UFCC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP62 UFCC
				INNER JOIN ChannelMaster CM ON UFCC.ChannelID = CM.Id 
				LEFT OUTER JOIN UserMaster UM ON UFCC.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON UFCC.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UFCC.DeletedBy = UM2.ID  
				where UFCC.ProcessId =@PROCESSID
					drop table #TEMP62
		 END
      IF UPPER(@MODULENAME) = 'TWITTERCONFIGURATION'     
		  BEGIN	 	
			SELECT * INTO #TEMP63 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ChannelID Bigint '$.ChannelID',
				ChannelSrcID Bigint '$.ChannelSrcID',
				UniqueId nvarchar(400) '$.UniqueId',
				ConfigKey nvarchar(400)  '$.ConfigKey',
				ConfigValue nvarchar(400)  '$.ConfigValue',
				ChannelName nvarchar(400)  '$.ChannelName',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				select ROW_NUMBER() OVER (ORDER BY UTC.Id DESC) as 'Sr No',UTC.ActionValue as 'Action Value',dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
				CM.ChannelName as 'Channel Name',UTC.ConfigKey as 'Config Key', UTC.ConfigValue as 'Config Value',
				UTC.ChannelSrcID as 'Channel Source ID',UTC.UniqueId as 'Unique Id',
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UTC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UTC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UTC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP63 UTC
				INNER JOIN ChannelMaster CM ON UTC.ChannelID = CM.Id 
				LEFT OUTER JOIN UserMaster UM ON UTC.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON UTC.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UTC.DeletedBy = UM2.ID  
				where UTC.ProcessId =@PROCESSID
					drop table #TEMP63
		 END
      IF UPPER(@MODULENAME) = 'VIBERCONFIGURATION'      
		  BEGIN	 	
			SELECT * INTO #TEMP64 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ChannelID Bigint '$.ChannelID',
				ChannelSrcID Bigint '$.ChannelSrcID',
				UniqueId nvarchar(400) '$.UniqueId',
				ConfigKey nvarchar(400)  '$.ConfigKey',
				ConfigValue nvarchar(400)  '$.ConfigValue',
				ChannelName nvarchar(400)  '$.ChannelName',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				select ROW_NUMBER() OVER (ORDER BY UVIC.Id DESC) as 'Sr No',UVIC.ActionValue as 'Action Value',dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
				CM.ChannelName as 'Channel Name',UVIC.ConfigKey as 'Config Key', UVIC.ConfigValue as 'Config Value',
				UVIC.ChannelSrcID as 'Channel Source ID',UVIC.UniqueId as 'Unique Id',
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UVIC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UVIC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UVIC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP64 UVIC
				INNER JOIN ChannelMaster CM ON UVIC.ChannelID = CM.Id 
				LEFT OUTER JOIN UserMaster UM ON UVIC.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON UVIC.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UVIC.DeletedBy = UM2.ID  
				where UVIC.ProcessId =@PROCESSID
					drop table #TEMP64
		 END
      IF UPPER(@MODULENAME) = 'TWITTERDM'      
		  BEGIN	 	
			SELECT * INTO #TEMP65 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ChannelID Bigint '$.ChannelID',
				ChannelSrcID Bigint '$.ChannelSrcID',
				UniqueId nvarchar(400) '$.UniqueId',
				ConfigKey nvarchar(400)  '$.ConfigKey',
				ConfigValue nvarchar(400)  '$.ConfigValue',
				ChannelName nvarchar(400)  '$.ChannelName',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				select ROW_NUMBER() OVER (ORDER BY UTM.Id DESC) as 'Sr No',UTM.ActionValue as 'Action Value',dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
				CM.ChannelName as 'Channel Name',UTM.ConfigKey as 'Config Key', UTM.ConfigValue as 'Config Value',
				UTM.ChannelSrcID as 'Channel Source ID',UTM.UniqueId as 'Unique Id',
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UTM.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UTM.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UTM.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP65 UTM
				INNER JOIN ChannelMaster CM ON UTM.ChannelID = CM.Id 
				LEFT OUTER JOIN UserMaster UM ON UTM.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON UTM.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UTM.DeletedBy = UM2.ID 
				where UTM.ProcessId =@PROCESSID
					drop table #TEMP65
		 END
      IF UPPER(@MODULENAME) = 'INSTAGRAMDM'      
		  BEGIN	 	
			SELECT * INTO #TEMP66 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ChannelID Bigint '$.ChannelID',
				ChannelSrcID Bigint '$.ChannelSrcID',
				UniqueId nvarchar(400) '$.UniqueId',
				ConfigKey nvarchar(400)  '$.ConfigKey',
				ConfigValue nvarchar(400)  '$.ConfigValue',
				ChannelName nvarchar(400)  '$.ChannelName',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				select ROW_NUMBER() OVER (ORDER BY UIDM.Id DESC) as 'Sr No',UIDM.ActionValue as 'Action Value',dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
				CM.ChannelName as 'Channel Name',UIDM.ConfigKey as 'Config Key', UIDM.ConfigValue as 'Config Value',
				UIDM.ChannelSrcID as 'Channel Source ID',UIDM.UniqueId as 'Unique Id',
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UIDM.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UIDM.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UIDM.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP66 UIDM
				INNER JOIN ChannelMaster CM ON UIDM.ChannelID = CM.Id 
				LEFT OUTER JOIN UserMaster UM ON UIDM.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON UIDM.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UTDM.DeletedBy = UM2.ID 
				where UIDM.ProcessId =@PROCESSID
					drop table #TEMP66
		 END
      IF UPPER(@MODULENAME) = 'INSTAGRAMPOST'      
		  BEGIN	 	
			SELECT * INTO #TEMP67 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ChannelID Bigint '$.ChannelID',
				ChannelSrcID Bigint '$.ChannelSrcID',
				UniqueId nvarchar(400) '$.UniqueId',
				ConfigKey nvarchar(400)  '$.ConfigKey',
				ConfigValue nvarchar(400)  '$.ConfigValue',
				ChannelName nvarchar(400)  '$.ChannelName',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				select ROW_NUMBER() OVER (ORDER BY UIP.Id DESC) as 'Sr No',UIP.ActionValue as 'Action Value',dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
				CM.ChannelName as 'Channel Name',UIP.ConfigKey as 'Config Key', UIP.ConfigValue as 'Config Value',
				UIP.ChannelSrcID as 'Channel Source ID',UIP.UniqueId as 'Unique Id',
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UIP.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UIP.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UIP.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP67 UIP
				INNER JOIN ChannelMaster CM ON UIP.ChannelID = CM.Id 
				LEFT OUTER JOIN UserMaster UM ON UIP.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON UIP.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UIP.DeletedBy = UM2.ID 
				where UIP.ProcessId =@PROCESSID
					drop table #TEMP67
		 END
      IF UPPER(@MODULENAME) = 'TELEGRAM'     
		  BEGIN	 	
			SELECT * INTO #TEMP68 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ChannelID Bigint '$.ChannelID',
				ChannelSrcID Bigint '$.ChannelSrcID',
				UniqueId nvarchar(400) '$.UniqueId',
				ConfigKey nvarchar(400)  '$.ConfigKey',
				ConfigValue nvarchar(400)  '$.ConfigValue',
				ChannelName nvarchar(400)  '$.ChannelName',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				select ROW_NUMBER() OVER (ORDER BY UTE.Id DESC) as 'Sr No',UTE.ActionValue as 'Action Value',dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
				CM.ChannelName as 'Channel Name',UTE.ConfigKey as 'Config Key', UTE.ConfigValue as 'Config Value',
				UTE.ChannelSrcID as 'Channel Source ID',UTE.UniqueId as 'Unique Id',
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UTE.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UTE.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UTE.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP68 UTE
				INNER JOIN ChannelMaster CM ON UTE.ChannelID = CM.Id 
				LEFT OUTER JOIN UserMaster UM ON UTE.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON UTE.ModifiedBy = UM1
				 LEFT OUTER JOIN UserMaster UM2 ON UTE.DeletedBy = UM2.ID 
				where UTE.ProcessId =@PROCESSID
					drop table #TEMP68
		 END
      IF UPPER(@MODULENAME) = 'TEAMS'    
		  BEGIN	 	
			SELECT * INTO #TEMP69 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ChannelID Bigint '$.ChannelID',
				ChannelSrcID Bigint '$.ChannelSrcID',
				UniqueId nvarchar(400) '$.UniqueId',
				ConfigKey nvarchar(400)  '$.ConfigKey',
				ConfigValue nvarchar(400)  '$.ConfigValue',
				ChannelName nvarchar(400)  '$.ChannelName',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				select ROW_NUMBER() OVER (ORDER BY UTM.Id DESC) as 'Sr No',UTM.ActionValue as 'Action Value',dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
				CM.ChannelName as 'Channel Name',UTM.ConfigKey as 'Config Key', UTM.ConfigValue as 'Config Value',
				UTM.ChannelSrcID as 'Channel Source ID',UTM.UniqueId as 'Unique Id',
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UTM.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UTM.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On]
				from #TEMP69 UTM
				INNER JOIN ChannelMaster CM ON UTM.ChannelID = CM.Id 
				LEFT OUTER JOIN UserMaster UM ON UTM.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON UTM.ModifiedBy = UM1.Id
				where UTM.ProcessId =@PROCESSID
					drop table #TEMP69
		 END
   
	IF UPPER(@MODULENAME) = 'VOICEIVR'   
		  BEGIN	 	
			SELECT * INTO #TEMP71 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				ChannelID Bigint '$.ChannelID',
				ChannelSrcID Bigint '$.ChannelSrcID',
				UniqueId nvarchar(400) '$.UniqueId',
				ConfigKey nvarchar(400)  '$.ConfigKey',
				ConfigValue nvarchar(400)  '$.ConfigValue',
				ChannelName nvarchar(400)  '$.ChannelName',
				ProcessId int '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				select ROW_NUMBER() OVER (ORDER BY UVR.Id DESC) as 'Sr No',UVR.ActionValue as 'Action Value',dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
				CM.ChannelName as 'Channel Name',UVR.ConfigKey as 'Config Key', UVR.ConfigValue as 'Config Value',
				UVR.ChannelSrcID as 'Channel Source ID',UVR.UniqueId as 'Unique Id',
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UVR.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UVR.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UVR.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP71 UVR
				INNER JOIN ChannelMaster CM ON UVR.ChannelID = CM.Id 
				LEFT OUTER JOIN UserMaster UM ON UVR.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON UVR.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UVR.DeletedBy = UM2.ID 
				where UVR.ProcessId =@PROCESSID
					drop table #TEMP71
		 END
	  IF UPPER(@MODULENAME) = 'USERS'   
		 -- BEGIN	 	

		--Select * from unfyd_mst_audit with(nolock) where Id = @Id and RefID =  @RefID

BEGIN	 
	SELECT * INTO #TEMP117 from openjson (@JSONDATA) WITH (
		Id Bigint '$.Id',
		UserName nvarchar(400) '$.UserName',
		Password nvarchar(250) '$.Password',
		FirstName nvarchar(200) '$.FirstName',
		LastName nvarchar(200)  '$.LastName',
		EmployeeId nvarchar(200)  '$.EmployeeId',
		Processid int '$.Processid',
		CreatedBy bigint '$.CreatedBy',
		CreatedOn datetime '$.CreatedOn',				
		ModifiedBy bigint '$.ModifiedBy',
		ActionValue  nvarchar(500) '$.ActionValue',
		DeletedOn datetime '$.DeletedOn',
		DeletedBy Bigint '$.DeletedBy',
		ModifiedOn datetime'$.ModifiedOn');
		
	SELECT 
		ROW_NUMBER() OVER (ORDER BY UVR.Id DESC) as 'Sr No',
		UVR.ActionValue as 'Action Value',
		UVR.UserName as 'User Name',  -- Added UVR. prefix
		UVR.Password as 'Password',  -- Added UVR. prefix
		UVR.FirstName as 'First Name',  -- Added UVR. prefix
		UVR.LastName as 'Last Name',  -- Added UVR. prefix
		UVR.EmployeeId as 'EmployeeId',  -- Added UVR. prefix
		um.[UserName] as 'Created By', 
		dbo.[unfyd_fn_adm_getdatetime](UVR.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
		um1.UserName as 'Modified By', 
		dbo.[unfyd_fn_adm_getdatetime](UVR.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
		um2.UserName as 'Deleted By', 
		dbo.[unfyd_fn_adm_getdatetime](UVR.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
	FROM #TEMP117 UVR
	LEFT OUTER JOIN UserMaster UM ON UVR.CreatedBy = UM.Id
	LEFT OUTER JOIN UserMaster UM1 ON UVR.ModifiedBy = UM1.Id
	LEFT OUTER JOIN UserMaster UM2 ON UVR.DeletedBy = UM2.ID 
	WHERE UVR.ProcessId = @PROCESSID;
	
	DROP TABLE #TEMP117;
END

	

		  IF UPPER(@MODULENAME) = 'USERS-CHANNELMAPPING'   
		  	BEGIN
    SELECT * INTO #TEMP183 
    FROM openjson (@JSONDATA) WITH (
        Id Bigint '$.Id',
        ChannelId int '$.ChannelId', 
		ChannelSourceId int '$.ChannelSourceId',
		InboundCapacity int '$.InboundCapacity',
		OutboundCapacity int '$.OutboundCapacity',
		FullCapacity bit '$.FullCapacity',
        CreatedBy bigint '$.CreatedBy',
        CreatedOn datetime '$.CreatedOn',				
        ModifiedBy bigint '$.ModifiedBy',
        ActionValue nvarchar(500) '$.ActionValue',
        DeletedOn datetime '$.DeletedOn',
        DeletedBy Bigint '$.DeletedBy',
        ModifiedOn datetime '$.ModifiedOn'
    );
    SELECT 
        ROW_NUMBER() OVER (ORDER BY UVR.Id DESC) as 'Sr No',
        UVR.ActionValue as 'Action Value',
       CM.ChannelName as 'Channel Name',
	   UTCM.ChannelSourceNames as 'Channel Source Names',
        um.[UserName] as 'Created By', 
        dbo.[unfyd_fn_adm_getdatetime](UVR.CreatedOn, @PROCESSID, @DATEPRODUCTID) as [Created On],
        um1.UserName as 'Modified By', 
        dbo.[unfyd_fn_adm_getdatetime](UVR.ModifiedOn, @PROCESSID, @DATEPRODUCTID) as [Modified On],							 
        um2.UserName as 'Deleted By', 
        dbo.[unfyd_fn_adm_getdatetime](UVR.DeletedOn, @PROCESSID, @DATEPRODUCTID) as [Deleted On]
    FROM #TEMP183 UVR
    LEFT OUTER JOIN unfyd_user_channelsource_map UPM ON UPM.UserId = UVR.Id
	LEFT OUTER JOIN UNFYD_TALK_CHANNELSOURCE_MST UTCM ON UTCM.Id = UPM.ChannelSourceId
	LEFT OUTER JOIN ChannelMaster CM ON CM.Id = UPM.channelID
    LEFT OUTER JOIN UserMaster UM ON UVR.CreatedBy = UM.Id
    LEFT OUTER JOIN UserMaster UM1 ON UVR.ModifiedBy = UM1.Id
    LEFT OUTER JOIN UserMaster UM2 ON UVR.DeletedBy = UM2.ID
   -- WHERE UVR.processid = @PROCESSID;
    
    DROP TABLE #TEMP183;


		 END
	

		 
		  IF UPPER(@MODULENAME) = 'USERROLESPERMISSION'   

		BEGIN
    SELECT * INTO #TEMP182 
    FROM openjson (@JSONDATA) WITH (
        Id Bigint '$.Id',
        UserId Bigint '$.UserId', 
		ProductId Bigint '$.ProductId',
        Processid int '$.Processid',
        CreatedBy bigint '$.CreatedBy',
        CreatedOn datetime '$.CreatedOn',				
        ModifiedBy bigint '$.ModifiedBy',
        ActionValue nvarchar(500) '$.ActionValue',
        DeletedOn datetime '$.DeletedOn',
        DeletedBy Bigint '$.DeletedBy',
        ModifiedOn datetime '$.ModifiedOn'
    );
    SELECT 
        ROW_NUMBER() OVER (ORDER BY UVR.Id DESC) as 'Sr No',
        UVR.ActionValue as 'Action Value',
        PR.Name as 'Role Name', 
        UAC.ControlName as 'AccessControl Name',
		UP.ProductName as 'Product Name',
        um.[UserName] as 'Created By', 
        dbo.[unfyd_fn_adm_getdatetime](UVR.CreatedOn, @PROCESSID, @DATEPRODUCTID) as [Created On],
        um1.UserName as 'Modified By', 
        dbo.[unfyd_fn_adm_getdatetime](UVR.ModifiedOn, @PROCESSID, @DATEPRODUCTID) as [Modified On],							 
        um2.UserName as 'Deleted By', 
        dbo.[unfyd_fn_adm_getdatetime](UVR.DeletedOn, @PROCESSID, @DATEPRODUCTID) as [Deleted On]
    FROM #TEMP182 UVR
    LEFT OUTER JOIN unfyd_user_product_mapping UPM ON UPM.UserId = UVR.UserId 
	LEFT OUTER JOIN UNFYD_PRODUCTS UP ON UP.Id = UPM.ProductId
	LEFT OUTER JOIN unfyd_access_controls UAC on UAC.Id  = UPM.AccessControlId
	LEFT OUTER JOIN ProfileMaster PR on PR.Id = UPM.RoleId
    LEFT OUTER JOIN UserMaster UM ON UVR.CreatedBy = UM.Id
    LEFT OUTER JOIN UserMaster UM1 ON UVR.ModifiedBy = UM1.Id
    LEFT OUTER JOIN UserMaster UM2 ON UVR.DeletedBy = UM2.ID
   -- WHERE UVR.processid = @PROCESSID;
    
    DROP TABLE #TEMP182;


		 END
		 
		 
		 IF UPPER(@MODULENAME) = 'USERS-ADDITIONALSETTINGS'   
		  BEGIN	 	

			  BEGIN	 	
			SELECT * INTO #TEMP181 from openjson (@JSONDATA) WITH (
				Id Bigint '$.Id',
				AdditionalSetting nvarchar(max) '$.AdditionalSetting',
				Processid int '$.Processid',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				select ROW_NUMBER() OVER (ORDER BY UVR.Id DESC) as 'Sr No',UVR.ActionValue as 'Action Value',UVR.AdditionalSetting as 'Additional Setting', 
				um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UVR.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UVR.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UVR.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP181 UVR
				LEFT OUTER JOIN UserMaster UM ON UVR.CreatedBy = UM.Id
				LEFT OUTER JOIN UserMaster UM1 ON UVR.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON UVR.DeletedBy = UM2.ID 
				where UVR.ProcessId =@PROCESSID
					drop table #TEMP181
		 END

		 END

	  IF UPPER(@MODULENAME) = 'TENANT'   
		  BEGIN	 	
			SELECT * INTO #TEMP73 from openjson (@JSONDATA) WITH (
				ProcessId Bigint '$.ProcessId',
				ShortCode nvarchar(400) '$.ShortCode',
				ProcessName nvarchar(400) '$.ProcessName',
				StartDate nvarchar(400) '$.StartDate',
				EndDate nvarchar(400)  '$.EndDate',
				EmailId nvarchar(400)  '$.EmailId',
				MobileNo nvarchar(400)  '$.MobileNo',
				FirstName nvarchar(400)  '$.FirstName',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',	
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',			
				ModifiedBy bigint '$.ModifiedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				SELECT ROW_NUMBER() OVER(ORDER BY Pro.ProcessId desc) as 'Sr No',Pro.ProcessName as 'Tenant Name', Pro.ShortCode as 'Short Code',
				(Select count(*) from UNFYD_TALK_CHANNEL_PROCESS_MAPPING  WITH (NOLOCK)   where ProcessId = Pro.ProcessId)  as 'No of Channels', 
				(Select count(*) from UNFYD_PRODUCTS_PROCESSMAPPING   WITH (NOLOCK) where ProcessId = Pro.ProcessId) as 'No of Products',
				(select SUM(licensecount) as 'User License Count' from [unfyd_role_process_mapping]  WITH (NOLOCK) where ProcessId = Pro.ProcessId ) as 'User License count',
				dbo.[unfyd_fn_adm_getdatetime](Pro.StartDate,@PROCESSID,@DATEPRODUCTID) 'Start Date',
				dbo.[unfyd_fn_adm_getdatetime](Pro.EndDate,@PROCESSID,@DATEPRODUCTID) 'Renewal Date',
				pro.FirstName as 'Contact Person Name', pro.MobileNo as 'Contact Person Number', Pro.EmailId, 
				um.[UserName] as 'Created By',dbo.[unfyd_fn_adm_getdatetime](Pro.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By',dbo.[unfyd_fn_adm_getdatetime](Pro.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](Pro.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On] 
				from #TEMP73 Pro    WITH (NOLOCK)
				left join [UserMaster] um   WITH (NOLOCK)on um.[Id]=Pro.CreatedBy                            
				left join [UserMaster] um1  WITH (NOLOCK) on um1.[Id]=Pro.ModifiedBy 
				 LEFT OUTER JOIN UserMaster UM2 ON Pro.DeletedBy = UM2.ID   
				where Pro.ProcessId = @PROCESSID order by Pro.ProcessId desc
					drop table #TEMP73
		 END
	  IF UPPER(@MODULENAME) = 'CANCELREASONMASTER'   
		BEGIN	 	
		SELECT * INTO #TEMP74 from openjson (@JSONDATA) WITH (
			ID Bigint '$.ID',
			ProcessId Bigint '$.Processid',
			CancelReason nvarchar(400) '$.CancelReason',
			MappedTrType nvarchar(400) '$.MappedTrType',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY CCM.ID desc) as 'Sr No',CCM.ActionValue as 'Action Value',CCM.CancelReason as 'Cancel Reason', CCM.MappedTrType as 'Mapped Tr Type',	 
			um.[UserName] as 'Created By',dbo.[unfyd_fn_adm_getdatetime](CCM.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			um1.UserName as 'Modified By',dbo.[unfyd_fn_adm_getdatetime](CCM.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
			um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](CCM.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On] 
			from #TEMP74 CCM    WITH (NOLOCK)
			left join [UserMaster] um   WITH (NOLOCK)on um.[Id]=CCM.CreatedBy                            
			left join [UserMaster] um1  WITH (NOLOCK) on um1.[Id]=CCM.ModifiedBy  
				 LEFT OUTER JOIN UserMaster UM2 ON CCM.DeletedBy = UM2.ID 
			where CCM.ProcessId = @PROCESSID 
				drop table #TEMP74
		END
	  IF UPPER(@MODULENAME) = 'ORGANISATIONSTRUCTURE'   
		BEGIN	 	
		SELECT * INTO #TEMP75 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId Bigint '$.ProcessId',
			BusinessUnit nvarchar(400) '$.BusinessUnit',
			DivisionLOB nvarchar(400) '$.DivisionLOB',
			Department nvarchar(400) '$.Department',
			Location nvarchar(400) '$.Location',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY UOS.Id  desc) as 'Sr No',UOS.ActionValue as 'Action Value',BusinessUnit as 'Business Unit',
			DivisionLOB as 'Division/LOB', ul.locationname as 'Location',UD.departmentname as 'Department',um.[UserName] as 'Created By',
				dbo.[unfyd_fn_adm_getdatetime](UOS.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On], um1.UserName as 'Modified By',
				dbo.[unfyd_fn_adm_getdatetime](UOS.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On]	,							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UOS.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On] 
				from #TEMP75 UOS 
				LEFT OUTER JOIN UserMaster UM ON UOS.CreatedBy = UM.ID
				LEFT OUTER JOIN UserMaster UM1 ON UOS.ModifiedBy = UM1.ID
				left outer join unfyd_Location ul on UOS.location = ul.ID
				left outer join unfyd_Department UD on UOS.department = UD.ID
				 LEFT OUTER JOIN UserMaster UM2 ON UOS.DeletedBy = UM2.ID 
				where  UOS.ProcessId =@PROCESSID  
				drop table #TEMP75
		END


IF UPPER(@MODULENAME) = 'STRUCTURE'  
		BEGIN	 	
		SELECT * INTO #TEMP134 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId Bigint '$.ProcessId',
			StructureName nvarchar(400) '$.StructureName',
			Description nvarchar(400) '$.Description',
			JsonData varchar(max) '$.JsonData',
			UserGroup nvarchar(400) '$.UserGroup',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DELETEDON',
			DeletedBy Bigint '$.DELETEDBY',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY UDE.Id  desc) as 'Sr No',UDE.ActionValue as 'Action Value',StructureName as 'Structure Name',JsonData,Description,
			um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UDE.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UDE.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UDE.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
				from #TEMP134 UDE
				LEFT OUTER JOIN UserMaster UM ON UDE.CreatedBy = UM.ID
				LEFT OUTER JOIN UserMaster UM1 ON UDE.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON UDE.DeletedBy = UM2.ID 
				where UDE.ProcessId =@PROCESSID  
				drop table #TEMP134
		END
	  

	  IF UPPER(@MODULENAME) = 'DEPARTMENT'  
		BEGIN	 	
		SELECT * INTO #TEMP76 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId Bigint '$.ProcessId',
			DepartmentName nvarchar(400) '$.DepartmentName',
			Description nvarchar(400) '$.Description',
			Location nvarchar(400) '$.Location',
			UserGroup nvarchar(400) '$.UserGroup',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DELETEDON',
			DeletedBy Bigint '$.DELETEDBY',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY UDE.Id  desc) as 'Sr No',UDE.ActionValue as 'Action Value',DepartmentName as 'Department Name',Description,ul.LocationName as 'Location',
			um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UDE.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UDE.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UDE.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
				from #TEMP76 UDE
				LEFT OUTER JOIN UserMaster UM ON UDE.CreatedBy = UM.ID
				LEFT OUTER JOIN UserMaster UM1 ON UDE.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON UDE.DeletedBy = UM2.ID 
				left outer join unfyd_Location ul on UDE.location = ul.ID
				where UDE.ProcessId =@PROCESSID  
				drop table #TEMP76
		END
	  

	  IF UPPER(@MODULENAME) = 'DEPARTMENT-MAPPING'  
		BEGIN	 	
		SELECT * INTO #TEMP123 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId Bigint '$.ProcessId',
			AccountName nvarchar(400) '$.AccountName',
			Department nvarchar(500) '$.Department',
			Description nvarchar(400) '$.Description',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DELETEDON',
			DeletedBy Bigint '$.DELETEDBY',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY UDE.Id  desc) as 'Sr No',UDE.ActionValue as 'Action Value',AccountName as 'Account Name',Department as 'Department Name',Description,
			um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UDE.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UDE.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UDE.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
				from #TEMP123 UDE
				LEFT OUTER JOIN UserMaster UM ON UDE.CreatedBy = UM.ID
				LEFT OUTER JOIN UserMaster UM1 ON UDE.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON UDE.DeletedBy = UM2.ID 
				where UDE.ProcessId =@PROCESSID  
				drop table #TEMP123
		END
	  
	    IF UPPER(@MODULENAME) = 'SUBDEPARTMENT-MAPPING'  
		BEGIN	 	
		SELECT * INTO #TEMP124 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId Bigint '$.ProcessId',
			AccountName nvarchar(400) '$.AccountName',
			DepartmentId bigint '$.DepartmentId',
			SubDepartment nvarchar(500) '$.SubDepartment',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DELETEDON',
			DeletedBy Bigint '$.DELETEDBY',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY UDE.Id DESC) as 'Sr No',
       UDE.ActionValue as 'Action Value',
       UDE.AccountName as 'Account Name',
       ROD.Department as 'Department Name',                        
       UM.[UserName] as 'Created By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
       UM1.UserName as 'Modified By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],
       UM2.UserName as 'Deleted By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
FROM #TEMP124 UDE
LEFT OUTER JOIN UserMaster UM  ON UDE.CreatedBy  = UM.ID
LEFT OUTER JOIN UserMaster UM1 ON UDE.ModifiedBy = UM1.ID
LEFT OUTER JOIN UserMaster UM2 ON UDE.DeletedBy  = UM2.ID 
LEFT OUTER JOIN unfyd_routing_orchestration_department ROD ON UDE.DepartmentId = ROD.Id
WHERE UDE.ProcessId = @PROCESSID  
DROP TABLE #TEMP124

		END
	  
	   IF UPPER(@MODULENAME) = 'CATEGORY-MAPPING'  
		BEGIN	 	
		SELECT * INTO #TEMP125 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId Bigint '$.ProcessId',
			AccountName nvarchar(400) '$.AccountName',
			DepartmentId bigint '$.DepartmentId',
			SubDepartmentId bigint '$.SubDepartmentId',
			Category nvarchar(500) '$.Category',
			Description nvarchar(500) '$.Description',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DELETEDON',
			DeletedBy Bigint '$.DELETEDBY',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY UDE.Id DESC) as 'Sr No',
       UDE.ActionValue as 'Action Value',
       UDE.AccountName as 'Account Name',
       ROD.Department as 'Department Name',     
	   ROS.SubDepartment as 'Sub Department Name',UDE.Description,
       UM.[UserName] as 'Created By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
       UM1.UserName as 'Modified By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],
       UM2.UserName as 'Deleted By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
FROM #TEMP125 UDE
LEFT OUTER JOIN UserMaster UM  ON UDE.CreatedBy  = UM.ID
LEFT OUTER JOIN UserMaster UM1 ON UDE.ModifiedBy = UM1.ID
LEFT OUTER JOIN UserMaster UM2 ON UDE.DeletedBy  = UM2.ID 
LEFT OUTER JOIN unfyd_routing_orchestration_department ROD ON UDE.DepartmentId = ROD.Id
LEFT OUTER JOIN unfyd_routing_orchestration_SubDepartment ROS ON UDE.SubDepartmentId = ROS.Id
WHERE UDE.ProcessId = @PROCESSID  
DROP TABLE #TEMP125

		END
	  
	    IF UPPER(@MODULENAME) = 'SUBCATEGORY-MAPPING'  
		BEGIN	 	
		SELECT * INTO #TEMP126 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId Bigint '$.ProcessId',
			AccountName nvarchar(400) '$.AccountName',
			DepartmentId bigint '$.DepartmentId',
			SubDepartmentId bigint '$.SubDepartmentId',
			CategoryId bigint '$.CategoryId',
			SubCategory nvarchar(500) '$.SubCategory',
			Description nvarchar(500) '$.Description',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DELETEDON',
			DeletedBy Bigint '$.DELETEDBY',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY UDE.Id DESC) as 'Sr No',
       UDE.ActionValue as 'Action Value',
       UDE.AccountName as 'Account Name',
       ROD.Department as 'Department Name',     
	   ROS.SubDepartment as 'Sub Department Name',ROC.Category as 'Category Name', UDE.Description,
       UM.[UserName] as 'Created By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
       UM1.UserName as 'Modified By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],
       UM2.UserName as 'Deleted By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
FROM #TEMP126 UDE
LEFT OUTER JOIN UserMaster UM  ON UDE.CreatedBy  = UM.ID
LEFT OUTER JOIN UserMaster UM1 ON UDE.ModifiedBy = UM1.ID
LEFT OUTER JOIN UserMaster UM2 ON UDE.DeletedBy  = UM2.ID 
LEFT OUTER JOIN unfyd_routing_orchestration_department ROD ON UDE.DepartmentId = ROD.Id
LEFT OUTER JOIN unfyd_routing_orchestration_SubDepartment ROS ON UDE.SubDepartmentId = ROS.Id
LEFT OUTER JOIN unfyd_routing_orchestration_category ROC ON UDE.CategoryId = ROC.Id
WHERE UDE.ProcessId = @PROCESSID  
DROP TABLE #TEMP126

		END
	  
	   IF UPPER(@MODULENAME) = 'LINKCATEGORY'  
		BEGIN	 	
		SELECT * INTO #TEMP127 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId Bigint '$.ProcessId',
			CategoryName nvarchar(400) '$.CategoryName',
			Description nvarchar(500) '$.Description',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DELETEDON',
			DeletedBy Bigint '$.DELETEDBY',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY UDE.Id DESC) as 'Sr No',
       UDE.ActionValue as 'Action Value',
       UDE.CategoryName as 'Category Name',UDE.Description,
       UM.[UserName] as 'Created By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
       UM1.UserName as 'Modified By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],
       UM2.UserName as 'Deleted By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
FROM #TEMP127 UDE
LEFT OUTER JOIN UserMaster UM  ON UDE.CreatedBy  = UM.ID
LEFT OUTER JOIN UserMaster UM1 ON UDE.ModifiedBy = UM1.ID
LEFT OUTER JOIN UserMaster UM2 ON UDE.DeletedBy  = UM2.ID 
WHERE UDE.ProcessId = @PROCESSID  
DROP TABLE #TEMP127

		END
	  
	   IF UPPER(@MODULENAME) = 'LINKSUBCATEGORY'  
		BEGIN	 	
		SELECT * INTO #TEMP128 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId Bigint '$.ProcessId',
			CategoryId bigint '$.CategoryId',
			SubCategory nvarchar(500) '$.SubCategory',
			Description nvarchar(500) '$.Description',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DELETEDON',
			DeletedBy Bigint '$.DELETEDBY',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY UDE.Id DESC) as 'Sr No',
       UDE.ActionValue as 'Action Value',LNC.CategoryName as 'Category Name',
       UDE.SubCategory as 'Sub Category Name',UDE.Description,
       UM.[UserName] as 'Created By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
       UM1.UserName as 'Modified By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],
       UM2.UserName as 'Deleted By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
FROM #TEMP128 UDE
LEFT OUTER JOIN UserMaster UM  ON UDE.CreatedBy  = UM.ID
LEFT OUTER JOIN UserMaster UM1 ON UDE.ModifiedBy = UM1.ID
LEFT OUTER JOIN UserMaster UM2 ON UDE.DeletedBy  = UM2.ID 
LEFT OUTER JOIN unfyd_link_na_category LNC ON UDE.CategoryId = LNC.Id
WHERE UDE.ProcessId = @PROCESSID  
DROP TABLE #TEMP128

		END
	  
	  IF UPPER(@MODULENAME) = 'LINKCASETYPE'  
		BEGIN	 	
		SELECT * INTO #TEMP129 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId Bigint '$.ProcessId',
			CategoryId bigint '$.CategoryId',
			SubCategoryId bigint '$.SubCategoryId',
			CaseType nvarchar(200) '$.CaseType',
			Description nvarchar(500) '$.Description',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DELETEDON',
			DeletedBy Bigint '$.DELETEDBY',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY UDE.Id DESC) as 'Sr No',
       UDE.ActionValue as 'Action Value',LNC.CategoryName as 'Category Name',
       UDE.CaseType as 'Case Type',LNS.SubCategory,UDE.Description,
       UM.[UserName] as 'Created By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
       UM1.UserName as 'Modified By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],
       UM2.UserName as 'Deleted By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
FROM #TEMP129 UDE
LEFT OUTER JOIN UserMaster UM  ON UDE.CreatedBy  = UM.ID
LEFT OUTER JOIN UserMaster UM1 ON UDE.ModifiedBy = UM1.ID
LEFT OUTER JOIN UserMaster UM2 ON UDE.DeletedBy  = UM2.ID 
LEFT OUTER JOIN unfyd_link_na_category LNC ON UDE.CategoryId = LNC.Id
LEFT OUTER JOIN unfyd_link_na_subcategory LNS ON UDE.SubCategoryId = LNS.Id
WHERE UDE.ProcessId = @PROCESSID  
DROP TABLE #TEMP129

		END
	  

	  IF UPPER(@MODULENAME) = 'LINKSUBCASETYPE'   
		BEGIN	 	
		SELECT * INTO #TEMP130 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId Bigint '$.ProcessId',
			CategoryId bigint '$.CategoryId',
			SubCategoryId bigint '$.SubCategoryId',
			CaseTypeId bigint '$.CaseTypeId',
			SubCaseType nvarchar(200) '$.SubCaseType',
			Description nvarchar(500) '$.Description',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DELETEDON',
			DeletedBy Bigint '$.DELETEDBY',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY UDE.Id DESC) as 'Sr No',
       UDE.ActionValue as 'Action Value',LNC.CategoryName as 'Category Name', LNS.SubCategory as 'Sub Category',
       LNCT.CaseType as 'Case Type',UDE.SubCaseType as 'Sub Case Type',UDE.Description,
       UM.[UserName] as 'Created By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
       UM1.UserName as 'Modified By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],
       UM2.UserName as 'Deleted By',
       dbo.[unfyd_fn_adm_getdatetime](UDE.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
FROM #TEMP130 UDE
LEFT OUTER JOIN UserMaster UM  ON UDE.CreatedBy  = UM.ID
LEFT OUTER JOIN UserMaster UM1 ON UDE.ModifiedBy = UM1.ID
LEFT OUTER JOIN UserMaster UM2 ON UDE.DeletedBy  = UM2.ID 
LEFT OUTER JOIN unfyd_link_na_category LNC ON UDE.CategoryId = LNC.Id
LEFT OUTER JOIN unfyd_link_na_subcategory LNS ON UDE.SubCategoryId = LNS.Id
LEFT OUTER JOIN unfyd_link_na_casetype LNCT on UDE.CaseTypeId = LNCT.Id
WHERE UDE.ProcessId = @PROCESSID  
DROP TABLE #TEMP130

		END
	  

	  IF UPPER(@MODULENAME) = 'LOCATIONMASTER' 
		BEGIN	 	
		SELECT * INTO #TEMP77 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId Bigint '$.ProcessId',
			LocationName nvarchar(400) '$.LocationName',
			LocationID nvarchar(400) '$.LocationID',
			State nvarchar(400) '$.State',
			Country nvarchar(400) '$.Country',
			City nvarchar(400) '$.City',
			Location nvarchar(400) '$.Location',
			Pincode nvarchar(400) '$.Pincode',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY ULO.Id  desc) as 'Sr No',ULO.ActionValue as 'Action Value',LocationName as 'Location Name',CT.CountryName as 'Country',ST.StateName as 'State',
			DT.DistrictName as 'City',Pincode,um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](ULO.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](ULO.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](ULO.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On] 	 
				from #TEMP77 ULO
				LEFT OUTER JOIN UserMaster UM ON ULO.CreatedBy = UM.ID
				LEFT OUTER JOIN UserMaster UM1 ON ULO.ModifiedBy = UM1.ID
				LEFT OUTER JOIN state ST on ULO.state = ST.StateId
				LEFT OUTER JOIN Countries CT on ULO.country = CT.CountryID
				LEFT OUTER JOIN district DT on ULO.city = DT.DistrictId
				 LEFT OUTER JOIN UserMaster UM2 ON ULO.DeletedBy = UM2.ID 
				where  ULO.ProcessId =@PROCESSID  
				drop table #TEMP77
		END
	  IF UPPER(@MODULENAME) = 'CHANNEL-REMINDER-CONFIG' 
		BEGIN	 	
		SELECT * INTO #TEMP78 from openjson (@JSONDATA) WITH (
			Id Bigint '$.ID',
			ProcessId Bigint '$.ProcessID',
			Channel nvarchar(400) '$.Channel',
			ChannelSource nvarchar(400) '$.ChannelSource',
			MainHSMTemplate nvarchar(400) '$.MainHSMTemplate',
			ReminderCount int '$.ReminderCount',
			CreatedBy bigint '$.CREATEDBY',
			CreatedOn datetime '$.CREATEDON',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',			
			ModifiedBy bigint '$.MODIFIEDBY',
			ModifiedOn datetime'$.MODIFIEDON');			
			SELECT ROW_NUMBER() OVER(ORDER BY CRC.Id  desc) as 'Sr No',CRC.ActionValue as 'Action Value', dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel',
			CS.ChannelSourceNames as CHANNELSOURCE, MAINHSMTEMPLATE , REMINDERCOUNT ,	
			UM.UserName 'Created By', dbo.[unfyd_fn_adm_getdatetime](CRC.CreatedOn,@PROCESSID,@DATEPRODUCTID) 'Created On', 
			UM1.UserName 'Modified By', dbo.[unfyd_fn_adm_getdatetime](CRC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) 'Modified On',							 
			um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](CRC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On] 
			from #TEMP78 CRC WITH (NOLOCK)
			LEFT OUTER JOIN UserMaster UM ON CRC.CreatedBy = UM.Id
			LEFT OUTER JOIN UserMaster UM1 ON CRC.ModifiedBy = UM1.Id
				 LEFT OUTER JOIN UserMaster UM2 ON CRC.DeletedBy = UM2.ID 
			LEFT OUTER JOIN ChannelMaster CM ON CRC.Channel = CM.Id
			LEFT OUTER JOIN UNFYD_TALK_CHANNELSOURCE_MST CS ON CRC.CHANNELSOURCE = CS.Id
			where  CRC.ProcessId = @PROCESSID  
		  drop table #TEMP78
		END
       IF UPPER(@MODULENAME) = 'HOLIDAYCALENDER' 
		BEGIN	 	
		SELECT * INTO #TEMP79 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId Bigint '$.ProcessId',
			HolidayCalenderName nvarchar(400) '$.HolidayCalenderName',
			Description nvarchar(400) '$.Description',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY UHC.Id  desc) as 'Sr No',UHC.ActionValue as 'Action Value',HolidayCalenderName as 'Holiday Calender Name',
			Description,um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UHC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
			 um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UHC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
			     	 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UHC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On] 
			 from #TEMP79 UHC
			 LEFT OUTER JOIN UserMaster UM ON UHC.CreatedBy = UM.ID
			 LEFT OUTER JOIN UserMaster UM1 ON UHC.ModifiedBy = UM1.ID
				 LEFT OUTER JOIN UserMaster UM2 ON UHC.DeletedBy = UM2.ID 
			 where  UHC.ProcessId =@PROCESSID
		  drop table #TEMP79
		END
		IF UPPER(@MODULENAME) = 'SHIFT' 
		BEGIN	 	
		SELECT * INTO #TEMP80 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId Bigint '$.PROCESSID',
			Shiftname nvarchar(400) '$.Shiftname',
			TimeZone nvarchar(400) '$.TimeZone',
			Description nvarchar(400) '$.Description',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY sa.Id  desc) as 'Sr No',sa.ActionValue as 'Action Value',sa.ShiftName  as 'Shift Name' ,
			sa.Description,sa.TimeZone as 'Time Zone',
			um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](sa.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
			um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](sa.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On] ,							 
			 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](sa.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
			from #TEMP80 sa
			left outer join [UserMaster] um on um.[Id]=sa.CreatedBy                    
			left outer join [UserMaster] um1 on um1.[Id]=sa.ModifiedBy
			LEFT OUTER JOIN UserMaster UM2 ON sa.DeletedBy = UM2.ID   
			where sa.PROCESSID = @PROCESSID
		  drop table #TEMP80
		  END
		  IF UPPER(@MODULENAME) = 'CONTENTANALYSER'  
		BEGIN	 	
		SELECT * INTO #TEMP81 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId int '$.ProcessId',
			AbusiveWord nvarchar(400) '$.AbusiveWord',
			IsContentAnalyser Bit '$.IsContentAnalyser',
			ProductId Bigint '$.ProductId',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY sa.Id  desc) as 'Sr No',sa.ActionValue as 'Action Value',sa.AbusiveWord  as 'Abusive Word' ,
			sa.IsContentAnalyser as 'Is Content Analyser',sa.ProductId,
			um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](sa.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
			um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](sa.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On] ,							 
			 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](sa.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
			from #TEMP81 sa
			left outer join [UserMaster] um on um.[Id]=sa.CreatedBy                    
			left outer join [UserMaster] um1 on um1.[Id]=sa.ModifiedBy
			LEFT OUTER JOIN UserMaster UM2 ON sa.DeletedBy = UM2.ID   
			where sa.ProcessId = @PROCESSID
		  drop table #TEMP81
		END

		IF UPPER(@MODULENAME) = 'BRANCHMANAGER'  
		BEGIN	 	
		SELECT * INTO #TEMP82 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId int '$.Processid',
			BranchName nvarchar(400) '$.BranchName',
			BranchZone nvarchar(100) '$.BranchZone',
			Zone Bigint '$.Zone',
			Region Bigint '$.Region',
			Area Bigint '$.Area',
			Pincode Bigint '$.Pincode',
			Department nvarchar(400) '$.Department',
			Hierarchy nvarchar(400) '$.Hierarchy',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			print @JSONDATA
			SELECT ROW_NUMBER() OVER(ORDER BY BM.Id  desc) as 'Sr No',BM.ActionValue as 'Action Value',BM.BranchName  as 'Branch Name',BM.BranchZone as 'Branch Zone',
			BM.Zone as 'Zone',BM.Region as 'Region',BM.Area as 'Area',BM.Pincode as 'Pincode',BM.Department as 'Department',BM.Hierarchy as 'Hierarchy',
			um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](BM.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
			um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](BM.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On] ,							 
			um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](BM.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
			from #TEMP82 BM
			left outer join [UserMaster] um on um.[Id]=BM.CreatedBy                    
			left outer join [UserMaster] um1 on um1.[Id]=BM.ModifiedBy
			LEFT OUTER JOIN UserMaster UM2 ON BM.DeletedBy = UM2.ID   
			where BM.ProcessId = @PROCESSID
		  drop table #TEMP82
		END

		--IF UPPER(@MODULENAME) = 'LOCATIONZONE'  
		--BEGIN	 	
		--SELECT * INTO #TEMP83 from openjson (@JSONDATA) WITH (
		--	Id Bigint '$.Id',
		--	ProcessId int '$.ProcessId',
		--	ZoneName nvarchar(400) '$.ZoneName',
		--	MapTo bigint '$.bigint',
		--	CreatedBy bigint '$.CreatedBy',
		--	CreatedOn datetime '$.CreatedOn',	
		--	ActionValue  nvarchar(500) '$.ActionValue',
		--	DeletedOn datetime '$.DeletedOn',
		--	DeletedBy Bigint '$.DeletedBy',			
		--	ModifiedBy bigint '$.ModifiedBy',
		--	ModifiedOn datetime'$.ModifiedOn');			
		--	SELECT ROW_NUMBER() OVER(ORDER BY LZ.Id  desc) as 'Sr No',LZ.ActionValue as 'Action Value',LZ.ZoneName  as 'Zone Name',LZ.MapTo as 'Map To',
		--	um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](LZ.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
		--	um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](LZ.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On] ,							 
		--	um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](LZ.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
		--	from #TEMP83 LZ
		--	left outer join [UserMaster] um on um.[Id]=LZ.CreatedBy                    
		--	left outer join [UserMaster] um1 on um1.[Id]=LZ.ModifiedBy
		--	LEFT OUTER JOIN UserMaster UM2 ON LZ.DeletedBy = UM2.ID   
		--	LEFT OUTER JOIN unfyd_Location_mst_Zone MZ on LZ.MapTO = MZ.Id
			
		--	where LZ.ProcessId = @PROCESSID
		--  drop table #TEMP83
		--END


		IF UPPER(@MODULENAME) = 'LOCATIONZONE'  
BEGIN	 	
    SELECT * 
    INTO #TEMP83 
    FROM OPENJSON (@JSONDATA) 
    WITH (
        Id BIGINT '$.Id',
        ProcessId INT '$.ProcessId',
        ZoneName NVARCHAR(400) '$.ZoneName',
        MapTo BIGINT '$.MapTo',
        CreatedBy BIGINT '$.CreatedBy',
        CreatedOn DATETIME '$.CreatedOn',	
        ActionValue NVARCHAR(500) '$.ActionValue',
        DeletedOn DATETIME '$.DeletedOn',
        DeletedBy BIGINT '$.DeletedBy',			
        ModifiedBy BIGINT '$.ModifiedBy',
        ModifiedOn DATETIME '$.ModifiedOn'
    );			

    SELECT 
        ROW_NUMBER() OVER (ORDER BY LZ.Id DESC) AS 'Sr No',
        LZ.ActionValue AS 'Action Value',
        LZ.ZoneName AS 'Zone Name',
        ISNULL(MZ.ZoneName, CAST(LZ.MapTo AS NVARCHAR)) AS 'Map To', -- Show name if exists
        um.[UserName] AS 'Created By',
        dbo.[unfyd_fn_adm_getdatetime](LZ.CreatedOn, @PROCESSID, @PRODUCTID) AS [Created On],
        um1.UserName AS 'Modified By',
        dbo.[unfyd_fn_adm_getdatetime](LZ.ModifiedOn, @PROCESSID, @PRODUCTID) AS [Modified On],							 
        um2.UserName AS 'Deleted By',
        dbo.[unfyd_fn_adm_getdatetime](LZ.DeletedOn, @PROCESSID, @DATEPRODUCTID) AS [Deleted On]  
    FROM #TEMP83 LZ
    LEFT JOIN [UserMaster] um ON um.[Id] = LZ.CreatedBy                    
    LEFT JOIN [UserMaster] um1 ON um1.[Id] = LZ.ModifiedBy
    LEFT JOIN [UserMaster] um2 ON um2.[Id] = LZ.DeletedBy   
    LEFT JOIN unfyd_Location_mst_Zone MZ ON LZ.MapTo = MZ.Id
    WHERE LZ.ProcessId = @PROCESSID;

    DROP TABLE #TEMP83;
END


		IF UPPER(@MODULENAME) = 'LOCATIONSTATE'  
			BEGIN	 	
				SELECT * 
				INTO #TEMP120 
				FROM OPENJSON (@JSONDATA) 
				WITH (
					Id BIGINT '$.Id',
					Processid INT '$.Processid',
					State NVARCHAR(400) '$.State',
					MapTo BIGINT '$.MapTo',
					CreatedBy BIGINT '$.CreatedBy',
					CreatedOn DATETIME '$.CreatedOn',	
					ActionValue NVARCHAR(500) '$.ActionValue',
					DeletedOn DATETIME '$.DeletedOn',
					DeletedBy BIGINT '$.DeletedBy',			
					ModifiedBy BIGINT '$.ModifiedBy',
					ModifiedOn DATETIME '$.ModifiedOn'
				);			

				SELECT 
					ROW_NUMBER() OVER (ORDER BY LZ.Id DESC) AS 'Sr No',
					LZ.ActionValue AS 'Action Value',
					LZ.State AS 'State Name',
					ISNULL(MS.State, CAST(LZ.MapTo AS NVARCHAR)) AS 'Map To', -- Show StateName, else ID
					um.[UserName] AS 'Created By', 
					dbo.[unfyd_fn_adm_getdatetime](LZ.CreatedOn, @PROCESSID, @PRODUCTID) AS [Created On],
					um1.UserName AS 'Modified By',
					dbo.[unfyd_fn_adm_getdatetime](LZ.ModifiedOn, @PROCESSID, @PRODUCTID) AS [Modified On],							 
					um2.UserName AS 'Deleted By',
					dbo.[unfyd_fn_adm_getdatetime](LZ.DeletedOn, @PROCESSID, @DATEPRODUCTID) AS [Deleted On]  
				FROM #TEMP120 LZ
				LEFT JOIN [UserMaster] um ON um.[Id] = LZ.CreatedBy                    
				LEFT JOIN [UserMaster] um1 ON um1.[Id] = LZ.ModifiedBy
				LEFT JOIN [UserMaster] um2 ON um2.[Id] = LZ.DeletedBy   
				LEFT JOIN unfyd_location_mst_state MS ON LZ.MapTo = MS.Id
				WHERE LZ.ProcessId = @PROCESSID;

				DROP TABLE #TEMP120;
			END


		
		--IF UPPER(@MODULENAME) = 'LOCATIONCITY'  
		--BEGIN	 	
		--SELECT * INTO #TEMP121 from openjson (@JSONDATA) WITH (
		--	Id Bigint '$.Id',
		--	Processid int '$.Processid',
		--	City nvarchar(400) '$.City',
		--	MapTo bigint '$.MapTo',
		--	CreatedBy bigint '$.CreatedBy',
		--	CreatedOn datetime '$.CreatedOn',	
		--	ActionValue  nvarchar(500) '$.ActionValue',
		--	DeletedOn datetime '$.DeletedOn',
		--	DeletedBy Bigint '$.DeletedBy',			
		--	ModifiedBy bigint '$.ModifiedBy',
		--	ModifiedOn datetime'$.ModifiedOn');			
		--	SELECT ROW_NUMBER() OVER(ORDER BY LZ.Id  desc) as 'Sr No',LZ.ActionValue as 'Action Value',LZ.City  as 'City Name',LZ.MapTo as 'Map To',
		--	um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](LZ.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
		--	um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](LZ.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On] ,							 
		--	um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](LZ.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
		--	from #TEMP121 LZ
		--	left outer join [UserMaster] um on um.[Id]=LZ.CreatedBy                    
		--	left outer join [UserMaster] um1 on um1.[Id]=LZ.ModifiedBy
		--	LEFT OUTER JOIN UserMaster UM2 ON LZ.DeletedBy = UM2.ID   
		--	LEFT OUTER JOIN unfyd_location_mst_city MCL ON LZ.MapTo = MCL.Id
		--	where LZ.ProcessId = @PROCESSID
		--  drop table #TEMP121
		--END


		IF UPPER(@MODULENAME) = 'LOCATIONCITY'  
BEGIN	 	
    SELECT * 
    INTO #TEMP121 
    FROM OPENJSON (@JSONDATA) 
    WITH (
        Id BIGINT '$.Id',
        Processid INT '$.Processid',
        City NVARCHAR(400) '$.City',
        MapTo BIGINT '$.MapTo',
        CreatedBy BIGINT '$.CreatedBy',
        CreatedOn DATETIME '$.CreatedOn',	
        ActionValue NVARCHAR(500) '$.ActionValue',
        DeletedOn DATETIME '$.DeletedOn',
        DeletedBy BIGINT '$.DeletedBy',			
        ModifiedBy BIGINT '$.ModifiedBy',
        ModifiedOn DATETIME '$.ModifiedOn'
    );			

    SELECT 
        ROW_NUMBER() OVER (ORDER BY LZ.Id DESC) AS 'Sr No',
        LZ.ActionValue AS 'Action Value',
        LZ.City AS 'City Name',
        ISNULL(MCL.City, CAST(LZ.MapTo AS NVARCHAR)) AS 'Map To', -- City name fallback to ID
        um.[UserName] AS 'Created By',
        dbo.[unfyd_fn_adm_getdatetime](LZ.CreatedOn, @PROCESSID, @PRODUCTID) AS [Created On],
        um1.UserName AS 'Modified By',
        dbo.[unfyd_fn_adm_getdatetime](LZ.ModifiedOn, @PROCESSID, @PRODUCTID) AS [Modified On],							 
        um2.UserName AS 'Deleted By',
        dbo.[unfyd_fn_adm_getdatetime](LZ.DeletedOn, @PROCESSID, @DATEPRODUCTID) AS [Deleted On]  
    FROM #TEMP121 LZ
    LEFT JOIN [UserMaster] um ON um.[Id] = LZ.CreatedBy                    
    LEFT JOIN [UserMaster] um1 ON um1.[Id] = LZ.ModifiedBy
    LEFT JOIN [UserMaster] um2 ON um2.[Id] = LZ.DeletedBy   
    LEFT JOIN unfyd_location_mst_city MCL ON LZ.MapTo = MCL.Id
    WHERE LZ.ProcessId = @PROCESSID;

    DROP TABLE #TEMP121;
END


		IF UPPER(@MODULENAME) = 'LOCATIONREGION'  
		BEGIN	 	
		SELECT * INTO #TEMP84 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId int '$.Processid',
			ZoneId nvarchar(400) '$.ZoneId',
			Region nvarchar(100) '$.Region',
			MapTo nvarchar(100) '$.MapTo',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY LR.Id  desc) as 'Sr No',LR.ActionValue as 'Action Value',LR.ZoneId  as 'Zone',LR.Region as 'Region',LR.MapTo as 'Map To',
			um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](LR.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
			um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](LR.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On] ,							 
			um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](LR.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
			from #TEMP84 LR
			left outer join [UserMaster] um on um.[Id]=LR.CreatedBy                    
			left outer join [UserMaster] um1 on um1.[Id]=LR.ModifiedBy
			LEFT OUTER JOIN UserMaster UM2 ON LR.DeletedBy = UM2.ID   
			where LR.ProcessId = @PROCESSID
		  drop table #TEMP84
		END

		IF UPPER(@MODULENAME) = 'LOCATIONAREA'  
		BEGIN	 	
		SELECT * INTO #TEMP85 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId int '$.Processid',
			ZoneId bigint '$.ZoneId',
			RegionId bigint '$.RegionId',
			Area nvarchar(100) '$.Area',
			MapTo nvarchar(100) '$.MapTo',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY LA.Id  desc) as 'Sr No',LA.ActionValue as 'Action Value',LA.ZoneId  as 'Zone',LA.RegionId as 'Region',LA.Area as 'Area',LA.MapTo as 'Map To',
			um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](LA.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
			um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](LA.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On] ,							 
			um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](LA.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
			from #TEMP85 LA
			left outer join [UserMaster] um on um.[Id]=LA.CreatedBy                    
			left outer join [UserMaster] um1 on um1.[Id]=LA.ModifiedBy
			LEFT OUTER JOIN UserMaster UM2 ON LA.DeletedBy = UM2.ID   
			where LA.ProcessId = @PROCESSID
		  drop table #TEMP85
		END

		--IF UPPER(@MODULENAME) = 'LOCATIONPINCODE'  
		--BEGIN	 	
		--SELECT * INTO #TEMP86 from openjson (@JSONDATA) WITH (
		--	Id Bigint '$.Id',
		--	ProcessId int '$.Processid',
		--	ZoneId bigint '$.ZoneId',
		--	AreaId bigint '$.AreaId',
		--	CityId bigint '$.CityId',
		--	PinCode bigint '$.PinCode',
		--	CreatedBy bigint '$.CreatedBy',
		--	CreatedOn datetime '$.CreatedOn',	
		--	ActionValue  nvarchar(500) '$.ActionValue',
		--	DeletedOn datetime '$.DeletedOn',
		--	DeletedBy Bigint '$.DeletedBy',			
		--	ModifiedBy bigint '$.ModifiedBy',
		--	ModifiedOn datetime'$.ModifiedOn');			
		--	SELECT ROW_NUMBER() OVER(ORDER BY LP .Id  desc) as 'Sr No',LP.ActionValue as 'Action Value',LP.ZoneId  as 'Zone',LP.RegionId as 'Region',LP.AreaId as 'Area',LP.City as 'City',LP.PinCode as 'Pincode',
		--	um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](LP.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
		--	um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](LP.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On] ,							 
		--	um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](LP.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
		--	from #TEMP86 LP
		--	left outer join [UserMaster] um on um.[Id]=LP.CreatedBy                    
		--	left outer join [UserMaster] um1 on um1.[Id]=LP.ModifiedBy
		--	LEFT OUTER JOIN UserMaster UM2 ON LP.DeletedBy = UM2.ID   
		--	LEFT OUTER JOIN unfyd_Location_mst_Zone MZ On LP.ZOneId = MZ.Id
		--	LEFT OUTER JOIN unfyd_Location_mst_State MS ON LP.stateID = MS.Id
		--	LEFT OUTER JOIN unfyd_Location_mst_City MCL ON LP.cityID = MCL.ID
		--	LEFT OUTER JOIN unfyd_Location_mst_area MA ON LP.areaId = MA.ID
		--	where LP.ProcessId = @PROCESSID
		--  drop table #TEMP86
		--END

		IF UPPER(@MODULENAME) = 'LOCATIONPINCODE'  
BEGIN	 	
    SELECT * 
    INTO #TEMP86 
    FROM OPENJSON (@JSONDATA) 
    WITH (
        Id BIGINT '$.Id',
        ProcessId INT '$.Processid',
        ZoneId BIGINT '$.ZoneId',
        RegionId BIGINT '$.RegionId',
        AreaId BIGINT '$.AreaId',
        CityId BIGINT '$.CityId',
        PinCode BIGINT '$.PinCode',
        CreatedBy BIGINT '$.CreatedBy',
        CreatedOn DATETIME '$.CreatedOn',	
        ActionValue NVARCHAR(500) '$.ActionValue',
        DeletedOn DATETIME '$.DeletedOn',
        DeletedBy BIGINT '$.DeletedBy',			
        ModifiedBy BIGINT '$.ModifiedBy',
        ModifiedOn DATETIME '$.ModifiedOn'
    );			

    SELECT 
        ROW_NUMBER() OVER (ORDER BY LP.Id DESC) AS 'Sr No',
        LP.ActionValue AS 'Action Value',
        ISNULL(MZ.ZoneName, CAST(LP.ZoneId AS NVARCHAR)) AS 'Zone',
        ISNULL(MR.Region, CAST(LP.RegionId AS NVARCHAR)) AS 'Region',
        ISNULL(MA.Area, CAST(LP.AreaId AS NVARCHAR)) AS 'Area',
        ISNULL(MCL.City, CAST(LP.CityId AS NVARCHAR)) AS 'City',
        LP.PinCode AS 'Pincode',
        um.[UserName] AS 'Created By',
        dbo.[unfyd_fn_adm_getdatetime](LP.CreatedOn, @PROCESSID, @PRODUCTID) AS [Created On],
        um1.UserName AS 'Modified By',
        dbo.[unfyd_fn_adm_getdatetime](LP.ModifiedOn, @PROCESSID, @PRODUCTID) AS [Modified On],							 
        um2.UserName AS 'Deleted By',
        dbo.[unfyd_fn_adm_getdatetime](LP.DeletedOn, @PROCESSID, @DATEPRODUCTID) AS [Deleted On]  
    FROM #TEMP86 LP
    LEFT JOIN [UserMaster] um ON um.[Id] = LP.CreatedBy                    
    LEFT JOIN [UserMaster] um1 ON um1.[Id] = LP.ModifiedBy
    LEFT JOIN [UserMaster] um2 ON um2.[Id] = LP.DeletedBy   
    LEFT JOIN unfyd_Location_mst_Zone MZ ON LP.ZoneId = MZ.Id
    LEFT JOIN unfyd_Location_mst_Region MR ON LP.RegionId = MR.Id
    LEFT JOIN unfyd_Location_mst_Area MA ON LP.AreaId = MA.Id
    LEFT JOIN unfyd_Location_mst_City MCL ON LP.CityId = MCL.Id
    WHERE LP.ProcessId = @PROCESSID;

    DROP TABLE #TEMP86;
END


		IF UPPER(@MODULENAME) = 'LOCATION-MAP-ZONE'  
		BEGIN	 	
		SELECT * INTO #TEMP87 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId int '$.Processid',
			ZoneName nvarchar(100) '$.ZoneName',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY LMZ .Id  desc) as 'Sr No',LMZ.ActionValue as 'Action Value',LMZ.ZoneName  as 'ZoneName',
			um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](LMZ.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
			um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](LMZ.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On] ,							 
			um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](LMZ.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
			from #TEMP87 LMZ
			left outer join [UserMaster] um on um.[Id]=LMZ.CreatedBy                    
			left outer join [UserMaster] um1 on um1.[Id]=LMZ.ModifiedBy
			LEFT OUTER JOIN UserMaster UM2 ON LMZ.DeletedBy = UM2.ID   
			where LMZ.ProcessId = @PROCESSID
		  drop table #TEMP87
		END

		IF UPPER(@MODULENAME) = 'LOCATION-MAP-REGION'  
		BEGIN	 	
		SELECT * INTO #TEMP88 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId int '$.Processid',
			ZoneId bigint '$.ZoneId',
			Region nvarchar(100) '$.Region',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY LMR .Id  desc) as 'Sr No',LMR.ActionValue as 'Action Value',LMR.ZoneId  as 'Zone',LMR.Region as 'Region',
			um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](LMR.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
			um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](LMR.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On] ,							 
			um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](LMR.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
			from #TEMP88 LMR
			left outer join [UserMaster] um on um.[Id]=LMR.CreatedBy                    
			left outer join [UserMaster] um1 on um1.[Id]=LMR.ModifiedBy
			LEFT OUTER JOIN UserMaster UM2 ON LMR.DeletedBy = UM2.ID   
			where LMR.ProcessId = @PROCESSID
		  drop table #TEMP88
		END

		IF UPPER(@MODULENAME) = 'LOCATION-MAP-AREA'  
		BEGIN	 	
		SELECT * INTO #TEMP89 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId int '$.Processid',
			ZoneId bigint '$.ZoneId',
			RegionId bigint '$.RegionId',
			Area nvarchar(100) '$.Area',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY LMR .Id  desc) as 'Sr No',LMR.ActionValue as 'Action Value',LMR.ZoneId  as 'Zone',LMR.RegionId as 'Region',LMR.Area as 'Area',
			um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](LMR.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
			um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](LMR.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On] ,							 
			um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](LMR.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
			from #TEMP89 LMR
			left outer join [UserMaster] um on um.[Id]=LMR.CreatedBy                    
			left outer join [UserMaster] um1 on um1.[Id]=LMR.ModifiedBy
			LEFT OUTER JOIN UserMaster UM2 ON LMR.DeletedBy = UM2.ID   
			where LMR.ProcessId = @PROCESSID
		  drop table #TEMP89
		END

		
		IF UPPER(@MODULENAME) = 'LOCATION-MAP-PINCODE'  
		BEGIN	 	
		SELECT * INTO #TEMP90 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId int '$.Processid',
			ZoneId bigint '$.ZoneId',
			RegionId bigint '$.RegionId',
			AreaId bigint '$.AreaId',
			PinCode bigint '$.PinCode',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT ROW_NUMBER() OVER(ORDER BY LMP .Id  desc) as 'Sr No',LMP.ActionValue as 'Action Value',LMP.ZoneId  as 'Zone',LMP.RegionId as 'Region',LMP.AreaId as 'Area',LMP.PinCode as 'PinCode',
			um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](LMP.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
			um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](LMP.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On] ,							 
			um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](LMP.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
			from #TEMP90 LMP
			left outer join [UserMaster] um on um.[Id]=LMP.CreatedBy                    
			left outer join [UserMaster] um1 on um1.[Id]=LMP.ModifiedBy
			LEFT OUTER JOIN UserMaster UM2 ON LMP.DeletedBy = UM2.ID   
			where LMP.ProcessId = @PROCESSID
		  drop table #TEMP90
		END


		IF UPPER(@MODULENAME) = 'RoutingOrchestration'  
		BEGIN	 	
		SELECT * INTO #TEMP91 from openjson (@JSONDATA) WITH (
			Id Bigint '$.Id',
			ProcessId int '$.Processid',
			AccountId VARCHAR(200) '$.AccountId',
			AccountName NVARCHAR(200) '$.AccountName',
			CreatedBy bigint '$.CreatedBy',
			CreatedOn datetime '$.CreatedOn',	
			ActionValue  nvarchar(500) '$.ActionValue',
			DeletedOn datetime '$.DeletedOn',
			DeletedBy Bigint '$.DeletedBy',			
			ModifiedBy bigint '$.ModifiedBy',
			ModifiedOn datetime'$.ModifiedOn');			
			SELECT LMP.ActionValue as 'Action Value',LMP.AccountId  as 'AccountId',LMP.AccountName as 'AccountName',
			um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](LMP.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
			um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](LMP.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On] ,							 
			um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](LMP.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]  
			from #TEMP91 LMP
			left outer join [UserMaster] um on um.[Id]=LMP.CreatedBy                    
			left outer join [UserMaster] um1 on um1.[Id]=LMP.ModifiedBy
			LEFT OUTER JOIN UserMaster UM2 ON LMP.DeletedBy = UM2.ID   
			--WHERE LMP.ProcessId = @PROCESSID
		  drop table #TEMP91
		END
		
		IF UPPER(@MODULENAME) = 'Accounts'     
		  BEGIN	 
			SELECT * INTO #TEMP92 from openjson (@JSONDATA) WITH (
				 Id Bigint '$.bigint',
				AccountName nvarchar(50) '$.AccountName',
				City nvarchar(50)  '$.City',
				Notes nvarchar(max)  '$.Notes',
				ServiceContractID nvarchar(250) '$.ServiceContractID',
				ParentAccountID nvarchar(500) '$.ParentAccountID',
				AccountRepContactID nvarchar(50)  '$.AccountRepContactID',
				AccountDomain nvarchar(250) '$.AccountDomain',
				LogoUrl nvarchar(max) '$.LogoUrl',
				IsActive bit '$.IsActive',
				ProcessId bigint '$.ProcessId',
				CreatedBy bigint '$.CreatedBy',
				CreatedOn datetime '$.CreatedOn',				
				ModifiedBy bigint '$.ModifiedBy',
				ActionValue  nvarchar(500) '$.ActionValue',
				DeletedOn datetime '$.DeletedOn',
				DeletedBy Bigint '$.DeletedBy',
				ModifiedOn datetime'$.ModifiedOn');			
				SELECT ROW_NUMBER() OVER(ORDER BY sa.Id  desc) as 'Sr No',sa.ActionValue as 'Action Value',sa.AccountName  as 'Account Name',sa.City as 'City',sa.Notes as 'Notes',
				sa.ServiceContractID as 'ServiceContractID',sa.ParentAccountID as 'ParentAccountID',sa.AccountRepContactID as 'AccountRepContactID',
				sa.AccountDomain as 'AccountDomain',sa.IsActive as 'IsActive',um.[UserName] as 'Created By',
				dbo.[unfyd_fn_adm_getdatetime](sa.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On], um1.UserName as 'Modified By',
				dbo.[unfyd_fn_adm_getdatetime](sa.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On] ,							 
				 um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](sa.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				from #TEMP92 sa
				left outer join [UserMaster] um on um.[Id]=sa.CreatedBy                    
				  left outer join [UserMaster] um1 on um1.[Id]=sa.ModifiedBy 
				 LEFT OUTER JOIN UserMaster UM2 ON sa.DeletedBy = UM2.ID   
				where sa.ProcessId=@PROCESSID order by sa.Id desc

				 drop table #TEMP92
		 END
		 IF UPPER(@MODULENAME) = 'TEMPLATEDESIGN'
BEGIN
    -- Insert JSON data into a temporary table
    SELECT * INTO #TEMP_TEMPLATE
    FROM OPENJSON(@JSONDATA) WITH (
        Id BIGINT '$.Id',
        TemplateName NVARCHAR(250) '$.TemplateName',
        Description NVARCHAR(MAX) '$.Description',
        TemplateType NVARCHAR(100) '$.TemplateType',
        MessageBody NVARCHAR(MAX) '$.MessageBody',
        Subject NVARCHAR(500) '$.Subject',
        ImageUrl NVARCHAR(MAX) '$.ImageUrl',
        CreatedBy BIGINT '$.CreatedBy',
        CreatedOn DATETIME '$.CreatedOn',
        ModifiedBy BIGINT '$.ModifiedBy',
        ModifiedOn DATETIME '$.ModifiedOn',
        ProcessId BIGINT '$.Processid',
        IsDeleted BIT '$.IsDeleted',
        PublicIP NVARCHAR(50) '$.PublicIP',
        PrivateIP NVARCHAR(50) '$.PrivateIP',
        BrowserVersion NVARCHAR(50) '$.BrowserVersion',
        BrowserName NVARCHAR(50) '$.BrowserName',
		ActionValue  nvarchar(500) '$.ActionValue'
    );

    -- Generate the result set with additional computed columns
    SELECT 
        ROW_NUMBER() OVER (ORDER BY tt.Id DESC) AS 'Sr No',
		tt.ActionValue as 'Action Value',
        tt.TemplateName AS 'Template Name',
        tt.Description AS 'Description',
        tt.TemplateType AS 'Template Type',
        tt.MessageBody AS 'Message Body',
        tt.Subject AS 'Subject',
        tt.ImageUrl AS 'Image URL',
        um.UserName AS 'Created By',
        dbo.[unfyd_fn_adm_getdatetime](tt.CreatedOn, @PROCESSID, @DATEPRODUCTID) AS [Created On],
        um1.UserName AS 'Modified By',
        dbo.[unfyd_fn_adm_getdatetime](tt.ModifiedOn, @PROCESSID, @DATEPRODUCTID) AS [Modified On],
        tt.IsDeleted AS 'Is Deleted',
        tt.PublicIP AS 'Public IP',
        tt.PrivateIP AS 'Private IP',
        tt.BrowserVersion AS 'Browser Version',
        tt.BrowserName AS 'Browser Name'
    FROM 
        #TEMP_TEMPLATE tt
    LEFT OUTER JOIN [UserMaster] um ON um.[Id] = tt.CreatedBy
    LEFT OUTER JOIN [UserMaster] um1 ON um1.[Id] = tt.ModifiedBy
    WHERE 
        tt.ProcessId = @PROCESSID
    ORDER BY 
        tt.Id DESC;

    -- Drop the temporary table
    DROP TABLE #TEMP_TEMPLATE;
END;
IF UPPER(@MODULENAME) = 'LINKTEMPLATES'
BEGIN
    -- Insert JSON data into a temporary table
    SELECT * INTO #TEMP_LINKTEMPLATES
    FROM OPENJSON(@JSONDATA) WITH (
        Id BIGINT '$.Id',
        TemplateName NVARCHAR(250) '$.TemplateName',
        Description NVARCHAR(MAX) '$.Description',
        ImageURL NVARCHAR(MAX) '$.ImageURL',
        MessageBody NVARCHAR(MAX) '$.MessageBody',
        CreatedBy BIGINT '$.CreatedBy',
        CreatedOn DATETIME '$.CreatedOn',
        Processid BIGINT '$.Processid',
        IsDeleted BIT '$.IsDeleted',
        PublicIP NVARCHAR(50) '$.PublicIP',
        PrivateIP NVARCHAR(50) '$.PrivateIP',
        BrowserVersion NVARCHAR(50) '$.BrowserVersion',
        BrowserName NVARCHAR(50) '$.BrowserName',
        ProductId BIGINT '$.ProductId',
        WrapperApiUrl NVARCHAR(MAX) '$.WrapperApiUrl',
        WrapperRequestFormat NVARCHAR(MAX) '$.WrapperRequestFormat',
        Subject NVARCHAR(500) '$.Subject',
        CategoryType NVARCHAR(100) '$.CategoryType',
		ActionValue  nvarchar(500) '$.ActionValue'
    );

    -- Generate the result set with additional computed columns
    SELECT 
        ROW_NUMBER() OVER (ORDER BY lt.Id DESC) AS 'Sr No',
		lt.ActionValue as 'Action Value',
        lt.TemplateName AS 'Template Name',
        lt.Description AS 'Description',
        lt.ImageURL AS 'Image URL',
        lt.MessageBody AS 'Message Body',
        lt.Subject AS 'Subject',
        lt.CategoryType AS 'Category Type',
        lt.WrapperApiUrl AS 'Wrapper API URL',
        lt.WrapperRequestFormat AS 'Wrapper Request Format',
        um.UserName AS 'Created By',
        dbo.[unfyd_fn_adm_getdatetime](lt.CreatedOn, @PROCESSID, @DATEPRODUCTID) AS [Created On],
        lt.IsDeleted AS 'Is Deleted',
        lt.PublicIP AS 'Public IP',
        lt.PrivateIP AS 'Private IP',
        lt.BrowserVersion AS 'Browser Version',
        lt.BrowserName AS 'Browser Name'
    FROM 
        #TEMP_LINKTEMPLATES lt
    LEFT OUTER JOIN [UserMaster] um ON um.[Id] = lt.CreatedBy
    WHERE 
        lt.Processid = @PROCESSID
    ORDER BY 
        lt.Id DESC;

    -- Drop the temporary table
    DROP TABLE #TEMP_LINKTEMPLATES;
END;

IF exists (select 1 from unfyd_link_config with(nolock) where Tab_Name = @MODULENAME)
BEGIN
    -- Insert JSON data into a temporary table
    SELECT * INTO #TEMP_CASENOMENCLATURE
    FROM OPENJSON(@JSONDATA) WITH (
        Id BIGINT '$.Id',
        ConfigName NVARCHAR(250) '$.ConfigName',
        ConfigValue NVARCHAR(100) '$.ConfigValue',
        Status BIT '$.Status',
        ProcessId BIGINT '$.ProcessId',
        CreatedBy BIGINT '$.CreatedBy',
        CreatedOn DATETIME '$.CreatedOn',
        ModifiedBy BIGINT '$.ModifiedBy',
        ModifiedOn DATETIME '$.ModifiedOn',
        IsDeleted BIT '$.IsDeleted',
        PublicIP NVARCHAR(50) '$.PublicIP',
        PrivateIP NVARCHAR(50) '$.PrivateIP',
        BrowserName NVARCHAR(50) '$.BrowserName',
        BrowserVersion NVARCHAR(50) '$.BrowserVersion',
        AccountID NVARCHAR(50) '$.AccountID',
        Tab_Name NVARCHAR(250) '$.Tab_Name',
		ActionValue  nvarchar(500) '$.ActionValue'
    );

    -- Generate the result set with additional computed columns
    SELECT ROW_NUMBER() OVER(ORDER BY cn.Id  desc) as 'Sr No',cn.ActionValue as 'Action Value',
        cn.ConfigName AS 'Configuration Name',
        cn.ConfigValue AS 'ConfigValue',
        cn.Status AS 'Status',
        cn.Tab_Name AS 'Tab Name',
        um.UserName AS 'Created By',
        dbo.[unfyd_fn_adm_getdatetime](cn.CreatedOn, @PROCESSID, @DATEPRODUCTID) AS [Created On],
        um1.UserName AS 'Modified By',
        dbo.[unfyd_fn_adm_getdatetime](cn.ModifiedOn, @PROCESSID, @DATEPRODUCTID) AS [Modified On],
        cn.IsDeleted AS 'Is Deleted',
        cn.PublicIP AS 'Public IP',
        cn.PrivateIP AS 'Private IP',
        cn.BrowserName AS 'Browser Name',
        cn.BrowserVersion AS 'Browser Version',
        cn.AccountID AS 'Account ID'
    FROM 
        #TEMP_CASENOMENCLATURE cn
    LEFT OUTER JOIN [UserMaster] um ON um.[Id] = cn.CreatedBy
    LEFT OUTER JOIN [UserMaster] um1 ON um1.[Id] = cn.ModifiedBy
    WHERE 
        cn.ProcessId = @PROCESSID
    ORDER BY 
        cn.Id DESC;

    -- Drop the temporary table
    DROP TABLE #TEMP_CASENOMENCLATURE;
END;




END 



END   
GO


