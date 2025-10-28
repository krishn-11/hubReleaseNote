IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE Name = N'ApprovalStatus' 
      AND Object_ID = Object_ID(N'HolidayList')
)
BEGIN
    ALTER TABLE HolidayList 
    ADD ApprovalStatus NVARCHAR(400) NULL;
END;