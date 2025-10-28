

CREATE OR ALTER PROCEDURE [dbo].[usp_unfyd_link_config]      
@FLAG VARCHAR(50)='',                   
@CHANNELID Int = NULL,    
@CHANNELSRCID  Int = NULL,     
@CONFIGNAME  nvarchar(250)= NULL,    
@CONFIGVALUE  nvarchar(max)= NULL,    
@CONTROLTYPE  nvarchar(250)= NULL,    
@STATUS BIT = NULL,
@PRODUCTID BIGINT = NULL,  
@PROCESSID BIGINT = NULL, 
@CREATEDBY BIGINT=null,      
@MODIFIEDBY BIGINT=null,      
@DELETEDBY BIGINT = null,  
@PRIVATEIP nvarchar(50) = null,            
@PUBLICIP NVARCHAR(50) = NULL,  
@BROWSERNAME nvarchar(50)= NULL,    
@BROWSERVERSION nvarchar(50) = NULL,    
@LANGUAGECODE nvarchar(100) = NULL,    
@ID bigint =  NULL,
@IP NVARCHAR(100)='',  
@ACCOUNTID nvarchar(200) = null,
@TAB_NAME nvarchar(200) = null,
@MULTIID NVARCHAR(MAX) = '',
@TEMPLATENAME NVARCHAR(MAX) = ''
AS                
BEGIN                

  DECLARE @AUDITREFID UNIQUEIDENTIFIER                 

                
IF(@FLAG='GET')                
BEGIN                

--select * from unfyd_link_config where IsDeleted = 0 or AccountID=@ACCOUNTID

SELECT *
FROM unfyd_link_config AS u
WHERE IsDeleted = 0 
  --AND (accountid = @ACCOUNTID OR AccountID IS NULL)


       
END    



               
IF(@FLAG='INSERT')                
BEGIN                            
--IF not EXISTS (SELECT 1 FROM unfyd_link_config WHERE ChannelSrcId = @CHANNELSRCID and ProcessId = @PROCESSID )                     
--BEGIN                    
	insert unfyd_link_config (ChannelId,ChannelSrcId,ConfigName,ConfigValue,ControlType,Status,ProcessId,ProductId,CreatedBy,CreatedOn,IsDeleted,PublicIP,PrivateIP,BrowserName,BrowserVersion,LanguageCode)
	values(@CHANNELID,@CHANNELSRCID,@CONFIGNAME,@CONFIGVALUE,@CONTROLTYPE,@STATUS,@PROCESSID,@PRODUCTID,@CREATEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@LANGUAGECODE)
	
	SET @AUDITREFID = NEWID();
		SET @ID = SCOPE_IDENTITY();

        IF ISNULL(@Id, '') != ''
        BEGIN
            INSERT INTO unfyd_mst_audit (ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion)
            VALUES ('ConfigManager', 'INSERT', 'New Value', CAST((SELECT * FROM unfyd_link_config WITH (NOLOCK) WHERE ID = CAST(@Id AS bigint) FOR JSON PATH) AS TEXT), @AUDITREFID, @CREATEDBY, GETDATE(), @PUBLICIP, @IP, @BROWSERNAME, @BROWSERVERSION)
        END
	

	 Select 'Data added successfully' as 'result',@ID as Id
--END                    
--ELSE                    
--BEGIN                                
--	Select 'Data already exists' as 'result'          
--END                    
END               
  


             
--IF(@FLAG='UPDATE')                
--BEGIN  
--     set @AUDITREFID = NEWID();
--	IF ISNULL(@CONFIGNAME,'') != ''
--			BEGIN			
--				insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
--				values('ConfigManager','UPDATE','Old Value',
--				Cast((SELECT * FROM unfyd_link_config WITH (NOLOCK) WHERE ConfigName = @CONFIGNAME and ProcessId = @PROCESSID and LanguageCode = @LANGUAGECODE FOR JSON PATH) as text)
--				,@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
--				@IP,@BROWSERNAME,@BROWSERVERSION)
--			END

