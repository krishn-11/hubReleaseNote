

CREATE OR ALTER PROCEDURE [dbo].[usp_unfyd_api_retry_config]                
  @FLAG           VARCHAR(50)     = '',
  @FROMDATE       NVARCHAR(100)   = '',
  @TODATE         NVARCHAR(100)   = '',
  @FAILURESTATUS  BIT             = 0,
  @RESPONSETIME   NVARCHAR(200)   = '',
  -- now make the rest optional:
  @CREATEDON      NVARCHAR(10)    = NULL,
  @ID             INT             = NULL,
  @Sequence       NVARCHAR(20)    = NULL,
  @Duration       NVARCHAR(10)    = NULL,
  @Action         NVARCHAR(50)    = NULL,
  @Message_Type   VARCHAR(50)     = NULL,
  @TemplateMsg    NVARCHAR(50)    = NULL,
  @TemplateBody   NVARCHAR(MAX)   = NULL,
  @CustomMsgBody  NVARCHAR(MAX)   = NULL,
  @ListRadio      VARCHAR(50)     = NULL,
  @ListHeader     NVARCHAR(500)   = NULL,
  @ListJSON       NVARCHAR(MAX)   = NULL,
  @ListFooter     NVARCHAR(500)   = NULL,
  @DELETEDBY      NVARCHAR(30)    = NULL,
  @RoutingOrchestartionID INT =NULL



AS                
BEGIN                
                
declare @Condition NVARCHAR(200)             
Declare @AuditRefId nvarchar(200)    
DECLARE @check varchar(25) = 'False';
      

DECLARE @FROMDT NVARCHAR(100)            
DECLARE @TODT NVARCHAR(100)     
SET @FROMDT = CONCAT('', CONVERT(nvarchar(100),cast(@FROMDATE as datetime)),'')            
SET @TODT = CONCAT('', CONVERT(nvarchar(100),cast(@TODATE as datetime)),'')      
                    
IF @FLAG = 'INSERT'
  BEGIN
    INSERT INTO unfyd_api_retry_config (
      CREATEDON,
      ID,
      Sequence,
      Duration,
      Action,
      Message_Type,
      TemplateMsg,
      TemplateBody,
      CustomMsgBody,
      ListRadio,
      ListHeader,
      ListJSON,
      ListFooter,RoutingOrchestartionID
    )
    VALUES (
      GETDATE(),
      @ID,
      @Sequence,
      @Duration,
      @Action,
      @Message_Type,
      @TemplateMsg,
      @TemplateBody,
      @CustomMsgBody,
      @ListRadio,
      @ListHeader,
      @ListJSON,
      @ListFooter,@RoutingOrchestartionID
    );

    SELECT 'Data added successfully' AS result;
  END
IF (@FLAG = 'UPDATE')
BEGIN
    UPDATE unfyd_api_retry_config
    SET
        Sequence      = @SEQUENCE,
        Duration      = @DURATION,
        ACTION        = @ACTION,
        Message_Type  = @MESSAGE_TYPE,
        TemplateMsg   = @TEMPLATEMSG,
        Templatebody  = @TEMPLATEBODY,
        CustomMsgBody = @CUSTOMMSGBODY,
        ListRadio     = @LISTRADIO,
        ListHeader    = @LISTHEADER,
        ListJSON      = @LISTJSON,
        ListFooter    = @LISTFOOTER
    WHERE
        SrNo = @ID;

    SELECT 'Data updated successfully' AS [result];
END


IF (@FLAG = 'EDIT')
BEGIN
    --SELECT
    --    SrNo,
    --    CREATEDON,
    --    ID,
    --    Sequence,
    --    Duration,
    --    ACTION      AS [Action],
    --    Message_Type,
    --    TemplateMsg,
    --    Templatebody,
    --    CustomMsgBody,
    --    ListRadio,
    --    ListHeader,
    --    ListJSON,
    --    ListFooter
    --FROM unfyd_api_retry_config WITH (NOLOCK)
    --WHERE ID = @ID;

    --RETURN;
	SELECT *
    FROM unfyd_api_retry_config WITH (NOLOCK)
    WHERE Id = @ID;
END

IF (@FLAG = 'DELETE')
BEGIN
    UPDATE unfyd_api_retry_config
	SET
		IsDeleted  = 1,
		DeletedBy  = @DELETEDBY,
		DeletedOn  = GETDATE()
	WHERE Id = @ID;

    SELECT 'Data deleted successfully' AS [result];
    RETURN;
END

IF (@FLAG = 'GET')
BEGIN
    SELECT
        SrNo,
        CREATEDON,
        ID,
        Sequence,
        Duration,
        ACTION      AS [Action],
        Message_Type,
        TemplateMsg,
        Templatebody,
        CustomMsgBody,
        ListRadio,
        ListHeader,
        ListJSON,
        ListFooter
    FROM unfyd_api_retry_config WITH (NOLOCK)
	WHERE IsDeleted != 1 and
	cast(CreatedOn as date) between cast(@FROMDATE as date) and cast(@TODATE as date);
END 
	


IF(@FLAG = 'ROUTING_ORCHESTARTION_EDIT')
	BEGIN
		select * from unfyd_api_retry_config where RoutingOrchestartionID = @RoutingOrchestartionID
	END



IF (@FLAG = 'ROUTING_ORCHESTARTION_UPDATE')
BEGIN
  
    DELETE FROM unfyd_api_retry_config 
    WHERE RoutingOrchestartionID = @RoutingOrchestartionID;

    INSERT INTO unfyd_api_retry_config (
      CREATEDON,
      ID,
      Sequence,
      Duration,
      Action,
      Message_Type,
      TemplateMsg,
      TemplateBody,
      CustomMsgBody,
      ListRadio,
      ListHeader,
      ListJSON,
      ListFooter,
      RoutingOrchestartionID
    )
    VALUES (
      GETDATE(),
      @ID,
      @Sequence,
      @Duration,
      @Action,
      @Message_Type,
      @TemplateMsg,
      @TemplateBody,
      @CustomMsgBody,
      @ListRadio,
      @ListHeader,
      @ListJSON,
      @ListFooter,
      @RoutingOrchestartionID
    );

    SELECT 'Data updated successfully' AS result;
END

IF (@FLAG = 'DELETE_BY_ROUTING_ORCHESTARTION_ID')
BEGIN
    DELETE FROM unfyd_api_retry_config WHERE RoutingOrchestartionID = @RoutingOrchestartionID
    
   
END


END
GO


