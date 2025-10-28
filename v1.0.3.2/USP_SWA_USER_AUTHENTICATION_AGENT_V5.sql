
GO

/****** Object:  StoredProcedure [dbo].[USP_SWA_USER_AUTHENTICATION_AGENT_V5]    Script Date: 18-09-2025 12:07:11 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


      
 --EXEC USP_SWA_USER_AUTHENTICATION_AGENT_V5  @UserName = 'faisal',@PASSWORD = 'GdXIsOXizmaM1dTVbMjoqA==';     
--[USP_SWA_USER_AUTHENTICATION_AGENT_V5] 'UnfydAgent1','LNkNCUtwG3j6dREdbzLXvg==';      
CREATE OR ALTER PROCEDURE [dbo].[USP_SWA_USER_AUTHENTICATION_AGENT_V5] @USERNAME AS NVARCHAR(50) = ''        
 ,@PASSWORD AS NVARCHAR(100) = ''        
AS        
BEGIN        
 DECLARE @currentCount INT        
 DECLARE @AvailableUser INT        
 DECLARE @IsLogedIn INT        
 DECLARE @totalAgentLoggedInCnt INT;        
 DECLARE @totalSupervisorLoggedInCnt INT;        
 DECLARE @P_ParentId INT        
 DECLARE @AGENTID INT      
 DECLARE @MAPPEDCHANNELJSON NVARCHAR(MAX) = ''

      
 set @AGENTID= (SELECT TOP 1 Id        
    FROM usermaster WITH (NOLOCK)        
    WHERE UserName =  @USERNAME      
     AND UserStatus = 1  )      
        
 SET @P_ParentId = (        
   SELECT Processid        
   FROM UserMaster WITH (NOLOCK)     
   WHERE UserName = @USERNAME        
    AND Password = @PASSWORD        
   )        
        
 PRINT @P_ParentId        
        
 --sets total [agents + supervisors] logged in count.                                  
 SELECT @currentCount = count(*)        
 FROM UserMaster WITH (NOLOCK)        
 WHERE IsloggedIn = 1        
  AND UserStatus = 1        
  AND ProfileId IN ('0'      
  ,'1'        
   ,'2'        
   ,'3'        
   )        
  AND Processid = @P_ParentId        
        
 PRINT @currentCount        
  PRINT 'test'      
 -- total agents logged in count                                  
 SELECT @totalAgentLoggedInCnt = count(RA.ID)        
 FROM UNFYD_TALK_REALTIME_AgentDetail RA WITH (NOLOCK)       
 LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON RA.agentid = UM.Id        
  AND RA.processes = UM.Processid        
 WHERE UM.IsloggedIn = 1        
  AND UM.UserStatus = 1        
  AND UM.ProfileId  IN ('0'      
  ,'1'        
   ,'2'        
   ,'3'        
   )      
  AND UM.Processid = @P_ParentId        
        
 -----------------------------------------------------------------------------------------------------------------            
 --total supervisor logged in count              
 SELECT @totalSupervisorLoggedInCnt = count(RA.ID)        
 FROM UNFYD_TALK_REALTIME_AgentDetail RA WITH (NOLOCK)        
 LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON RA.agentid = UM.Id        
  AND RA.processes = UM.Processid        
 WHERE UM.IsloggedIn = 1        
  AND UM.UserStatus = 1        
  AND UM.ProfileId  IN ('0'      
  ,'1'        
   ,'2'        
   ,'3'        
   )       
  AND UM.Processid = @P_ParentId        
        
 PRINT @totalAgentLoggedInCnt        
 PRINT 'test'      
        
 --sets current user logged in status                                   
 SELECT @IsLogedIn = count(*)        
 FROM UserMaster WITH (NOLOCK)        
 WHERE UserName = @USERNAME        
  AND Password = @PASSWORD        
  AND IsloggedIn = 1        
  AND UserStatus = 1        
  AND ProfileId  IN ('0'      
  ,'1'        
   ,'2'        
   ,'3'        
   )       
  AND Processid = @P_ParentId        
        
 PRINT @IsLogedIn        
       
        
 SELECT @AvailableUser = count(*)        
 FROM UserMaster WITH (NOLOCK)        
 WHERE UserName = @USERNAME        
  AND Password = @PASSWORD        
  AND UserStatus = 1        
       
  AND Processid = 1        
        
      
        
 ----------------------------get total [agents + supervisor] logged-in count, current agent logged in status,totalAgentLoggedInCnt,totalSupervisorLoggedInCnt [0]----------                                    
 SELECT @currentCount        
  ,@IsLogedIn        
  ,@totalAgentLoggedInCnt        
  ,@totalSupervisorLoggedInCnt        
        
 --------------------------------------------------------------------------------------------------                                    
      
  ----------------------------1 Represents a valid agent [1]------------------------------------------------                                    
  SELECT 1        
        
  --UPDATE [UserMaster]        
  --SET IsloggedIn = 1        
  --WHERE UserName = @USERNAME        
  -- AND UserStatus = 1        
  -- AND Password NOT IN (        
  --  SELECT TOP (1) ConfigValue        
  --  FROM adminconfiguration        
  --  WHERE ConfigName = 'DefaultPassword'        
  --  );        
  ------------------------------Mapped Channel Json --------------------------------------------------------------------------
  select @MAPPEDCHANNELJSON =
  (
 SELECT CM.Id,CM.ChannelName,CMAP.ChannelSourceId,CSMST.ChannelSourceNames ChannelSource,CMAP.InboundCapacity,
	CMAP.OutboundCapacity,CMAP.FullCapacity
  FROM unfyd_user_channelsource_map CMAP WITH (NOLOCK)       
  LEFT OUTER JOIN ChannelMaster CM WITH (NOLOCK) ON CMAP.channelid = CM.Id        
  LEFT OUTER JOIN UNFYD_TALK_CHANNELSOURCE_MST CSMST WITH (NOLOCK) ON CMAP.ChannelSourceId = CSMST.Id
  WHERE CSMST.ChannelSourceStatus = 1 and CMAP.userid = (        
    SELECT TOP 1 Id        
    FROM usermaster WITH (NOLOCK)       
    WHERE UserName = @USERNAME     
     AND UserStatus = 1 
    )  for json path)
  
  ----------------------------get usermaster data for agent section [2]------------------------------------------------                                    
 
  SELECT um.[Id] Id        
   ,concat(um.FirstName,' ',um.LastName) [FullName]      
   ,[UserName]      
   ,[Password]        
   ,[ProfileId]        
   ,[FirstName]        
   ,[LastName]        
   ,[EmployeeId]        
   ,[UserStatus]        
   ,[IsloggedIn]      
   ,[EmailId]
   ,[ContactNumber]      
   ,[ProfilePic] AS profile      
   ,pm.RoleId roletype
	,um.LanguageCode
   ,[avayaagentid]
   ,(select STRING_AGG(language,',') LanguageCode from UNFYD_TALK_LANG_MST LMST 
   where langcode in (select value from string_split(um.LanguageCode,','))) AS LanguageName
   ,(select( 
	select langcode,[language]  from UNFYD_TALK_LANG_MST LMST 
   where langcode in (select value from string_split(um.LanguageCode,',')) for json auto)) LanguageJson
   ,cloc.CCLocation
   ,SC.S2C_extension
   ,(        
    SELECT TOP (1) ConfigValue        
    FROM adminconfiguration WITH (NOLOCK)       
    WHERE ConfigName = 'DefaultPassword'        
    ) 'DefaultPassword'        
	,@MAPPEDCHANNELJSON MappedChannelJson
	,'['+AdditionalSetting+']' AdditionalSetting,AliasName
  FROM [UserMaster] um  WITH (NOLOCK)
      
  LEFT JOIN  unfyd_cc_location_user_map cmap WITH (NOLOCK) ON cmap.UserId = um.Id       
  LEFT JOIN  unfyd_cc_location cloc WITH (NOLOCK) ON cmap.CCLocationId = cloc.Id
  LEFT JOIN  SIPVoiceConfig SC WITH (NOLOCK) ON SC.AgentId = um.Id
  JOIN unfyd_user_product_mapping pm WITH (NOLOCK) ON um.Id = pm.UserId       
  LEFT OUTER JOIN unfyd_user_Department_mapping udm with(nolock) on um.id = udm.UserId
       
  WHERE UserName = @USERNAME        
   AND Password = @PASSWORD        
   AND UserStatus = 1 and Pm.RoleId in (2,3) and ISNULL(AdminAccess,'') = ''-- WHERE ProfileId = 2                     
      
        
  ----------------------------get process name and group section [3]---------------------------------------------------                    
  SELECT TOP 1 P.ProcessId AS 'ProcessId'        
   ,P.ProcessName AS 'ProcessName'        
  FROM ProcessMaster P WITH (NOLOCK)        
  INNER JOIN USERMASTER UM ON P.ProcessId = UM.ProcessId        
  WHERE Id = (        
    SELECT TOP 1 Id        
    FROM usermaster WITH (NOLOCK)       
    WHERE UserName = @USERNAME        
     AND UserStatus = 1        
    )        
        
  ----------------------------get password expiration date section [4]------------------------------------------------                                    
  SELECT convert(DATE, EXPIREDON) EXPIREDON        
  FROM passwordhistory WITH (NOLOCK)       
  WHERE id IN (        
    SELECT ID        
    FROM passwordhistory  WITH (NOLOCK)      
    WHERE CREATEDDATE = (        
      SELECT max(CREATEDDATE)        
      FROM passwordhistory WITH (NOLOCK)       
      WHERE USER_ID = (        
        SELECT id        
        FROM usermaster WITH (NOLOCK)       
        WHERE UserName = @USERNAME        
         AND UserStatus = 1        
        )        
      )        
    )        
        
  ------------------------------Get Queue Details for Agent [5]-------------------------------------------------------            
  SELECT DISTINCT ConfigName        
   ,ConfigValue        
  FROM AdminConfiguration WITH (NOLOCK)       
  WHERE ConfigName IN (        
    'QUEUEPATH-API-WRITE'        
    ,'QUEUEPATH-AGENT-READ'        
    ,'QUEUEPATH-SUPERVISOR-READ'        
    ,'AGENTRULEENGINEQPATH'        
    ,'QUEUEPATH-DBENGINE-READ'        
    )        
   AND ProcessId = 1        
        
  ----------------------------Get Conn Details for Agent [6]-----------------------------------------------------------            
  SELECT ConnectionString        
  FROM ProcessMaster WITH (NOLOCK)       
  WHERE ProcessId = @P_ParentId        
  ----------------------------Get Assigend Channels for Agent [7]-----------------------------------------------------------        
  SELECT DISTINCT upper(CM.ChannelName) AS 'MappedChannels'        
  FROM ChannelMapping CMAP WITH (NOLOCK)       
  LEFT OUTER JOIN ChannelMaster CM WITH (NOLOCK) ON CMAP.channelid = CM.Id        
  WHERE CMAP.userid = (        
    SELECT TOP 1 Id        
    FROM usermaster WITH (NOLOCK)       
    WHERE UserName = @USERNAME        
     AND UserStatus = 1        
    )        


  ----------------------------Get Assigend Capacity for Agent [8]-----------------------------------------------------------        
  SELECT Top 1 trim(ACM.ConfigValue) AS 'AgentCapacity'           
  FROM AgentConfigMapping ACM WITH (NOLOCK)       
  WHERE       
 ACM.MappingStatus = 1        
   AND ACM.AgentId = @AGENTID     
       
   ---------------------------Get Channel Source Mapping--------------------------------------------------    
   
   --SELECT DISTINCT(MST.ChannelSourceNames) AS 'ChannelSource',    
   --CM.ChannelName AS 'Channel' 
   --FROM UNFYD_TALK_CHANNELSOURCE_MST MST WITH (NOLOCK) INNER JOIN ChannelMaster CM WITH (NOLOCK) 
   --ON MST.ChannelId = CM.Id
   --RIGHT JOIN unfyd_user_channelsource_map MAP WITH (NOLOCK)
   --ON MAP.ChannelSourceId = MST.Id 
   --WHERE MAP.UserId = @AGENTID  
   --AND MST.ChannelSourceNames is not null

   SELECT DISTINCT(MST.ChannelSourceNames) AS 'ChannelSource',    
   CM.ChannelName AS 'Channel',UCC.ConfigValue ServiceProviderName 
   FROM UNFYD_TALK_CHANNELSOURCE_MST MST WITH (NOLOCK) INNER JOIN ChannelMaster CM WITH (NOLOCK) ON MST.ChannelId = CM.Id 
   RIGHT JOIN unfyd_user_channelsource_map MAP WITH (NOLOCK) ON MAP.ChannelSourceId = MST.Id 
   LEFT OUTER JOIN unfyd_channel_config UCC WITH (NOLOCK) ON MST.Id = UCC.ChannelSrcID 
   AND UCC.ConfigKey = case when CM.ChannelName = 'WhatsApp' then 'WhatsApp_Provider' when CM.ChannelName = 'Voice' then  'voiceServiceProvider' end
   WHERE MAP.UserId = @AGENTID    
   AND MST.ChannelSourceNames is not null
       
	   ------------------------------Mapped Channel Json --------------------------------------------------------------------------
  select 
  (SELECT CM.Id,CM.ChannelName       
  FROM ChannelMapping CMAP WITH (NOLOCK)       
  LEFT OUTER JOIN ChannelMaster CM WITH (NOLOCK) ON CMAP.channelid = CM.Id        
  WHERE CMAP.userid = (        
    SELECT TOP 1 Id        
    FROM usermaster WITH (NOLOCK)       
    WHERE UserName = @USERNAME      
     AND UserStatus = 1        
    )  for json auto) MappedChannelJson
	

END        
    
--    
--select * from ChannelMaster select * from unfyd_user_channelsource_map select * from UNFYD_TALK_CHANNELSOURCE_MST    
--update unfyd_user_channelsource_map set ChannelSourceId = 21 where Id = 2    
--EXEC USP_SWA_USER_AUTHENTICATION_AGENT_V5  @USERNAME='ameya', @PASSWORD='0WvFTcwEh7OSg48oxGXfQg=='; 
GO