--		Update unfyd_link_config set ConfigValue=@CONFIGVALUE,ModifiedBy=@MODIFIEDBY,ModifiedOn=GETDATE()
--		where ChannelId=@CHANNELID and ChannelSrcId=@CHANNELSRCID and ProcessId=@PROCESSID and ProductId=@PRODUCTID
--		and LanguageCode=@LANGUAGECODE and ConfigName = @CONFIGNAME

		

--		IF ISNULL(@CONFIGNAME,'') != ''
--				BEGIN
			
--				insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
--				values('ConfigManager','UPDATE','New Value',
--				Cast((SELECT * FROM unfyd_link_config WITH (NOLOCK) where  ConfigName=@CONFIGNAME  and ProcessId = @PROCESSID and LanguageCode = @LANGUAGECODE  FOR JSON PATH) as text)
--				,@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
--				@IP,@BROWSERNAME,@BROWSERVERSION)
--			END
--		 Select 'Data updated successfully' as 'result'
--	END       
--	ELSE
--	BEGIN
--		Select 'Data does not exists' as result;
--	END
--END  



IF(@FLAG = 'UPDATE')
BEGIN

    IF NOT EXISTS (SELECT 1 FROM [unfyd_link_config] WITH (NOLOCK) 
                                          WHERE ConfigName = @CONFIGNAME  
                                          AND AccountId = @ACCOUNTID)
    BEGIN
        INSERT INTO unfyd_link_config (ChannelId, ChannelSrcId, ConfigName, ConfigValue, ControlType, Status, ProcessId, ProductId, CreatedBy, CreatedOn, IsDeleted, PublicIP, PrivateIP, BrowserName, BrowserVersion, LanguageCode, AccountID)
        VALUES (@CHANNELID, @CHANNELSRCID, @CONFIGNAME, @CONFIGVALUE, @CONTROLTYPE, @STATUS, @PROCESSID, @PRODUCTID, @CREATEDBY, GETDATE(), 0, @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION, @LANGUAGECODE, @ACCOUNTID);
		
	END
    ELSE
    BEGIN
	
        UPDATE unfyd_link_config
        SET ConfigValue = @CONFIGVALUE,
            ControlType = @CONTROLTYPE,
            Status = @STATUS,
            ModifiedBy = @MODIFIEDBY,
            ModifiedOn = GETDATE(),
            PublicIP = @PUBLICIP,
            PrivateIP = @PRIVATEIP,
            BrowserName = @BROWSERNAME,
            BrowserVersion = @BROWSERVERSION,
            LanguageCode = @LANGUAGECODE
        WHERE ChannelId = @CHANNELID 
          AND ChannelSrcId = @CHANNELSRCID 
          AND ProcessId = @PROCESSID 
          AND ProductId = @PRODUCTID 
          AND LanguageCode = @LANGUAGECODE 
          AND ConfigName = @CONFIGNAME
          AND AccountId = @ACCOUNTID; 
    END
END




IF(@FLAG='EDIT')                
BEGIN                

SELECT * from unfyd_link_config where  Id=@ID 
       
END 

IF(@FLAG='PRODUCT_EDIT')                
BEGIN                

SELECT * from Products with(nolock) where  AccountID=@ID and IsDeleted = 0;
       
END

IF(@FLAG='LINK_EDIT')                
BEGIN                

select * from unfyd_link_config with(nolock) where AccountID = @ACCOUNTID and IsDeleted = 0 and ProcessId = @PROCESSID;
       
END 

IF(@FLAG='LINK_EDIT_API')                
BEGIN                

select ConfigName as [ConfigKey] ,ConfigValue from unfyd_link_config with(nolock) where AccountID = @ACCOUNTID and IsDeleted = 0 and ProcessId = @PROCESSID;
       
END 

--IF(@FLAG='GETLINKCONFIG')                
--BEGIN     

--if (@TAB_NAME = 'Product')
--BEGIN
---- Step 1: Create a temporary table
--CREATE TABLE #TempLabelValue (
--    label NVARCHAR(100),
--    value NVARCHAR(100)
--);

---- Step 2: Insert split values into the temporary table

