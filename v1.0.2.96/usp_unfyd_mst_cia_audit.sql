
CREATE OR ALTER PROCEDURE [dbo].[usp_unfyd_mst_cia_audit]      
@FLAG VARCHAR(50)='',                   
@MODULENAME	nvarchar(50) = null,           
@ACTIONVALUE	nvarchar(20) = null,           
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
@PROCESSID INT = NULL,
@PRODUCTID INT = NULL,
@DATEPRODUCTID INT = NULL,          
@FROMDT	Datetime = null,           
@TODT	Datetime = null,
@SETID NVARCHAR(200) = '',
@CONVERSEID bigint = null,
@ACTION	nvarchar(20) = null
AS                
BEGIN                
    

   IF(@FLAG='GET_AUDIT_DATA')                
	 BEGIN  
	select @PRODUCTID = Id from UNFYD_PRODUCTS where ProductName = 'HUB ADMIN';
		IF (@MODULENAME = 'PromptManager')
		  BEGIN
				  WITH CTE AS (
				  SELECT UB.Id,UB.RefID AS Actionable, UB.SetID as SetID, UB.ActionType as Action,UM.UserName [Action By],dbo.[unfyd_fn_adm_getdatetime](UB.ActionOn,@PROCESSID,@PRODUCTID) [Action On] ,
				  UB.PublicIP, UB.PrivateIP, UB.BrowserName, UB.BrowserVersion, ROW_NUMBER() OVER (PARTITION BY UB.RefID ORDER BY UB.Id DESC) AS rn
				  FROM unfyd_mst_cia_audit UB 
				  LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON UB.ActionBy = UM.Id
				  WHERE UB.ModuleName =  @MODULENAME AND UB.ActionType IN (SELECT Value FROM STRING_SPLIT(@ACTIONTYPE, ',')) 
				  and cast(UB.ActionOn as date) between cast(@FROMDT as date)  and  cast(@TODT as date)	and SubModuleName = 'unfyd_converse_products'
				  )
				  SELECT TOP(100) Id, Actionable,SetID, Action,[Action By],[Action On],PublicIP,PrivateIP,BrowserName,BrowserVersion
				  FROM CTE WHERE rn = 1 ORDER BY  Id DESC
		  END
		  ELSE
		  BEGIN
				  WITH CTE AS (
				  SELECT UB.Id,UB.RefID AS Actionable, UB.SetID as SetID, UB.ActionType as Action,UM.UserName [Action By],dbo.[unfyd_fn_adm_getdatetime](UB.ActionOn,@PROCESSID,@PRODUCTID) [Action On] ,
				  UB.PublicIP, UB.PrivateIP, UB.BrowserName, UB.BrowserVersion, ROW_NUMBER() OVER (PARTITION BY UB.RefID ORDER BY UB.Id DESC) AS rn
				  FROM unfyd_mst_cia_audit UB 
				  LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON UB.ActionBy = UM.Id
				  WHERE UB.ModuleName =  @MODULENAME AND UB.ActionType IN (SELECT Value FROM STRING_SPLIT(@ACTIONTYPE, ',')) 
				  and cast(UB.ActionOn as date) between cast(@FROMDT as date)  and  cast(@TODT as date)
				  )
				  SELECT TOP(100) Id, Actionable,SetID, Action,[Action By],[Action On],PublicIP,PrivateIP,BrowserName,BrowserVersion
				  FROM CTE WHERE rn = 1 ORDER BY  Id DESC
		  END
       
	END 



 IF(@FLAG='GET_MUDULE_DATA') 

	  BEGIN 

	  IF (@MODULENAME != 'PromptManager' and @MODULENAME != 'INTENTS' and @MODULENAME != 'CASETYPE')
	  BEGIN
	SET @PROCESSID  = 1
	 select @DATEPRODUCTID = Id from UNFYD_PRODUCTS where ProductName = 'HUB ADMIN'
	 	 select @JSONDATA =  CONCAT('[',STRING_AGG(JSON_MODIFY(REPLACE(REPLACE(CONVERT(nvarchar(max),JsonData),'[',''),']',''),'$.ActionValue',''+ActionValue+''),','),']')

	 --select @JSONDATA =  CONCAT('[',STRING_AGG(JSON_MODIFY(REPLACE(REPLACE(CONVERT(nvarchar(max),JsonData),'[',''),']',''),'$.ActionValue',''+ActionValue+''),','),']')
	 from unfyd_mst_cia_audit WITH (NOLOCK)  where ModuleName = @MODULENAME   and RefID = @REFID 	
	 END
			 IF UPPER(@MODULENAME) = 'INTENTS'  
			  BEGIN	 
				--SELECT * INTO #TEMP from openjson (@JSONDATA) WITH (
				--	Id Bigint '$.Id',
				--	IntentName nvarchar(500) '$.IntentName',
				--	Application nvarchar(500) '$.Application',
				--	CaseType nvarchar(500)  '$.CaseType',
				--	CaseSubType nvarchar(500)  '$.CaseSubType',
				--	Prompt nvarchar(500)  '$.Prompt',
				--	TemplateResponse nvarchar(500)  '$.TemplateResponse',
				--	Tags nvarchar(500)  '$.Tags',
				--	ProcessId int '$.ProcessId',
				--	ProductId int '$.ProductId',
				--	CreatedBy bigint '$.CreatedBy',
				--	CreatedOn datetime '$.CreatedOn',
				--	ModifiedBy bigint '$.ModifiedBy',
				--	ModifiedOn datetime'$.ModifiedOn',
				--	Status bit '$.Status',
				--	ActionValue  nvarchar(500) '$.ActionValue',
				--	DeletedOn datetime '$.DeletedOn',
				--	DeletedBy Bigint '$.DeletedBy' );		
				--	SELECT ROW_NUMBER() OVER(ORDER BY UI.Id  desc) as 'Sr No',UI.ActionValue as 'Action Value', UI.IntentName as 'Intent', UI.Application,
				--	uct.CaseType as 'Case Type', ucst.CaseSubType as 'Sub Type', UI.Status, 				
				--	um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UI.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				--	um1.UserName as 'Modified By',dbo.[unfyd_fn_adm_getdatetime](UI.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],				 
				--     um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UI.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				--	from #TEMP UI with (nolock)
				--	left join [UserMaster] um with (nolock) on um.[Id]=UI.CreatedBy                            
				--	left join [UserMaster] um1 with (nolock) on um1.[Id]=UI.ModifiedBy
				--      LEFT OUTER JOIN UserMaster UM2 ON UI.DeletedBy = UM2.ID
				--	left join unfyd_converse_case_type uct with (nolock) on uct.[Id]= TRY_CAST(UI.CaseType as bigint)
				--	left join unfyd_converse_case_sub_type ucst with (nolock) on ucst.[Id]= TRY_CAST(UI.CaseSubType as bigint)					 
				--	where UI.ProcessId =@PROCESSID 
				--	 drop table #TEMP

				SELECT JsonData, SubModulename, ActionValue FROM unfyd_mst_cia_audit WITH (NOLOCK) WHERE SetId = @SETID and ModuleName = 'Intents';

			 END
			 IF UPPER(@MODULENAME) = 'CASETYPE'   
			  BEGIN	 
				--SELECT * INTO #TEMP1 from openjson (@JSONDATA) WITH (
				--	Id Bigint '$.Id',
				--	CaseType nvarchar(500)  '$.CaseType',
				--	Description nvarchar(500)  '$.Description',
				--	ActionValue  nvarchar(500) '$.ActionValue',
				--	ProcessId int '$.ProcessId',
				--	ProductId int '$.ProductId',
				--	CreatedBy bigint '$.CreatedBy',
				--	CreatedOn datetime '$.CreatedOn',
				--	ModifiedBy bigint '$.ModifiedBy',
				--	ModifiedOn datetime'$.ModifiedOn',
				--	DeletedOn datetime '$.DeletedOn',
				--	DeletedBy Bigint '$.DeletedBy');		
				--	SELECT ROW_NUMBER() OVER(ORDER BY CUP.Id  desc) as 'Sr No',CUP.ActionValue as 'Action Value',CaseType as 'Case Type',Description,
				--	 um.[UserName] as 'Created By',	 dbo.[unfyd_fn_adm_getdatetime](CUP.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
				--	 um1.UserName as 'Modified By',	 dbo.[unfyd_fn_adm_getdatetime](CUP.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],				 
				--     um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](CUP.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
				--	 from #TEMP1 CUP 
				--	 LEFT OUTER JOIN UserMaster UM ON CUP.CreatedBy = UM.Id
				--	 LEFT OUTER JOIN UserMaster UM1 ON CUP.ModifiedBy = UM1.Id
				--      LEFT OUTER JOIN UserMaster UM2 ON CUP.DeletedBy = UM2.ID
				--	 where CUP.ProcessId =@PROCESSID 
				--	 drop table #TEMP1

				SELECT JsonData, SubModulename, ActionValue FROM unfyd_mst_cia_audit WITH (NOLOCK) WHERE RefId = @REFID and ModuleName = 'CaseType';

			 END
			 IF UPPER(@MODULENAME) = 'CASESUBTYPE'  
			   BEGIN	 
				SELECT * INTO #TEMP2 from openjson (@JSONDATA) WITH (
					Id Bigint '$.Id',
					CaseTypeId Bigint '$.CaseTypeId',
					ActionValue  nvarchar(500) '$.ActionValue',
					CaseSubType nvarchar(500)  '$.CaseSubType',
					Description nvarchar(500)  '$.Description',
					ProcessId int '$.ProcessId',
					ProductId int '$.ProductId',
					CreatedBy bigint '$.CreatedBy',
					CreatedOn datetime '$.CreatedOn',
					ModifiedBy bigint '$.ModifiedBy',
					ModifiedOn datetime'$.ModifiedOn',
					DeletedOn datetime '$.DeletedOn',
					DeletedBy Bigint '$.DeletedBy');		
					SELECT ROW_NUMBER() OVER(ORDER BY CUC.Id  desc) as 'Sr No',CUC.ActionValue as 'Action Value',uct.CaseType as 'Case Type',	CaseSubType as 'Case Sub Type',CUC.Description,
						um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](CUC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
						um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](CUC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],				 
				     um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](CUC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
					 from #TEMP2 CUC 
					left join unfyd_converse_case_type uct with (nolock) on uct.[Id]= TRY_CAST(CUC.CaseTypeId as bigint)
					 LEFT OUTER JOIN UserMaster UM  WITH (NOLOCK) ON CUC.CreatedBy = UM.Id
					 LEFT OUTER JOIN UserMaster UM1 WITH (NOLOCK)  ON CUC.ModifiedBy = UM1.Id
				      LEFT OUTER JOIN UserMaster UM2 ON CUC.DeletedBy = UM2.ID
					 where CUC.ProcessId = @PROCESSID
					 drop table #TEMP2
			 END
			 IF UPPER(@MODULENAME) = 'POLICY'  
			   BEGIN	 
				SELECT * INTO #TEMP3 from openjson (@JSONDATA) WITH (
					Id Bigint '$.id',
					PolicyName  nvarchar(500) '$.PolicyName',
					PolicyDescription nvarchar(500)  '$.PolicyDescription',
					PolicyContent nvarchar(500)  '$.PolicyContent',
					PolicyFeatures nvarchar(500)  '$.PolicyFeatures',
					PolicyEndDate datetime '$.PolicyEndDate',
					PolicyStartDate datetime '$.PolicyStartDate',
					ProcessId int '$.ProcessId',
					CreatedBy bigint '$.CreatedBy',
					CreatedOn datetime '$.CreatedOn',
					ModifiedBy bigint '$.ModifiedBy',
					ModifiedOn datetime'$.ModifiedOn',
					DeletedOn datetime '$.DeletedOn',
					ActionValue  nvarchar(500) '$.ActionValue',
					DeletedBy Bigint '$.DeletedBy');		
					SELECT ROW_NUMBER() OVER(ORDER BY UCP.Id  desc) as 'Sr No' ,UCP.ActionValue as 'Action Value',UCP.PolicyName [Policy Name],
					UCP.PolicyDescription [Policy Description],UCP.PolicyContent [Policy Content],
					UCP.PolicyFeatures [Policy Features] ,
					dbo.[unfyd_fn_adm_getdate](PolicyStartDate,1,@DATEPRODUCTID) 'Policy Start Date',
					dbo.[unfyd_fn_adm_getdate](PolicyEndDate,@PROCESSID,@DATEPRODUCTID) 'Policy End Date',
					um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](UCP.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
					um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](UCP.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],				 
				     um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](UCP.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
					 from #TEMP3 UCP  With (NOLOCK)
					 left outer join UserMaster UM  WITH (NOLOCK) ON UCP.CreatedBy = UM.Id
					 left outer join UserMaster UM1  WITH (NOLOCK) ON UCP.ModifiedBy = UM1.Id
				      LEFT OUTER JOIN UserMaster UM2 ON UCP.DeletedBy = UM2.ID
					 where  UCP.ProcessId = @PROCESSID
					 drop table #TEMP3
			 END
			 IF UPPER(@MODULENAME) = 'USERAPPLICATION'  
			   BEGIN	 
				SELECT * INTO #TEMP4 from openjson (@JSONDATA) WITH (
					Id Bigint '$.Id',
					ProcessName  nvarchar(500) '$.ProcessName',
					Description nvarchar(500)  '$.Description',
					ProcessId int '$.ProcessId',
					ProductId int '$.ProductId',
					ActionValue  nvarchar(500) '$.ActionValue',
					CreatedBy bigint '$.CreatedBy',
					CreatedOn datetime '$.CreatedOn',
					ModifiedBy bigint '$.ModifiedBy',
					ModifiedOn datetime'$.ModifiedOn',
					DeletedOn datetime '$.DeletedOn',
					DeletedBy Bigint '$.DeletedBy',
					LanguageJson nvarchar(4000) '$.LanguageJson');		
					SELECT ROW_NUMBER() OVER(ORDER BY CUP.Id  desc) as 'Sr No' ,CUP.ActionValue as 'Action Value', ProcessName 'Process Name',Description,
					 um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](CUP.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
					 um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](CUP.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],				 
				     um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](CUP.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On], CUP.LanguageJson
					 from #TEMP4 CUP  With (NOLOCK)
					 LEFT OUTER JOIN UserMaster   UM WITH (NOLOCK) ON CUP.CreatedBy = UM.Id
					 LEFT OUTER JOIN UserMaster UM1 WITH (NOLOCK)  ON CUP.ModifiedBy = UM1.Id
				      LEFT OUTER JOIN UserMaster UM2 ON CUP.DeletedBy = UM2.ID
					 where CUP.ProcessId =@PROCESSID
					 drop table #TEMP4
			 END
			 IF UPPER(@MODULENAME) = 'USERSUBPROCESS'  
			   BEGIN	 
				SELECT * INTO #TEMPSUB from openjson (@JSONDATA) WITH (
					Id Bigint '$.Id',
					SubProcessName  nvarchar(500) '$.ProcessName',
					Description nvarchar(500)  '$.Description',
					UserAppProcessId int '$.UserAppProcessId',
					Script nvarchar(4000) '$.Script',
					ProcessInfo nvarchar(4000) '$.ProcessInfo',
					UserGroup int '$.UserGroup',
					ProcessId int '$.ProcessId',
					ProductId int '$.ProductId',
					ActionValue  nvarchar(500) '$.ActionValue',
					CreatedBy bigint '$.CreatedBy',
					CreatedOn datetime '$.CreatedOn',
					ModifiedBy bigint '$.ModifiedBy',
					ModifiedOn datetime'$.ModifiedOn',
					DeletedOn datetime '$.DeletedOn',
					DeletedBy Bigint '$.DeletedBy',
					LanguageJson nvarchar(4000) '$.LanguageJson');		
					SELECT ROW_NUMBER() OVER(ORDER BY CUP.Id  desc) as 'Sr No' ,CUP.ActionValue as 'Action Value', CUP.SubProcessName 'Sub Process Name',CUP.Description,
					CU.ProcessName,CUP.Script,CUP.ProcessInfo,GM.GroupName as 'UserGroup',
					 um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](CUP.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
					 um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](CUP.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],				 
				     um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](CUP.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On], CUP.LanguageJson
					 from #TEMPSUB CUP  With (NOLOCK)
					 LEFT OUTER JOIN UserMaster   UM WITH (NOLOCK) ON CUP.CreatedBy = UM.Id
					 LEFT OUTER JOIN UserMaster UM1 WITH (NOLOCK)  ON CUP.ModifiedBy = UM1.Id
				     LEFT OUTER JOIN UserMaster UM2 WITH (NOLOCK) ON CUP.DeletedBy = UM2.ID
					 LEFT OUTER JOIN unfyd_converse_ua_process CU WITH (NOLOCK) ON CUP.UserAppProcessId = CU.ID
					 LEFT OUTER JOIN Group_Master GM WITH (NOLOCK) ON CUP.UserGroup =  GM.GroupID
					 where CUP.ProcessId =@PROCESSID
					 drop table #TEMPSUB
			 END
			  IF UPPER(@MODULENAME) = 'PROMPTCATEGORY'  
			BEGIN
			--select * from unfyd_mst_audit where ModuleName = 'PromptCategory'
			---SELECT JsonData, SubModulename, ActionValue FROM unfyd_mst_cia_audit WITH (NOLOCK) WHERE SetId = @SETID and ModuleName = 'PromptCategory'

			SELECT * INTO #TEMPPROMPTCATEGORY from openjson (@JSONDATA) WITH (
					Id Bigint '$.Id',
					CategoryName  nvarchar(500) '$.CategoryName',
					[key] nvarchar(500)  '$.key',
					ProcessId int '$.ProcessId',
					ProductId int '$.ProductId',
					ActionValue  nvarchar(500) '$.ActionValue',
					createdBy bigint '$.createdBy',
					createdOn datetime '$.createdOn',
					ModifiedBy bigint '$.ModifiedBy',
					ModifiedOn datetime'$.ModifiedOn',
					deletedOn datetime '$.deletedOn',
					deletedBy Bigint '$.deletedBy');	

					SELECT ROW_NUMBER() OVER(ORDER BY PTC.Id  desc) as 'Sr No' ,PTC.ActionValue as 'Action Value', PTC.CategoryName 'Category Name',PTC.[Key],
					 um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](PTC.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
					 um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](PTC.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],				 
				     um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](PTC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
					 from #TEMPPROMPTCATEGORY PTC  With (NOLOCK)
					 LEFT OUTER JOIN UserMaster   UM WITH (NOLOCK) ON PTC.CreatedBy = UM.Id
					 LEFT OUTER JOIN UserMaster UM1 WITH (NOLOCK)  ON PTC.ModifiedBy = UM1.Id
				     LEFT OUTER JOIN UserMaster UM2 WITH (NOLOCK) ON PTC.DeletedBy = UM2.ID
					 where PTC.ProcessId =@PROCESSID
					 drop table #TEMPPROMPTCATEGORY

			 END
			  IF UPPER(@MODULENAME) = 'MASKINGRULE'  
BEGIN
	SELECT * 
	INTO #TEMP7 
	FROM OPENJSON (@JSONDATA) 
	WITH (
		Id BIGINT '$.Id',
		RuleName NVARCHAR(500) '$.RuleName',
		Description NVARCHAR(500) '$.Description',
		Regex NVARCHAR(500) '$.Regex',
		MaskChar NVARCHAR(500) '$.MaskChar',
		StartIndex INT '$.StartIndex',
		EndIndex INT '$.EndIndex',
		Status BIT '$.Status',
		ProcessId INT '$.ProcessId',
		CreatedBy BIGINT '$.CreatedBy',
		CreatedOn DATETIME '$.CreatedOn',
		ModifiedBy BIGINT '$.ModifiedBy',
		ModifiedOn DATETIME '$.ModifiedOn',
		DeletedBy BIGINT '$.DeletedBy',
		DeletedOn DATETIME '$.DeletedOn',
		IsDeleted BIT '$.IsDeleted',
		BrowserName NVARCHAR(300) '$.BrowserName',
		BrowserVersion NVARCHAR(300) '$.BrowserVersion',
		PublicIP NVARCHAR(200) '$.PublicIP',
		PrivateIP NVARCHAR(200) '$.PrivateIP',
		Isglobal BIT '$.Isglobal',
		UserAppProcessId INT '$.UserAppProcessId',
		LanguageJson NVARCHAR(MAX) '$.LanguageJson',
		Category NVARCHAR(500) '$.Category',
		ActionValue NVARCHAR(500) '$.ActionValue'

	);

	SELECT 
		ROW_NUMBER() OVER(ORDER BY MR.Id DESC) AS [Sr No],
		MR.RuleName AS [RuleName],
		MR.Description,
		MR.Regex AS [Regex],
		MR.MaskChar,
		MR.StartIndex,
		MR.EndIndex,
		MR.Status,
		dbo.unfyd_fn_adm_getdatetime(MR.CreatedOn, @PROCESSID, @PRODUCTID) AS [Created On],
		UM1.UserName AS [Modified By],
		dbo.unfyd_fn_adm_getdatetime(MR.ModifiedOn, @PROCESSID, @PRODUCTID) AS [Modified On],
		UM2.UserName AS [Deleted By],
		dbo.unfyd_fn_adm_getdatetime(MR.DeletedOn, @PROCESSID, @PRODUCTID) AS [Deleted On]
	FROM #TEMP7 MR WITH (NOLOCK)
	LEFT JOIN UserMaster UM WITH (NOLOCK) ON MR.CreatedBy = UM.Id
	LEFT JOIN UserMaster UM1 WITH (NOLOCK) ON MR.ModifiedBy = UM1.Id
	LEFT JOIN UserMaster UM2 WITH (NOLOCK) ON MR.DeletedBy = UM2.Id
	WHERE MR.ProcessId = @PROCESSID;

	DROP TABLE #TEMP7;

	-- Optional debug/trace queries (uncomment if needed):
	-- SELECT * FROM unfyd_mst_cia_audit WHERE ModuleName = 'MaskingRule'
	-- SELECT JsonData, SubModulename, ActionValue FROM unfyd_mst_cia_audit WITH (NOLOCK) WHERE Id = @ID AND ModuleName = 'MaskingRule'
END

			 IF UPPER(@MODULENAME) = 'USERCATEGORY'   
			   BEGIN	 
				SELECT * INTO #TEMP5 from openjson (@JSONDATA) WITH (
					Id Bigint '$.Id',
					UserAppProcessId Bigint '$.UserAppProcessId',
					Category  nvarchar(500) '$.Category',
					Description nvarchar(500)  '$.Description',
					ProcessId int '$.ProcessId',
					ProductId int '$.ProductId',
					ActionValue  nvarchar(500) '$.ActionValue',
					CreatedBy bigint '$.CreatedBy',
					CreatedOn datetime '$.CreatedOn',
					ModifiedBy bigint '$.ModifiedBy',
					ModifiedOn datetime'$.ModifiedOn',
					DeletedOn datetime '$.DeletedOn',
					DeletedBy Bigint '$.DeletedBy',
					LanguageJson nvarchar(4000) '$.LanguageJson');		
					SELECT ROW_NUMBER() OVER(ORDER BY CUC.Id  desc) as 'Sr No' ,CUC.ActionValue as 'Action Value', CUP.ProcessName as 'Process Name',Category as 'Category',CUC.Description,
					 um.[UserName] as 'Created By',dbo.[unfyd_fn_adm_getdatetime](CUC.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
					 um1.UserName as 'Modified By',dbo.[unfyd_fn_adm_getdatetime](CUC.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On],				 
				     um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](CUC.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On], CUC.LanguageJson
					 from #TEMP5 CUC  With (NOLOCK)
					 LEFT OUTER JOIN UserMaster UM  WITH (NOLOCK) ON CUC.CreatedBy = UM.Id
					 LEFT OUTER JOIN UserMaster UM1 ON CUC.ModifiedBy = UM1.Id
				      LEFT OUTER JOIN UserMaster UM2 ON CUC.DeletedBy = UM2.ID
					 LEFT OUTER JOIN unfyd_converse_ua_process CUP WITH (NOLOCK) ON CUC.UserAppProcessId = CUP.Id
					 where  CUC.ProcessId = @PROCESSID 
					 drop table #TEMP5
			 END
             IF UPPER(@MODULENAME) = 'USERINPUTFIELD'    
			   BEGIN	 
				SELECT * INTO #TEMP6 from openjson (@JSONDATA) WITH (
					Id Bigint '$.Id',
					UserAppProcessId Bigint '$.UserAppProcessId',
					CategoryId Bigint '$.CategoryId',
					InputField  nvarchar(500) '$.InputField',
					Description nvarchar(500)  '$.Description',
					ActionValue  nvarchar(500) '$.ActionValue',
					ProcessId int '$.ProcessId',
					ProductId int '$.ProductId',
					CreatedBy bigint '$.CreatedBy',
					CreatedOn datetime '$.CreatedOn',
					ModifiedBy bigint '$.ModifiedBy',
					ModifiedOn datetime'$.ModifiedOn',
					DeletedOn datetime '$.DeletedOn',
					DeletedBy Bigint '$.DeletedBy',
					LanguageJson nvarchar(4000) '$.LanguageJson');		
					SELECT ROW_NUMBER() OVER(ORDER BY CUI.Id  desc) as 'Sr No' ,CUI.ActionValue as 'Action Value',CUP.ProcessName as 'Process Name',
					CUC.Category as 'Category',InputField as 'Input Field',CUI.Description, 
					 um.[UserName] as 'Created By', dbo.[unfyd_fn_adm_getdatetime](CUI.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
					 um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](CUI.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On],				 
				     um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](CUI.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On],CUI.LanguageJson
					 from #TEMP6 CUI  With (NOLOCK)
					 LEFT OUTER JOIN UserMaster UM WITH (NOLOCK)ON CUI.CreatedBy = UM.Id
					 LEFT OUTER JOIN UserMaster UM1 WITH (NOLOCK) ON CUI.ModifiedBy = UM1.Id
				      LEFT OUTER JOIN UserMaster UM2  WITH (NOLOCK) ON CUI.DeletedBy = UM2.ID
					 LEFT OUTER JOIN unfyd_converse_ua_category CUC WITH (NOLOCK) ON CUI.CategoryId = CUC.Id
					 LEFT OUTER JOIN unfyd_converse_ua_process CUP WITH (NOLOCK)ON CUI.UserAppProcessId = CUP.Id
					 where CUI.ProcessId = @PROCESSID  
					 drop table #TEMP6
			 END

		IF UPPER(@MODULENAME) = 'PROMPTMANAGER'
			   BEGIN	
			  --Select @JSONDATA =  CONCAT('[',STRING_AGG(JSON_MODIFY(REPLACE(REPLACE(CONVERT(nvarchar(max),JsonData),'[',''),']',''),'$.ActionValue',''+ActionValue+''),','),']')
			  --from unfyd_mst_cia_audit WITH (NOLOCK)  where ModuleName = @MODULENAME   and SetID = @SETID 

			  --SELECT * INTO #PROMPTMANAGER from openjson (@JSONDATA) WITH (
					--Id Bigint '$.Id',
					--CIAService nvarchar(500) '$.CIAService',
					--Name  nvarchar(500) '$.Name',
					--Description nvarchar(500)  '$.Description',
					--ProcessId int '$.ProcessId',
					--ActionValue  nvarchar(500) '$.ActionValue',
					--ProductId int '$.ProductId',
					--CreatedBy bigint '$.CreatedBy',
					--CreatedOn datetime '$.CreatedOn',
					--ModifiedBy bigint '$.ModifiedBy',
					--ModifiedOn datetime'$.ModifiedOn',
					--DeletedOn datetime '$.DeletedOn',
					--DeletedBy Bigint '$.DeletedBy');		
					-- SELECT *, um.[UserName] as 'Created By',dbo.[unfyd_fn_adm_getdatetime](cp.CreatedOn,@PROCESSID,@DATEPRODUCTID) [Created On],
					-- um1.UserName as 'Modified By',dbo.[unfyd_fn_adm_getdatetime](cp.ModifiedOn,@PROCESSID,@DATEPRODUCTID) [Modified On],				 
				 --    um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](cp.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
					-- from #PROMPTMANAGER cp with(nolock)
					-- left join [UserMaster] um with(nolock) on um.[Id]=cp.CreatedBy                            
					-- left join [UserMaster] um1 with(nolock) on um1.[Id]=cp.ModifiedBy
				 --     LEFT OUTER JOIN UserMaster UM2 ON cp.DeletedBy = UM2.ID
					-- left join [ProcessMaster] pm with(nolock) on pm.ProcessId = cp.Processid  
					-- LEFT JOIN [ConverseConfigManager] ccm with(nolock) ON cp.CIAService = ccm.Name
					-- where  cp.ProcessId =@PROCESSID  
					-- order by cp.CreatedOn desc 
					-- drop table #PROMPTMANAGER
					print 'Prompt start'
					--SELECT @JSONDATA = CONCAT(
					--	'[',
					--	STRING_AGG(
					--		JSON_MODIFY(
					--			JSON_MODIFY(
					--				REPLACE(REPLACE(CONVERT(NVARCHAR(MAX), JsonData), '[', ''), ']', ''),
					--				'$.ActionValue',
					--				ISNULL(ActionValue, '')
					--			),
					--			'$.SubModuleName',
					--			ISNULL(SubModuleName, '')
					--		),
					--		','
					--	),
					--	']'
					--)
					--FROM unfyd_mst_cia_audit WITH (NOLOCK)
					--WHERE SetId = @SETID;

					--SELECT @JSONDATA AS PROPMTJSONDATA;


					SELECT JsonData, SubModulename, ActionValue FROM unfyd_mst_cia_audit WITH (NOLOCK) WHERE SetId = @SETID and SubModuleName = 'unfyd_converse_products';
			 END
			 IF UPPER(@MODULENAME) = 'DUMMYCRMDATA'  
			   BEGIN	 
				SELECT * INTO #TEMP8 from openjson (@JSONDATA) WITH (
					CUSTOMERID Bigint '$.CUSTOMERID',
					Name  nvarchar(500) '$.NAME',
					DOB datetime  '$.DOB',
					Address varchar(500)  '$.ADDRESS',
					Email varchar(500)  '$.EMAIL',
					Phone varchar(200) '$.PHONE',
					LOANACCOUNTNUMBER varchar(200) '$.LOANACCOUNTNUMBER',
					EMPLOYMENTSTATUS varchar(200) '$.EMPLOYMENTSTATUS',
					ANNUALINCOME bigint '$.ANNUALINCOME',
					CIBILSCORE int '$.CIBILSCORE',
					PRODUCT varchar(200) '$.PRODUCT',
					LOANSTATUS varchar(200) '$.LOANSTATUS',
					SANCTIONEDAMOUNT bigint '$.SANCTIONEDAMOUNT',
					RATEOFINTEREST bigint '$.RATEOFINTEREST',
					DISBURSEMENTDATE date '$.DISBURSEMENTDATE',
					TENURE varchar(200) '$.TENURE',
					EMIAMOUNT bigint '$.EMIAMOUNT',
					EMIDUEDATE date '$.EMIDUEDATE',
					BALANCEINSTALLMENTS int '$.BALANCEINSTALLMENTS',
					REGISTEREDBANK varchar(200) '$.REGISTEREDBANK',
					REGISTEREDBANKACCOUNTNUMBER varchar(200) '$.REGISTEREDBANKACCOUNTNUMBER',
					PRINCIPALOUTSTANDING bigint '$.PRINCIPALOUTSTANDING',
					OVERDUEINSTALLMENT int '$.OVERDUEINSTALLMENT',
					OVERDUEAMOUNT bigint '$.OVERDUEAMOUNT',
					SOA_File nvarchar(200) '$.SOA_File',
					RPS_File nvarchar(200) '$.RPS_File',
					PARTPAYMENT_RECEIVED varchar(200) '$.PARTPAYMENT_RECEIVED',
					PARTPAYMENT_AMOUNT varchar(200) '$.PARTPAYMENT_AMOUNT',
					IS_EXCESS_EMI varchar(200) '$.IS_EXCESS_EMI',
					EXCESS_EMI_AMOUNT varchar(200) '$.EXCESS_EMI_AMOUNT',
					IS_REFUND_ELIGIBLE varchar(200) '$.IS_REFUND_ELIGIBLE',
					PENAL_CHARGES varchar(200) '$.PENAL_CHARGES',
					Customer_Care_No varchar(200) '$.Customer_Care_No',
					Branch_Email nvarchar(200) '$.Branch_Email',
					Branch_Address varchar(200) '$.Branch_Address',
					ProcessId int '$.Processid',
					CreatedBy bigint '$.CreatedBy',
					CreatedOn datetime '$.CreatedOn',
					ModifiedBy bigint '$.ModifiedBy',
					ModifiedOn datetime'$.ModifiedOn',
					DeletedOn datetime '$.DeletedOn',
					ActionValue  nvarchar(500) '$.ActionValue',
					DeletedBy Bigint '$.DeletedBy');		
					SELECT ROW_NUMBER() OVER(ORDER BY dcd.CUSTOMERID  desc) as 'Sr No',dcd.ActionValue as 'Action Value',
					 [NAME] as 'Name', dbo.[unfyd_fn_adm_getdatetime](dcd.DOB, @PROCESSID, '') [DOB], dcd.Address,dcd.Email, dcd.Phone,
					 [EMPLOYMENTSTATUS] as 'Employment Status', [ANNUALINCOME] as 'Annual Income', [CIBILSCORE] as 'Cibil Score', [PRODUCT] as 'Product', 
					 [LOANACCOUNTNUMBER] as 'Loan Account Number', [LOANSTATUS] as 'Loan Status', [SANCTIONEDAMOUNT] as 'Sanctioned Amount', [RATEOFINTEREST] as 'Rate Of Interest', 
					 dbo.[unfyd_fn_adm_getdatetime](dcd.DISBURSEMENTDATE, @PROCESSID, '') as 'Disbursement Date', [TENURE] as 'Tenure', [EMIAMOUNT] as 'EMI Amount', 
					 dbo.[unfyd_fn_adm_getdatetime](dcd.EMIDUEDATE,@PROCESSID,'') as 'EMI Duedate', 
					 [BALANCEINSTALLMENTS] as 'Balance Installments', [REGISTEREDBANK] as 'Registered Bank', [REGISTEREDBANKACCOUNTNUMBER] as 'Registered Bank Account Number', 
					 [PRINCIPALOUTSTANDING] 'Pricipal Outstanding', [OVERDUEINSTALLMENT] as 'Overdue Installment', 
					 [OVERDUEAMOUNT] as 'Overdue Amount', [SOA_File], [RPS_File], [PARTPAYMENT_RECEIVED] as 'Part Payment Received', [PARTPAYMENT_AMOUNT] as 'Part Payment Amount', 
					 [IS_EXCESS_EMI] as 'Is Excess EMI', [EXCESS_EMI_AMOUNT] as 'Excess EMI Amount', [IS_REFUND_ELIGIBLE] as 'Is Refund Eligible', [PENAL_CHARGES] as 'Penal Charges', [Customer_Care_No] as 'Customer Care No', 
					 [Branch_Email] as 'Branch Email', [Branch_Address] as 'Branch Address', um.[UserName] as 'Created By',
					 dbo.[unfyd_fn_adm_getdatetime](dcd.CreatedOn,@PROCESSID,'') [Created On],
					 um1.UserName as 'Modified By', dbo.[unfyd_fn_adm_getdatetime](dcd.ModifiedOn,@PROCESSID,'') [Modified On],				 
				     um2.UserName as 'Deleted By', dbo.[unfyd_fn_adm_getdatetime](dcd.DeletedOn,@PROCESSID,@DATEPRODUCTID) [Deleted On]
					 from #TEMP8  dcd 	WITH (NOLOCK) 
					 left outer join UserMaster UM  WITH (NOLOCK) ON dcd.CreatedBy = UM.Id
					 left outer join UserMaster UM1  WITH (NOLOCK) ON dcd.ModifiedBy = UM1.Id					 
				      LEFT OUTER JOIN UserMaster UM2 ON dcd.DeletedBy = UM2.ID
					 where  dcd.ProcessId = @PROCESSID
					 drop table #TEMP8
			 END
			 IF UPPER(@MODULENAME) = 'CONVERSEADMINCONFIG'    
			   BEGIN	 
				SELECT * INTO #TEMP_CONFIG 
				FROM OPENJSON(@JSONDATA)
				WITH (
					Id INT '$.Id',
					ConfigName NVARCHAR(500) '$.ConfigName',
					ConfigValue NVARCHAR(MAX) '$.ConfigValue',
					ControlType NVARCHAR(200) '$.controltype',
					Category VARCHAR(200) '$.Category',
					Description NVARCHAR(4000) '$.Description',
					ProductId INT '$.ProductId',
					CreatedBy BIGINT '$.CreatedBy',
					CreatedOn DATETIME '$.CreatedOn',
					ModifiedBy BIGINT '$.ModifiedBy',
					ModifiedOn DATETIME '$.ModifiedOn',
					IsDeleted BIT '$.IsDeleted',
					DeletedBy BIGINT '$.DeletedBy',
					DeletedOn DATETIME '$.DeletedOn',
					ProcessId INT '$.Processid',
					PublicIP NVARCHAR(300) '$.PublicIP',
					PrivateIP NVARCHAR(300) '$.PrivateIP',
					BrowserName NVARCHAR(300) '$.BrowserName',
					BrowserVersion NVARCHAR(300) '$.BrowserVersion',
					Sequence INT '$.Sequence',
					Application NVARCHAR(400) '$.Application',
					ActionValue  nvarchar(500) '$.ActionValue'
				);

				SELECT 
					ROW_NUMBER() OVER(ORDER BY C.Id DESC) AS 'Sr No',
					C.ActionValue AS 'Action Value',
					C.ConfigName AS 'Config Name',
					C.ConfigValue AS 'Config Value',
					C.ControlType AS 'Control Type',
					C.Category,
					C.Description,
					UM.UserName AS 'Created By',
					dbo.unfyd_fn_adm_getdatetime(C.CreatedOn, @PROCESSID, @PRODUCTID) AS 'Created On',
					UM1.UserName AS 'Modified By',
					dbo.unfyd_fn_adm_getdatetime(C.ModifiedOn, @PROCESSID, @PRODUCTID) AS 'Modified On',
					UM2.UserName AS 'Deleted By',
					dbo.unfyd_fn_adm_getdatetime(C.DeletedOn, @PROCESSID, @PRODUCTID) AS 'Deleted On',
					C.PublicIP,
					C.PrivateIP,
					C.BrowserName,
					C.BrowserVersion,
					C.Sequence,
					C.Application
				FROM #TEMP_CONFIG C WITH (NOLOCK)
				LEFT JOIN UserMaster UM WITH (NOLOCK) ON C.CreatedBy = UM.Id
				LEFT JOIN UserMaster UM1 WITH (NOLOCK) ON C.ModifiedBy = UM1.Id
				LEFT JOIN UserMaster UM2 WITH (NOLOCK) ON C.DeletedBy = UM2.Id
				WHERE C.ProcessId = @PROCESSID

				DROP TABLE #TEMP_CONFIG;

			 END
			 IF UPPER(@MODULENAME) = 'CONDITIONALVALUE'    
			   BEGIN	 
				SELECT * INTO #TEMP_CONDITIONAL_CONFIG 
				FROM OPENJSON(@JSONDATA)
				WITH (
					Id INT '$.Id',
					ConditionalValue NVARCHAR(4000) '$.ConditionalValue',
					CreatedOn DATETIME '$.CreatedOn',
					CreatedBy BIGINT '$.CreatedBy',
					ModifiedOn DATETIME '$.ModifiedOn',
					ModifiedBy BIGINT '$.ModifiedBy',
					ProcessId INT '$.ProcessId',
					IsDeleted BIT '$.IsDeleted',
					DeletedBy BIGINT '$.DeletedBy',
					DeletedOn DATETIME '$.DeletedOn',
					PublicIP NVARCHAR(200) '$.PublicIP',
					PrivateIP NVARCHAR(200) '$.PrivateIP',
					BrowserName NVARCHAR(200) '$.BrowserName',
					BrowserVersion NVARCHAR(200) '$.BrowserVersion',
					ProductId BIGINT '$.ProductId',
					Application NVARCHAR(400) '$.Application',
					ActionValue  nvarchar(500) '$.ActionValue'
				);

				SELECT 
					ROW_NUMBER() OVER(ORDER BY C.Id DESC) AS 'Sr No',
					C.ActionValue AS 'Action Value',
					C.ConditionalValue AS 'Conditional Value',
					UM.UserName AS 'Created By',
					dbo.unfyd_fn_adm_getdatetime(C.CreatedOn, @PROCESSID, @PRODUCTID) AS 'Created On',
					UM1.UserName AS 'Modified By',
					dbo.unfyd_fn_adm_getdatetime(C.ModifiedOn, @PROCESSID, @PRODUCTID) AS 'Modified On',
					UM2.UserName AS 'Deleted By',
					dbo.unfyd_fn_adm_getdatetime(C.DeletedOn, @PROCESSID, @PRODUCTID) AS 'Deleted On',
					C.PublicIP,
					C.PrivateIP,
					C.BrowserName,
					C.BrowserVersion,
					C.Application
				FROM #TEMP_CONDITIONAL_CONFIG C WITH (NOLOCK)
				LEFT JOIN UserMaster UM WITH (NOLOCK) ON C.CreatedBy = UM.Id
				LEFT JOIN UserMaster UM1 WITH (NOLOCK) ON C.ModifiedBy = UM1.Id
				LEFT JOIN UserMaster UM2 WITH (NOLOCK) ON C.DeletedBy = UM2.Id
				WHERE C.ProcessId = @PROCESSID

				DROP TABLE #TEMP_CONDITIONAL_CONFIG
			 END
			 IF UPPER(@MODULENAME) = 'APILIST'    
			   BEGIN	 
				SELECT * INTO #TEMPPROMPTAPI FROM OPENJSON(@JSONDATA)
				WITH (
					Id BIGINT '$.Id',
					PromptID BIGINT '$.PromptID',
					ApiName NVARCHAR(400) '$.ApiName',
					Method NVARCHAR(400) '$.Method',
					RequestUrl NVARCHAR(1000) '$.RequestUrl',
					Header NVARCHAR(MAX) '$.Header',
					Body NVARCHAR(MAX) '$.Body',
					ResponseMapping NVARCHAR(MAX) '$.ResponseMapping',
					ProcessId INT '$.ProcessId',
					ProductId INT '$.ProductId',
					CreatedBy BIGINT '$.CreatedBy',
					CreatedOn DATETIME '$.CreatedOn',
					ModifiedBy BIGINT '$.ModifiedBy',
					ModifiedOn DATETIME '$.ModifiedOn',
					IsDeleted BIT '$.IsDeleted',
					DeletedBy BIGINT '$.DeletedBy',
					DeletedOn DATETIME '$.DeletedOn',
					PublicIP NVARCHAR(200) '$.PublicIP',
					PrivateIP NVARCHAR(200) '$.PrivateIP',
					BrowserName NVARCHAR(200) '$.BrowserName',
					BrowserVersion NVARCHAR(200) '$.BrowserVersion',
					Params NVARCHAR(MAX) '$.Params',
					Auth NVARCHAR(MAX) '$.Auth',
					RequestParam NVARCHAR(MAX) '$.RequestParam',
					TokenGeneration NVARCHAR(MAX) '$.TokenGeneration',
					Format NVARCHAR(MAX) '$.Format',
					Description NVARCHAR(1000) '$.Description',
					Application NVARCHAR(400) '$.Application',
					IsConfig BIT '$.IsConfig',
					ActionValue  nvarchar(500) '$.ActionValue'
				);

				SELECT 
					ROW_NUMBER() OVER (ORDER BY PAI.Id DESC) AS 'Sr No',
					PAI.ActionValue AS 'Action Value',
					PAI.ApiName AS 'API Name',
					PAI.Method AS 'Method',
					PAI.Header AS 'Header',
					PAI.Body AS 'Body',
					PAI.ResponseMapping AS 'ResponseMapping',
					PAI.RequestUrl AS 'Request URL',
					PAI.Description AS 'Description',
					UM.UserName AS 'Created By',
					dbo.unfyd_fn_adm_getdatetime(PAI.CreatedOn, @PROCESSID, @PRODUCTID) AS 'Created On',
					UM1.UserName AS 'Modified By',
					dbo.unfyd_fn_adm_getdatetime(PAI.ModifiedOn, @PROCESSID, @PRODUCTID) AS 'Modified On',
					UM2.UserName AS 'Deleted By',
					dbo.unfyd_fn_adm_getdatetime(PAI.DeletedOn, @PROCESSID, @PRODUCTID) AS 'Deleted On',
					PAI.Application AS 'Application',
					CASE WHEN PAI.IsConfig = 1 THEN 'Yes' ELSE 'No' END AS 'Is Config'
				FROM #TEMPPROMPTAPI PAI WITH (NOLOCK)
				LEFT JOIN UserMaster UM WITH (NOLOCK) ON PAI.CreatedBy = UM.Id
				LEFT JOIN UserMaster UM1 WITH (NOLOCK) ON PAI.ModifiedBy = UM1.Id
				LEFT JOIN UserMaster UM2 WITH (NOLOCK) ON PAI.DeletedBy = UM2.Id
				WHERE PAI.ProcessId = @PROCESSID;

				DROP TABLE #TEMPPROMPTAPI;
			 END
			 IF UPPER(@MODULENAME) = 'FREQUENTLYUSEDPROMPTS'    
			   BEGIN	 
				-- Step 1: Insert JSON into Temp Table
				SELECT * INTO #TempConverse FROM OPENJSON(@JSONDATA)
				WITH (
					Id BIGINT '$.Id',
					[Option] VARCHAR(100) '$.Option',
					Description NVARCHAR(MAX) '$.Description',
					IncludeList BIT '$.IncludeList',
					IsActive BIT '$.IsActive',
					ProductId INT '$.ProductId',
					ProcessId INT '$.ProcessId',
					CreatedBy BIGINT '$.CreatedBy',
					CreatedOn DATETIME '$.CreatedOn',
					ModifiedBy BIGINT '$.ModifiedBy',
					ModifiedOn DATETIME '$.ModifiedOn',
					Isdeleted BIT '$.Isdeleted',
					DeletedBy BIGINT '$.DeletedBy',
					PublicIP NVARCHAR(200) '$.PublicIP',
					PrivateIP NVARCHAR(200) '$.PrivateIP',
					BrowserName NVARCHAR(500) '$.BrowserName',
					BrowserVersion NVARCHAR(200) '$.BrowserVersion',
					ConverseId INT '$.ConverseId',
					DeletedOn DATETIME '$.DeletedOn',
					Sequence INT '$.Sequence',
					APIID NVARCHAR(200) '$.APIID',
					Placeholder NVARCHAR(200) '$.Placeholder',
					SystemType NVARCHAR(200) '$.SystemType',
					Application NVARCHAR(400) '$.Application',
					ActionValue  nvarchar(500) '$.ActionValue'

				);

				-- Step 2: Select from Temp Table
				SELECT 
					ROW_NUMBER() OVER (ORDER BY TC.Id DESC) AS 'Sr No',
					TC.[ActionValue] AS 'Action Value',
					TC.[Option] AS 'Option',
					TC.Description AS 'Description',
					CASE WHEN TC.IncludeList = 1 THEN 'Yes' ELSE 'No' END AS 'Include List',
					CASE WHEN TC.IsActive = 1 THEN 'Active' ELSE 'Inactive' END AS 'Is Active',
					TC.ProductId AS 'Product ID',
					TC.ProcessId AS 'Process ID',
					UM.UserName AS 'Created By',
					dbo.unfyd_fn_adm_getdatetime(TC.CreatedOn, @PROCESSID, @PRODUCTID) AS 'Created On',
					UM1.UserName AS 'Modified By',
					dbo.unfyd_fn_adm_getdatetime(TC.ModifiedOn, @PROCESSID, @PRODUCTID) AS 'Modified On',
					UM2.UserName AS 'Deleted By',
					dbo.unfyd_fn_adm_getdatetime(TC.DeletedOn, @PROCESSID, @PRODUCTID) AS 'Deleted On',
					TC.PublicIP AS 'Public IP',
					TC.PrivateIP AS 'Private IP',
					TC.BrowserName AS 'Browser Name',
					TC.BrowserVersion AS 'Browser Version',
					TC.ConverseId AS 'Converse ID',
					TC.Sequence AS 'Sequence',
					cop.ApiName AS 'API NAME',
					TC.Placeholder AS 'Placeholder',
					TC.SystemType AS 'System Type',
					TC.Application AS 'Application'
				FROM #TempConverse TC WITH (NOLOCK)
				LEFT JOIN UserMaster UM WITH (NOLOCK) ON TC.CreatedBy = UM.Id
				LEFT JOIN UserMaster UM1 WITH (NOLOCK) ON TC.ModifiedBy = UM1.Id
				LEFT JOIN UserMaster UM2 WITH (NOLOCK) ON TC.DeletedBy = UM2.Id
				LEFT JOIN unfyd_converse_options_api cop WITH (NOLOCK) ON TC.APIID = cop.Id
				WHERE TC.ProcessId = @PROCESSID;

				-- Step 3: Drop Temp Table
				DROP TABLE #TempConverse;
			 END
			 IF UPPER(@MODULENAME) = 'AISERVICE'    
			   BEGIN	 
				-- Step 1: Insert JSON into Temp Table
					SELECT * INTO #TempEndpoint FROM OPENJSON(@JSONDATA)
					WITH (
						Id BIGINT '$.Id',
						Name NVARCHAR(400) '$.Name',
						Region NVARCHAR(1000) '$.Region',
						EndPointKey NVARCHAR(1000) '$.EndPointKey',
						EndPointURL NVARCHAR(MAX) '$.EndPointURL',
						CreatedBy BIGINT '$.CreatedBy',
						CreatedOn DATETIME '$.CreatedOn',
						ModifiedBy BIGINT '$.ModifiedBy',
						ModifiedOn DATETIME '$.ModifiedOn',
						IsDeleted BIT '$.IsDeleted',
						DeletedBy BIGINT '$.DeletedBy',
						DeletedOn DATETIME '$.DeletedOn',
						--PublicIP NVARCHAR(400) '$.PublicIP',
						--PrivateIP NVARCHAR(400) '$.PrivateIP',
						--BrowserName NVARCHAR(400) '$.BrowserName',
						--BrowserVersion NVARCHAR(400) '$.BrowserVersion',
						--Sequence INT '$.Sequence',
						ProcessId BIGINT '$.ProcessId',
						IsActive BIT '$.IsActive',
						OEM NVARCHAR(400) '$.OEM',
						Country NVARCHAR(400) '$.Country',
						ServiceType NVARCHAR(400) '$.ServiceType',
						Application NVARCHAR(400) '$.Application',
						AzureSearchKey NVARCHAR(400) '$.AzureSearchKey',
						EndPointHeader NVARCHAR(400) '$.EndPointHeader',
						ActionValue  nvarchar(500) '$.ActionValue'
					);

					-- Step 2: Select from Temp Table
					SELECT 
						ROW_NUMBER() OVER (ORDER BY TE.Id DESC) AS 'Sr No',
						TE.ActionValue AS 'Action Value',
						TE.Name AS 'Name',
						TE.Region AS 'Region',
						TE.EndPointKey AS 'EndPoint Key',
						TE.EndPointURL AS 'EndPoint URL',
						UM.UserName AS 'Created By',
						dbo.unfyd_fn_adm_getdatetime(TE.CreatedOn, @PROCESSID, @PRODUCTID) AS 'Created On',
						UM1.UserName AS 'Modified By',
						dbo.unfyd_fn_adm_getdatetime(TE.ModifiedOn, @PROCESSID, @PRODUCTID) AS 'Modified On',
						UM2.UserName AS 'Deleted By',
						dbo.unfyd_fn_adm_getdatetime(TE.DeletedOn, @PROCESSID, @PRODUCTID) AS 'Deleted On',
						CASE WHEN TE.IsActive = 1 THEN 'Active' ELSE 'Inactive' END AS 'Is Active',
						TE.OEM AS 'OEM',
						TE.Country AS 'Country',
						TE.ServiceType AS 'Service Type',
						TE.Application AS 'Application',
						TE.AzureSearchKey AS 'Azure Search Key',
						TE.EndPointHeader AS 'EndPoint Header',
						--TE.Sequence AS 'Sequence',
						--TE.PublicIP AS 'Public IP',
						--TE.PrivateIP AS 'Private IP',
						--TE.BrowserName AS 'Browser Name',
						--TE.BrowserVersion AS 'Browser Version',
						TE.ProcessId AS 'Process ID'
					FROM #TempEndpoint TE WITH (NOLOCK)
					LEFT JOIN UserMaster UM WITH (NOLOCK) ON TE.CreatedBy = UM.Id
					LEFT JOIN UserMaster UM1 WITH (NOLOCK) ON TE.ModifiedBy = UM1.Id
					LEFT JOIN UserMaster UM2 WITH (NOLOCK) ON TE.DeletedBy = UM2.Id
					WHERE TE.ProcessId = @PROCESSID;

					-- Step 3: Drop Temp Table
					DROP TABLE #TempEndpoint;
			 END
			 IF UPPER(@MODULENAME) = 'SEEKPROCESS'    
			   BEGIN	 
				-- Step 1: Insert JSON into Temp Table
				SELECT * INTO #TempLobDepartment FROM OPENJSON(@JSONDATA)
				WITH (
					id BIGINT '$.id',
					lob BIGINT '$.lob',
					department NVARCHAR(200) '$.department',
					ProcessId INT '$.ProcessId',
					CreatedBy BIGINT '$.CreatedBy',
					CreatedOn DATETIME '$.CreatedOn',
					ModifiedBy BIGINT '$.ModifiedBy',
					ModifiedOn DATETIME '$.ModifiedOn',
					IsDeleted BIT '$.IsDeleted',
					DeletedBy BIGINT '$.DeletedBy',
					DeletedOn DATETIME '$.DeletedOn',
					PublicIP NVARCHAR(200) '$.PublicIP',
					BrowserVersion NVARCHAR(200) '$.BrowserVersion',
					BrowserName NVARCHAR(200) '$.BrowserName',
					PrivateIP NVARCHAR(200) '$.PrivateIP',
					ProductId INT '$.ProductId'
				);

				-- Step 2: Select from Temp Table
				SELECT 
					ROW_NUMBER() OVER (ORDER BY TLD.id DESC) AS 'Sr No',
					ul.lobname AS 'LOB',
					TLD.department AS 'Department',
					UM.UserName AS 'Created By',
					dbo.unfyd_fn_adm_getdatetime(TLD.CreatedOn, TLD.ProcessId, TLD.ProductId) AS 'Created On',
					UM1.UserName AS 'Modified By',
					dbo.unfyd_fn_adm_getdatetime(TLD.ModifiedOn, TLD.ProcessId, TLD.ProductId) AS 'Modified On',
					UM2.UserName AS 'Deleted By',
					dbo.unfyd_fn_adm_getdatetime(TLD.DeletedOn, TLD.ProcessId, TLD.ProductId) AS 'Deleted On',
					CASE WHEN TLD.IsDeleted = 0 THEN 'Active' ELSE 'Deleted' END AS 'Status',
					TLD.PublicIP AS 'Public IP',
					TLD.PrivateIP AS 'Private IP',
					TLD.BrowserName AS 'Browser Name',
					TLD.BrowserVersion AS 'Browser Version',
					TLD.ProcessId AS 'Process ID',
					TLD.ProductId AS 'Product ID'
				FROM #TempLobDepartment TLD WITH (NOLOCK)
				LEFT JOIN UserMaster UM WITH (NOLOCK) ON TLD.CreatedBy = UM.Id
				LEFT JOIN UserMaster UM1 WITH (NOLOCK) ON TLD.ModifiedBy = UM1.Id
				LEFT JOIN UserMaster UM2 WITH (NOLOCK) ON TLD.DeletedBy = UM2.Id
				LEFT JOIN unfyd_lob ul WITH (NOLOCK) ON TLD.lob = ul.Id
				WHERE TLD.ProcessId = @PROCESSID;

				-- Step 3: Drop Temp Table
				DROP TABLE #TempLobDepartment;

			 END
			  IF UPPER(@MODULENAME) = 'KEYWORDS'    
			   BEGIN	 
				-- Step 1: Insert JSON into Temp Table
			-- Step 1: Create Temporary Table from JSON Input
