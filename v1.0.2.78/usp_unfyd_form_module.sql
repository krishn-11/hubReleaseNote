

CREATE OR ALTER PROC [dbo].[usp_unfyd_form_module]
@ID BIGINT = NULL,
@PROCESSID INT = NULL,
@PRODUCTID INT = NULL,
@MODULE NVARCHAR(100) = '',
@DISPLAYNAME NVARCHAR(100) = '',
@MODULEURL NVARCHAR(250) = '',
@MODULEGROUPPING NVARCHAR(100) = '',
@CREATEDBY	NVARCHAR(100) = '',
@MODIFIEDBY	NVARCHAR(100) = '',
@ISDELETED	BIT = NULL,
@DELETEDBY	NVARCHAR(100) = '',
@PUBLICIP	NVARCHAR(100) = '',
@PRIVATEIP	NVARCHAR(100)= '',
@BROWSERNAME	NVARCHAR(200)= '',
@BROWSERVERSION	NVARCHAR(100) = '',
@FLAG NVARCHAR(100) = '',
@ICON NVARCHAR(250) = null,
@DESCRIPTION NVARCHAR(max) = null,
@SUBMODULEGROUPPING NVARCHAR(100) = '',
@PRODUCTNAME VARCHAR(100) = '',
@MULTIID NVARCHAR(MAX) = '',
@REPORTBUILDERID BIGINT = NULL,
@Sequence	BIT = NULL,
@ENABLEAPPROVAL	BIT = NULL,
@APPROVALPROCESSID	INT = NULL
AS
BEGIN

Declare @AuditRefId nvarchar(200)    

BEGIN TRANSACTION;
SAVE TRANSACTION unfyd_form_module;      
BEGIN TRY



SELECT @PRODUCTID = Id FROM UNFYD_PRODUCTS WITH (NOLOCK) where ProductName = @PRODUCTNAME;
IF @FLAG = 'GET'
BEGIN

--select @PRODUCTID = Id from UNFYD_PRODUCTS where ProductName = 'HUB ADMIN'


	SELECT ROW_NUMBER() OVER(ORDER BY UFM.Id  desc) as 'Sr No',UFM.Id Actionable,Module,DisplayName [Display Name],ModuleURL [Module URL],Icon [Icon],[Description],Sequence,
	ModuleGroupping [Category],UM.UserName [Created By],	
	--dbo.fngetdateTimeformat(UFM.CreatedOn) [Created On]
	--CONVERT(nvarchar(20),UFM.CreatedOn,113) [Created On],
	dbo.[unfyd_fn_adm_getdatetime](UFM.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],

	UM1.UserName [Modified By],	
	--dbo.fngetdateTimeformat(UFM.ModifiedOn) [Modified On]
	--CONVERT(nvarchar(20),UFM.ModifiedOn,113) [Modified On]
	dbo.[unfyd_fn_adm_getdatetime](UFM.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On]

	FROM [unfyd_form_module] UFM WITH (NOLOCK)
	LEFT OUTER JOIN UserMaster UM  WITH (NOLOCK) ON UFM.CreatedBy = UM.Id
	LEFT OUTER JOIN UserMaster UM1  WITH (NOLOCK) ON UFM.ModifiedBy = UM1.Id
	WHERE UFM.ProcessId = @PROCESSID 
	--AND UFM.ProductId = @PRODUCTID
	and UFM.IsDeleted = 0 and  ISNULL(UFM.ModuleGroupping,'') != ''
END