--INSERT INTO #TempLabelValue (label, value)
--SELECT 
--    ProductName AS label,
--    ProductID AS value
--FROM 
--    Products WITH (NOLOCK)

--WHERE 
--    IsDeleted = 0 
--	AND AccountId = @ACCOUNTID
--	AND IsActive = 1 AND Status = 1;

---- Step 3: Get data from the temporary table
--SELECT * FROM #TempLabelValue;

---- Step 4: Drop the temporary table (if not needed further)
--DROP TABLE #TempLabelValue;

--END
--ELSE IF (@TAB_NAME = 'CaseProperties')
--BEGIN
--   -- Step 1: Create a temporary table
--CREATE TABLE #TempLabelValue2 (
--    label NVARCHAR(100),
--    value NVARCHAR(MAX), -- Use NVARCHAR(MAX) to accommodate larger JSON data
--    status BIT,
--	sequence NVARCHAR(100)
--);

--IF NOT EXISTS (
--    SELECT 1 
--    FROM unfyd_link_config 
--    WHERE AccountId = @ACCOUNTID 
--      AND Tab_Name = 'CaseProperties' 
--      AND ConfigName = 'CaseProperties_Enabled' 
--      AND Status = 0
--)
--BEGIN
--    -- Step 2: Insert split values into the temporary table
--    INSERT INTO #TempLabelValue2 (label, value, status,sequence)
--    SELECT 
--        TRIM(ConfigName) AS label, -- Map ConfigName to Label
--        CASE 
--            WHEN ConfigValue IS NULL THEN NULL -- Handle NULL ConfigValue
--            ELSE ConfigValue                  -- Directly use ConfigValue for JSON-like data
--        END AS value,
--        CAST(Status AS BIT) AS status, -- Ensure Status is of type BIT
--		controltype AS sequence
--    FROM 
--        unfyd_link_config WITH (NOLOCK)
--    WHERE 
--        IsDeleted = 0 
--        AND ProcessId = @PROCESSID
--        AND Tab_Name = 'CaseProperties'
--        AND AccountId = @ACCOUNTID
--        AND ConfigName NOT LIKE '%Toggle'
--        AND ConfigName NOT LIKE '%StartDate%' 
--        AND ConfigName NOT LIKE '%EndDate%'
--        AND ConfigName NOT LIKE '%CaseProperties_Enabled%'
--		AND ConfigName NOT LIKE '%Accounts%'; -- Ensure both conditions are true
--END

---- Step 3: Get data from the temporary table
--SELECT * FROM #TempLabelValue2;

---- Optional: Drop the temporary table
--DROP TABLE #TempLabelValue2;


--END
--ELSE IF (@TAB_NAME = 'CasePriority')
--BEGIN
-- -- Step 1: Create a temporary table
--CREATE TABLE #TempLabelValue3 (
--    label NVARCHAR(100),
--    value NVARCHAR(100),
--    status BIT
--);
--If NOT EXISTS (select 1 from unfyd_link_config where AccountId = @ACCOUNTID and Tab_Name = 'CasePriority' and ConfigName = 'CasePriority_Enabled' and Status = 0)
--BEGIN 
---- Step 2: Insert split values into the temporary table
--INSERT INTO #TempLabelValue3 (label, value, status)
--SELECT 
--    TRIM(value) AS label,          -- Map ConfigValue to Label
--    TRIM(ConfigName) AS value,     -- Map ConfigName to Value
--    CAST(Status AS BIT) AS status  -- Ensure Status is of type BIT
--FROM 
--    unfyd_link_config WITH (NOLOCK)
--CROSS APPLY 
--    STRING_SPLIT(ConfigValue, ',') -- Split ConfigValue into individual rows
--WHERE 
--    IsDeleted = 0 
--    AND ProcessId = @PROCESSID
--    AND Tab_Name = 'CasePriority'
--    AND AccountId = @ACCOUNTID
--    AND ConfigName NOT LIKE '%Toggle'
--    AND (
--        ConfigName = 'P1' OR
--        ConfigName = 'P2' OR
--        ConfigName = 'P3' OR
--        ConfigName = 'P4'
--    ); -- Fetch rows matching any of the specified patterns