SELECT * INTO #TempKeywords FROM OPENJSON(@JSONDATA)
WITH (
	Id BIGINT '$.Id',
	Language VARCHAR(20) '$.Language',
	LanguageCode VARCHAR(5) '$.LanguageCode',
	PrimaryId BIGINT '$.PrimaryId',
	Criticality VARCHAR(20) '$.Criticality',
	Keywords NVARCHAR(200) '$.Keywords',
	KeywordsValue NVARCHAR(250) '$.KeywordsValue',
	Description NVARCHAR(MAX) '$.Description',
	CreatedBy BIGINT '$.CreatedBy',
	CreatedOn SMALLDATETIME '$.CreatedOn',
	ModifiedBy BIGINT '$.ModifiedBy',
	ModifiedOn SMALLDATETIME '$.ModifiedOn',
	Processid INT '$.Processid',
	IsDeleted BIT '$.IsDeleted',
	DeletedBy BIGINT '$.DeletedBy',
	DeletedOn DATETIME '$.DeletedOn',
	PublicIP NVARCHAR(100) '$.PublicIP',
	PrivateIP NVARCHAR(100) '$.PrivateIP',
	BrowserVersion NVARCHAR(100) '$.BrowserVersion',
	BrowserName NVARCHAR(250) '$.BrowserName',
	Sequence INT '$.Sequence',
	Value NVARCHAR(200) '$.Value'
);

