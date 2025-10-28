

CREATE OR ALTER PROCEDURE [dbo].[usp_unfyd_link_na_subcategory]
(
    @FLAG NVARCHAR(50) = '',
    @ID BIGINT = '',
    @CATEGORYID BIGINT = '',
    @SUBCATEGORY NVARCHAR(200) = '',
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
	@SUBCATEGORYID BIGINT = '',
	@CASETYPEID BIGINT = ''
)
AS
BEGIN
    DECLARE @AUDITREFID NVARCHAR(200);

    BEGIN TRANSACTION;
    BEGIN TRY

    IF @FLAG = 'INSERT'
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM unfyd_link_na_subcategory WITH (NOLOCK) WHERE AccountID = @ACCOUNTID and CategoryId = @CATEGORYID and SubCategory = @SUBCATEGORY AND ProcessId = @PROCESSID)
        BEGIN
            INSERT INTO unfyd_link_na_subcategory (CategoryId, SubCategory, Description, ProcessId, ProductId, CreatedBy, CreatedOn, 
                                                    ModifiedBy, ModifiedOn, IsDeleted, PublicIP, PrivateIP, BrowserName, BrowserVersion,AccountID)
            VALUES (@CATEGORYID, @SUBCATEGORY, @DESCRIPTION, @PROCESSID, @PRODUCTID, @CREATEDBY, GETDATE(), @MODIFIEDBY, GETDATE(), @ISDELETED, 
                    @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION,@ACCOUNTID)

            SET @ID = SCOPE_IDENTITY();

            ----------AUDIT-----------
            SET @AUDITREFID = NEWID();
            IF ISNULL(@ID, '') != ''
            BEGIN
                INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
                VALUES ('LinkSubCategory', 'INSERT', 'New Value', 
                        CAST((SELECT * FROM unfyd_link_na_subcategory WITH (NOLOCK) WHERE ID = CAST(@ID AS BIGINT) FOR JSON PATH) AS TEXT), 
                        @AUDITREFID, @CREATEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
            END
            ----------AUDIT-----------

            SELECT 'Data added successfully' AS result, @ID AS Id
        END
        ELSE
        BEGIN
            SELECT 'Data already exists' AS result, IsDeleted AS 'Status' 
            FROM unfyd_link_na_subcategory WHERE SubCategory = @SUBCATEGORY AND ProcessId = @PROCESSID
        END
    END
    IF @FLAG = 'GetSubCategory'
    BEGIN
        SELECT ROW_NUMBER() OVER (ORDER BY ST.Id DESC) [Sr No],ST.Id Actionable,ua.AccountName AS 'Account Name',
			lc.CategoryName AS 'Category Name',ST.SubCategory AS 'Sub Category', ST.Description AS 'Description',
            um.[UserName] AS 'Created By', dbo.[unfyd_fn_adm_getdatetime](ST.CreatedOn, @PROCESSID, @PRODUCTID) AS 'Created On', 
            um1.UserName AS 'Modified By', dbo.[unfyd_fn_adm_getdatetime](ST.ModifiedOn, @PROCESSID, @PRODUCTID) AS 'Modified On'
        FROM unfyd_link_na_subcategory ST WITH (NOLOCK)
        LEFT OUTER JOIN [UserMaster] um WITH (NOLOCK) ON um.[Id] = ST.CreatedBy
        LEFT OUTER JOIN [UserMaster] um1 WITH (NOLOCK) ON um1.[Id] = ST.ModifiedBy
		LEFT OUTER JOIN [unfyd_link_na_category] lc WITH (NOLOCK) ON lc.[Id] = ST.CategoryID
		LEFT OUTER JOIN [unfyd_accounts] ua WITH (NOLOCK) ON ua.[AccountID] = ST.AccountID
        WHERE ST.IsDeleted = 0 AND ST.ProcessId = @PROCESSID AND ST.AccountID = @ACCOUNTID
		AND ST.CategoryID = @CATEGORYID
        ORDER BY ST.Id DESC
    END

    IF @FLAG = 'EDIT'
    BEGIN
        SELECT * FROM unfyd_link_na_subcategory WITH (NOLOCK) WHERE Id = @ID;
    END

    IF @FLAG = 'UPDATE'
    BEGIN
        SET @AUDITREFID = NEWID();
        ----------AUDIT-----------
        IF ISNULL(@ID, '') != ''
        BEGIN
            INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
            VALUES ('LinkSubCategory', 'UPDATE', 'Old Value', 
                    CAST((SELECT * FROM unfyd_link_na_subcategory WITH (NOLOCK) WHERE Id = CAST(@ID AS BIGINT) FOR JSON PATH) AS TEXT),
                    @AUDITREFID, @MODIFIEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
        END
        ----------AUDIT-----------

        UPDATE unfyd_link_na_subcategory
        SET CategoryId = @CATEGORYID, SubCategory = @SUBCATEGORY, Description = @DESCRIPTION, ProcessId = @PROCESSID, ProductId = @PRODUCTID, 
            ModifiedBy = @MODIFIEDBY, ModifiedOn = GETDATE(), IsDeleted = @ISDELETED, PublicIP = @PUBLICIP, 
            PrivateIP = @PRIVATEIP, BrowserName = @BROWSERNAME, BrowserVersion = @BROWSERVERSION, AccountID = @ACCOUNTID
        WHERE Id = @ID;

        ----------AUDIT-----------
        IF ISNULL(@ID, '') != ''
        BEGIN
            INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
            VALUES ('LinkSubCategory', 'UPDATE', 'New Value', 
                    CAST((SELECT * FROM unfyd_link_na_subcategory WITH (NOLOCK) WHERE Id = CAST(@ID AS BIGINT) FOR JSON PATH) AS TEXT),
                    @AUDITREFID, @MODIFIEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
        END
        ----------AUDIT-----------

        SELECT 'Data updated successfully' AS result, @ID AS Id
    END

    IF @FLAG = 'DELETE'
    BEGIN
	 If Not Exists (Select 1 from unfyd_link_na_casetype with(nolock) where SubCategoryId = @ID and IsDeleted = 0)
        BEGIN
		UPDATE unfyd_link_na_subcategory 
        SET IsDeleted = 1, DeletedBy = @DELETEDBY, DeletedOn = GETDATE()
        WHERE Id = @ID;

        ----------AUDIT-----------
        SET @AUDITREFID = NEWID();
        IF ISNULL(@ID, '') != ''
        BEGIN
            INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
            VALUES ('LinkSubCategory', 'DELETE', 'Soft Delete', 
                    CAST((SELECT * FROM unfyd_link_na_subcategory WITH (NOLOCK) WHERE ID = CAST(@ID AS BIGINT) FOR JSON PATH) AS TEXT),
                    @AUDITREFID, @DELETEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
        END
        ----------AUDIT-----------

        SELECT 'Data deleted successfully' AS result
		END
		ELSE
		BEGIN
		SELECT 'Sub Category is mapped to CaseType' AS result
		END
    END

    IF @FLAG = 'EXPORT'
    BEGIN
        SELECT Id, CategoryId, SubCategory, Description, ProcessId, ProductId, CreatedBy, CreatedOn, ModifiedBy, ModifiedOn, 
               IsDeleted, DeletedBy, DeletedOn, PublicIP, PrivateIP, BrowserName, BrowserVersion
        FROM unfyd_link_na_subcategory WITH (NOLOCK)
    END

    IF @FLAG = 'BULK_DELETE'
    BEGIN
        UPDATE unfyd_link_na_subcategory 
        SET IsDeleted = 1, DeletedBy = @DELETEDBY, DeletedOn = GETDATE(), PublicIP = @PUBLICIP
        WHERE Id IN (SELECT data FROM dbo.FN_SPLIT(@MULTIID, ','));

        ----------AUDIT-----------
        SET @AUDITREFID = NEWID();
        IF ISNULL(@MULTIID, '') != ''
        BEGIN
            INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
            VALUES ('SubCategory', 'DELETE', 'Soft Delete', 
                    CAST((SELECT * FROM unfyd_link_na_subcategory WITH (NOLOCK) WHERE Id IN (SELECT data FROM dbo.FN_SPLIT(@MULTIID, ',')) FOR JSON PATH) AS TEXT),
                    @AUDITREFID, @DELETEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION)
        END
        ----------AUDIT-----------

        SELECT 'Data deleted successfully' AS result
    END

    IF @FLAG = 'ACTIVATE'
    BEGIN
        SET @AUDITREFID = NEWID();
        IF EXISTS (SELECT 1 FROM unfyd_link_na_subcategory WITH (NOLOCK) WHERE  AccountID = @ACCOUNTID and CategoryId = CATEGORYID and SubCategory = @SUBCATEGORY AND ProcessId = @PROCESSID)
        BEGIN
            UPDATE unfyd_link_na_subcategory 
            SET IsDeleted = 0, DeletedBy = @DELETEDBY, DeletedOn = GETDATE()
            WHERE AccountID = @ACCOUNTID and CategoryId = CATEGORYID and SubCategory = @SUBCATEGORY AND ProcessId = @PROCESSID;

            SET @ID = (SELECT Id FROM unfyd_link_na_subcategory WITH (NOLOCK) WHERE  AccountID = @ACCOUNTID and CategoryId = CATEGORYID and SubCategory = @SUBCATEGORY AND ProcessId = @PROCESSID);

            IF ISNULL(@ID, '') != ''
            BEGIN
                INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
                VALUES ('LinkSubCategory', 'ACTIVATE', 'Old Value', 
                        CAST((SELECT * FROM unfyd_link_na_subcategory WITH (NOLOCK) WHERE Id = CAST(@ID AS BIGINT) FOR JSON PATH) AS TEXT),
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