--END
---- Step 3: Get data from the temporary table
--SELECT label,value FROM #TempLabelValue3 where status = 1;

---- Optional: Drop the temporary table
--DROP TABLE #TempLabelValue3;


--END
--else if (@TAB_NAME = 'CaseNomenclature')
--BEGIN
---- Step 1: Create a temporary table
--CREATE TABLE #TempLabelValue4 (
--    label NVARCHAR(100),
--    value NVARCHAR(100),
--	status BIT
--);

---- Step 2: Insert split values into the temporary table
--If NOT EXISTS (select 1 from unfyd_link_config where AccountId = @ACCOUNTID and Tab_Name = 'CaseNomenclature' and ConfigName = 'CaseNomenclature_Enabled' and Status = 0)
--BEGIN
--INSERT INTO #TempLabelValue4 (label, value, status)
--SELECT 
--    TRIM(value) AS label,          -- Map ConfigValue to Label
--    TRIM(ConfigName) AS value,     -- Map ConfigName to Value
--    CAST(Status AS BIT) AS status  -- Ensure Status is of type BIT
--FROM 
--    unfyd_link_config WITH (NOLOCK)
--CROSS APPLY 
--    STRING_SPLIT(ConfigValue, ',') -- Split ConfigValue into individual rows
--WHERE 
--    IsDeleted = 0 
--    AND ProcessId = @PROCESSID
--    AND Tab_Name = 'CaseNomenclature'
--	AND AccountId = @ACCOUNTID
--	AND ConfigName NOT LIKE '%CaseNomenclature_Enabled%'
--	AND ConfigName NOT LIKE '%Toggle';
--END
---- Step 3: Get data from the temporary table
--SELECT * FROM #TempLabelValue4;

---- Step 4: Drop the temporary table (if not needed further)
--DROP TABLE #TempLabelValue4;

--END
--ELSE IF (@TAB_NAME = 'CaseStatus')
--BEGIN
-- -- Step 1: Create a temporary table
--CREATE TABLE #TempLabelValue5 (
--    label NVARCHAR(100),
--    value NVARCHAR(100),
--    status BIT
--);
--If NOT EXISTS (select 1 from unfyd_link_config where AccountId = @ACCOUNTID and Tab_Name = 'CaseStatus' and ConfigName = 'CaseStatus_Enabled' and Status = 0)
--BEGIN 
---- Step 2: Insert split values into the temporary table
--INSERT INTO #TempLabelValue5 (label, value, status)
--SELECT 
--    TRIM(value) AS label,          -- Map ConfigValue to Label
--    TRIM(ConfigName) AS value,     -- Map ConfigName to Value
--    CAST(Status AS BIT) AS status  -- Ensure Status is of type BIT
--FROM 
--    unfyd_link_config WITH (NOLOCK)
--CROSS APPLY 
--    STRING_SPLIT(ConfigValue, ',') -- Split ConfigValue into individual rows
--WHERE 
--    IsDeleted = 0 
--    AND ProcessId = @PROCESSID
--    AND Tab_Name = 'CaseStatus'
--    AND AccountId = @ACCOUNTID
--    AND ConfigName NOT LIKE '%Toggle'
--    AND ConfigName NOT LIKE '%CaseStatus_Enabled%'

--END
---- Step 3: Get data from the temporary table
--SELECT label,value FROM #TempLabelValue5 where status = 1;

---- Optional: Drop the temporary table
--DROP TABLE #TempLabelValue5;


--END
--ELSE
--BEGIN
--select ConfigName, ConfigValue, Status from unfyd_link_config with(nolock) where AccountID = @ACCOUNTID and IsDeleted = 0 and ProcessId = @PROCESSID and Tab_Name = @TAB_NAME;
--END

       
--END 


IF(@FLAG='GETLINKCONFIG')                
BEGIN     

if (@TAB_NAME = 'Product')
BEGIN
-- Step 1: Create a temporary table
CREATE TABLE #TempLabelValue (
    label NVARCHAR(100),
    value NVARCHAR(100)
);

-- Step 2: Insert split values into the temporary table