-- Step 2: Select from Temp Table with Joins and Transformations
SELECT 
	ROW_NUMBER() OVER (ORDER BY TK.Id DESC) AS 'Sr No',
	TK.Language AS 'Language',
	TK.LanguageCode AS 'Language Code',
	TK.Keywords AS 'Keywords',
	TK.KeywordsValue AS 'Keywords Value',
	TK.Criticality AS 'Criticality',
	TK.Description AS 'Description',
	TK.Value AS 'Value',
	TK.Sequence AS 'Sequence',
	UM.UserName AS 'Created By',
	dbo.unfyd_fn_adm_getdatetime(TK.CreatedOn, TK.Processid, NULL) AS 'Created On',
	UM1.UserName AS 'Modified By',
	dbo.unfyd_fn_adm_getdatetime(TK.ModifiedOn, TK.Processid, NULL) AS 'Modified On',
	UM2.UserName AS 'Deleted By',
	dbo.unfyd_fn_adm_getdatetime(TK.DeletedOn, TK.Processid, NULL) AS 'Deleted On'
FROM #TempKeywords TK WITH (NOLOCK)
LEFT JOIN UserMaster UM WITH (NOLOCK) ON TK.CreatedBy = UM.Id
LEFT JOIN UserMaster UM1 WITH (NOLOCK) ON TK.ModifiedBy = UM1.Id
LEFT JOIN UserMaster UM2 WITH (NOLOCK) ON TK.DeletedBy = UM2.Id
WHERE TK.Processid = @PROCESSID;

				-- Step 3: Drop Temp Table
				DROP TABLE #TempKeywords;

			 END
		 END	

 IF (@FLAG='GET_PROMPT_MODULE_DATA')
 BEGIN 

