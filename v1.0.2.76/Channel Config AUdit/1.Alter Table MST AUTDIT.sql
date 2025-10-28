-- Add UniqueId column if it doesn't exist
IF COL_LENGTH('unfyd_mst_audit', 'UniqueId') IS NULL
BEGIN
    ALTER TABLE unfyd_mst_audit ADD UniqueId NVARCHAR(500) NULL;
END

-- Add ParentModule column if it doesn't exist
IF COL_LENGTH('unfyd_mst_audit', 'ParentModule') IS NULL
BEGIN
    ALTER TABLE unfyd_mst_audit ADD ParentModule NVARCHAR(500) NULL;
END