INSERT INTO #TempLabelValue (label, value)
SELECT 
    ProductName AS label,
    ProductID AS value
FROM 
    Products WITH (NOLOCK)

WHERE 
    IsDeleted = 0 
	AND AccountId = @ACCOUNTID
	AND IsActive = 1 AND Status = 1;

-- Step 3: Get data from the temporary table
SELECT * FROM #TempLabelValue;

-- Step 4: Drop the temporary table (if not needed further)
DROP TABLE #TempLabelValue;

END
ELSE IF (@TAB_NAME = 'CaseProperties')
BEGIN
   -- Step 1: Create a temporary table
CREATE TABLE #TempLabelValue2 (
    label NVARCHAR(100),
    value NVARCHAR(MAX), -- Use NVARCHAR(MAX) to accommodate larger JSON data
    status BIT,
	sequence NVARCHAR(100)
);

IF NOT EXISTS (
    SELECT 1 
    FROM unfyd_link_config 
    WHERE AccountId = @ACCOUNTID 
      AND Tab_Name = 'CaseProperties' 
      AND ConfigName = 'CaseProperties_Enabled' 
      AND Status = 0
)
BEGIN
    -- Step 2: Insert split values into the temporary table
    INSERT INTO #TempLabelValue2 (label, value, status,sequence)
    SELECT 
        TRIM(ConfigName) AS label, -- Map ConfigName to Label
        CASE 
            WHEN ConfigValue IS NULL THEN NULL -- Handle NULL ConfigValue
            ELSE ConfigValue                  -- Directly use ConfigValue for JSON-like data
        END AS value,
        CAST(Status AS BIT) AS status, -- Ensure Status is of type BIT
		controltype AS sequence
    FROM 
        unfyd_link_config WITH (NOLOCK)
    WHERE 
        IsDeleted = 0 
        AND ProcessId = @PROCESSID
        AND Tab_Name = 'CaseProperties'
        AND AccountId = @ACCOUNTID
        AND ConfigName NOT LIKE '%Toggle'
        AND ConfigName NOT LIKE '%StartDate%' 
        AND ConfigName NOT LIKE '%EndDate%'
        AND ConfigName NOT LIKE '%CaseProperties_Enabled%'
		AND ConfigName NOT LIKE '%Accounts%'; -- Ensure both conditions are true
END

-- Step 3: Get data from the temporary table
SELECT * FROM #TempLabelValue2;

-- Optional: Drop the temporary table
DROP TABLE #TempLabelValue2;


END
ELSE IF (@TAB_NAME = 'CasePriority')
BEGIN
    CREATE TABLE #TempLabelValue3 (
        label NVARCHAR(100),
        value NVARCHAR(MAX),
        status BIT,
        sequence NVARCHAR(100)
    );

    INSERT INTO #TempLabelValue3 (label, value, status, sequence)
    SELECT 
        TRIM(PriorityName),
        Severity,
        CAST(IsActive AS BIT),
        NULL
    FROM Tbl_Priority WITH (NOLOCK)
    WHERE 
        IsDeleted = 0 AND 
        AccountId = @ACCOUNTID AND
        PriorityName NOT LIKE '%CasePriority_Enabled%'; -- Exclude this key here

    SELECT label, value FROM #TempLabelValue3 WHERE status = 1;

    DROP TABLE #TempLabelValue3;
END




else if (@TAB_NAME = 'CaseNomenclature')
BEGIN
-- Step 1: Create a temporary table
CREATE TABLE #TempLabelValue4 (
    label NVARCHAR(100),
    value NVARCHAR(100),
	status BIT
);

-- Step 2: Insert split values into the temporary table
If NOT EXISTS (select 1 from unfyd_link_config where AccountId = @ACCOUNTID and Tab_Name = 'CaseNomenclature' and ConfigName = 'CaseNomenclature_Enabled' and Status = 0)
BEGIN
INSERT INTO #TempLabelValue4 (label, value, status)
SELECT 
    TRIM(value) AS label,          -- Map ConfigValue to Label
    TRIM(ConfigName) AS value,     -- Map ConfigName to Value
    CAST(Status AS BIT) AS status  -- Ensure Status is of type BIT