IF @ACTION = 'INSERT'
BEGIN
DROP TABLE IF EXISTS #temp_jsondata_unfyd_converse_products_insert;
DROP TABLE IF EXISTS #temp_jsondata_unfyd_converse_config_insert;
DROP TABLE IF EXISTS #temp_jsondata_unfyd_converse_custom_options_insert;
DROP TABLE IF EXISTS #temp_jsondata_unfyd_converse_system_options_insert;
DROP TABLE IF EXISTS #temp_jsondata_unfyd_converse_prompt_option_map_insert;

DECLARE @INSERTJSON1 NVARCHAR(MAX) = (SELECT JSONDATA FROM unfyd_mst_cia_audit WHERE ActionValue = 'INSERT' AND SetID = @SETID AND SubModuleName = 'unfyd_converse_products');
SELECT Id, Name, CIAService, Description, ProductId, ProcessId, CreatedBy, CreatedOn, ModifiedBy, ModifiedOn, IsDeleted, DeletedBy, PublicIP, PrivateIP, BrowserName, BrowserVersion, DeletedOn, URL, AccessKey, MergerApplicable, TokenValue, SetID, ApplicationType, [Status]
INTO #temp_jsondata_unfyd_converse_products_insert
FROM OPENJSON(@INSERTJSON1)
WITH (
    Id bigint, 
    Name nvarchar(200), 
    CIAService nvarchar(200), 
    Description nvarchar(max), 
    ProductId int, 
    ProcessId int, 
    CreatedBy bigint, 
    CreatedOn datetime, 
    ModifiedBy bigint, 
    ModifiedOn datetime, 
    IsDeleted bit, 
    DeletedBy bigint, 
    PublicIP nvarchar(100), 
    PrivateIP nvarchar(100), 
    BrowserName nvarchar(250), 
    BrowserVersion nvarchar(100), 
    DeletedOn datetime, 
    URL nvarchar(500), 
    AccessKey nvarchar(500), 
    MergerApplicable bit, 
    TokenValue nvarchar(200), 
    SetID nvarchar(200), 
    ApplicationType nvarchar(200), 
    [Status] bit
);

