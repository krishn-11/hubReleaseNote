

CREATE OR ALTER PROCEDURE [dbo].[usp_unfyd_link_na_subcasetype]
(
    @FLAG NVARCHAR(50) = '',
    @ID BIGINT = '',
    @CATEGORYID BIGINT = '',
    @SUBCATEGORYID BIGINT = '',
    @CASETYPEID BIGINT = '',
    @SUBCASETYPE NVARCHAR(200) = '',
    @DESCRIPTION NVARCHAR(MAX) = '',
    @PROCESSID INT = '',
    @PRODUCTID INT = '',
    @CREATEDBY BIGINT = '',
    @MODIFIEDBY BIGINT = '',
    @DELETEDBY BIGINT = '',
    @ISDELETED BIT = '',
    @PUBLICIP NVARCHAR(100) = '',
    @PRIVATEIP NVARCHAR(100) = '',
    @BROWSERNAME NVARCHAR(200) = '',
    @BROWSERVERSION NVARCHAR(100) = '',
    @MULTIID NVARCHAR(MAX) = '',
	@ACCOUNTID BIGINT = ''
)
AS
BEGIN
    DECLARE @AUDITREFID NVARCHAR(200);

    BEGIN TRANSACTION;
    BEGIN TRY

    IF @FLAG = 'INSERT'
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM unfyd_link_na_subcasetype WITH (NOLOCK) WHERE AccountID = @ACCOUNTID and CategoryId = @CATEGORYID and SubCategoryId = @SUBCATEGORYID 
		and CaseTypeId = @CASETYPEID and SubCaseType = @SUBCASETYPE AND ProcessId = @PROCESSID)
        BEGIN
            INSERT INTO unfyd_link_na_subcasetype (CategoryId, SubCategoryId, CaseTypeId, SubCaseType, Description, ProcessId, ProductId, CreatedBy, CreatedOn, 
                                                    ModifiedBy, ModifiedOn, IsDeleted, PublicIP, PrivateIP, BrowserName, BrowserVersion,AccountID)
            VALUES (@CATEGORYID, @SUBCATEGORYID, @CASETYPEID, @SUBCASETYPE, @DESCRIPTION, @PROCESSID, @PRODUCTID, @CREATEDBY, GETDATE(), @MODIFIEDBY, GETDATE(), @ISDELETED, 
                    @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION,@ACCOUNTID)

            SET @ID = SCOPE_IDENTITY();

            ----------AUDIT-----------
            SET @AUDITREFID = NEWID();
            IF ISNULL(@ID, '') != ''
            BEGIN
                INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
                VALUES ('LinkSubCaseType', 'INSERT', 'New Value', 
                        CAST((SELECT * FROM unfyd_link_na_subcasetype WITH (NOLOCK) WHERE ID = CAST(@ID AS BIGINT) FOR JSON PATH) AS TEXT), 
                        @AUDITREFID, @CREATEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
            END
            ----------AUDIT-----------

            SELECT 'Data added successfully' AS result, @ID AS Id
        END
        ELSE
        BEGIN
            SELECT 'Data already exists' AS result, IsDeleted AS 'Status' 
            FROM unfyd_link_na_subcasetype WHERE AccountID = @ACCOUNTID and CategoryId = @CATEGORYID and SubCategoryId = @SUBCATEGORYID 
		and CaseTypeId = @CASETYPEID and SubCaseType = @SUBCASETYPE AND ProcessId = @PROCESSID
        END
    END

    IF @FLAG = 'GetSubCaseType'
    BEGIN
        SELECT ROW_NUMBER() OVER (ORDER BY ST.Id DESC) [Sr No],ST.Id Actionable,ua.AccountName AS 'Account Name',
		lc.CategoryName AS 'CategoryName', ls.SubCategory AS 'Sub Category', lct.CaseType AS 'CaseType',
        ST.SubCaseType AS 'Sub Case Type', ST.Description AS 'Description', 
        um.[UserName] AS 'Created By', dbo.[unfyd_fn_adm_getdatetime](ST.CreatedOn, @PROCESSID, @PRODUCTID) AS 'Created On', 
        um1.UserName AS 'Modified By', dbo.[unfyd_fn_adm_getdatetime](ST.ModifiedOn, @PROCESSID, @PRODUCTID) AS 'Modified On'
        FROM unfyd_link_na_subcasetype ST WITH (NOLOCK)
        LEFT OUTER JOIN [UserMaster] um WITH (NOLOCK) ON um.[Id] = ST.CreatedBy
        LEFT OUTER JOIN [UserMaster] um1 WITH (NOLOCK) ON um1.[Id] = ST.ModifiedBy
		LEFT OUTER JOIN [unfyd_accounts] ua WITH (NOLOCK) ON ua.[AccountID] = ST.AccountID
		LEFT OUTER JOIN [unfyd_link_na_subcategory] ls WITH (NOLOCK) ON ls.[Id] = ST.SubCategoryID
		LEFT OUTER JOIN [unfyd_link_na_category] lc WITH (NOLOCK) ON lc.[Id] = ST.CategoryID
		LEFT OUTER JOIN [unfyd_link_na_casetype] lct WITH (NOLOCK) ON lct.[Id] = ST.CaseTypeId
        WHERE ST.IsDeleted = 0 AND ST.AccountID = @ACCOUNTID and ST.CategoryId = @CATEGORYID and 
		ST.SubCategoryId = @SUBCATEGORYID and ST.CaseTypeId = @CASETYPEID  
		AND ST.ProcessId = @PROCESSID
        ORDER BY ST.Id DESC
    END

    IF @FLAG = 'EDIT'
    BEGIN
        SELECT * FROM unfyd_link_na_subcasetype WITH (NOLOCK) WHERE Id = @ID;
    END

	IF @FLAG = 'GET_SUBCASETYPE'
    BEGIN
        SELECT Id, SubCaseType FROM unfyd_link_na_subcasetype ST WITH (NOLOCK) WHERE 
		ST.IsDeleted = 0 AND ST.AccountID = @ACCOUNTID and ST.CategoryId = @CATEGORYID and 
		ST.ProcessId = @PROCESSID AND ST.SubCategoryId = @SUBCATEGORYID and ST.CaseTypeId = @CASETYPEID  
	;
    END

    IF @FLAG = 'UPDATE'
    BEGIN
        SET @AUDITREFID = NEWID();
        ----------AUDIT-----------
        IF ISNULL(@ID, '') != ''
        BEGIN
            INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
            VALUES ('LinkSubCaseType', 'UPDATE', 'Old Value', 
                    CAST((SELECT * FROM unfyd_link_na_subcasetype WITH (NOLOCK) WHERE Id = CAST(@ID AS BIGINT) FOR JSON PATH) AS TEXT),
                    @AUDITREFID, @MODIFIEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
        END
        ----------AUDIT-----------

        UPDATE unfyd_link_na_subcasetype
        SET CategoryId = @CATEGORYID, SubCategoryId = @SUBCATEGORYID, CaseTypeId = @CASETYPEID, SubCaseType = @SUBCASETYPE, Description = @DESCRIPTION, 
            ProcessId = @PROCESSID, ProductId = @PRODUCTID, ModifiedBy = @MODIFIEDBY, ModifiedOn = GETDATE(), IsDeleted = @ISDELETED, 
            PublicIP = @PUBLICIP, PrivateIP = @PRIVATEIP, BrowserName = @BROWSERNAME, BrowserVersion = @BROWSERVERSION , AccountID = @ACCOUNTID
        WHERE Id = @ID;

        ----------AUDIT-----------
        IF ISNULL(@ID, '') != ''
        BEGIN
            INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
            VALUES ('LinkSubCaseType', 'UPDATE', 'New Value', 
                    CAST((SELECT * FROM unfyd_link_na_subcasetype WITH (NOLOCK) WHERE Id = CAST(@ID AS BIGINT) FOR JSON PATH) AS TEXT),
                    @AUDITREFID, @MODIFIEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
        END
        ----------AUDIT-----------

        SELECT 'Data updated successfully' AS result, @ID AS Id
    END

    IF @FLAG = 'DELETE'
    BEGIN
        UPDATE unfyd_link_na_subcasetype 
        SET IsDeleted = 1, DeletedBy = @DELETEDBY, DeletedOn = GETDATE()
        WHERE Id = @ID;

        ----------AUDIT-----------
        SET @AUDITREFID = NEWID();
        IF ISNULL(@ID, '') != ''
        BEGIN
            INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
            VALUES ('LinkSubCaseType', 'DELETE', 'Soft Delete', 
                    CAST((SELECT * FROM unfyd_link_na_subcasetype WITH (NOLOCK) WHERE ID = CAST(@ID AS BIGINT) FOR JSON PATH) AS TEXT),
                    @AUDITREFID, @DELETEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
        END
        ----------AUDIT-----------

        SELECT 'Data deleted successfully' AS result
    END

    IF @FLAG = 'EXPORT'
    BEGIN
        SELECT Id, CategoryId, SubCategoryId, CaseTypeId, SubCaseType, Description, ProcessId, ProductId, CreatedBy, CreatedOn, 
               ModifiedBy, ModifiedOn, IsDeleted, DeletedBy, DeletedOn, PublicIP, PrivateIP, BrowserName, BrowserVersion
        FROM unfyd_link_na_subcasetype WITH (NOLOCK)
    END

    IF @FLAG = 'BULK_DELETE'
    BEGIN
        UPDATE unfyd_link_na_subcasetype 
        SET IsDeleted = 1, DeletedBy = @DELETEDBY, DeletedOn = GETDATE(), PublicIP = @PUBLICIP
        WHERE Id IN (SELECT data FROM dbo.FN_SPLIT(@MULTIID, ','));

        ----------AUDIT-----------
        SET @AUDITREFID = NEWID();
        IF ISNULL(@MULTIID, '') != ''
        BEGIN
            INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
            VALUES ('LinkSubCaseType', 'DELETE', 'Soft Delete', 
                    CAST((SELECT * FROM unfyd_link_na_subcasetype WITH (NOLOCK) WHERE Id IN (SELECT data FROM dbo.FN_SPLIT(@MULTIID, ',')) FOR JSON PATH) AS TEXT),
                    @AUDITREFID, @DELETEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
        END
        ----------AUDIT-----------

        SELECT 'Data deleted successfully' AS result
    END

    IF @FLAG = 'ACTIVATE'
    BEGIN
        SET @AUDITREFID = NEWID();
        IF EXISTS (SELECT 1 FROM unfyd_link_na_subcasetype WITH (NOLOCK) WHERE AccountID = @ACCOUNTID and CategoryId = @CATEGORYID and SubCategoryId = @SUBCATEGORYID 
		and CaseTypeId = @CASETYPEID and SubCaseType = @SUBCASETYPE AND ProcessId = @PROCESSID)
        BEGIN
            UPDATE unfyd_link_na_subcasetype 
            SET IsDeleted = 0, DeletedBy = @DELETEDBY, DeletedOn = GETDATE()
            WHERE AccountID = @ACCOUNTID and CategoryId = @CATEGORYID and SubCategoryId = @SUBCATEGORYID 
		and CaseTypeId = @CASETYPEID and SubCaseType = @SUBCASETYPE AND ProcessId = @PROCESSID;

            SET @ID = (SELECT Id FROM unfyd_link_na_subcasetype WITH (NOLOCK) WHERE AccountID = @ACCOUNTID and CategoryId = @CATEGORYID and SubCategoryId = @SUBCATEGORYID 
		and CaseTypeId = @CASETYPEID and SubCaseType = @SUBCASETYPE AND ProcessId = @PROCESSID);

            IF ISNULL(@ID, '') != ''
            BEGIN
                INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
                VALUES ('LinkSubCaseType', 'ACTIVATE', 'Old Value', 
                        CAST((SELECT * FROM unfyd_link_na_subcasetype WITH (NOLOCK) WHERE Id = CAST(@ID AS BIGINT) FOR JSON PATH) AS TEXT),
                        @AUDITREFID, @DELETEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
            END
            SELECT 'Data enabled successfully' AS result, @ID AS Id
        END
    END

    COMMIT TRANSACTION
    END TRY
    BEGIN CATCH
        PRINT ('Inside Catch');
        PRINT (ERROR_MESSAGE());

        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END

        COMMIT TRANSACTION
    END CATCH

END
GO