FROM 
    unfyd_link_config WITH (NOLOCK)
CROSS APPLY 
    STRING_SPLIT(ConfigValue, ',') -- Split ConfigValue into individual rows
WHERE 
    IsDeleted = 0 
    AND ProcessId = @PROCESSID
    AND Tab_Name = 'CaseNomenclature'
	AND AccountId = @ACCOUNTID
	AND ConfigName NOT LIKE '%CaseNomenclature_Enabled%'
	AND ConfigName NOT LIKE '%Toggle';
END
-- Step 3: Get data from the temporary table
SELECT * FROM #TempLabelValue4;

-- Step 4: Drop the temporary table (if not needed further)
DROP TABLE #TempLabelValue4;

END
ELSE IF (@TAB_NAME = 'CaseStatus')
BEGIN
 -- Step 1: Create a temporary table
CREATE TABLE #TempLabelValue5 (
    label NVARCHAR(100),
    value NVARCHAR(100),
    status BIT
);
If NOT EXISTS (select 1 from unfyd_link_config where AccountId = @ACCOUNTID and Tab_Name = 'CaseStatus' and ConfigName = 'CaseStatus_Enabled' and Status = 0)
BEGIN 
-- Step 2: Insert split values into the temporary table
INSERT INTO #TempLabelValue5 (label, value, status)
SELECT 
    TRIM(value) AS label,          -- Map ConfigValue to Label
    TRIM(ConfigName) AS value,     -- Map ConfigName to Value
    CAST(Status AS BIT) AS status  -- Ensure Status is of type BIT
FROM 
    unfyd_link_config WITH (NOLOCK)
CROSS APPLY 
    STRING_SPLIT(ConfigValue, ',') -- Split ConfigValue into individual rows
WHERE 
    IsDeleted = 0 
    AND ProcessId = @PROCESSID
    AND Tab_Name = 'CaseStatus'
    AND AccountId = @ACCOUNTID
    AND ConfigName NOT LIKE '%Toggle'
    AND ConfigName NOT LIKE '%CaseStatus_Enabled%'

END
-- Step 3: Get data from the temporary table
SELECT label,value FROM #TempLabelValue5 where status = 1;

-- Optional: Drop the temporary table
DROP TABLE #TempLabelValue5;


END
ELSE
BEGIN
select ConfigName, ConfigValue, Status from unfyd_link_config with(nolock) where AccountID = @ACCOUNTID and IsDeleted = 0 and ProcessId = @PROCESSID and Tab_Name = @TAB_NAME;
END

       
END 