DECLARE @INSERTJSON2 NVARCHAR(MAX) = (SELECT JSONDATA FROM unfyd_mst_cia_audit WHERE ActionValue = 'INSERT' AND SetID = @SETID AND SubModuleName = 'unfyd_converse_config');

SELECT Id, PromptName, PersonaIsActive, FinalPromptIsActive, DefaultPrompt, FinalPrompt, ProductId, ProcessId, CreatedBy, CreatedOn, ModifiedBy, ModifiedOn, IsDeleted, DeletedBy, PublicIP, PrivateIP, BrowserName, BrowserVersion, OptionVal, TypeConverse, ConverseId, Persona, UpdateID, PromptToggle, MergerToggle, DeletedOn, Sequence, ChoosePrompt, Input, SystemMessage, UserMessage, Temperature, Top_P, Translatetoggle, OldId
INTO #temp_jsondata_unfyd_converse_config_insert
FROM OPENJSON(@INSERTJSON2)
WITH (
    Id bigint, 
    PromptName nvarchar(200), 
    PersonaIsActive bit, 
    FinalPromptIsActive bit, 
    DefaultPrompt nvarchar, 
    FinalPrompt nvarchar(max), 
    ProductId int, 
    ProcessId int, 
    CreatedBy bigint, 
    CreatedOn datetime, 
    ModifiedBy bigint, 
    ModifiedOn datetime, 
    IsDeleted bit, 
    DeletedBy bigint, 
    PublicIP nvarchar(100), 
    PrivateIP nvarchar(100), 
    BrowserName nvarchar(250), 
    BrowserVersion nvarchar(100), 
    OptionVal nvarchar(max), 
    TypeConverse nvarchar(100), 
    ConverseId int, 
    Persona nvarchar(200), 
    UpdateID int, 
    PromptToggle bit, 
    MergerToggle bit, 
    DeletedOn datetime, 
    Sequence int, 
    ChoosePrompt nvarchar(200), 
    Input nvarchar(200), 
    SystemMessage nvarchar(max), 
    UserMessage nvarchar(max), 
    Temperature decimal(5), 
    Top_P decimal(5), 
    Translatetoggle bit, 
    OldId bigint
);

