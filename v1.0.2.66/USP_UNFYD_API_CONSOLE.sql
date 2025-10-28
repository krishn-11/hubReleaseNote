


CREATE OR ALTER PROCEDURE [dbo].[usp_unfyd_api_console]                
@FLAG VARCHAR(50)='',                
@TYPE VARCHAR(20)='',       
@CATEGORY NVARCHAR(100)='',     
@SUBCATEGORY NVARCHAR(100)='',     
@MODULE NVARCHAR(100)='',  
@KEYNAME VARCHAR(100)='',  
@URL NVARCHAR(MAX)='', 
@REQUESTTYPE NVARCHAR(100)='',  
@HEADER NVARCHAR(250)='',  
@AUTHTOKEN NVARCHAR(350)='',  
@REQUESTFORMAT NVARCHAR(MAX)='',  
@SAMPLEREQUEST NVARCHAR(MAX)='',  
@SAMPLERESPONSE NVARCHAR(MAX)='',  
@PRODUCTID Int = NULL,  
@PROCESSID NVARCHAR(100) = NULL,  
@ISDELETED BIT = 0,  
@CREATEDBY nvarchar(20)=null,      
@MODIFIEDBY NVARCHAR(50)=null,      
@DELETEDBY NVARCHAR(50) = '',  
@ROUTINGORCHESTARTIONID INT = null,   
@PRIVATEIP nvarchar(100) = null,            
@PUBLICIP NVARCHAR(100) = NULL,  
@BROWSERNAME nvarchar(100) = '',  
@BROWSERVERSION nvarchar(100) = '',
@AGENTID nvarchar(max) = '',
@ACTION nvarchar(100) = null,   
@ID bigint =  NULL,
@DAYCOUNT int = NULL
,@FROMDATE   NVARCHAR(100) =  ''            
,@TODATE   NVARCHAR(100) =  ''    
,@FAILURESTATUS BIT =''
,@RESPONSETIME NVARCHAR(200)=''


AS                
BEGIN                
                
declare @Condition NVARCHAR(200)             
Declare @AuditRefId nvarchar(200)    
DECLARE @check varchar(25) = 'False';
      

DECLARE @FROMDT NVARCHAR(100)            
DECLARE @TODT NVARCHAR(100)     
SET @FROMDT = CONCAT('', CONVERT(nvarchar(100),cast(@FROMDATE as datetime)),'')            
SET @TODT = CONCAT('', CONVERT(nvarchar(100),cast(@TODATE as datetime)),'')      
                    
IF (@FLAG = 'INSERT')
BEGIN


    INSERT INTO unfyd_api_console2 (
        Type,
        Category,
        Subcategory,
        Module,
        KeyName,
        URL,
        RequestType,
        Header,
        AuthToken,
        RequestFormat,
        SampleRequest,
        SampleResponse,
        ProductId,
        ProcessId,
        IsDeleted,
        CreatedOn,
        CreatedBy,
        PublicIP,
        PrivateIp,
        BrowserName,
        BrowserVersion,
        Action,
        FailureStatus,
        ResponseTime,
		RoutingOrchestartionID
    )
    VALUES (
        @TYPE,
        @CATEGORY,
        @SUBCATEGORY,
        @MODULE,
        @KEYNAME,
        @URL,
        @REQUESTTYPE,
        @HEADER,
        @AUTHTOKEN,
        @REQUESTFORMAT,
        @SAMPLEREQUEST,
        @SAMPLERESPONSE,
        @PRODUCTID,
        @PROCESSID,
        0,
        GETDATE(),
        @CREATEDBY,
        @PUBLICIP,
        @PRIVATEIP,
        @BROWSERNAME,
        @BROWSERVERSION,
        @ACTION,
        @FAILURESTATUS,
        @RESPONSETIME,
		@ROUTINGORCHESTARTIONID 
    );
	SET @Id = SCOPE_IDENTITY();
--SELECT @ID AS [Id], 'Data added successfully' AS [result];
 	SELECT 'Data added successfully' AS result, @Id as Id from unfyd_api_console2  WITH (NOLOCK)  Where Id = @Id;  