IF(@FLAG='GETLINKSTATUS')                
BEGIN  
declare @isStatusEnabled varchar(10) = null;
select @isStatusEnabled=StatusValue  from Tbl_Status with(nolock)  where AccountId=@ACCOUNTID  and StatusName='CaseStatus_Enabled'
if(ISNULL(@isStatusEnabled,'false')='true')
begin
select StatusName as [value],StatusValue as [label] from Tbl_Status with(nolock) 
where AccountId=@ACCOUNTID and 
StatusName not like 'CaseStatus_%' and IsActive=1 and StatusValue is not null 
end
END            
IF(@FLAG='DELETE')                
BEGIN                           
 --    
     SET @AUDITREFID = NEWID();
 
		 IF ISNULL(@Id,'') != ''
						BEGIN
							insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
							values('ConfigManager','DELETE','Soft Delete',Cast((SELECT * FROM unfyd_link_config WITH (NOLOCK) WHERE ID = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
							@IP,@BROWSERNAME,@BROWSERVERSION)
						END  
		Update unfyd_link_config set IsDeleted = 1,DeletedBy = @DELETEDBY,DeletedOn = GETDATE() where Id=@Id  

		SELECT 'Data deleted successfully' as result                
 --    END          
	-- ELSE
	--BEGIN
	--	Select 'Data does not exists' as result;
	--END
END 

IF(@FLAG='GET_TEMPLATES')  
BEGIN
	select @TEMPLATENAME = ConfigValue from unfyd_link_config with (nolock) where AccountID = @ACCOUNTID and Tab_Name = 'Templates' and ConfigName = 'TemplateArray'
	--print @TEMPLATENAME
	select * from unfyd_link_template_master with (nolock) where ProductId = 6 and TemplateName in (SELECT data FROM dbo.FN_SPLIT(@TEMPLATENAME, ','))
    and IsDeleted = 0 and Processid = @PROCESSID;
END

IF(@FLAG='GET_SLA')  
BEGIN
	select Id, SLANAME from unfyd_sla with (nolock) where ProductId = 6 and IsDeleted = 0 and Processid = @PROCESSID;
END


IF(@FLAG='LINK_INSERT')  
BEGIN
IF EXISTS (SELECT 1 FROM unfyd_link_config with (nolock) WHERE AccountID = @ACCOUNTID and IsDeleted = 0 and ConfigName = @CONFIGNAME and Tab_Name = @TAB_NAME)
BEGIN
    -- Update existing record based on AccountID
    UPDATE unfyd_link_config
    SET ConfigName = @CONFIGNAME,
        ConfigValue = @CONFIGVALUE,
        ControlType = @CONTROLTYPE,
        Status = @STATUS,
        ProcessId = @PROCESSID,
        ProductId = @PRODUCTID,
        ModifiedBy = @MODIFIEDBY,
        ModifiedOn = GETDATE(),
        PublicIP = @PUBLICIP,
        PrivateIP = @PRIVATEIP,
        BrowserName = @BROWSERNAME,
        BrowserVersion = @BROWSERVERSION
    WHERE AccountID = @ACCOUNTID and Tab_Name = @TAB_NAME and ConfigName = @CONFIGNAME;

    -- Set Audit ID and retrieve ID of the updated record
    SET @AUDITREFID = NEWID();
    SET @ID = (SELECT ID FROM unfyd_link_config with (nolock) WHERE AccountID = @ACCOUNTID and IsDeleted = 0 and ConfigName = @CONFIGNAME and Tab_Name = @TAB_NAME);

    -- Insert audit log for update action
    INSERT INTO unfyd_mst_audit 
    (
        ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion
    )
    VALUES 
    (
        'LinkConfigManager', 'UPDATE', 'Updated Value', 
        CAST((SELECT * FROM unfyd_link_config WITH (NOLOCK) WHERE ID = @ID FOR JSON PATH) AS TEXT), 
        @AUDITREFID, @MODIFIEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION
    );

    SELECT 'Data updated successfully' AS result, @ID AS Id;
END
ELSE
BEGIN
    -- Insert new record if AccountID does not exist
    INSERT INTO unfyd_link_config 
    (
        ConfigName, ConfigValue, ControlType, Status, ProcessId, ProductId, CreatedBy, CreatedOn, 
        IsDeleted, PublicIP, PrivateIP, BrowserName, BrowserVersion, AccountID, Tab_Name
    )
    VALUES 
    (
       @CONFIGNAME, @CONFIGVALUE, @CONTROLTYPE, @STATUS, @PROCESSID, @PRODUCTID, @CREATEDBY, 
        GETDATE(), 0, @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION, @ACCOUNTID, @TAB_NAME
    );

    -- Set Audit ID and retrieve ID of the newly inserted record
    SET @AUDITREFID = NEWID();
    SET @ID = SCOPE_IDENTITY();

    -- Insert audit log for insert action
    INSERT INTO unfyd_mst_audit 
    (
        ModuleName, ActionType, ActionValue, JsonData, RefID, ActionBy, ActionOn, PublicIP, PrivateIP, BrowserName, BrowserVersion
    )
    VALUES 
    (
        'LinkConfigManager', 'INSERT', 'New Value', 
        CAST((SELECT * FROM unfyd_link_config WITH (NOLOCK) WHERE ID = @ID FOR JSON PATH) AS TEXT), 
        @AUDITREFID, @CREATEDBY, GETDATE(), @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION
    );

    SELECT 'Data added successfully' AS result, @ID AS Id;
END;

END


END   
GO