DECLARE @INSERTJSON3 NVARCHAR(MAX) = (SELECT JSONDATA FROM unfyd_mst_cia_audit WHERE ActionValue = 'INSERT' AND SetID = @SETID AND SubModuleName = 'unfyd_converse_custom_options');

SELECT Id, ConfigID, [Option], Description, IncludeList, IsActive, ProductId, ProcessId, CreatedBy, CreatedOn, ModifiedBy, ModifiedOn, IsDeleted, DeletedBy, PublicIP, PrivateIP, BrowserName, BrowserVersion, ConverseId, DeletedOn, Sequence, APIID, Placeholder, Application
INTO #temp_jsondata_unfyd_converse_custom_options_insert
FROM OPENJSON(@INSERTJSON3)
WITH (
    Id bigint, 
    ConfigID bigint, 
    [Option] nvarchar(200), 
    Description nvarchar(max), 
    IncludeList bit, 
    IsActive bit, 
    ProductId int, 
    ProcessId int, 
    CreatedBy bigint, 
    CreatedOn datetime, 
    ModifiedBy bigint, 
    ModifiedOn datetime, 
    IsDeleted bit, 
    DeletedBy bigint, 
    PublicIP nvarchar(100), 
    PrivateIP nvarchar(100), 
    BrowserName nvarchar(250), 
    BrowserVersion nvarchar(100), 
    ConverseId int, 
    DeletedOn datetime, 
    Sequence int, 
    APIID nvarchar(200), 
    Placeholder nvarchar(200), 
    Application nvarchar(200)
);

DECLARE @INSERTJSON4 NVARCHAR(MAX) = (SELECT JSONDATA FROM unfyd_mst_cia_audit WHERE ActionValue = 'INSERT' AND SetID = @SETID AND SubModuleName = 'unfyd_converse_system_options');

SELECT Id, [Option], Description, IncludeList, IsActive, ProductId, ProcessId, CreatedBy, CreatedOn, ModifiedBy, ModifiedOn, Isdeleted, DeletedBy, PublicIP, PrivateIP, BrowserName, BrowserVersion, ConverseId, DeletedOn, Sequence, APIID, Placeholder, SystemType, Application
INTO #temp_jsondata_unfyd_converse_system_options_insert
FROM OPENJSON(@INSERTJSON4)
WITH (
    Id bigint, 
    [Option] nvarchar(200), 
    Description nvarchar(max), 
    IncludeList bit, 
    IsActive bit, 
    ProductId int, 
    ProcessId int, 
    CreatedBy bigint, 
    CreatedOn datetime, 
    ModifiedBy bigint, 
    ModifiedOn datetime, 
    Isdeleted bit, 
    DeletedBy bigint, 
    PublicIP nvarchar(100), 
    PrivateIP nvarchar(100), 
    BrowserName nvarchar(250), 
    BrowserVersion nvarchar(100), 
    ConverseId int, 
    DeletedOn datetime, 
    Sequence int, 
    APIID nvarchar(200), 
    Placeholder nvarchar(200), 
    SystemType nvarchar(200), 
    Application nvarchar(200)
);

