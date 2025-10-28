
GO

/****** Object:  StoredProcedure [dbo].[usp_unfyd_link_na_casetype]    Script Date: 03-09-2025 11:57:22 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[usp_unfyd_link_na_casetype]
(
    @FLAG NVARCHAR(50) = '',
    @ID BIGINT = '',
    @CATEGORYID BIGINT = '',
    @SUBCATEGORYID BIGINT = '',
    @CASETYPE NVARCHAR(200) = '',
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
	@ACCOUNTID BIGINT = '',
	@CASETYPEID BIGINT = ''
)
AS
BEGIN
    DECLARE @AUDITREFID NVARCHAR(200);

    BEGIN TRANSACTION;
    BEGIN TRY
    IF @FLAG = 'INSERT'
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM unfyd_link_na_casetype WITH (NOLOCK) WHERE AccountID = @ACCOUNTID and CategoryId = @CATEGORYID and SubCategoryId = @SUBCATEGORYID and
		CaseType = @CASETYPE AND ProcessId = @PROCESSID)
        BEGIN
            INSERT INTO unfyd_link_na_casetype (CategoryId, SubCategoryId, CaseType, Description, ProcessId, ProductId, CreatedBy, CreatedOn, 
                                                 ModifiedBy, ModifiedOn, IsDeleted, PublicIP, PrivateIP, BrowserName, BrowserVersion,AccountID)
            VALUES (@CATEGORYID, @SUBCATEGORYID, @CASETYPE, @DESCRIPTION, @PROCESSID, @PRODUCTID, @CREATEDBY, GETDATE(), @MODIFIEDBY, GETDATE(), @ISDELETED, 
                    @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION,@ACCOUNTID)

            SET @ID = SCOPE_IDENTITY();

            ----------AUDIT-----------
            SET @AUDITREFID = NEWID();
            IF ISNULL(@ID, '') != ''
            BEGIN
                INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
                VALUES ('LinkCaseType', 'INSERT', 'New Value', 
                        CAST((SELECT * FROM unfyd_link_na_casetype WITH (NOLOCK) WHERE ID = CAST(@ID AS BIGINT) FOR JSON PATH) AS TEXT), 
                        @AUDITREFID, @CREATEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
            END
            ----------AUDIT-----------

            SELECT 'Data added successfully' AS result, @ID AS Id
        END
        ELSE
        BEGIN
            SELECT 'Data already exists' AS result, IsDeleted AS 'Status' 
            FROM unfyd_link_na_casetype WHERE AccountID = @ACCOUNTID and CategoryId = @CATEGORYID and SubCategoryId = @SUBCATEGORYID
		and CaseType = @CASETYPE AND ProcessId = @PROCESSID
        END
    END

    IF @FLAG = 'GetCaseType'
    BEGIN
       SELECT ROW_NUMBER() OVER (ORDER BY ST.Id DESC) [Sr No],ST.Id Actionable,ua.AccountName AS 'Account Name', 
            lc.CategoryName AS 'CategoryName', ls.SubCategory AS 'Sub Category', ST.CaseType AS 'CaseType', ST.Description AS 'Description', 
            um.[UserName] AS 'Created By', dbo.[unfyd_fn_adm_getdatetime](ST.CreatedOn, @PROCESSID, @PRODUCTID) AS 'Created On', 
            um1.UserName AS 'Modified By', dbo.[unfyd_fn_adm_getdatetime](ST.ModifiedOn, @PROCESSID, @PRODUCTID) AS 'Modified On'
        FROM unfyd_link_na_casetype ST WITH (NOLOCK)
        LEFT OUTER JOIN [UserMaster] um WITH (NOLOCK) ON um.[Id] = ST.CreatedBy
        LEFT OUTER JOIN [UserMaster] um1 WITH (NOLOCK) ON um1.[Id] = ST.ModifiedBy
		LEFT OUTER JOIN [unfyd_accounts] ua WITH (NOLOCK) ON ua.[AccountID] = ST.AccountID
		LEFT OUTER JOIN [unfyd_link_na_category] lc WITH (NOLOCK) ON lc.[Id] = ST.CategoryID
		LEFT OUTER JOIN [unfyd_link_na_subcategory] ls WITH (NOLOCK) ON ls.[Id] = ST.SubCategoryID
        WHERE ST.IsDeleted = 0 AND ST.AccountID = @ACCOUNTID and ST.CategoryId = @CATEGORYID and ST.SubCategoryId = @SUBCATEGORYID
		AND ST.ProcessId = @PROCESSID
        ORDER BY ST.Id DESC
    END

    IF @FLAG = 'EDIT'
    BEGIN
        SELECT * FROM unfyd_link_na_casetype WITH (NOLOCK) WHERE Id = @ID;
    END

	IF @FLAG = 'GETCASETYPEFORLINK'
    BEGIN
	select Id,CaseType from unfyd_link_na_casetype with(nolock) where AccountId = @ACCOUNTID
    END

	IF @FLAG = 'GETCASESUBTYPEFORLINK'
    BEGIN
	select Id,SubCaseType from unfyd_link_na_subcasetype with(nolock) where AccountId = @ACCOUNTID
    END

	IF @FLAG = 'GETCATEGORYFORLINK'
    BEGIN
	select Id,CategoryName from unfyd_link_na_category with(nolock) where AccountId = @ACCOUNTID
    END

	 IF @FLAG = 'GET_SUBCATEGORY'
    BEGIN
        SELECT Id, SubCategory FROM unfyd_link_na_subcategory ST WITH (NOLOCK) WHERE 
		ST.IsDeleted = 0 AND ST.AccountID = @ACCOUNTID and ST.CategoryId = @CATEGORYID and 
		ST.ProcessId = @PROCESSID;
    END

	IF @FLAG = 'GET_CASETYPE'
    BEGIN
        SELECT Id, CaseType FROM unfyd_link_na_casetype ST WITH (NOLOCK) WHERE 
		ST.IsDeleted = 0 AND ST.AccountID = @ACCOUNTID and ST.CategoryId = @CATEGORYID and 
		ST.ProcessId = @PROCESSID AND ST.SubCategoryId = @SUBCATEGORYID
	;
    END

    IF @FLAG = 'UPDATE'
    BEGIN
        SET @AUDITREFID = NEWID();
        ----------AUDIT-----------
        IF ISNULL(@ID, '') != ''
        BEGIN
            INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
            VALUES ('LinkCaseType', 'UPDATE', 'Old Value', 
                    CAST((SELECT * FROM unfyd_link_na_casetype WITH (NOLOCK) WHERE Id = CAST(@ID AS BIGINT) FOR JSON PATH) AS TEXT),
                    @AUDITREFID, @MODIFIEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
        END
        ----------AUDIT-----------

        UPDATE unfyd_link_na_casetype
        SET CategoryId = @CATEGORYID, SubCategoryId = @SUBCATEGORYID, CaseType = @CASETYPE, Description = @DESCRIPTION, ProcessId = @PROCESSID, 
            ProductId = @PRODUCTID, ModifiedBy = @MODIFIEDBY, ModifiedOn = GETDATE(), IsDeleted = @ISDELETED, PublicIP = @PUBLICIP, 
            PrivateIP = @PRIVATEIP, BrowserName = @BROWSERNAME, BrowserVersion = @BROWSERVERSION, AccountID = @ACCOUNTID
        WHERE Id = @ID;

        ----------AUDIT-----------
        IF ISNULL(@ID, '') != ''
        BEGIN
            INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
            VALUES ('LinkCaseType', 'UPDATE', 'New Value', 
                    CAST((SELECT * FROM unfyd_link_na_casetype WITH (NOLOCK) WHERE Id = CAST(@ID AS BIGINT) FOR JSON PATH) AS TEXT),
                    @AUDITREFID, @MODIFIEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
        END
        ----------AUDIT-----------

        SELECT 'Data updated successfully' AS result, @ID AS Id
    END

    IF @FLAG = 'DELETE'
    BEGIN
	If Not Exists (Select 1 from unfyd_link_na_subcasetype with(nolock) where CaseTypeId = @ID and IsDeleted = 0)
        BEGIN
        UPDATE unfyd_link_na_casetype 
        SET IsDeleted = 1, DeletedBy = @DELETEDBY, DeletedOn = GETDATE()
        WHERE Id = @ID;

        ----------AUDIT-----------
        SET @AUDITREFID = NEWID();
        IF ISNULL(@ID, '') != ''
        BEGIN
            INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
            VALUES ('LinkCaseType', 'DELETE', 'Soft Delete', 
                    CAST((SELECT * FROM unfyd_link_na_casetype WITH (NOLOCK) WHERE ID = CAST(@ID AS BIGINT) FOR JSON PATH) AS TEXT),
                    @AUDITREFID, @DELETEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
        END
        ----------AUDIT-----------

        SELECT 'Data deleted successfully' AS result
		END
		ELSE
		BEGIN
		SELECT 'CaseType is mapped to Sub Case Type' AS result
		END
    END

    IF @FLAG = 'EXPORT'
    BEGIN
        SELECT Id, CategoryId, SubCategoryId, CaseType, Description, ProcessId, ProductId, CreatedBy, CreatedOn, ModifiedBy, ModifiedOn, 
               IsDeleted, DeletedBy, DeletedOn, PublicIP, PrivateIP, BrowserName, BrowserVersion
        FROM unfyd_link_na_casetype WITH (NOLOCK)
    END

    IF @FLAG = 'BULK_DELETE'
    BEGIN
        UPDATE unfyd_link_na_casetype 
        SET IsDeleted = 1, DeletedBy = @DELETEDBY, DeletedOn = GETDATE(), PublicIP = @PUBLICIP
        WHERE Id IN (SELECT data FROM dbo.FN_SPLIT(@MULTIID, ','));

        ----------AUDIT-----------
        SET @AUDITREFID = NEWID();
        IF ISNULL(@MULTIID, '') != ''
        BEGIN
            INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
            VALUES ('LinkCaseType', 'DELETE', 'Soft Delete', 
                    CAST((SELECT * FROM unfyd_link_na_casetype WITH (NOLOCK) WHERE Id IN (SELECT data FROM dbo.FN_SPLIT(@MULTIID, ',')) FOR JSON PATH) AS TEXT),
                    @AUDITREFID, @DELETEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
        END
        ----------AUDIT-----------

        SELECT 'Data deleted successfully' AS result
    END

    IF @FLAG = 'ACTIVATE'
    BEGIN
        SET @AUDITREFID = NEWID();
        IF EXISTS (SELECT 1 FROM unfyd_link_na_casetype WITH (NOLOCK) WHERE AccountID = @ACCOUNTID and CategoryId = @CATEGORYID and SubCategoryId = @SUBCATEGORYID
		and CaseType = @CASETYPE AND ProcessId = @PROCESSID)
        BEGIN
            UPDATE unfyd_link_na_casetype 
            SET IsDeleted = 0, DeletedBy = @DELETEDBY, DeletedOn = GETDATE()
            WHERE AccountID = @ACCOUNTID and CategoryId = @CATEGORYID and SubCategoryId = @SUBCATEGORYID
		    and CaseType = @CASETYPE AND ProcessId = @PROCESSID;

            SET @ID = (SELECT Id FROM unfyd_link_na_casetype WITH (NOLOCK) WHERE AccountID = @ACCOUNTID and CategoryId = @CATEGORYID and SubCategoryId = @SUBCATEGORYID
		    and CaseType = @CASETYPE AND ProcessId = @PROCESSID);

            IF ISNULL(@ID, '') != ''
            BEGIN
                INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
                VALUES ('LinkCaseType', 'ACTIVATE', 'Old Value', 
                        CAST((SELECT * FROM unfyd_link_na_casetype WITH (NOLOCK) WHERE Id = CAST(@ID AS BIGINT) FOR JSON PATH) AS TEXT),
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