IF @FLAG = 'INSERT'
BEGIN
	IF NOT EXISTS (SELECT 1 FROM [unfyd_form_module] WITH (NOLOCK) WHERE Module = @MODULE AND ProcessId = @PROCESSID AND ProductId = @PRODUCTID AND ModuleGroupping = @MODULEGROUPPING)
	BEGIN
		INSERT INTO [unfyd_form_module](ProcessId,ProductId,Module,DisplayName,ModuleURL,ModuleGroupping,CreatedBy,CreatedOn,IsDeleted,
		PublicIP,PrivateIP,BrowserName,BrowserVersion,Icon,[Description],SubModuleGroupping,Sequence,ReportBuilderId)
		VALUES(@PROCESSID,@PRODUCTID,@MODULE,@DISPLAYNAME,@MODULEURL,@MODULEGROUPPING,@CREATEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,
		@BROWSERNAME,@BROWSERVERSION,@ICON,@DESCRIPTION,@SUBMODULEGROUPPING,@Sequence,@REPORTBUILDERID)
		
		SET @ID = SCOPE_IDENTITY();
							
			----------AUDIT-----------
			SET @AUDITREFID = NEWID();
			IF ISNULL(@Id,'') != ''
			BEGIN
					insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
					values('HubModules','INSERT','New Value',Cast((SELECT * FROM [unfyd_form_module] WITH (NOLOCK) WHERE ID = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@CREATEDBY,GETDATE(),@PUBLICIP,
					@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
			END 
			----------AUDIT-----------

		SELECT 'Data added successfully' as result,@ID AS ID,IsDeleted as 'Status'  from [unfyd_form_module] WITH (NOLOCK) where Module = @MODULE AND ProcessId = @PROCESSID AND ProductId = @PRODUCTID
	END
	ELSE
	BEGIN
		SELECT 'Data already exists' as result,IsDeleted as 'Status'  from [unfyd_form_module] WITH (NOLOCK) where Module = @MODULE AND ProcessId = @PROCESSID AND ProductId = @PRODUCTID
	END
END


IF @FLAG = 'EDIT'
BEGIN
	--SELECT UFM.Id,UFM.ProcessId,UFM.ProductId,UFM.Module,UFM.DisplayName,UFM.ModuleURL,UFM.ModuleGroupping,UFM.Icon,UFm.ReportBuilderId,UFM.EnableApproval,UFM.ApprovalProcessId,
	--UFM.Description,UFM.Sequence,UFM.SubModuleGroupping, STRING_AGG(UMAL.ActionList,',') as [ActionList] FROM [unfyd_form_module] UFM WITH (NOLOCK) 
	--LEFT OUTER JOIN unfyd_module_action_list UMAL  WITH (NOLOCK) ON UFM.Id = UMAL.ModuleId
	--WHERE UFM.Id = @ID group by  UFM.Id,UFM.ProcessId,UFm.ReportBuilderId,UFM.ProductId,UFM.Module,UFM.DisplayName,UFM.ModuleURL,UFM.ModuleGroupping,UFM.Icon,
	--UFM.Description,UFM.Sequence,UFM.SubModuleGroupping

	SELECT UFM.Id, UFM.ProcessId, UFM.ProductId, UFM.Module, UFM.DisplayName, UFM.ModuleURL, UFM.ModuleGroupping, UFM.Icon
	, UFm.ReportBuilderId, UFM.Description, UFM.Sequence, UFM.SubModuleGroupping, 
	STRING_AGG(UMAL.ActionList, ',') AS [ActionList] FROM [unfyd_form_module] UFM WITH (NOLOCK) LEFT OUTER JOIN unfyd_module_action_list UMAL 
	WITH (NOLOCK) ON UFM.Id = UMAL.ModuleId WHERE UFM.Id = @ID GROUP BY UFM.Id, UFM.ProcessId, UFM.ProductId, UFM.Module, 
	UFM.DisplayName, UFM.ModuleURL, UFM.ModuleGroupping, UFM.Icon, UFm.ReportBuilderId,UFM.Description, UFM.Sequence, UFM.SubModuleGroupping;

END

IF @FLAG = 'UPDATE'
BEGIN
	IF EXISTS (SELECT 1 FROM [unfyd_form_module] WITH (NOLOCK) WHERE Id = @ID)
	BEGIN

		SET @AUDITREFID = NEWID();

				----------AUDIT-----------
				IF ISNULL(@ID,'') != ''
				BEGIN
					insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
					values('HubModules','UPDATE','Old Value',Cast((SELECT * FROM [unfyd_form_module]  WITH (NOLOCK) WHERE Id = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
					@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
				END 
				----------AUDIT-----------

		UPDATE [unfyd_form_module] SET DisplayName = @DISPLAYNAME,ModuleURL = @MODULEURL,ModuleGroupping = @MODULEGROUPPING,ReportBuilderId = @ReportBuilderId,
		Icon = @ICON, [Description] = @DESCRIPTION,ModifiedBy = @MODIFIEDBY,MODIFIEDON = GETDATE(),Sequence = case when @MODULEURL = 'masters/accesscontrol' then NULL else @Sequence end,ProductId = @PRODUCTID,
		SubModuleGroupping = @SUBMODULEGROUPPING WHERE Id = @ID


				----------AUDIT-----------
				IF ISNULL(@Id,'') != ''
				BEGIN
					insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
					values('HubModules','UPDATE','New Value',Cast((SELECT * FROM [unfyd_form_module] WITH (NOLOCK) WHERE Id = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
					@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
				END 
				----------AUDIT-----------

		SELECT 'Data updated successfully' as result,@ID as ID ;
	END
END

IF @FLAG = 'DELETE'
BEGIN
	UPDATE [unfyd_form_module] SET IsDeleted = 1,DeletedBy = @DELETEDBY, DeletedOn = GETDATE()
	WHERE Id = @ID

			
		 	----------AUDIT-----------
			SET @AUDITREFID = NEWID();
			IF ISNULL(@ID,'') != ''
			BEGIN
				insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
				values('HubModules','DELETE','Soft Delete',Cast((SELECT * FROM [unfyd_form_module] WITH (NOLOCK) WHERE Id = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
				@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)				
			END 
			--------------------------

	SELECT 'Data deleted successfully' as result;
END

IF @FLAG = 'GET_MODULE_CATEGORY'
BEGIN
 	SELECT  distinct ModuleGroupping FROM unfyd_form_module WITH (NOLOCK) WHERE ProcessId = 1 
	--AND ProductId = 11
	and IsDeleted = 0 and ModuleGroupping <> 'NULL' and ModuleGroupping <> 'Master' and ModuleGroupping <> ''

END

IF @FLAG = 'GET_SUB_MODULE_CATEGORY'
BEGIN
	SELECT distinct SubModuleGroupping FROM unfyd_form_module  WITH (NOLOCK) WHERE ProcessId = @PROCESSID
	--AND ProductId = @PRODUCTID
	and IsDeleted = 0 and ModuleGroupping = @MODULEGROUPPING and ISNULL(SubModuleGroupping,'') != ''
END

IF @FLAG = 'GET_MODULE_LIST'
BEGIN
	SELECT Id,Module,DisplayName FROM unfyd_form_module WITH (NOLOCK) WHERE ProcessId = @PROCESSID
	--AND ProductId = @PRODUCTID
	and IsDeleted = 0 AND ModuleGroupping = @MODULEGROUPPING
	--AND ISNULL(SubModuleGroupping,'') = @SUBMODULEGROUPPING
END

IF @FLAG = 'GET_MODULE_LIST_TEST'
BEGIN
	SELECT Id,Module,DisplayName FROM unfyd_form_module WITH (NOLOCK) WHERE ProcessId = @PROCESSID
	--AND ProductId = @PRODUCTID
	and IsDeleted = 0 AND ModuleGroupping = @MODULEGROUPPING and Sequence = 1
	--AND ISNULL(SubModuleGroupping,'') = @SUBMODULEGROUPPING
END

IF @FLAG = 'BULK_DELETE'
BEGIN
	UPDATE [unfyd_form_module] SET IsDeleted = 1,DeletedBy = @DELETEDBY, DeletedOn = GETDATE()
	WHERE Id IN (SELECT DATA FROM dbo.FN_SPLIT(@MULTIID,','))


		SET @Id = SCOPE_IDENTITY();

			--------AUDIT-----------
			SET @AUDITREFID = NEWID();
			IF ISNULL(@MULTIID,'') != ''
			BEGIN
				insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
				values('HubModules','DELETE','Soft Delete',Cast((SELECT * FROM [unfyd_form_module] WITH (NOLOCK) WHERE Id in (SELECT DATA FROM dbo.FN_SPLIT(@MULTIID,',')) FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
				@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)		
			END 
			------------------------

	SELECT 'Data deleted successfully' as result;
END


 IF(@FLAG='ACTIVATE')
BEGIN
	IF EXISTS (SELECT 1 FROM unfyd_form_module WITH (NOLOCK) WHERE Module = @MODULE and Processid = @PROCESSID and ProductId = @PRODUCTID AND IsDeleted = 1) 
	BEGIN
	update unfyd_form_module set  IsDeleted = 0, 
		PublicIP=@PUBLICIP,PrivateIP = @PRIVATEIP,BrowserName=@BROWSERNAME,BrowserVersion=@BROWSERVERSION,
		DeletedBy=cast(@DELETEDBY as int), DeletedOn=getdate()
		where Module = @MODULE and Processid = @PROCESSID and ProductId = @PRODUCTID

					----------AUDIT-----------
					select @Id = Id from unfyd_form_module  WITH (NOLOCK)  where Module = @MODULE and Processid = @PROCESSID  and ProductId = @PRODUCTID
					SET @AUDITREFID = NEWID();
					IF ISNULL(@ID,'') != ''
					BEGIN
						insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
						values('HubModules','ACTIVATE','Old Value',Cast((SELECT * FROM unfyd_form_module WITH (NOLOCK) WHERE ID = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
						@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
					END 
					----------AUDIT-----------

		Select 'Hub Module ' +@MODULE+' enabled successfully' as 'result'
	END
	ELSE
	BEGIN
		Select 'Hub Module '+@MODULE+' already enabled' as 'result'
	END
END

IF @FLAG = 'EXPORT_SAMPLE_DATA'
BEGIN
	SELECT 1 [SrNo],'hubmodule' [Module],'hub modules' [DisplayName] ,'Process can be defined along with the frequency of archival basis the Business Contract'[Description],
	'Master Data Management'[ModuleGroupping],'masters/hubmodule'[ModuleURL],11[ProductId]
END

IF @FLAG ='GETHUBMODULES'
BEGIN
	WITH ApprovalCheck AS (
    SELECT 
        UAUS.ApprovalId,
        MAX(CASE WHEN UAUS.Status = 'Pending' THEN 1 ELSE 0 END) AS HasPending
    FROM unfyd_approvals_user_status UAUS
    GROUP BY UAUS.ApprovalId
),
FilteredApprovers AS (
    SELECT 
        UG.Id AS Actionable,
        UG.Module AS Module,
        UG.Description AS [Description],
        'Pending' AS [Approval Status], 
        UM.UserName AS 'Created By',
        dbo.[unfyd_fn_adm_getdatetime](UG.CreatedOn, @PROCESSID, @PRODUCTID) AS [Created On],
        UM1.UserName AS 'Modified By',
        dbo.[unfyd_fn_adm_getdatetime](UG.ModifiedOn, @PROCESSID, @PRODUCTID) AS [Modified On],
        1 AS TablePriority,  -- Sorting ke liye (final result me nahi dikhayenge)
        UG.Id AS SortingID
    FROM unfyd_hubmodules_mst_approver UG WITH (NOLOCK)
    LEFT JOIN UserMaster UM ON UG.CreatedBy = UM.Id
    LEFT JOIN UserMaster UM1 ON UG.ModifiedBy = UM1.Id
    LEFT JOIN ApprovalCheck AC ON UG.ApprovalId = AC.ApprovalId
    WHERE UG.IsDeleted = 0 
      AND UG.Processid = @PROCESSID
      AND (AC.ApprovalId IS NULL OR AC.HasPending = 1) -- Only select if at least one pending
      AND UG.OldId IS NULL
)

SELECT 
    ROW_NUMBER() OVER(ORDER BY TablePriority ASC, SortingID DESC) AS 'Sr No', 
    Actionable,
    [Module],
    [Description],
    [Approval Status],
    [Created By],
    [Created On],
    [Modified By],
    [Modified On]
FROM (
    -- Filtered Approver Data (Comes First)
    SELECT 
        Actionable,
        [Module],
        [Description],
        [Approval Status],
        [Created By],
        [Created On],
        [Modified By],
        [Modified On],
        1 AS TablePriority,
        Actionable AS SortingID
    FROM FilteredApprovers

    UNION ALL

    -- Group_Master Table Data
    SELECT 
        GM.Id AS Actionable,
        GM.module AS [Group Name],
        GM.Description AS [Group Description],
        GM.ApprovalStatus AS [Approval Status],
        UM.UserName AS 'Created By',
        dbo.[unfyd_fn_adm_getdatetime](GM.CreatedOn, @PROCESSID, @PRODUCTID) AS [Created On],
        UM1.UserName AS 'Modified By',
        dbo.[unfyd_fn_adm_getdatetime](GM.ModifiedOn, @PROCESSID, @PRODUCTID) AS [Modified On],
        2 AS TablePriority,
        GM.Id AS SortingID
    FROM unfyd_form_module GM WITH (NOLOCK)
    LEFT JOIN UserMaster UM ON GM.CreatedBy = UM.Id
    LEFT JOIN UserMaster UM1 ON GM.ModifiedBy = UM1.Id
    WHERE GM.IsDeleted = 0 AND GM.ProcessId = @PROCESSID   
) FM
ORDER BY TablePriority ASC, SortingID DESC;

END





COMMIT TRANSACTION
END TRY
BEGIN CATCH
	PRINT ('Inside Catch');
	PRINT (ERROR_MESSAGE());

	IF @@TRANCOUNT > 0
	BEGIN
		ROLLBACK TRANSACTION unfyd_form_module;                    
	END

	COMMIT TRANSACTION
END CATCH


END
GO