DECLARE @INSERTJSON5 NVARCHAR(MAX) = (SELECT JSONDATA FROM unfyd_mst_cia_audit WHERE ActionValue = 'Old Value' AND SetID = @SETID AND SubModuleName = 'unfyd_converse_prompt_option_map');

SELECT Id, ConverseId, PromptId, OptionId, Status, ProcessId, CreatedBy, ModifiedBy, IsDeleted, BrowserName, BrowserVersion, PublicIP, PrivateIP, Sequence
INTO #temp_jsondata_unfyd_converse_prompt_option_map_insert
FROM OPENJSON(@INSERTJSON5)
WITH (
    Id bigint, 
    ConverseId bigint, 
    PromptId bigint, 
    OptionId bigint, 
    Status bit, 
    ProcessId int, 
    CreatedBy bigint, 
    ModifiedBy bigint, 
    IsDeleted bit, 
    BrowserName nvarchar(250), 
    BrowserVersion nvarchar(100), 
    PublicIP nvarchar(100), 
    PrivateIP nvarchar(100), 
    Sequence int
);

Set @CONVERSEID = (Select Id from #temp_jsondata_unfyd_converse_products_insert)
Set @PROCESSID = (Select ProcessId from #temp_jsondata_unfyd_converse_products_insert)

SELECT (SELECT 
	
    ucp.*, 
    (
        SELECT 
            uc.*, 
            (
                SELECT * FROM
                (
                    SELECT uco.Id, uco.[Option], uco.[Sequence] 
                    FROM #temp_jsondata_unfyd_converse_custom_options_insert uco WITH (NOLOCK)
                    WHERE uc.Id = uco.ConfigID
 
                    UNION ALL
 
                    SELECT ucs.Id, ucs.[Option], pom.[Sequence] 
                    FROM #temp_jsondata_unfyd_converse_system_options_insert ucs WITH (NOLOCK)
                    INNER JOIN #temp_jsondata_unfyd_converse_prompt_option_map_insert pom WITH (NOLOCK)
                    ON ucs.Id = pom.OptionId AND uc.Id = pom.PromptId
                    WHERE ucs.IsDeleted = 0
                ) AS tab
                FOR JSON PATH
            ) AS matchingObjects 
        FROM #temp_jsondata_unfyd_converse_config_insert uc WITH (NOLOCK)
        WHERE uc.ConverseId = ucp.Id 
          AND uc.IsDeleted = 0 
          AND uc.ProcessId = @PROCESSID
        FOR JSON PATH
    ) AS ConfigPromptData 
FROM #temp_jsondata_unfyd_converse_products_insert ucp WITH (NOLOCK)
WHERE ucp.Id = @CONVERSEID
FOR JSON PATH) as 'INSERT';

END
IF @ACTION = 'Update'
BEGIN

-- Drop temporary tables if they exist
DROP TABLE IF EXISTS #temp_jsondata_unfyd_converse_products_old;
DROP TABLE IF EXISTS #temp_jsondata_unfyd_converse_products_new;
DROP TABLE IF EXISTS #temp_jsondata_unfyd_converse_config_old;
DROP TABLE IF EXISTS #temp_jsondata_unfyd_converse_config_new;
DROP TABLE IF EXISTS #temp_jsondata_unfyd_converse_custom_options_old;
DROP TABLE IF EXISTS #temp_jsondata_unfyd_converse_custom_options_new;
DROP TABLE IF EXISTS #temp_jsondata_unfyd_converse_system_options_old;
DROP TABLE IF EXISTS #temp_jsondata_unfyd_converse_system_options_new;
DROP TABLE IF EXISTS #temp_jsondata_unfyd_converse_prompt_option_map_old;
DROP TABLE IF EXISTS #temp_jsondata_unfyd_converse_prompt_option_map_new;

-- Old value for unfyd_converse_products
DECLARE @JSON1 NVARCHAR(MAX) = (SELECT JSONDATA FROM unfyd_mst_cia_audit WHERE ActionValue = 'Old Value' AND SetID = @SETID AND SubModuleName = 'unfyd_converse_products');

SELECT Id, Name, CIAService, Description, ProductId, ProcessId, CreatedBy, CreatedOn, ModifiedBy, ModifiedOn, IsDeleted, DeletedBy, PublicIP, PrivateIP, BrowserName, BrowserVersion, DeletedOn, URL, AccessKey, MergerApplicable, TokenValue, SetID, ApplicationType, [Status]
INTO #temp_jsondata_unfyd_converse_products_old
FROM OPENJSON(@JSON1)
WITH (
    Id bigint, 
    Name nvarchar(200), 
    CIAService nvarchar(200), 
    Description nvarchar(max), 
    ProductId int, 
    ProcessId int, 
    CreatedBy bigint, 
    CreatedOn datetime, 
    ModifiedBy bigint, 
    ModifiedOn datetime, 
    IsDeleted bit, 
    DeletedBy bigint, 
    PublicIP nvarchar(100), 
    PrivateIP nvarchar(100), 
    BrowserName nvarchar(250), 
    BrowserVersion nvarchar(100), 
    DeletedOn datetime, 
    URL nvarchar(500), 
    AccessKey nvarchar(500), 
    MergerApplicable bit, 
    TokenValue nvarchar(200), 
    SetID nvarchar(200), 
    ApplicationType nvarchar(200), 
    [Status] bit
);

-- New value for unfyd_converse_products
DECLARE @JSONNEW1 NVARCHAR(MAX) = (SELECT JSONDATA FROM unfyd_mst_cia_audit WHERE ActionValue = 'New Value' AND SetID = @SETID AND SubModuleName = 'unfyd_converse_products');

SELECT Id, Name, CIAService, Description, ProductId, ProcessId, CreatedBy, CreatedOn, ModifiedBy, ModifiedOn, IsDeleted, DeletedBy, PublicIP, PrivateIP, BrowserName, BrowserVersion, DeletedOn, URL, AccessKey, MergerApplicable, TokenValue, SetID, ApplicationType, [Status]
INTO #temp_jsondata_unfyd_converse_products_new
FROM OPENJSON(@JSONNEW1)
WITH (
    Id bigint, 
    Name nvarchar(200), 
    CIAService nvarchar(200), 
    Description nvarchar(max), 
    ProductId int, 
    ProcessId int, 
    CreatedBy bigint, 
    CreatedOn datetime, 
    ModifiedBy bigint, 
    ModifiedOn datetime, 
    IsDeleted bit, 
    DeletedBy bigint, 
    PublicIP nvarchar(100), 
    PrivateIP nvarchar(100), 
    BrowserName nvarchar(250), 
    BrowserVersion nvarchar(100), 
    DeletedOn datetime, 
    URL nvarchar(500), 
    AccessKey nvarchar(500), 
    MergerApplicable bit, 
    TokenValue nvarchar(200), 
    SetID nvarchar(200), 
    ApplicationType nvarchar(200), 
    [Status] bit
);

-- Old value for unfyd_converse_config
DECLARE @JSON2 NVARCHAR(MAX) = (SELECT JSONDATA FROM unfyd_mst_cia_audit WHERE ActionValue = 'Old Value' AND SetID = @SETID AND SubModuleName = 'unfyd_converse_config');

SELECT Id, PromptName, PersonaIsActive, FinalPromptIsActive, DefaultPrompt, FinalPrompt, ProductId, ProcessId, CreatedBy, CreatedOn, ModifiedBy, ModifiedOn, IsDeleted, DeletedBy, PublicIP, PrivateIP, BrowserName, BrowserVersion, OptionVal, TypeConverse, ConverseId, Persona, UpdateID, PromptToggle, MergerToggle, DeletedOn, Sequence, ChoosePrompt, Input, SystemMessage, UserMessage, Temperature, Top_P, Translatetoggle, OldId
INTO #temp_jsondata_unfyd_converse_config_old
FROM OPENJSON(@JSON2)
WITH (
    Id bigint, 
    PromptName nvarchar(200), 
    PersonaIsActive bit, 
    FinalPromptIsActive bit, 
    DefaultPrompt nvarchar, 
    FinalPrompt nvarchar(max), 
    ProductId int, 
    ProcessId int, 
    CreatedBy bigint, 
    CreatedOn datetime, 
    ModifiedBy bigint, 
    ModifiedOn datetime, 
    IsDeleted bit, 
    DeletedBy bigint, 
    PublicIP nvarchar(100), 
    PrivateIP nvarchar(100), 
    BrowserName nvarchar(250), 
    BrowserVersion nvarchar(100), 
    OptionVal nvarchar(max), 
    TypeConverse nvarchar(100), 
    ConverseId int, 
    Persona nvarchar(200), 
    UpdateID int, 
    PromptToggle bit, 
    MergerToggle bit, 
    DeletedOn datetime, 
    Sequence int, 
    ChoosePrompt nvarchar(200), 
    Input nvarchar(200), 
    SystemMessage nvarchar(max), 
    UserMessage nvarchar(max), 
    Temperature decimal(5), 
    Top_P decimal(5), 
    Translatetoggle bit, 
    OldId bigint
);

-- New value for unfyd_converse_config
DECLARE @JSONNEW2 NVARCHAR(MAX) = (SELECT JSONDATA FROM unfyd_mst_cia_audit WHERE ActionValue = 'New Value' AND SetID = @SETID AND SubModuleName = 'unfyd_converse_config');

SELECT Id, PromptName, PersonaIsActive, FinalPromptIsActive, DefaultPrompt, FinalPrompt, ProductId, ProcessId, CreatedBy, CreatedOn, ModifiedBy, ModifiedOn, IsDeleted, DeletedBy, PublicIP, PrivateIP, BrowserName, BrowserVersion, OptionVal, TypeConverse, ConverseId, Persona, UpdateID, PromptToggle, MergerToggle, DeletedOn, Sequence, ChoosePrompt, Input, SystemMessage, UserMessage, Temperature, Top_P, Translatetoggle, OldId
INTO #temp_jsondata_unfyd_converse_config_new
FROM OPENJSON(@JSONNEW2)
WITH (
    Id bigint, 
    PromptName nvarchar(200), 
    PersonaIsActive bit, 
    FinalPromptIsActive bit, 
    DefaultPrompt nvarchar, 
    FinalPrompt nvarchar(max), 
    ProductId int, 
    ProcessId int, 
    CreatedBy bigint, 
    CreatedOn datetime, 
    ModifiedBy bigint, 
    ModifiedOn datetime, 
    IsDeleted bit, 
    DeletedBy bigint, 
    PublicIP nvarchar(100), 
    PrivateIP nvarchar(100), 
    BrowserName nvarchar(250), 
    BrowserVersion nvarchar(100), 
    OptionVal nvarchar(max), 
    TypeConverse nvarchar(100), 
    ConverseId int, 
    Persona nvarchar(200), 
    UpdateID int, 
    PromptToggle bit, 
    MergerToggle bit, 
    DeletedOn datetime, 
    Sequence int, 
    ChoosePrompt nvarchar(200), 
    Input nvarchar(200), 
    SystemMessage nvarchar(max), 
    UserMessage nvarchar(max), 
    Temperature decimal(5), 
    Top_P decimal(5), 
    Translatetoggle bit, 
    OldId bigint
);

DECLARE @JSON3 NVARCHAR(MAX) = (SELECT JSONDATA FROM unfyd_mst_cia_audit WHERE ActionValue = 'Old Value' AND SetID = @SETID AND SubModuleName = 'unfyd_converse_custom_options');

SELECT Id, ConfigID, [Option], Description, IncludeList, IsActive, ProductId, ProcessId, CreatedBy, CreatedOn, ModifiedBy, ModifiedOn, IsDeleted, DeletedBy, PublicIP, PrivateIP, BrowserName, BrowserVersion, ConverseId, DeletedOn, Sequence, APIID, Placeholder, Application
INTO #temp_jsondata_unfyd_converse_custom_options_old
FROM OPENJSON(@JSON3)
WITH (
    Id bigint, 
    ConfigID bigint, 
    [Option] nvarchar(200), 
    Description nvarchar(max), 
    IncludeList bit, 
    IsActive bit, 
    ProductId int, 
    ProcessId int, 
    CreatedBy bigint, 
    CreatedOn datetime, 
    ModifiedBy bigint, 
    ModifiedOn datetime, 
    IsDeleted bit, 
    DeletedBy bigint, 
    PublicIP nvarchar(100), 
    PrivateIP nvarchar(100), 
    BrowserName nvarchar(250), 
    BrowserVersion nvarchar(100), 
    ConverseId int, 
    DeletedOn datetime, 
    Sequence int, 
    APIID nvarchar(200), 
    Placeholder nvarchar(200), 
    Application nvarchar(200)
);

-- New value for unfyd_converse_custom_options
DECLARE @JSONNEW3 NVARCHAR(MAX) = (SELECT JSONDATA FROM unfyd_mst_cia_audit WHERE ActionValue = 'New Value' AND SetID = @SETID AND SubModuleName = 'unfyd_converse_custom_options');

SELECT Id, ConfigID, [Option], Description, IncludeList, IsActive, ProductId, ProcessId, CreatedBy, CreatedOn, ModifiedBy, ModifiedOn, IsDeleted, DeletedBy, PublicIP, PrivateIP, BrowserName, BrowserVersion, ConverseId, DeletedOn, Sequence, APIID, Placeholder, Application
INTO #temp_jsondata_unfyd_converse_custom_options_new
FROM OPENJSON(@JSONNEW3)
WITH (
    Id bigint, 
    ConfigID bigint, 
    [Option] nvarchar(200), 
    Description nvarchar(max), 
    IncludeList bit, 
    IsActive bit, 
    ProductId int, 
    ProcessId int, 
    CreatedBy bigint, 
    CreatedOn datetime, 
    ModifiedBy bigint, 
    ModifiedOn datetime, 
    IsDeleted bit, 
    DeletedBy bigint, 
    PublicIP nvarchar(100), 
    PrivateIP nvarchar(100), 
    BrowserName nvarchar(250), 
    BrowserVersion nvarchar(100), 
    ConverseId int, 
    DeletedOn datetime, 
    Sequence int, 
    APIID nvarchar(200), 
    Placeholder nvarchar(200), 
    Application nvarchar(200)
);

DECLARE @JSON4 NVARCHAR(MAX) = (SELECT JSONDATA FROM unfyd_mst_cia_audit WHERE ActionValue = 'Old Value' AND SetID = @SETID AND SubModuleName = 'unfyd_converse_system_options');

SELECT Id, [Option], Description, IncludeList, IsActive, ProductId, ProcessId, CreatedBy, CreatedOn, ModifiedBy, ModifiedOn, Isdeleted, DeletedBy, PublicIP, PrivateIP, BrowserName, BrowserVersion, ConverseId, DeletedOn, Sequence, APIID, Placeholder, SystemType, Application
INTO #temp_jsondata_unfyd_converse_system_options_old
FROM OPENJSON(@JSON4)
WITH (
    Id bigint, 
    [Option] nvarchar(200), 
    Description nvarchar(max), 
    IncludeList bit, 
    IsActive bit, 
    ProductId int, 
    ProcessId int, 
    CreatedBy bigint, 
    CreatedOn datetime, 
    ModifiedBy bigint, 
    ModifiedOn datetime, 
    Isdeleted bit, 
    DeletedBy bigint, 
    PublicIP nvarchar(100), 
    PrivateIP nvarchar(100), 
    BrowserName nvarchar(250), 
    BrowserVersion nvarchar(100), 
    ConverseId int, 
    DeletedOn datetime, 
    Sequence int, 
    APIID nvarchar(200), 
    Placeholder nvarchar(200), 
    SystemType nvarchar(200), 
    Application nvarchar(200)
);

-- New value for unfyd_converse_system_options
DECLARE @JSONNEW4 NVARCHAR(MAX) = (SELECT JSONDATA FROM unfyd_mst_cia_audit WHERE ActionValue = 'New Value' AND SetID = @SETID AND SubModuleName = 'unfyd_converse_system_options');

SELECT Id, [Option], Description, IncludeList, IsActive, ProductId, ProcessId, CreatedBy, CreatedOn, ModifiedBy, ModifiedOn, Isdeleted, DeletedBy, PublicIP, PrivateIP, BrowserName, BrowserVersion, ConverseId, DeletedOn, Sequence, APIID, Placeholder, SystemType, Application
INTO #temp_jsondata_unfyd_converse_system_options_new
FROM OPENJSON(@JSONNEW4)
WITH (
    Id bigint, 
    [Option] nvarchar(200), 
    Description nvarchar(max), 
    IncludeList bit, 
    IsActive bit, 
    ProductId int, 
    ProcessId int, 
    CreatedBy bigint, 
    CreatedOn datetime, 
    ModifiedBy bigint, 
    ModifiedOn datetime, 
    Isdeleted bit, 
    DeletedBy bigint, 
    PublicIP nvarchar(100), 
    PrivateIP nvarchar(100), 
    BrowserName nvarchar(250), 
    BrowserVersion nvarchar(100), 
    ConverseId int, 
    DeletedOn datetime, 
    Sequence int, 
    APIID nvarchar(200), 
    Placeholder nvarchar(200), 
    SystemType nvarchar(200), 
    Application nvarchar(200)
);

DECLARE @JSON5 NVARCHAR(MAX) = (SELECT JSONDATA FROM unfyd_mst_cia_audit WHERE ActionValue = 'Old Value' AND SetID = @SETID AND SubModuleName = 'unfyd_converse_prompt_option_map');

SELECT Id, ConverseId, PromptId, OptionId, Status, ProcessId, CreatedBy, ModifiedBy, IsDeleted, BrowserName, BrowserVersion, PublicIP, PrivateIP, Sequence
INTO #temp_jsondata_unfyd_converse_prompt_option_map_old
FROM OPENJSON(@JSON5)
WITH (
    Id bigint, 
    ConverseId bigint, 
    PromptId bigint, 
    OptionId bigint, 
    Status bit, 
    ProcessId int, 
    CreatedBy bigint, 
    ModifiedBy bigint, 
    IsDeleted bit, 
    BrowserName nvarchar(250), 
    BrowserVersion nvarchar(100), 
    PublicIP nvarchar(100), 
    PrivateIP nvarchar(100), 
    Sequence int
);

-- New value for unfyd_converse_prompt_option_map
DECLARE @JSONNEW5 NVARCHAR(MAX) = (SELECT JSONDATA FROM unfyd_mst_cia_audit WHERE ActionValue = 'New Value' AND SetID = @SETID AND SubModuleName = 'unfyd_converse_prompt_option_map');

SELECT Id, ConverseId, PromptId, OptionId, Status, ProcessId, CreatedBy, ModifiedBy, IsDeleted, BrowserName, BrowserVersion, PublicIP, PrivateIP, Sequence
INTO #temp_jsondata_unfyd_converse_prompt_option_map_new
FROM OPENJSON(@JSONNEW5)
WITH (
    Id bigint, 
    ConverseId bigint, 
    PromptId bigint, 
    OptionId bigint, 
    Status bit, 
    ProcessId int, 
    CreatedBy bigint, 
    ModifiedBy bigint, 
    IsDeleted bit, 
    BrowserName nvarchar(250), 
    BrowserVersion nvarchar(100), 
    PublicIP nvarchar(100), 
    PrivateIP nvarchar(100), 
    Sequence int
);

Set @CONVERSEID  = (Select Id from #temp_jsondata_unfyd_converse_products_old)
Set @PROCESSID = (Select ProcessId from #temp_jsondata_unfyd_converse_products_old)

SELECT (SELECT 
	
    ucp.*, 
    (
        SELECT 
            uc.*, 
            (
                SELECT * FROM
                (
                    SELECT uco.Id, uco.[Option], uco.[Sequence] 
                    FROM #temp_jsondata_unfyd_converse_custom_options_old uco WITH (NOLOCK)
                    WHERE uc.Id = uco.ConfigID
 
                    UNION ALL
 
                    SELECT ucs.Id, ucs.[Option], pom.[Sequence] 
                    FROM #temp_jsondata_unfyd_converse_system_options_old ucs WITH (NOLOCK)
                    INNER JOIN #temp_jsondata_unfyd_converse_prompt_option_map_old pom WITH (NOLOCK)
                    ON ucs.Id = pom.OptionId AND uc.Id = pom.PromptId
                    WHERE ucs.IsDeleted = 0
                ) AS tab
                FOR JSON PATH
            ) AS matchingObjects 
        FROM #temp_jsondata_unfyd_converse_config_old uc WITH (NOLOCK)
        WHERE uc.ConverseId = ucp.Id 
          AND uc.IsDeleted = 0 
          AND uc.ProcessId = @PROCESSID
        FOR JSON PATH
    ) AS ConfigPromptData 
FROM #temp_jsondata_unfyd_converse_products_old ucp WITH (NOLOCK)
WHERE ucp.Id = @CONVERSEID
FOR JSON PATH) as 'Old Value';


SELECT (SELECT 
    new_ucp.*,  -- Alias for unfyd_converse_products_new
    (
        SELECT 
            new_uc.*,  -- Alias for unfyd_converse_config_new
            (
                SELECT * FROM
                (
                    SELECT new_uco.Id, new_uco.[Option], new_uco.[Sequence] 
                    FROM #temp_jsondata_unfyd_converse_custom_options_new new_uco WITH (NOLOCK)
                    WHERE new_uc.Id = new_uco.ConfigID
 
                    UNION ALL
 
                    SELECT new_ucs.Id, new_ucs.[Option], new_pom.[Sequence] 
                    FROM #temp_jsondata_unfyd_converse_system_options_new new_ucs WITH (NOLOCK)
                    INNER JOIN #temp_jsondata_unfyd_converse_prompt_option_map_new new_pom WITH (NOLOCK)
                    ON new_ucs.Id = new_pom.OptionId AND new_uc.Id = new_pom.PromptId
                    WHERE new_ucs.IsDeleted = 0
                ) AS tab
                FOR JSON PATH
            ) AS matchingObjects 
        FROM #temp_jsondata_unfyd_converse_config_new new_uc WITH (NOLOCK)
        WHERE new_uc.ConverseId = new_ucp.Id 
          AND new_uc.IsDeleted = 0 
          AND new_uc.ProcessId = @PROCESSID
        FOR JSON PATH
    ) AS ConfigPromptData 
FROM #temp_jsondata_unfyd_converse_products_new new_ucp WITH (NOLOCK)
WHERE new_ucp.Id = @CONVERSEID
FOR JSON PATH) AS 'New Value';

 END
 END
END   
GO


