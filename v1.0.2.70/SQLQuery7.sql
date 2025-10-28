IF NOT EXISTS (
    SELECT 1 
    FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_NAME = 'unfyd_link_template_master' 
      AND COLUMN_NAME = 'AttachmentEnabled'
)
BEGIN
    ALTER TABLE unfyd_link_template_master 
    ADD AttachmentEnabled bit NULL;
END