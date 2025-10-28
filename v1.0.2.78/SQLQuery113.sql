

IF COL_LENGTH('unfyd_mst_audit', 'ParentModule') IS NULL
BEGIN
    alter table unfyd_mst_audit
	add ParentModule nvarchar(100)
END