END

IF (@FLAG = 'UPDATE')
BEGIN
    UPDATE unfyd_api_console2
    SET
        Type            = @TYPE,
        Category        = @CATEGORY,
        Subcategory     = @SUBCATEGORY,
        Module          = @MODULE,
        KeyName         = @KEYNAME,
        URL             = @URL,
        RequestType     = @REQUESTTYPE,
        Header          = @HEADER,
        AuthToken       = @AUTHTOKEN,
        RequestFormat   = @REQUESTFORMAT,
        SampleRequest   = @SAMPLEREQUEST,
        SampleResponse  = @SAMPLERESPONSE,
        PublicIP        = @PUBLICIP,
        PrivateIp       = @PRIVATEIP,
        BrowserName     = @BROWSERNAME,
        BrowserVersion  = @BROWSERVERSION,
        ModifiedOn      = GETDATE(),
        ModifiedBy      = @MODIFIEDBY,
        Action          = @ACTION,
        FailureStatus   = @FAILURESTATUS,
        ResponseTime    = @RESPONSETIME
		
    WHERE
        Id          = @ID
        AND ProductId = @PRODUCTID
        AND ProcessId = @PROCESSID;

    SELECT 'Data updated successfully' AS [result];
END

IF (@FLAG = 'EDIT')
BEGIN
    SELECT *
    FROM unfyd_api_console2 WITH (NOLOCK)
    WHERE Id = @ID;
END

IF (@FLAG = 'DELETE')
BEGIN
    UPDATE unfyd_api_console2
    SET
        IsDeleted  = 1,
        DeletedBy  = @DELETEDBY,
        DeletedOn  = GETDATE()
    WHERE Id = @ID;

    SELECT 'Data deleted successfully' AS [result];
END

IF (@FLAG = 'GET')
BEGIN
    SELECT  *
    FROM unfyd_api_console2 WITH (NOLOCK)
    WHERE
        --Action      = @ACTION
        --AND Category    = @CATEGORY
        --AND KeyName     = @KEYNAME
        --AND Module      = @MODULE
        --AND RequestType = @REQUESTTYPE
        --AND Type        = @TYPE
        --AND URL         = @URL;
		ProcessId = @PROCESSID AND
		CreatedBy = @CREATEDBY and 
		IsDeleted != 1 and
		Productid = @PRODUCTID and
		cast(CreatedOn as date) between cast(@FROMDATE as date) and cast(@TODATE as date) 
	order by id desc;
END
 

IF(@FLAG = 'ROUTING_ORCHESTARTION_EDIT')
	BEGIN
		select * from unfyd_api_console2 with(nolock) where RoutingOrchestartionID = @ROUTINGORCHESTARTIONID;
	END

END   

IF(@FLAG = 'ROUTING_ORCHESTARTION_UPDATE')
  BEGIN
	UPDATE unfyd_api_console2
    SET
        Type            = @TYPE,
        Category        = @CATEGORY,
        Subcategory     = @SUBCATEGORY,
        Module          = @MODULE,
        KeyName         = @KEYNAME,
        URL             = @URL,
        RequestType     = @REQUESTTYPE,
        Header          = @HEADER,
        AuthToken       = @AUTHTOKEN,
        RequestFormat   = @REQUESTFORMAT,
        SampleRequest   = @SAMPLEREQUEST,
        SampleResponse  = @SAMPLERESPONSE,
        PublicIP        = @PUBLICIP,
        PrivateIp       = @PRIVATEIP,
        BrowserName     = @BROWSERNAME,
        BrowserVersion  = @BROWSERVERSION,
        ModifiedOn      = GETDATE(),
        ModifiedBy      = @MODIFIEDBY,
        Action          = @ACTION,
        FailureStatus   = @FAILURESTATUS,
        ResponseTime    = @RESPONSETIME
		
    WHERE
        routingOrchestartionID= @ROUTINGORCHESTARTIONID
       

    SELECT 'Data updated successfully' AS [result];
  END
GO


