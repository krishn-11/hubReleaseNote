
GO

/****** Object:  StoredProcedure [dbo].[usp_report_builder_v2]    Script Date: 24-09-2025 20:07:46 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE OR ALTER PROCEDURE [dbo].[usp_report_builder_v2]
    @flag VARCHAR(50) = NULL,

    -- primary identifier
    @id INT = NULL,

    -- core fields
    @productid INT = NULL,
    @processid INT = NULL,          -- table requires NOT NULL for actual inserts; SP will validate
    @category INT = NULL,
    @name VARCHAR(100) = NULL,
    @description NVARCHAR(200) = NULL,
    @dap INT = NULL,
    @type VARCHAR(10) = NULL,
    @tablemode NVARCHAR(MAX) = NULL,
    @expertmode NVARCHAR(MAX) = NULL,
    @querymode NVARCHAR(MAX) = NULL,
    @spmode NVARCHAR(MAX) = NULL,

    -- enable control (for enable flag). default 1 (enable) if not provided
    @isenabled BIT = 0,

    -- single user/browsertime used for all audit actions as requested
    @userid INT = NULL,
    @browsertime DATETIME = NULL,
    @privilege VARCHAR(100) = NULL,
    @isexportallow BIT = 0

AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        IF @flag IS NULL
        BEGIN
            SELECT -1 AS StatusCode, 'Flag parameter is required.' AS result;
        END

        DECLARE @lcFlag VARCHAR(50) = LOWER(LTRIM(RTRIM(@flag)));

        IF @lcFlag = 'insert'
        BEGIN
                -- check uniqueness: name, processid, productid (case-insensitive)
                -- Insert (no explicit transaction per request)
                INSERT INTO dbo.unfyd_report_builder_v2
                (
                    productid, processid, category, name, description, dap, [type],
                    tablemode, expertmode, querymode, spmode,
                    createdby, createdon, isdeleted, isenabled,
                    privilege, isexportallow
                )
                VALUES
                (
                    @productid, @processid, @category, @name, @description, @dap, @type,
                    @tablemode, @expertmode, @querymode, @spmode,
                    @userid, ISNULL(@browsertime, GETDATE()), 0, @isenabled,
                    @privilege, @isexportallow
                );

                DECLARE @newId INT = SCOPE_IDENTITY();

                SELECT 1 AS StatusCode, 'Insert successful.' AS result, @newId AS id;
        END

        ELSE IF @lcFlag = 'update'
        BEGIN
            UPDATE dbo.unfyd_report_builder_v2
            SET
                productid = ISNULL(@productid, productid),
                category = ISNULL(@category, category),
                name = ISNULL(@name, name),
                description = ISNULL(@description, description),
                dap = ISNULL(@dap, dap),
                [type] = ISNULL(@type, [type]),
                tablemode = COALESCE(@tablemode, tablemode),
                expertmode = COALESCE(@expertmode, expertmode),
                querymode = COALESCE(@querymode, querymode),
                spmode = COALESCE(@spmode, spmode),
                modifiedby = @userid,
                modifiedon = ISNULL(@browsertime, GETDATE()),
                privilege = @privilege,
                isexportallow = @isexportallow
            WHERE id = @id;

            SELECT 1 AS StatusCode, 'Update successful.' AS result, @id AS UpdatedId;
        END

        ELSE IF @lcFlag = 'delete'
        BEGIN
            UPDATE dbo.unfyd_report_builder_v2
            SET isdeleted = 1,
                deletedby = @userid,
                deletedon = ISNULL(@browsertime, GETDATE()),
                modifiedby = @userid,
                modifiedon = ISNULL(@browsertime, GETDATE())
            WHERE id = @id;

            SELECT 1 AS StatusCode, 'Delete (soft) successful.' AS result, @id AS DeletedId;
        END

        ELSE IF @lcFlag = 'enable'
        BEGIN
            UPDATE dbo.unfyd_report_builder_v2
            SET isenabled = @isenabled,
                enabledby = @userid,
                enabledon = ISNULL(@browsertime, GETDATE()),
                modifiedby = @userid,
                modifiedon = ISNULL(@browsertime, GETDATE())
            WHERE id = @id;

            SELECT 1 AS StatusCode, CASE WHEN @isenabled = 1 THEN 'Enabled' ELSE 'Disabled' END AS result, @id;
        END

        ELSE IF @lcFlag = 'getall'
        BEGIN
            SELECT * FROM dbo.unfyd_report_builder_v2;
        END

        ELSE IF @lcFlag = 'getbyprocessid'
        BEGIN
            SELECT * FROM dbo.unfyd_report_builder_v2
            WHERE processid = @processid;
        END

        ELSE IF @lcFlag = 'getbyprocessidandproductid'
        BEGIN
            SELECT * FROM dbo.unfyd_report_builder_v2
            WHERE processid = @processid
              AND productid = @productid;
        END

        ELSE IF @lcFlag = 'getsingle'
        BEGIN
            -- If @id is NULL this will return zero rows
            SELECT * FROM dbo.unfyd_report_builder_v2 WHERE id = @id;
        END
        ELSE IF @lcFlag = 'LIVEREPORT'
        BEGIN
            select id, processid, [name] from unfyd_report_builder_v2 WHERE isenabled = 1;
        END

        ELSE
        BEGIN
            SELECT -1 AS StatusCode, CONCAT('Unknown flag value: ', ISNULL(@flag,'')) AS result;
        END
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END
GO


