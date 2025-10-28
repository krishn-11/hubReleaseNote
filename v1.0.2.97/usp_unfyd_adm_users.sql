


CREATE OR ALTER PROC [dbo].[usp_unfyd_adm_users]
@FLAG VARCHAR(50) = ''
,@EMPLOYEEID NVARCHAR(50) = ''
,@MODIFIEDBY NVARCHAR(50) = ''
,@AGENTID NVARCHAR(50) = ''
,@USERNAME NVARCHAR(50) = ''
,@PASSWORD NVARCHAR(200) = ''
,@FIRSTNAME NVARCHAR(100) = ''
,@LASTNAME NVARCHAR(100) = ''
,@PROFILEID NVARCHAR(50) = ''
,@CAPACITY NVARCHAR(50) = ''
,@PROCESSID NVARCHAR(max) = ''
,@CREATEDBY NVARCHAR(50) = ''
,@PORT NVARCHAR(50) = ''
,@EMAILID NVARCHAR(100) = ''
,@ID INT = 0
,@SCOPEID INT = 0
,@SKILLSMAP NVARCHAR(max) = ''
,@GROUPID NVARCHAR(max) = ''
,@CHANNELID NVARCHAR(max) = ''
,@CHANNELSOURCEID NVARCHAR(max) = ''
,@ALLOWOUTBOUND NVARCHAR(50) = ''
,@CHANNELWISECAPACITY NVARCHAR(MAX) = ''
,@PROFILETYPEID NVARCHAR(50)=''
,@CONTACTNUMBER NVARCHAR(100) = ''
,@PRODUCTID NVARCHAR(400) = ''
,@LANGUAGECODE NVARCHAR(max) = ''
,@CCLOCATIONID NVARCHAR(200) = ''
,@BU NVARCHAR(max) = ''
,@ISUSERCREATIONBYBU INT = 0
,@IP NVARCHAR(50) = ''
,@PUBLICIP nvarchar(100)=''
,@ISDELETED BIT = 0
,@DELETEDBY NVARCHAR(50) = ''
,@BROWSERNAME nvarchar(100) = ''
,@BROWSERVERSION nvarchar(100) = ''
,@PROFILEPIC NVARCHAR(MAX) = ''
,@RMID BIGINT = NULL
,@ALIASNAME nvarchar(100) = '',
@USERSTATUS bit = '',
@ISLOGGEDIN int = '',
@UNIQUEUSERID nvarchar(100) = '',
@PRIMARYBACKUPID bigint = '',
@SECONDARYBACKUPID bigint = '',
@TERTIARYBACKUPID bigint = '',
@ISFIRSTTIMELOGIN int = '',
@ISRESETPASSWORD int = '',
@PROFILETYPE int = '',
@PROFILESUBTYPE int = '',
@CONTACTID nvarchar(100) = '',
@PRIVATEIP nvarchar(100) = '',
@COUNTRYCODE nvarchar(10)=  '',
@CRMID nvarchar(500) = '',
@TIMEZONE nvarchar(500) = '',
@STARTTIME nvarchar(500)=  '',
@ENDTIME nvarchar(500)=  '',
@DESIGNATION nvarchar(500)=  '',
@SUBLOCATIONID nvarchar(500)=  '',
@SUBSUBLOCATIONID nvarchar(500)=  '',
@REPORTINGMGR nvarchar(500)=  '',
@EnableChannelwiseCapacity bit=  '',
@INBOUND INT = NULL,
@OUTBOUND INT = NULL,
@FULLCAPACITY BIT = NULL,
@MULTIID NVARCHAR(MAX) = '',
@RMUSERID BIGINT = NULL,
@CHANNELJSON NVARCHAR(MAX) = '',
@CHANNELSRCJSON NVARCHAR(MAX) = '',
@LANGJSON nvarchar(max)='',
@AdditionalSetting nvarchar(Max) = '',
@DEPARTMENTID nvarchar(Max) = '',
@ORGANISATIONID nvarchar(100)='',
@LID INT = '',
@SHIFTID nvarchar(100)='',
@ADAUTH BIT = 0,
@ZONEID BIGINT =NULL,
@AREAID BIGINT=NULL,
@STATEID BIGINT =NULL,
@CITYID BIGINT=NULL,
@REGIONID BIGINT =NULL,
@BRANCHID BIGINT=NULL,
@ROLEID INT= NULL,
@ACCESSCONTROL NVARCHAR(100)= NULL,
@ACCOUNTID NVARCHAR(100)= NULL,
@ACCOUNTNAME NVARCHAR(100)= NULL
,@CREATEDUSER NVARCHAR(50) = NULL
,@MODIFIEDUSER NVARCHAR(50) = NULL
,@UNIQUEID NVARCHAR(50) = NULL
,@TYPE NVARCHAR(50) = NULL
,@DELETEBYUSER NVARCHAR(50) = NULL
,@JSON NVARCHAR(MAX) = NULL
,@CHANNELNAME VARCHAR(50)=NULL
,@CHANNELSOURCENAME VARCHAR(100)=NULL
,@SKILLS VARCHAR(100) = NULL
,@SKILLSIDS VARCHAR(100) = NULL
,@LOBID int = null
,@SEEKPROCESSID int =null
,@MPIN nvarchar(50) =null

AS
BEGIN
DECLARE @DID NVARCHAR(20)
DECLARE @Condition NVARCHAR(200)
DECLARE @AUDITREFID UNIQUEIDENTIFIER
DECLARE @RETID NVARCHAR(50)
DECLARE @AGENTID1 BIGINT
DECLARE @cnt INT
DECLARE @MaxIncorrectPasswordAttempt INT
--DECLARE @EnableChannelwiseCapacity bit = 0;

--IF(@CHANNELWISECAPACITY = '') BEGIN set @EnableChannelwiseCapacity = 0 END 
--ELSE BEGIN set @EnableChannelwiseCapacity = 1 END;
--IF ISNULL(@LANGUAGECODE,'') = '' BEGIN set @LANGUAGECODE = 'en' END;
--IF ISNULL(@LANGUAGECODE,'') = '' OR @LANGUAGECODE = 'en' BEGIN 
--SELECT @LANGUAGECODE=Id from UNFYD_TALK_LANG_MST where langcode = 'en' END

	BEGIN TRANSACTION;
	SAVE TRANSACTION UserMaster;
	BEGIN TRY
		IF (@FLAG = 'INSERTUSER')
		BEGIN
			IF NOT EXISTS (
					SELECT 1
					FROM UserMaster WITH (NOLOCK)
					WHERE (
							UserName = @UserName
							)
						AND UserStatus = 1
						--AND Processid = @PROCESSID
					)
			BEGIN
				--IF ISNULL(@LANGUAGECODE,'') = '' BEGIN SELECT @LANGUAGECODE=Id from UNFYD_TALK_LANG_MST where langcode = 'en' END

				INSERT INTO UserMaster (Username,[Password],FirstName,LastName,EmployeeID,EmailId,IP,Port,UserStatus,ProfileId,CreatedBy,CreatedOn,
				Processid,ProfileType,ContactNumber,LanguageCode,EnableChannelwiseCapacity,IsloggedIn,ProfilePic,IsDeleted,PublicIP,PrivateIP,BrowserName,BrowserVersion)
				VALUES (RTRIM(LTRIM(@USERNAME)),'Ccnq4M2iGEPPoqW5jCvrIg==',RTRIM(LTRIM(@FIRSTNAME)),RTRIM(LTRIM(@LASTNAME)),RTRIM(LTRIM(@EMPLOYEEID)),@EMAILID,@IP,
				@PORT,1,@PROFILEID,@CREATEDBY,getdate(),@PROCESSID,@PROFILETYPEID,@CONTACTNUMBER,@LANGUAGECODE,@EnableChannelwiseCapacity,0,@PROFILEPIC,0,@PUBLICIP,@IP,@BROWSERNAME,@BROWSERVERSION)

				SELECT @AGENTID1 = SCOPE_IDENTITY()
				PRINT @AGENTID1

				--SkillMapping
				INSERT INTO AgentSkillMapping(AgentId,SkillId,MappingStatus,CreatedBy,CreatedOn,IsDeleted,BrowserName,BrowserVersion)
				SELECT @AGENTID1,Data,1,@CREATEDBY,getdate(),0,@BROWSERNAME,@BROWSERVERSION FROM [dbo].[FN_SPLIT](@SKILLSMAP, ',')

				--GroupMapping
				IF (ISNULL(@GROUPID,'') != '')
				BEGIN
					INSERT INTO GroupMapping (userid,Groupid,activestatus,createdby,createdon,IsDeleted,BrowserName,BrowserVersion)
					SELECT @AGENTID1,Data,1,@CREATEDBY,getdate(),0,@BROWSERNAME,@BROWSERVERSION FROM [dbo].[FN_SPLIT](@GROUPID, ',')
				END

				--ChannelMapping/ChannelwiseCapacity 
				declare @count int
				declare @row int 
				set @row = 1;
				--IF (@CHANNELWISECAPACITY != '') 
				--BEGIN
				--select @count= count(1) from  dbo.FN_SPLIT(@CHANNELWISECAPACITY,'^')
				--while(@row <= @count)
				--begin
				--	declare @channel int
				--	declare @inbound int
				--	declare @outbound int
				--	declare @fullcapacity bit

				--	select top(1)  @channel= Data from dbo.FN_SPLIT(
				--	(select Data from  dbo.FN_SPLIT(@CHANNELWISECAPACITY,'^') where id=@row),'|') where id=1

				--	select top(1)  @inbound= Data from dbo.FN_SPLIT(
				--	(select Data from  dbo.FN_SPLIT(@CHANNELWISECAPACITY,'^') where id=@row),'|') where id=2

				--	select top(1)  @outbound= Data from dbo.FN_SPLIT(
				--	(select Data from  dbo.FN_SPLIT(@CHANNELWISECAPACITY,'^') where id=@row),'|') where id=3

				--	select top(1)  @fullcapacity= Data from dbo.FN_SPLIT(
				--	(select Data from  dbo.FN_SPLIT(@CHANNELWISECAPACITY,'^') where id=@row),'|') where id=4


				--	INSERT INTO ChannelMapping (userid,channelid,activestatus,CreatedBy,CreatedOn,InboundCapacity,OutboundCapacity,fullcapacity,
				--	IsDeleted,BrowserName,BrowserVersion)
				--	SELECT @AGENTID1,@channel,1,@CREATEDBY,getdate(),@inbound,@outbound,@fullcapacity,0,@BROWSERNAME,@BROWSERVERSION
					
				--set @row=@row+1;
				--end
				--END
				--ELSE
				--BEGIN
				--	INSERT INTO ChannelMapping (userid,channelid,activestatus,CreatedBy,CreatedOn,IsDeleted,BrowserName,BrowserVersion)
				--	SELECT @AGENTID1,Data,1,@CREATEDBY,getdate(),@ISDELETED,@BROWSERNAME,@BROWSERVERSION from dbo.FN_SPLIT(@CHANNELID,',')
				--END

				--Capacity
				INSERT INTO agentconfigmapping (agentid,configid,configvalue,mappingstatus,createdby,createdon,IsDeleted,BrowserName,BrowserVersion)
				SELECT Cast(@AGENTID1 AS INT),
				--CASE WHEN b.configname = 'Capacity' THEN b.id WHEN b.configname = 'OB Allowed' THEN b.id
				--ELSE '0' END AS ConfigID
				'' ConfigID,
				--,CASE WHEN b.configname = 'Capacity' THEN RTRIM(LTRIM(@Capacity)) WHEN b.configname = 'OB Allowed' THEN @ALLOWOUTBOUND
				--ELSE '0' END AS ConfigValue
				'' ConfigValue
				,1 ,@CREATEDBY ,Getdate(),0,@BROWSERNAME,@BROWSERVERSION
				--FROM adminconfiguration b
				--WHERE b.ProcessId = @PROCESSID AND b.configname IN ('Capacity','OB Allowed')

				INSERT INTO passwordhistory (password,createddate,createdby,expiredon,loginAttempt,[user_id],IsDeleted,BrowserName,BrowserVersion)
				VALUES (@PASSWORD,getdate(),'1',getdate() + 365 ,0 ,@AGENTID1,0,@BROWSERNAME,@BROWSERVERSION)

				-- Product
				IF (ISNULL(@PRODUCTID, '') <> '')
				BEGIN
					INSERT INTO [dbo].[UNFYD_PRODUCTS_USERMAPPING] ([ProcessId],[UserId],[UnfydProductId],[CreatedBy],[CreatedDate],IsDeleted,BrowserName,BrowserVersion)
					SELECT @PROCESSID,@AGENTID1,Data,@CREATEDBY,GETDATE(),0,@BROWSERNAME,@BROWSERVERSION FROM FN_SPLIT(@PRODUCTID, ',')
				END

				--Location
				IF ISNULL(@CCLOCATIONID,'0') != '0' AND @CCLOCATIONID != 'null'
				BEGIN
					INSERT INTO [dbo].[UNFYD_TALK_USERLOCATIONMAP] ([UserId],[LocationId],[CreatedBy],[CreatedOn],IsDeleted,BrowserName,BrowserVersion)
					VALUES (@AGENTID1,@CCLOCATIONID,@CREATEDBY,GETDATE(),0,@BROWSERNAME,@BROWSERVERSION)
				END

				--RM
				IF ISNULL(@RMID,'') != ''
				BEGIN
					INSERT INTO [unfyd_reportingmgr](UserId,ReportingMgr,CreatedBy,CreatedOn,IsDeleted,PublicIP,PrivateIP,BrowserName,BrowserVersion)
					VALUES(@AGENTID1,@RMID,@CREATEDBY,GETDATE(),0,@PUBLICIP,@IP,@BROWSERNAME,@BROWSERVERSION)
				END

				SELECT 'User name ' + @UserName + ' added successfully' AS 'result'
					,1 AS STATUS
					,@AGENTID1 AS AgentId 

				IF (@ISUSERCREATIONBYBU != 1)
				BEGIN
					-- Get User Details
					SELECT FirstName + ' ' + LastName [FullName],EmailId,UserName,[Password] Password,ProfileId,UM.Processid,ISNULL(RTRIM(LTRIM(ACM.ConfigValue)), 0) [Capacity]
					FROM UserMaster UM WITH (NOLOCK) INNER JOIN AgentConfigMapping ACM WITH (NOLOCK) ON UM.Id = ACM.AgentId WHERE UM.Id = @AGENTID1;

					-- Get Product Details
					SELECT UP.Id,UP.ProductName,UPP.LinkURL,UPP.CAI_URL FROM UNFYD_PRODUCTS_PROCESSMAPPING UPP WITH (NOLOCK)
					INNER JOIN UNFYD_PRODUCTS UP WITH (NOLOCK) ON UPP.UnfydProductId = up.Id
					WHERE UnfydProductId IN (SELECT UnfydProductId FROM UNFYD_PRODUCTS_USERMAPPING UPP WITH (NOLOCK) WHERE UPP.UserId = @AGENTID1)
					AND ProcessId = @PROCESSID
					
				END
			END
			ELSE
			BEGIN
				SELECT 'User name ' + @UserName + '  already exists' AS 'result'
					,0 AS STATUS
			END
		END

		IF (@FLAG = 'GETALLUSERS')
		BEGIN

			select @PRODUCTID = Id from UNFYD_PRODUCTS WITH (NOLOCK) where ProductName = 'HUB ADMIN'

			SELECT UPM.UserId,
			CASE WHEN MAX(CAST(UPM.IsLock AS INT)) = 1 THEN 'Locked' ELSE 'Active' END AS Status into #tblAccLock
			FROM UserMaster UM WITH (NOLOCK) INNER JOIN unfyd_user_product_mapping UPM WITH (NOLOCK) ON UM.Id = UPM.UserId 
			WHERE UM.Processid = @PROCESSID
			GROUP BY UPM.UserId

			select userid,max(logindatetime) logindatetime into #unfyd_user_session from unfyd_user_session group by userid


			SELECT '' [Sr.no],UM.Id as Actionable
				,um.Id
				,um.FirstName as [First Name]
				,um.LastName as [Last Name]
				,um.UserName as [Username]
				,um.AliasName as [Alias Name]
				,um.EmailId as [Email Id]
				,um.ContactNumber as [Contact Number]
				,um.LanguageCode as [Language Code]
				,um.EmployeeId as [Employee Id]
				,um.timezone as [Time Zone]
			   ,CASE  WHEN um.IsloggedIn = 1 OR ISNULL(US.UserId,'') != ''  THEN 'Logged In' ELSE 'Logged Out' END AS [Login Status]
				,UC.UserName AS 'Created By'
				,dbo.[unfyd_fn_adm_getdatetime](um.CreatedOn,@PROCESSID,@PRODUCTID) 'Created On'
				,UN.UserName AS 'Modified By'                             
				,dbo.[unfyd_fn_adm_getdatetime](um.ModifiedOn,@PROCESSID,@PRODUCTID) 'Modified On'
				,AL.Status [Account Status]
			,isnull((
							SELECT dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName)
							FROM ChannelMapping CMap WITH (NOLOCK)
							JOIN ChannelMaster CM WITH (NOLOCK) ON CMap.channelid = CM.Id
							WHERE CMap.userid = um.Id
							FOR XML PATH('')
							), '') AS [Channel]
			,isnull(stuff((
							SELECT ', ' + GrpMst.GroupName
							FROM GroupMapping GrpMap WITH (NOLOCK)
							JOIN Group_Master GrpMst WITH (NOLOCK) ON GrpMap.Groupid = GrpMst.GroupID
							WHERE GrpMap.userid = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [User Groups]
			
			,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN SkillName IS NULL
										THEN ''
									ELSE SkillName
									END
							FROM AgentSkillMapping A WITH (NOLOCK)
							JOIN SkillMaster WITH (NOLOCK) ON SkillId = SkillMaster.Id
							WHERE A.AgentId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS Skill
				,isnull(STUFF((
							SELECT distinct ', ' + CASE 
									WHEN [Name] IS NULL
										THEN ''
									ELSE [Name]
									END
							FROM unfyd_user_product_mapping A WITH (NOLOCK)
							JOIN ProfileMaster B WITH (NOLOCK) ON A.RoleId = B.Id
							WHERE A.UserId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Role]
			FROM USERMASTER UM  WITH (NOLOCK)
			LEFT OUTER JOIN USERMASTER UC WITH (NOLOCK) ON UM.CreatedBy = UC.ID
			LEFT OUTER JOIN USERMASTER UN WITH (NOLOCK) ON UM.ModifiedBy = UN.Id
			LEFT OUTER JOIN #unfyd_user_session US WITH (NOLOCK) ON UM.ID = US.userid
			LEFT OUTER JOIN #tblAccLock AL WITH(NOLOCK) ON UM.Id = AL.UserId
			WHERE UM.UserStatus = 1
				--AND UM.Id != @AGENTID
				AND UM.UserName != 'unfyd-admin'
				AND UM.ProcessId = @PROCESSID
			ORDER BY Um.CreatedOn DESC
		END

        IF @FLAG = 'GET_USERDETAILS_BY_USERNAME'
		BEGIN
			 Select * from UserMaster with(nolock) where UserName = @USERNAME AND UserStatus = 1;
		END

--IF (@FLAG = 'GETALLUSERS_EXPORT')
--		BEGIN
--		select @PRODUCTID = Id from UNFYD_PRODUCTS where ProductName = 'HUB ADMIN'


--			SELECT @MaxIncorrectPasswordAttempt = ConfigValue FROM AdminConfiguration WHERE ConfigName = 'IncorrectAttemptRequiredToLockUser' AND ProcessId = @PROCESSID;

--			WITH cte (agentid,Created_DateTime,Id)
--			AS (
--				SELECT AgentID,MAX(Created_DateTime) AS Created_DateTime,MAX(Id)
--				FROM USER_DISABLE_TRACKING WHERE isactive = 0 GROUP BY AgentID
--				),
--				cte1 ([user_id],createddate,Id,loginAttempt)
--			AS (
--				SELECT ph.[user_id],ph.createddate AS Created_DateTime,ph.Id,ph.loginAttempt FROM passwordhistory ph inner join
--				(select max(createddate) createddate,[user_id] from passwordhistory WHERE loginAttempt >= @MaxIncorrectPasswordAttempt group by user_id) tab
--				on ph.createddate = tab.createddate and ph.user_id = tab.user_id)


--			SELECT ROW_NUMBER() OVER (ORDER BY um.Id DESC) [Sr No] --,UM.Id as Actionable
--			--,case when UM.Isloggedin = 1 then 'true' else 'false' end as 
--			--[Logged In]
--				--um.Id
				
--				,um.FirstName as [First Name]
--				,um.LastName as [Last Name]
--				,um.UserName as [Username]
--				,um.AliasName as [Alias Name]
--				,um.EmailId as [Email Id]
--				,um.ContactNumber as [Contact Number]
--				,um.LanguageCode as [Language Code]
--				,um.EmployeeId as [Employee Id]
--				,um.timezone as [Time Zone]
--				--,um.starttime as [Start Time]
--				--,um.endtime as [End Time]
--				--,um.IsloggedIn
--			   ,CASE  WHEN um.IsloggedIn = 1 --OR ISNULL(US.UserId,'') != ''  
--			   THEN 'Logged In'
--			   ELSE 'Logged Out' END AS [Login Status]
--				--,pm.Name  as [Role]
--				--,PM1.SubType  [Profile Type]
--				--,CASE  WHEN um.UserStatus = 1 THEN 'Active' ELSE 'Inactive' END [Status]

--				--,UC.UserName AS 'Created By'
--				--,dbo.fngetdateTimeformat(um.CreatedOn) AS 'Created On'
--				--,UN.UserName AS 'Modified By'                                                                                             
--				--,dbo.fngetdateTimeformat(um.ModifiedOn) AS 'Modified On'



--				,UC.UserName AS 'Created By'
--				,dbo.[unfyd_fn_adm_getdatetime](um.CreatedOn,@PROCESSID,@PRODUCTID) 'Created On'

--				,UN.UserName AS 'Modified By'                                                                                             
--				,dbo.[unfyd_fn_adm_getdatetime](um.ModifiedOn,@PROCESSID,@PRODUCTID) 'Modified On'








--				--,um.ContactNumber [Contact Number]
--				--,CASE  WHEN CTE.ID != 0 THEN CTE.ID ELSE '0' END AS [LockedAgent]
--				--,CASE  WHEN CTE.ID != 0 THEN 'Active' ELSE 'Locked' END AS [Account Status]
--				,CASE  WHEN cte1.ID != 0 THEN 'Locked' ELSE 'Active' END AS [Account Status]

--				--,CASE  WHEN cast(cte1.loginAttempt AS INT) >= @MaxIncorrectPasswordAttempt THEN cte1.id ELSE '0' END AS [Blocked User]
--				--,CASE  WHEN (cast(isnull(cte1.loginAttempt, 0) AS INT) > @MaxIncorrectPasswordAttempt AND isnull(CTE.ID, 0) != 0) THEN 'User is locked due to idle behavior and attempt of wrong password.'
--	   --  			   WHEN (cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt AND isnull(CTE.ID, 0) = 0) THEN 'User is enabled.'
--				--	   WHEN (cast(isnull(cte1.loginAttempt, 0) AS INT) >= @MaxIncorrectPasswordAttempt AND isnull(CTE.ID, 0) = 0) THEN 'Agent is locked due to attempt exceed of wrong passowrd.'
--				--	   WHEN (cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt AND isnull(CTE.ID, 0) != 0) THEN 'Agent is locked due to idle behavior.'
--				--ELSE 'User is enabled.' END AS [Blocked Reason]
--				--,UM.LanguageCode [Language Code]
--				,isnull(stuff((
--							SELECT ', ' + CM.ChannelName
--							FROM ChannelMapping CMap
--							JOIN ChannelMaster CM ON CMap.channelid = CM.Id
--							WHERE CMap.userid = um.Id
--							FOR XML PATH('')
--							), 1, 1, ''), '') AS [Channel]
--			,isnull(stuff((
--							SELECT ', ' + GrpMst.GroupName
--							FROM GroupMapping GrpMap
--							JOIN Group_Master GrpMst ON GrpMap.Groupid = GrpMst.GroupID
--							WHERE GrpMap.userid =  cast(um.Id as nvarchar(10))
--							FOR XML PATH('')
--							), 1, 1, ''), '') AS [User Groups]
			
--			,isnull(STUFF((
--							SELECT ', ' + CASE 
--									WHEN SkillName IS NULL
--										THEN ''
--									ELSE SkillName
--									END
--							FROM AgentSkillMapping A
--							JOIN SkillMaster ON SkillId = SkillMaster.Id
--							WHERE A.AgentId = um.Id
--							FOR XML PATH('')
--							), 1, 1, ''), '') AS Skill
--				,isnull(STUFF((
--							SELECT ', ' + CASE 
--									WHEN [Name] IS NULL
--										THEN ''
--									ELSE [Name]
--									END
--							FROM unfyd_user_product_mapping A
--							JOIN ProfileMaster B ON A.RoleId = B.Id
--							WHERE A.UserId = um.Id
--							FOR XML PATH('')
--							), 1, 1, ''), '') AS [Role]
				
--				--,isnull(stuff((
--				--			SELECT ', ' + UP.ProductName
--				--			FROM UNFYD_PRODUCTS_USERMAPPING UPM
--				--			JOIN UNFYD_PRODUCTS UP ON UPM.UnfydProductId = UP.Id
--				--			WHERE UPM.userid = um.Id
--				--			FOR XML PATH('')
--				--			), 1, 1, ''), '') AS [Product]
--				--,ISNULL(LD.LocationName,'') [Location]
--			FROM USERMASTER UM
--			LEFT OUTER JOIN PROFILEMASTER PM ON UM.PROFILEID = PM.ID
--			--LEFT OUTER JOIN unfyd_role_subtype PM1 ON UM.ProfileType = PM1.ID
--			LEFT OUTER JOIN USERMASTER UC ON UM.CreatedBy = UC.ID
--			LEFT OUTER JOIN USERMASTER UN ON UM.ModifiedBy = UN.Id
--			LEFT OUTER JOIN cte ON cte.agentid = UM.Id
--			LEFT OUTER JOIN cte1 ON UM.ID = cte1.[user_id]
--			LEFT OUTER JOIN UNFYD_TALK_USERLOCATIONMAP ULM ON UM.Id = ULM.UserId
--			LEFT OUTER JOIN LocationDetails LD ON ULM.LocationId = LD.Id 
--			--LEFT OUTER JOIN unfyd_user_session US ON UM.ID = US.userid
--			WHERE UM.UserStatus = 1
--				--AND UM.Id != @AGENTID
--				AND UM.UserName != 'unfyd-admin'
--				AND UM.ProcessId = @PROCESSID
--			ORDER BY Um.CreatedOn DESC
--		END


IF (@FLAG = 'GETALLUSERS_EXPORT')
		BEGIN
		select @PRODUCTID = Id from UNFYD_PRODUCTS WITH (NOLOCK) where ProductName = 'HUB ADMIN'


			SELECT @MaxIncorrectPasswordAttempt = ConfigValue FROM AdminConfiguration  WITH (NOLOCK) WHERE ConfigName = 'IncorrectAttemptRequiredToLockUser' AND ProcessId = @PROCESSID;

			WITH cte (agentid,Created_DateTime,Id)
			AS (
				SELECT AgentID,MAX(Created_DateTime) AS Created_DateTime,MAX(Id)
				FROM USER_DISABLE_TRACKING  WITH (NOLOCK) WHERE isactive = 0 GROUP BY AgentID
				),
				cte1 ([user_id],createddate,Id,loginAttempt)
			AS (
				SELECT ph.[user_id],ph.createddate AS Created_DateTime,ph.Id,ph.loginAttempt FROM passwordhistory ph  WITH (NOLOCK) inner join
				(select max(createddate) createddate,[user_id] from passwordhistory  WITH (NOLOCK) WHERE loginAttempt >= @MaxIncorrectPasswordAttempt group by user_id) tab
				on ph.createddate = tab.createddate and ph.user_id = tab.user_id)


			SELECT ROW_NUMBER() OVER (ORDER BY um.Id DESC) [Sr No] --,UM.Id as Actionable
			--,case when UM.Isloggedin = 1 then 'true' else 'false' end as 
			--[Logged In]
				--um.Id
				
				,um.FirstName as [First Name]
				,um.LastName as [Last Name]
				,um.UserName as [Username]
				,um.AliasName as [Alias Name]
				,um.EmailId as [Email Id]
				,um.ContactNumber as [Contact Number]
				,um.LanguageCode as [Language Code]
				,um.EmployeeId as [Employee Id]
				,um.timezone as [Time Zone]
				--,um.starttime as [Start Time]
				--,um.endtime as [End Time]
				--,um.IsloggedIn
			   ,CASE  WHEN um.IsloggedIn = 1 --OR ISNULL(US.UserId,'') != ''  
			   THEN 'Logged In'
			   ELSE 'Logged Out' END AS [Login Status]
				--,pm.Name  as [Role]
				--,PM1.SubType  [Profile Type]
				--,CASE  WHEN um.UserStatus = 1 THEN 'Active' ELSE 'Inactive' END [Status]

				--,UC.UserName AS 'Created By'
				--,dbo.fngetdateTimeformat(um.CreatedOn) AS 'Created On'
				--,UN.UserName AS 'Modified By'                                                                                             
				--,dbo.fngetdateTimeformat(um.ModifiedOn) AS 'Modified On'



				,UC.UserName AS 'Created By'
				,dbo.[unfyd_fn_adm_getdatetime](um.CreatedOn,@PROCESSID,@PRODUCTID) 'Created On'

				,UN.UserName AS 'Modified By'                                                                                             
				,dbo.[unfyd_fn_adm_getdatetime](um.ModifiedOn,@PROCESSID,@PRODUCTID) 'Modified On'








				--,um.ContactNumber [Contact Number]
				--,CASE  WHEN CTE.ID != 0 THEN CTE.ID ELSE '0' END AS [LockedAgent]
				--,CASE  WHEN CTE.ID != 0 THEN 'Active' ELSE 'Locked' END AS [Account Status]
				,CASE  WHEN cte1.ID != 0 THEN 'Locked' ELSE 'Active' END AS [Account Status]

				--,CASE  WHEN cast(cte1.loginAttempt AS INT) >= @MaxIncorrectPasswordAttempt THEN cte1.id ELSE '0' END AS [Blocked User]
				--,CASE  WHEN (cast(isnull(cte1.loginAttempt, 0) AS INT) > @MaxIncorrectPasswordAttempt AND isnull(CTE.ID, 0) != 0) THEN 'User is locked due to idle behavior and attempt of wrong password.'
	   --  			   WHEN (cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt AND isnull(CTE.ID, 0) = 0) THEN 'User is enabled.'
				--	   WHEN (cast(isnull(cte1.loginAttempt, 0) AS INT) >= @MaxIncorrectPasswordAttempt AND isnull(CTE.ID, 0) = 0) THEN 'Agent is locked due to attempt exceed of wrong passowrd.'
				--	   WHEN (cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt AND isnull(CTE.ID, 0) != 0) THEN 'Agent is locked due to idle behavior.'
				--ELSE 'User is enabled.' END AS [Blocked Reason]
				--,UM.LanguageCode [Language Code]
				,isnull(stuff((
							SELECT ', ' + CM.ChannelName
							FROM ChannelMapping CMap WITH (NOLOCK)
							JOIN ChannelMaster CM WITH (NOLOCK) ON CMap.channelid = CM.Id
							WHERE CMap.userid = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Channel]
			,isnull(stuff((
							SELECT ', ' + GrpMst.GroupName
							FROM GroupMapping GrpMap WITH (NOLOCK)
							JOIN Group_Master GrpMst WITH (NOLOCK) ON GrpMap.Groupid = GrpMst.GroupID
							WHERE GrpMap.userid =  cast(um.Id as nvarchar(10))
							FOR XML PATH('')
							), 1, 1, ''), '') AS [User Groups]
			
			,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN SkillName IS NULL
										THEN ''
									ELSE SkillName
									END
							FROM AgentSkillMapping A WITH (NOLOCK)
							JOIN SkillMaster WITH (NOLOCK) ON SkillId = SkillMaster.Id
							WHERE A.AgentId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS Skill
				,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN [Name] IS NULL
										THEN ''
									ELSE [Name]
									END
							FROM unfyd_user_product_mapping A WITH (NOLOCK)
							JOIN ProfileMaster B WITH (NOLOCK) ON A.RoleId = B.Id
							WHERE A.UserId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Role]
				
				--,isnull(stuff((
				--			SELECT ', ' + UP.ProductName
				--			FROM UNFYD_PRODUCTS_USERMAPPING UPM
				--			JOIN UNFYD_PRODUCTS UP ON UPM.UnfydProductId = UP.Id
				--			WHERE UPM.userid = um.Id
				--			FOR XML PATH('')
				--			), 1, 1, ''), '') AS [Product]
				--,ISNULL(LD.LocationName,'') [Location]
			FROM USERMASTER UM WITH (NOLOCK)
			LEFT OUTER JOIN PROFILEMASTER PM WITH (NOLOCK) ON UM.PROFILEID = PM.ID
			--LEFT OUTER JOIN unfyd_role_subtype PM1 ON UM.ProfileType = PM1.ID
			LEFT OUTER JOIN USERMASTER UC WITH (NOLOCK) ON UM.CreatedBy = UC.ID
			LEFT OUTER JOIN USERMASTER UN WITH (NOLOCK) ON UM.ModifiedBy = UN.Id
			LEFT OUTER JOIN cte WITH (NOLOCK) ON cte.agentid = UM.Id
			LEFT OUTER JOIN cte1 WITH (NOLOCK) ON UM.ID = cte1.[user_id]
			LEFT OUTER JOIN UNFYD_TALK_USERLOCATIONMAP ULM WITH (NOLOCK) ON UM.Id = ULM.UserId
			LEFT OUTER JOIN LocationDetails LD WITH (NOLOCK) ON ULM.LocationId = LD.Id 
			LEFT OUTER JOIN unfyd_user_session US WITH (NOLOCK) ON UM.ID = US.userid
			WHERE UM.UserStatus = 1
				--AND UM.Id != @AGENTID
				AND UM.UserName != 'unfyd-admin'
				AND UM.ProcessId = @PROCESSID
			ORDER BY Um.CreatedOn DESC
		END




		IF (@FLAG = 'GETALLDISABLEUSERS')
		BEGIN

			SELECT @MaxIncorrectPasswordAttempt = ConfigValue FROM AdminConfiguration WHERE ConfigName = 'IncorrectAttemptRequiredToLockUser' AND ProcessId = @PROCESSID;

			WITH cte (agentid,Created_DateTime,Id)
			AS (
				SELECT AgentID,MAX(Created_DateTime) AS Created_DateTime,MAX(Id)
				FROM USER_DISABLE_TRACKING WHERE isactive = 0 GROUP BY AgentID
				),cte1 ([user_id],createddate,Id,loginAttempt)
			AS (
				SELECT ph.[user_id],ph.createddate AS Created_DateTime,ph.Id,ph.loginAttempt FROM passwordhistory ph inner join
				(select max(createddate) createddate,[user_id] from passwordhistory WHERE loginAttempt >= @MaxIncorrectPasswordAttempt group by user_id) tab
				on ph.createddate = tab.createddate and ph.user_id = tab.user_id)


			SELECT UM.Id as Actionable
			--,case when UM.Isloggedin = 1 then 'true' else 'false' end as 
			--[Logged In]
				,um.Id
				
				,um.FirstName as [First Name]
				,um.LastName as [Last Name]
				,um.UserName as [Username]
				,um.AliasName as [Alias Name]
				,um.EmailId as [Email Id]
				,um.ContactNumber as [Contact Number]
				,um.LanguageCode as [Language Code]
				,um.EmployeeId as [Employee Id]
				,um.timezone as [Time Zone]
				,um.starttime as [Start Time]
				,um.endtime as [End Time]
				,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN [Name] IS NULL
										THEN ''
									ELSE [Name]
									END
							FROM unfyd_user_product_mapping A
							JOIN ProfileMaster B ON A.RoleId = B.Id
							WHERE A.UserId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Role]
				--,PM1.SubType  [Profile Type]
				--,CASE  WHEN um.UserStatus = 1 THEN 'Active' ELSE 'Inactive' END [Status]
				--,UC.UserName AS 'Created By'
				--,dbo.fngetdateTimeformat(um.CreatedOn) AS 'Created On'
				--,UN.UserName AS 'Modified By'                                                                                             
				--,dbo.fngetdateTimeformat(um.ModifiedOn) AS 'Modified On'
				--,um.ContactNumber [Contact Number]
				--,CASE  WHEN CTE.ID != 0 THEN CTE.ID ELSE '0' END AS [Locked Agent]
				--,CASE  WHEN cast(cte1.loginAttempt AS INT) >= @MaxIncorrectPasswordAttempt THEN cte1.id ELSE '0' END AS [Blocked User]
				--,CASE  WHEN (cast(isnull(cte1.loginAttempt, 0) AS INT) > @MaxIncorrectPasswordAttempt AND isnull(CTE.ID, 0) != 0) THEN 'User is locked due to idle behavior and attempt of wrong password.'
	   --  			   WHEN (cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt AND isnull(CTE.ID, 0) = 0) THEN 'User is enabled.'
				--	   WHEN (cast(isnull(cte1.loginAttempt, 0) AS INT) >= @MaxIncorrectPasswordAttempt AND isnull(CTE.ID, 0) = 0) THEN 'Agent is locked due to attempt exceed of wrong passowrd.'
				--	   WHEN (cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt AND isnull(CTE.ID, 0) != 0) THEN 'Agent is locked due to idle behavior.'
				--ELSE 'User is enabled.' END AS [Blocked Reason]
				--,UM.LanguageCode [Language Code]
			,isnull((
							SELECT dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName)
							FROM ChannelMapping CMap
							JOIN ChannelMaster CM ON CMap.channelid = CM.Id
							WHERE CMap.userid = um.Id
							FOR XML PATH('')
							), '') AS [Channel]
			,isnull(stuff((
							SELECT ', ' + GrpMst.GroupName
							FROM GroupMapping GrpMap
							JOIN Group_Master GrpMst ON GrpMap.Groupid = GrpMst.GroupID
							WHERE GrpMap.userid = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Group]
			
			,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN SkillName IS NULL
										THEN ''
									ELSE SkillName
									END
							FROM AgentSkillMapping A
							JOIN SkillMaster ON SkillId = SkillMaster.Id
							WHERE A.AgentId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS Skill
				
				
				--,isnull(stuff((
				--			SELECT ', ' + UP.ProductName
				--			FROM UNFYD_PRODUCTS_USERMAPPING UPM
				--			JOIN UNFYD_PRODUCTS UP ON UPM.UnfydProductId = UP.Id
				--			WHERE UPM.userid = um.Id
				--			FOR XML PATH('')
				--			), 1, 1, ''), '') AS [Product]
				--,ISNULL(LD.LocationName,'') [Location]
			FROM USERMASTER UM
			LEFT OUTER JOIN PROFILEMASTER PM ON UM.PROFILEID = PM.ID
			LEFT OUTER JOIN unfyd_role_subtype PM1 ON UM.ProfileType = PM1.ID
			LEFT OUTER JOIN USERMASTER UC ON UM.CreatedBy = UC.ID
			LEFT OUTER JOIN USERMASTER UN ON UM.ModifiedBy = UN.Id
			LEFT OUTER JOIN cte ON cte.agentid = UM.Id
			LEFT OUTER JOIN cte1 ON UM.ID = cte1.[user_id]
			LEFT OUTER JOIN UNFYD_TALK_USERLOCATIONMAP ULM ON UM.Id = ULM.UserId
			LEFT OUTER JOIN LocationDetails LD ON ULM.LocationId = LD.Id 
			WHERE UM.UserStatus = 0
				AND UM.Id != @AGENTID
				AND UM.UserName != 'unfyd-admin'
				AND UM.ProcessId = @PROCESSID
			ORDER BY Um.CreatedOn DESC
		END

		IF (@FLAG = 'GETALLDISABLEUSERS_EXPORT')
		BEGIN
			SELECT @MaxIncorrectPasswordAttempt = ConfigValue FROM AdminConfiguration WHERE ConfigName = 'IncorrectAttemptRequiredToLockUser' AND ProcessId = @PROCESSID;

			WITH cte (agentid,Created_DateTime,Id)
			AS (
				SELECT AgentID,MAX(Created_DateTime) AS Created_DateTime,MAX(Id)
				FROM USER_DISABLE_TRACKING WHERE isactive = 0 GROUP BY AgentID
				),cte1 ([user_id],createddate,Id,loginAttempt)
			AS (
				SELECT ph.[user_id],ph.createddate AS Created_DateTime,ph.Id,ph.loginAttempt FROM passwordhistory ph inner join
				(select max(createddate) createddate,[user_id] from passwordhistory WHERE loginAttempt >= @MaxIncorrectPasswordAttempt group by user_id) tab
				on ph.createddate = tab.createddate and ph.user_id = tab.user_id)


			SELECT ROW_NUMBER() OVER (ORDER BY um.Id DESC) [Sr No] --UM.Id as Actionable
			--,case when UM.Isloggedin = 1 then 'true' else 'false' end as 
			--[Logged In]
				--,um.Id
				
				,um.FirstName as [First Name]
				,um.LastName as [Last Name]
				,um.UserName as [Username]
				,um.AliasName as [Alias Name]
				,um.EmailId as [Email Id]
				,um.ContactNumber as [Contact Number]
				,um.LanguageCode as [Language Code]
				,um.EmployeeId as [Employee Id]
				,um.timezone as [Time Zone]
				,um.starttime as [Start Time]
				,um.endtime as [End Time]
				,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN [Name] IS NULL
										THEN ''
									ELSE [Name]
									END
							FROM unfyd_user_product_mapping A
							JOIN ProfileMaster B ON A.RoleId = B.Id
							WHERE A.UserId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Role]
				--,PM1.SubType  [Profile Type]
				--,CASE  WHEN um.UserStatus = 1 THEN 'Active' ELSE 'Inactive' END [Status]
				--,UC.UserName AS 'Created By'
				--,dbo.fngetdateTimeformat(um.CreatedOn) AS 'Created On'
				--,UN.UserName AS 'Modified By'                                                                                             
				--,dbo.fngetdateTimeformat(um.ModifiedOn) AS 'Modified On'
				--,um.ContactNumber [Contact Number]
				--,CASE  WHEN CTE.ID != 0 THEN CTE.ID ELSE '0' END AS [Locked Agent]
				--,CASE  WHEN cast(cte1.loginAttempt AS INT) >= @MaxIncorrectPasswordAttempt THEN cte1.id ELSE '0' END AS [Blocked User]
				--,CASE  WHEN (cast(isnull(cte1.loginAttempt, 0) AS INT) > @MaxIncorrectPasswordAttempt AND isnull(CTE.ID, 0) != 0) THEN 'User is locked due to idle behavior and attempt of wrong password.'
	   --  			   WHEN (cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt AND isnull(CTE.ID, 0) = 0) THEN 'User is enabled.'
				--	   WHEN (cast(isnull(cte1.loginAttempt, 0) AS INT) >= @MaxIncorrectPasswordAttempt AND isnull(CTE.ID, 0) = 0) THEN 'Agent is locked due to attempt exceed of wrong passowrd.'
				--	   WHEN (cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt AND isnull(CTE.ID, 0) != 0) THEN 'Agent is locked due to idle behavior.'
				--ELSE 'User is enabled.' END AS [Blocked Reason]
				--,UM.LanguageCode [Language Code]
			,isnull(stuff((
							SELECT ', ' + CM.ChannelName
							FROM ChannelMapping CMap
							JOIN ChannelMaster CM ON CMap.channelid = CM.Id
							WHERE CMap.userid = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Channel]
			,isnull(stuff((
							SELECT ', ' + GrpMst.GroupName
							FROM GroupMapping GrpMap
							JOIN Group_Master GrpMst ON GrpMap.Groupid = GrpMst.GroupID
							WHERE GrpMap.userid = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Group]
			
			,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN SkillName IS NULL
										THEN ''
									ELSE SkillName
									END
							FROM AgentSkillMapping A
							JOIN SkillMaster ON SkillId = SkillMaster.Id
							WHERE A.AgentId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS Skill
				
				
				--,isnull(stuff((
				--			SELECT ', ' + UP.ProductName
				--			FROM UNFYD_PRODUCTS_USERMAPPING UPM
				--			JOIN UNFYD_PRODUCTS UP ON UPM.UnfydProductId = UP.Id
				--			WHERE UPM.userid = um.Id
				--			FOR XML PATH('')
				--			), 1, 1, ''), '') AS [Product]
				--,ISNULL(LD.LocationName,'') [Location]
			FROM USERMASTER UM
			LEFT OUTER JOIN PROFILEMASTER PM ON UM.PROFILEID = PM.ID
			LEFT OUTER JOIN unfyd_role_subtype PM1 ON UM.ProfileType = PM1.ID
			LEFT OUTER JOIN USERMASTER UC ON UM.CreatedBy = UC.ID
			LEFT OUTER JOIN USERMASTER UN ON UM.ModifiedBy = UN.Id
			LEFT OUTER JOIN cte ON cte.agentid = UM.Id
			LEFT OUTER JOIN cte1 ON UM.ID = cte1.[user_id]
			LEFT OUTER JOIN UNFYD_TALK_USERLOCATIONMAP ULM ON UM.Id = ULM.UserId
			LEFT OUTER JOIN LocationDetails LD ON ULM.LocationId = LD.Id 
			WHERE UM.UserStatus = 0
				AND UM.Id != @AGENTID
				AND UM.UserName != 'unfyd-admin'
				AND UM.ProcessId = @PROCESSID
			ORDER BY Um.CreatedOn DESC
		END

		IF (@FLAG = 'GETUSERBYID')
		BEGIN
		
			DECLARE @PRODUCTMAPPING NVARCHAR(MAX) = ''			
		---	DECLARE @SHIFTID BIGINT = ''

			SET @PRODUCTMAPPING = (select CategoryId as 'productCategory',CustProductId as 'productgroup',SubProductId as 'productSubcategory' from unfyd_user_cust_product_mapping with (NOLOCK) where UserId = @AGENTID for json path)
			--SET @SHIFTID = (select SHIFTID  from unfyd_user_shift_mapping with (NOLOCK) where UserId = @AGENTID )

			select top(1) tab1.Id,tab1.Username as 'UserName',tab1.Password,tab1.CRMID as 'crmid',tab1.ProfileId,tab1.[FirstName],tab1.[LastName],tab1.[EmployeeId],tab1.[UserStatus],tab1.[CreatedBy],
			tab1.[CreatedOn] ,tab1.[ModifiedBy] ,tab1.[ModifiedOn] ,tab1.[IsloggedIn] ,tab1.[IP] ,tab1.[Port] ,tab1.[Processid] ,tab1.[UniqueUserId] ,tab1.[EmailId] ,tab1.[MPIN],
			tab1.[AgentLoadGroupType],tab1.[ProfilePic] ,tab1.[PrimaryBackupId],tab1.[SecondaryBackupId],tab1.[TertiaryBackupId],tab1.[ContactNumber] ,tab1.[IsResetPassword],tab1.AdditionalSetting,
			tab1.[IsFirstTimeLogin],tab1.[ADAuth],
			tab1.[Number] ,
			--tab1.[LanguageCode] ,
			tab1.[ProfileType],
			tab1.[EnableChannelwiseCapacity],
			tab1.[IsDeleted] ,
			tab1.[PublicIP] ,
			tab1.[PrivateIP],
			tab1.[BrowserName],
			tab1.[BrowserVersion],
			tab1.[DeletedBy] ,
			tab1.[DeletedOn] ,
			tab1.[AliasName] ,
			tab1.[CountryCode] ,
			tab1.[Timezone] ,
			tab1.[StartTime] as 'starttime',
			tab1.[EndTime] as 'endtime' ,
			tab1.[RMID] ,
			tab1.[ProfileSubType] ,
			tab1.[ContactID],
			tab1.Capacity,
			tab6.LanguageProficiency,
			tab2.SkillId, tab3.GroupId,tab4.ChannelId,tab5.ProductId,
			CAST(ULM.CCLocationId as int) CCLocationId,URM.Designation,URM.ReportingManager,URM.RMUserID,OSM.OrganisationId,UDM.departmentID,USM.shiftID,UBM.AreaId,UBM.BranchId,UBM.RegionId,UBM.ZoneId,ulmz.ZoneName,ulma.area,UB1.BranchName,ulcit.City,ulstat.State,UBM.StateId,UBM.CityId,uulob.LobId,uulob.SeekProcessId,USEK.department,UL.lobname,
			@PRODUCTMAPPING ProductMapping  from 
			(SELECT UM.*,RTRIM(LTRIM(ACM.ConfigValue)) Capacity FROM UserMaster UM WITH (NOLOCK)
			LEFT OUTER JOIN AgentConfigMapping ACM WITH (NOLOCK) ON UM.Id = ACM.AgentId			
			WHERE UM.id = @AGENTID)tab1 
			LEFT OUTER JOIN 
			(select UM1.Id,STRING_AGG(ASM.SkillId,',') SkillId from UserMaster UM1 with (NOLOCK) LEFT OUTER JOIN
			AgentSkillMapping ASM WITH (NOLOCK) ON UM1.Id = ASM.AgentId where UM1.Id = @AGENTID group by UM1.Id) tab2 on tab1.Id = tab2.Id
			LEFT OUTER JOIN 
			(select UM1.Id,STRING_AGG(GM.Groupid,',') GroupId from UserMaster UM1 with (NOLOCK) LEFT OUTER JOIN
			GroupMapping GM WITH (NOLOCK) ON UM1.Id = GM.userid where UM1.Id = @AGENTID group by UM1.Id) tab3 on tab1.Id = tab3.Id
			LEFT OUTER JOIN 
			(select UM1.Id,STRING_AGG(CM.channelid,',') ChannelId from UserMaster UM1 with (NOLOCK) LEFT OUTER JOIN
			ChannelMapping CM WITH (NOLOCK) ON UM1.Id = CM.userid where UM1.Id = @AGENTID group by UM1.Id) tab4 on tab1.Id = tab4.Id
			LEFT OUTER JOIN 
			(select UM1.Id,STRING_AGG(UPM.UnfydProductId,',') ProductId from UserMaster UM1 with (NOLOCK) LEFT OUTER JOIN
			UNFYD_PRODUCTS_USERMAPPING UPM WITH (NOLOCK) ON UM1.Id = UPM.UserId where UM1.Id = @AGENTID group by UM1.Id) tab5 on tab1.Id = tab5.Id
			LEFT OUTER JOIN unfyd_cc_location_user_map ULM WITH (NOLOCK) ON tab1.Id = ULM.UserId AND ULM.UserId = @AGENTID
			LEFT OUTER JOIN UNFYD_TALK_REPORTINGMGRMAP URM WITH (NOLOCK) ON tab1.Id = URM.UserId
			--LEFT OUTER JOIN unfyd_user_lang_mapping UULM on tab1.Id = UULM.UserId
			LEFT OUTER JOIN unfyd_user_organisation_structure_mapping OSM WITH (NOLOCK) on tab1.Id = OSM.userId
			LEFT OUTER JOIN unfyd_user_Department_mapping  UDM WITH (NOLOCK) on tab1.Id = UDM.UserId
			LEFT OUTER JOIN unfyd_user_shift_map USM WITH (NOLOCK) on tab1.Id = USM.UserId
			LEFT OUTER JOIN unfyd_user_Branch_mapping UBM WITH(NOLOCK) on tab1.Id = UBM.UserId
			LEFT OUTER JOIN unfyd_location_map_zone ulmz WITH(NOLOCK) on UBM.ZoneId=ulmz.Id					
			LEFT OUTER JOIN unfyd_location_map_area ulma WITH (NOLOCK) on UBM.AreaId = ulma.Id
			LEFT OUTER JOIN unfyd_location_map_state ulstat WITH (NOLOCK) on UBM.StateId = ulstat.Id
			LEFT OUTER JOIN unfyd_location_map_city ulcit WITH (NOLOCK) on UBM.CityId = ulcit.Id			
			--LEFT OUTER JOIN unfyd_location_map_region ulmr WITH (NOLOCK) on UBM.RegionId = ulmr.Id
			--LEFT OUTER JOIN unfyd_location_map_pincode ulpin WITH (NOLOCK) on ulpin.RegionId = ulmr.Id
			LEFT OUTER JOIN unfyd_Branch UB1 WITH (NOLOCK) on UBM.BranchId = UB1.Id
			LEFT OUTER JOIN unfyd_user_lob_map uulob with (nolock) on tab1.Id= uulob.userId
			LEFT OUTER JOIN unfyd_Lob UL with (nolock) on uulob.LobId = UL.id
			LEFT OUTER JOIN unfyd_seek_process USEK with(noLock) on uulob.SeekProcessId = USEK.id


			LEFT OUTER JOIN 
			(SELECT UM1.Id, STRING_AGG(CONCAT(USM.LanguageCode,':',  USM.LanguageProficiency,':', USM.IsDefaultLang), ',') AS LanguageProficiency 
			 FROM UserMaster UM1 WITH (NOLOCK)
			 LEFT OUTER JOIN unfyd_user_lang_mapping USM WITH (NOLOCK) ON UM1.Id = USM.UserID 
			 WHERE UM1.Id = @AGENTID
			 GROUP BY UM1.Id) AS tab6 ON tab1.Id = tab6.Id


		--	select 'Channel' DataTable,CMAP.*,CM.ChannelName from ChannelMaster CM LEFT OUTER JOIN ChannelMapping CMAP ON CM.Id = CMAP.channelid where userid = @AGENTID
			
		END



		IF (@FLAG = 'UPDATEUSER')
		BEGIN
			                                             
			UPDATE UserMaster
			SET FirstName = @FirstName
				,LastName = @LastName
				,EmailId = @EMAILID
				,IP = @IP
				,Port = cast(@Port AS INT)
				,ContactNumber = @CONTACTNUMBER
				,LanguageCode = @LANGUAGECODE
				,EnableChannelwiseCapacity = @EnableChannelwiseCapacity
				,ProfilePic = @PROFILEPIC
				,ModifiedBy = @ModifiedBy
				,ModifiedOn = getdate()
			WHERE id = cast(@AGENTID AS INT)
			
			--**Capacity**--
			DELETE
			FROM AgentConfigMapping
			WHERE AgentId = cast(@AGENTID AS INT)

			INSERT INTO AgentConfigMapping (
				AgentId
				,ConfigId
				,ConfigValue
				,MappingStatus
				,CreatedBy
				,CreatedOn
				)
			SELECT cast(@AGENTID AS INT)
				,CASE 
					WHEN b.ConfigName = 'Capacity'
						THEN b.id
					WHEN b.ConfigName = 'OB Allowed'
						THEN b.id
					ELSE '0'
					END AS ConfigID
				,CASE 
					WHEN b.ConfigName = 'Capacity'
						THEN RTRIM(LTRIM(@Capacity))
					WHEN b.ConfigName = 'OB Allowed'
						THEN @ALLOWOUTBOUND
					ELSE '0'
					END AS ConfigValue
				,1
				,@ModifiedBy
				,getdate()
			FROM AdminConfiguration b WITH (NOLOCK)
			WHERE b.ConfigName IN (
					'Capacity'
					,'OB Allowed'
					)
			and b.ProcessId = @PROCESSID

			--**Skill**--
			EXEC [usp_unfyd_mapped_details] @AGENTID
				,@skillsmap
				,@AUDITREFID
				,'SKILL'
				,@ModifiedBy
				,@IP
				,@CHANNELWISECAPACITY
			----**Process**--
			--EXEC UNFYD_TALK_USERPROCESSMAPPING_PROC 'UPDATEMAPPING'
			--	,@PROCESSID
			--	,@AGENTID
			--**GROUP**--
			EXEC [usp_unfyd_mapped_details] @AGENTID
				,@GROUPID
				,@AUDITREFID
				,'GROUP'
				,@ModifiedBy
				,@IP
				,@CHANNELWISECAPACITY
			--**CHANNEL**--
			--EXEC [usp_unfyd_mapped_details] @AGENTID
			--	,@CHANNELID
			--	,@AUDITREFID
			--	,'CHANNEL'
			--	,@ModifiedBy
			--	,@IP
			--	,@CHANNELWISECAPACITY

			--**LOCATION**--
			IF @CCLOCATIONID = 'null' BEGIN SET @CCLOCATIONID = '0' END
			DELETE FROM UNFYD_TALK_USERLOCATIONMAP WHERE UserId = cast(@AGENTID AS INT)

			INSERT INTO [dbo].[UNFYD_TALK_USERLOCATIONMAP] ([UserId],[LocationId],[CreatedBy],[CreatedOn])
			VALUES (@AGENTID,@CCLOCATIONID,@MODIFIEDBY,GETDATE())

			--**RM**--
			IF ISNULL(@RMID,'') != ''
			BEGIN
				DELETE FROM UNFYD_TALK_REPORTINGMGRMAP WHERE UserId = cast(@AGENTID AS INT)

				select @REPORTINGMGR = Designation from [UNFYD_TALK_REPORTINGMGRMAP] WITH (NOLOCK) where UserId = RMUserID

				INSERT INTO [dbo].[UNFYD_TALK_REPORTINGMGRMAP]([UserId],[Designation],[ReportingManager],RMUserID,[CreatedBy],[CreatedOn])
				VALUES (@AGENTID,@DESIGNATION,@REPORTINGMGR,@RMUSERID,@MODIFIEDBY,GETDATE())

				--UPDATE UNFYD_TALK_REPORTINGMGRMAP SET Designation = @DESIGNATION,ReportingManager = @RMID,
				--CreatedBy = @ModifiedBy,CreatedOn = getdate() WHERE UserId = cast(@AGENTID AS INT)
			END

			--**PRODUCT**--
			DELETE FROM [UNFYD_PRODUCTS_USERMAPPING] WHERE UserId = @AGENTID

			IF (ISNULL(@PRODUCTID, '') <> '')
			BEGIN
				INSERT INTO [dbo].[UNFYD_PRODUCTS_USERMAPPING] ([ProcessId],[UserId],[UnfydProductId],[CreatedBy],[CreatedDate])
				SELECT @PROCESSID,@AGENTID,Data,@MODIFIEDBY,GETDATE() FROM FN_SPLIT(@PRODUCTID, ',')

			

			SELECT 'User name ' + @UserName + ' updated successfully' AS 'result'
				,1 AS STATUS
				,@AGENTID AS AgentId

		END

		END

		IF (@FLAG = 'GET_DROPDOWN_LIST_DATA')
		BEGIN
		--Group--
		SELECT  'Group',GroupID Id,GroupName [Value] from Group_Master WITH (NOLOCK) where Groupstatus = 1 AND Processid = @PROCESSID 
		--Skill--
		SELECT 'Skill',ID Id,SkillName [Value] from SkillMaster WITH (NOLOCK) where SkillStatus=1 AND Processid = @PROCESSID             
		--CHANNEL--
		select 'Channel',CM.Id ,channelName [Value] from ChannelMaster CM WITH (NOLOCK) inner join UNFYD_TALK_CHANNEL_PROCESS_MAPPING UCPM WITH (NOLOCK) ON CM.Id = UCPM.ChannelId
		WHERE UCPM.ProcessId = @PROCESSID AND  CM.status=1
		--PRODUCT--
		SELECT 'Product',UP.Id ,UP.ProductName [Value] FROM UNFYD_PRODUCTS UP WITH (NOLOCK) INNER JOIN UNFYD_PRODUCTS_PROCESSMAPPING UPP WITH (NOLOCK) ON UP.Id = UPP.UnfydProductId WHERE UPP.ProcessId = @PROCESSID              
		--Location--
		SELECT 'Location',Id ,LocationName [Value] from LocationDetails WITH (NOLOCK) where ProcessId = @PROCESSID    
		--Language--
		SELECT 'Language',[language] Id,langcode [Value] FROM UNFYD_TALK_LANG_MST LM WITH (NOLOCK) INNER JOIN UNFYD_TALK_LANG_PROCESS_MAPPING LMP WITH (NOLOCK) ON LM.langcode = LMP.LanguageCode WHERE LMP.ProcessId = @PROCESSID  
		--USER TYPE--
		select 'UserType',Id ,NAME [Value] from ProfileMaster WITH (NOLOCK) where ProcessId = @PROCESSID and NAME not in('Admin','Agent','Supervisor','SuperAdmin')
		--Agent--
		 select 'Agent',UM.Id,UM.UserName [Value] from UserMaster UM WITH (NOLOCK) where UM.ProfileId = 2 and UM.UserStatus = 1 AND UM.ProcessId = @PROCESSID 
		END
		
		IF @FLAG ='BULK_DELETE'
		 BEGIN
			set @AUDITREFID = NEWID();
			print '1'
				UPDATE UserMaster SET userstatus  = 0,IsDeleted = 1,DeletedBy = @DELETEDBY,DeletedOn = GETDATE()
				WHERE ID IN (SELECT CAST(DATA AS int) FROM DBO.FN_SPLIT(@MULTIID,','))
                IF ISNULL(@MULTIID,'') != ''
				BEGIN
					insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
					values('Users','DELETE','Soft Delete',Cast((SELECT * FROM UserMaster WITH (NOLOCK) WHERE Id in (SELECT DATA FROM dbo.FN_SPLIT(@multiid,',')) FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
					@IP,@BROWSERNAME,@BROWSERVERSION)
				END  
			  SELECT 'Data deleted successfully' AS result;
		 END

		IF (@FLAG = 'DELETEUSER')
		BEGIN
		set @AUDITREFID = NEWID();
		print '1'
			UPDATE UserMaster
			SET UserStatus = 0, IsDeleted = 1,DeletedBy = @DELETEDBY,DeletedOn = GETDATE() WHERE Id = @AGENTID
  			
				IF ISNULL(@AGENTID,'') != ''
			BEGIN
				insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
				values('Users','DELETE','Soft Delete',Cast((SELECT * FROM UserMaster WITH (NOLOCK) WHERE Id = CAST(@AGENTID as bigint) FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
				@IP,@BROWSERNAME,@BROWSERVERSION)
			END                                        
			SELECT  'Data Deleted successfully' AS 'result', @AGENTID as 'UserId'
		END
		--BEGIN  
		--	IF @AGENTID NOT IN ( SELECT Id FROM UserMaster WHERE Id IN ( SELECT Processid FROM UserMaster WHERE Id = @MODIFIEDBY ) )
		--	BEGIN
		--		IF @BU = '1'
		--		BEGIN
		--			IF NOT EXISTS (
		--					SELECT 1
		--					FROM UserMaster
		--					WHERE IsloggedIn = 1
		--						AND Id = @AGENTID
		--					)
		--			BEGIN

		--			set @USERNAME = (SELECT UserName FROM UserMaster WHERE Id = @AGENTID)

		--				DELETE
		--				FROM UserMaster
		--				WHERE Id = @AGENTID

		--				Update UserMaster SET IsDeleted = '1'
		--				,DeletedBy = @DELETEDBY
		--				WHERE Id = @AGENTID
                                                 
		--				SELECT 'User named ' + @USERNAME + ' deactivated successfully' AS 'result'
		--			END
		--			ELSE
		--			BEGIN
		--				SELECT 'User is logged In , cannot delete user. Logout user and try' AS 'result'
		--			END
		--		END
		--		ELSE
		--		BEGIN
		--			IF NOT EXISTS (
		--					SELECT 1
		--					FROM UserMaster
		--					WHERE IsloggedIn = 1
		--						AND Id = @AGENTID
		--					)
		--			BEGIN
		--				UPDATE UserMaster
		--				SET UserStatus = 0
		--				,IsDeleted = '1'
		--				,DeletedBy = @DELETEDBY
		--				WHERE Id = @AGENTID
			                                                     
		--				SELECT 'User named ' + (
		--						SELECT TOP 1 UserName
		--						FROM UserMaster
		--						WHERE Id = @AGENTID
		--						) + ' deleted successfully' AS 'result'
		--			END
		--			ELSE
		--			BEGIN
		--				SELECT 'User is logged In , cannot inactive user. Logout user and try' AS 'result'
		--			END
		--		END
		--	END
		--	ELSE
		--	BEGIN
		--		SELECT 'You are not authorized to delete Parent Business Unit User Id' AS 'result'
		--	END
		--END

		IF (@FLAG = 'RESETPASSWORD_BULK_USER')
		BEGIN
			UPDATE UserMaster
			SET Password = (
					SELECT TOP (1) ConfigValue
					FROM unfyd_adminconfig  WITH (NOLOCK) 
					WHERE ConfigName = 'DefaultPassword'
						AND Processid = @PROCESSID
					)
				,ModifiedBy = @MODIFIEDBY
				,IsResetPassword=1
				,ModifiedOn = GETDATE()
			WHERE Id in (select data from dbo.FN_SPLIT(@MULTIID,','));

			update passwordhistory set loginAttempt = 0 where user_id in (select data from dbo.FN_SPLIT(@MULTIID,','));

			SELECT TOP (1) 'Default Password is Unfyd@123' as result  
			FROM unfyd_adminconfig  WITH (NOLOCK) 
			WHERE ConfigName = 'DefaultPassword'
				AND Processid = @PROCESSID
		END

		IF (@FLAG = 'RESETLOGIN_BULK_USER')
		BEGIN
			UPDATE UserMaster
			SET IsloggedIn = 0
			WHERE Id in (select data from dbo.FN_SPLIT(@MULTIID,','));

			delete from unfyd_user_session where userid in (select data from dbo.FN_SPLIT(@MULTIID,','));
			                                                                                   
			SELECT 'Users are logged out' AS result;
		END

		IF (@FLAG = 'RESETLOCKUSER_BULK_USER')
		BEGIN
		   UPDATE passwordhistory SET loginAttempt=0 WHERE user_id in (select data from dbo.FN_SPLIT(@MULTIID,','));

		   SELECT 'Users are unlocked' AS result;
		END

		IF (@FLAG = 'RESETLOGIN')
		BEGIN
			UPDATE UserMaster
			SET IsloggedIn = 0
			WHERE Id = @ID
			                                                                                   
			SELECT Id,IsloggedIn,'User is logged out' AS Message,ProfileId FROM UserMaster WHERE Id = @ID
		END

		IF (@FLAG = 'ACTIVATEATTEMPTEXCEEDAGENT')
		BEGIN
			UPDATE passwordhistory SET loginAttempt = 0 WHERE id = @ID

			SELECT 'true' AS returntype
		END
	
		IF (@FLAG = 'ACTIVATEDISABLEDUSER')
		BEGIN
			DECLARE @RecordID AS INT;

			SELECT TOP 1 @RecordID = ID
			FROM USER_DISABLE_TRACKING
			WHERE AgentID = @AGENTID
			ORDER BY ID DESC;

			IF (@RecordID IS NOT NULL)
			BEGIN
				UPDATE USER_DISABLE_TRACKING
				SET Updated_DateTime = GETDATE()
					,Updated_BY = @MODIFIEDBY
					,IsActive = 1
				WHERE ID = @RecordID;

				UPDATE UserMaster
				SET IsloggedIn = 0
				WHERE Id = @AGENTID;

				SELECT 'true';

				RETURN 1;
			END
			ELSE
			BEGIN
				SELECT 'false';

				RETURN 0;
			END
		END

		IF (@FLAG = 'GETDELETEDUSERS')
		BEGIN
			SELECT um.Id
				,um.UserName
				,um.FirstName
				,um.LastName
				,um.EmployeeId
				,pm.Name AgentType
				,Um.CreatedOn CreatedOn1
				,DENSE_RANK() OVER (
					ORDER BY um.Id DESC
					) AS SrNo
				,um.id
				,CASE 
					WHEN um.UserStatus = 1
						THEN 'Active'
					ELSE 'Inactive'
					END UserStatus
				,um.UserStatus AS [InactiveStatus]
				,um.EmailId
				,UC.UserName AS 'CreatedBy'
				,dbo.fngetdateformat(um.CreatedOn) AS CreatedOn
				,UN.UserName AS 'ModifiedBy'
				,-- am.ConfigValue as ConfigValue,                                                                       
				dbo.fngetdateformat(um.ModifiedOn) AS ModifiedOn
				,STUFF((
						SELECT ', ' + SkillName
						FROM AgentSkillMapping A
						JOIN SkillMaster ON SkillId = SkillMaster.Id
						WHERE A.AgentId = um.Id
						FOR XML PATH('')
						), 1, 1, '') AS skill
				,stuff((
						SELECT ', ' + GrpMst.GroupName
						FROM GroupMapping GrpMap
						JOIN Group_Master GrpMst ON GrpMap.Groupid = GrpMst.GroupID
						WHERE GrpMap.userid = um.Id
						FOR XML PATH('')
						), 1, 1, '') AS GroupName
				,isnull(stuff((
							SELECT ', ' + CM.ChannelName
							FROM ChannelMapping CMap
							JOIN ChannelMaster CM ON CMap.channelid = CM.Id
							WHERE CMap.userid = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS ChannelName
				,UM.LanguageCode
				,stuff((
						SELECT ', ' + pm.ProcessName
						FROM UNFYD_TALK_USERPROCESSMAPPING upm
						JOIN ProcessMaster pm ON upm.ProcessId = pm.ProcessId
						WHERE upm.UserId = um.Id
						FOR XML PATH('')
						), 1, 1, '') AS ProcessName
			FROM USERMASTER UM
			LEFT OUTER JOIN PROFILEMASTER PM ON UM.PROFILEID = PM.ID
			LEFT OUTER JOIN USERMASTER UC ON UM.CreatedBy = UC.ID
			LEFT OUTER JOIN USERMASTER UN ON UM.ModifiedBy = UN.Id
			LEFT OUTER JOIN USER_DISABLE_TRACKING T ON UM.Id = T.AgentID
			LEFT OUTER JOIN UNFYD_TALK_USERPROCESSMAPPING UPM ON UPM.UserId = UM.Id
			WHERE UM.UserStatus = 0
				AND UPM.Processid = @PROCESSID
			ORDER BY Um.CreatedOn DESC
		END

		IF (@FLAG = 'ACTIVATEDELETEUSER')
		BEGIN
		SET @AUDITREFID = NEWID();

			UPDATE UserMaster
			SET UserStatus = 1
			WHERE Id = @ID
			
		IF ISNULL(@ID ,'') != ''
		BEGIN
			insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
			values('Users','ACTIVATE','Old Value',Cast((SELECT * FROM UserMaster WITH (NOLOCK) WHERE ID = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
			@IP,@BROWSERNAME,@BROWSERVERSION)
		END 

			SELECT 'UserName ' + UserName + ' is active now' AS result
			FROM UserMaster
			WHERE Id = @ID
		END
		IF (@FLAG = 'ACTIVATEBULKUSER')
		BEGIN 
			UPDATE UserMaster
			SET UserStatus = 1
			WHERE ID in (select data from dbo.FN_SPLIT(@MULTIID,',')) 
			SELECT 'Selected Users are Active now' AS result
		END

		IF (@FLAG='GETRESETPASSWORDUSERS')
		BEGIN    
		
	
		select @PRODUCTID = Id from UNFYD_PRODUCTS where ProductName = 'HUB ADMIN'

			SELECT @MaxIncorrectPasswordAttempt = ConfigValue
			FROM AdminConfiguration
			WHERE ConfigName = 'IncorrectAttemptRequiredToLockUser'
				AND ProcessId = @PROCESSID
				--print @MaxIncorrectPasswordAttempt                                                                                         
				;

			WITH cte (
				agentid
				,Created_DateTime
				,Id
				)
			AS (
				SELECT AgentID
					,MAX(Created_DateTime) AS Created_DateTime
					,MAX(Id)
				FROM USER_DISABLE_TRACKING
				WHERE isactive = 0
				GROUP BY AgentID
				)
				,cte1 (
				[user_id]
				,createddate
				,Id
				,loginAttempt
				)
			AS (
				--select [user_id], max(createddate) as Created_DateTime ,max(Id ),max(loginAttempt)                                                                                          
				--from passwordhistory                                                                          
				-- where loginAttempt > @MaxIncorrectPasswordAttempt                    --group by [user_id]                                                                                             
				SELECT [user_id]
					,createddate AS Created_DateTime
					,Id
					,loginAttempt
				FROM passwordhistory
				WHERE loginAttempt >= @MaxIncorrectPasswordAttempt
					-- group by [user_id]                                                                                                 
					--ORDER BY id DESC  
				)
			SELECT 
			
			--UM.Isloggedin

			CASE  WHEN um.IsloggedIn = 1 
			   THEN 'Logged In'
			   ELSE 'Logged Out' END AS [Login Status]
			   --,CASE  WHEN cte1.ID != 0 THEN 'Locked' ELSE 'Active' END AS [Account Status]
			   ,CASE  WHEN um.IsLock != 0 THEN 'Locked' ELSE 'Active' END AS [Account Status]	
				,CASE 
					WHEN CTE.ID != 0
						THEN CTE.ID
					ELSE '0'
					END AS LockedAgent
				,CASE 
					WHEN cast(cte1.loginAttempt AS INT) >= @MaxIncorrectPasswordAttempt
						THEN cte1.id
					ELSE '0'
					END AS BlockedUser
				,CASE 
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) > @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) != 0
							)
						THEN 'User is locked due to idle behavior and attempt of wrong password.'
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) = 0
							)
						THEN 'User is enabled.'
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) >= @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) = 0
							)
						THEN 'Agent is locked due to attempt exceed of wrong passowrd.'
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) != 0
							)
						THEN 'Agent is locked due to idle behavior.'
					ELSE 'User is enabled.'
					END AS BlockedReason
				--,'' [Sr.no]
				,UM.Id as Actionable
				,um.Id
				,um.UserName [Username]
				,um.FirstName [First Name]
				,um.LastName [Last Name]
				,um.AliasName as [Alias Name]
				,um.EmailId as [Email Id]
				,um.ContactNumber as [Contact Number]
				,um.LanguageCode as [Language Code]
				,um.EmployeeId as [Employee Id]
				,um.timezone as [Time Zone]
				,um.starttime as [Start Time]
				,um.endtime as [End Time]
				,um.EmailId
				,pm.Name AgentType
				--,Um.CreatedOn CreatedOn1
				,DENSE_RANK() OVER (
					ORDER BY um.Id DESC
					) AS SrNo
				,CASE 
					WHEN um.UserStatus = 1
						THEN 'Active'
					ELSE 'Inactive'
					END UserStatus
				,UC.UserName AS 'Created By'
				--,dbo.fngetdateformat(um.CreatedOn) AS 'Created On'
				,dbo.[unfyd_fn_adm_getdatetime](um.CreatedOn,@PROCESSID,@PRODUCTID) 'Created On'

				,UN.UserName AS 'Modified By'      
				-- am.ConfigValue as ConfigValue,      
				,dbo.[unfyd_fn_adm_getdatetime](um.ModifiedOn,@PROCESSID,@PRODUCTID) 'Modified On'
				--dbo.fngetdateformat(um.ModifiedOn) AS 'Modified On'
				,um.ContactNumber
				,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN SkillName IS NULL
										THEN ''
									ELSE SkillName
									END
							FROM AgentSkillMapping A
							JOIN SkillMaster ON SkillId = SkillMaster.Id
							WHERE A.AgentId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS Skill
				,isnull(stuff((
							SELECT ', ' + GrpMst.GroupName
							FROM GroupMapping GrpMap
							JOIN Group_Master GrpMst ON GrpMap.Groupid = GrpMst.GroupID
							WHERE GrpMap.userid = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Group]
				,isnull((
							SELECT dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName)
							FROM ChannelMapping CMap
							JOIN ChannelMaster CM ON CMap.channelid = CM.Id
							WHERE CMap.userid = um.Id
							FOR XML PATH('')
							), '') AS [Channel]

				,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN [Name] IS NULL
										THEN ''
									ELSE [Name]
									END
							FROM unfyd_user_product_mapping A
							JOIN ProfileMaster B ON A.RoleId = B.Id
							WHERE A.UserId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Role]
			--	,UM.LanguageCode
				,isnull(stuff((
							SELECT ', ' + pm.ProcessName
							FROM UNFYD_TALK_USERPROCESSMAPPING upm
							JOIN ProcessMaster pm ON upm.ProcessId = pm.ProcessId
							WHERE upm.UserId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS ProcessName
			FROM USERMASTER UM
			LEFT OUTER JOIN PROFILEMASTER PM ON UM.PROFILEID = PM.ID
			LEFT OUTER JOIN USERMASTER UC ON UM.CreatedBy = UC.ID
			LEFT OUTER JOIN USERMASTER UN ON UM.ModifiedBy = UN.Id
			LEFT OUTER JOIN USER_DISABLE_TRACKING T ON UM.Id = T.AgentID
			LEFT OUTER JOIN UNFYD_TALK_USERPROCESSMAPPING UPM ON UPM.UserId = UM.Id
			LEFT OUTER JOIN cte ON cte.agentid = UM.Id
			LEFT OUTER JOIN cte1 ON UM.ID = cte1.[user_id]
			WHERE UM.UserStatus = 1
				AND UM.Id != @AGENTID
				AND UM.UserName != 'unfyd-admin'
				AND UM.ProcessId = @PROCESSID
			ORDER BY Um.CreatedOn DESC
		END


		IF (@FLAG='GETRESETPASSWORDUSERS_EXPORT')
		BEGIN    
		
	
		select @PRODUCTID = Id from UNFYD_PRODUCTS where ProductName = 'HUB ADMIN'

			SELECT @MaxIncorrectPasswordAttempt = ConfigValue
			FROM AdminConfiguration
			WHERE ConfigName = 'IncorrectAttemptRequiredToLockUser'
				AND ProcessId = @PROCESSID
				--print @MaxIncorrectPasswordAttempt                                                                                         
				;

			WITH cte (
				agentid
				,Created_DateTime
				,Id
				)
			AS (
				SELECT AgentID
					,MAX(Created_DateTime) AS Created_DateTime
					,MAX(Id)
				FROM USER_DISABLE_TRACKING
				WHERE isactive = 0
				GROUP BY AgentID
				)
				,cte1 (
				[user_id]
				,createddate
				,Id
				,loginAttempt
				)
			AS (
				--select [user_id], max(createddate) as Created_DateTime ,max(Id ),max(loginAttempt)                                                                                          
				--from passwordhistory                                                                          
				-- where loginAttempt > @MaxIncorrectPasswordAttempt                    --group by [user_id]                                                                                             
				SELECT [user_id]
					,createddate AS Created_DateTime
					,Id
					,loginAttempt
				FROM passwordhistory
				WHERE loginAttempt >= @MaxIncorrectPasswordAttempt
					-- group by [user_id]                                                                                                 
					--ORDER BY id DESC  
				)
			SELECT ROW_NUMBER() OVER (ORDER BY um.Id DESC) [Sr No]
			
			--UM.Isloggedin

			,CASE  WHEN um.IsloggedIn = 1 
			   THEN 'Logged In'
			   ELSE 'Logged Out' END AS [Login Status]
			   ,CASE  WHEN cte1.ID != 0 THEN 'Locked' ELSE 'Active' END AS [Account Status]
				--,CASE 
				--	WHEN CTE.ID != 0
				--		THEN CTE.ID
				--	ELSE '0'
				--	END AS LockedAgent
				--,CASE 
				--	WHEN cast(cte1.loginAttempt AS INT) >= @MaxIncorrectPasswordAttempt
				--		THEN cte1.id
				--	ELSE '0'
				--	END AS BlockedUser
				
				--'' [Sr.no]
				--,UM.Id as Actionable
				--,um.Id
				,um.UserName [Username]
				,um.FirstName [First Name]
				,um.LastName [Last Name]
				,um.AliasName as [Alias Name]
				,um.EmailId as [Email Id]
				,um.ContactNumber as [Contact Number]
				--,um.LanguageCode as [Language Code]
				,um.EmployeeId as [Employee Id]
				,um.timezone as [Time Zone]
				,um.starttime as [Start Time]
				,um.endtime as [End Time]
				,um.EmailId
				,pm.Name AgentType
				--,Um.CreatedOn CreatedOn1
				--,DENSE_RANK() OVER (
				--	ORDER BY um.Id DESC
				--	) AS SrNo
				,CASE 
					WHEN um.UserStatus = 1
						THEN 'Active'
					ELSE 'Inactive'
					END UserStatus
				,UC.UserName AS 'Created By'
				--,dbo.fngetdateformat(um.CreatedOn) AS 'Created On'
				,dbo.[unfyd_fn_adm_getdatetime](um.CreatedOn,@PROCESSID,@PRODUCTID) 'Created On'

				,UN.UserName AS 'Modified By'      
				-- am.ConfigValue as ConfigValue,      
				,dbo.[unfyd_fn_adm_getdatetime](um.ModifiedOn,@PROCESSID,@PRODUCTID) 'Modified On'
				--dbo.fngetdateformat(um.ModifiedOn) AS 'Modified On'
				,um.ContactNumber
				,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN SkillName IS NULL
										THEN ''
									ELSE SkillName
									END
							FROM AgentSkillMapping A
							JOIN SkillMaster ON SkillId = SkillMaster.Id
							WHERE A.AgentId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS Skill
				,isnull(stuff((
							SELECT ', ' + GrpMst.GroupName
							FROM GroupMapping GrpMap
							JOIN Group_Master GrpMst ON GrpMap.Groupid = GrpMst.GroupID
							WHERE GrpMap.userid = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Group]
				,isnull((
							SELECT dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName)
							FROM ChannelMapping CMap
							JOIN ChannelMaster CM ON CMap.channelid = CM.Id
							WHERE CMap.userid = um.Id
							FOR XML PATH('')
							), '') AS [Channel]

				,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN [Name] IS NULL
										THEN ''
									ELSE [Name]
									END
							FROM unfyd_user_product_mapping A
							JOIN ProfileMaster B ON A.RoleId = B.Id
							WHERE A.UserId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Role]
				,UM.LanguageCode
				,isnull(stuff((
							SELECT ', ' + pm.ProcessName
							FROM UNFYD_TALK_USERPROCESSMAPPING upm
							JOIN ProcessMaster pm ON upm.ProcessId = pm.ProcessId
							WHERE upm.UserId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS ProcessName
			FROM USERMASTER UM
			LEFT OUTER JOIN PROFILEMASTER PM ON UM.PROFILEID = PM.ID
			LEFT OUTER JOIN USERMASTER UC ON UM.CreatedBy = UC.ID
			LEFT OUTER JOIN USERMASTER UN ON UM.ModifiedBy = UN.Id
			LEFT OUTER JOIN USER_DISABLE_TRACKING T ON UM.Id = T.AgentID
			LEFT OUTER JOIN UNFYD_TALK_USERPROCESSMAPPING UPM ON UPM.UserId = UM.Id
			LEFT OUTER JOIN cte ON cte.agentid = UM.Id
			LEFT OUTER JOIN cte1 ON UM.ID = cte1.[user_id]
			WHERE UM.UserStatus = 1
				AND UM.Id != @AGENTID
				AND UM.UserName != 'unfyd-admin'
				AND UM.ProcessId = @PROCESSID
			ORDER BY Um.CreatedOn DESC
		END




		IF (@FLAG = 'GETLOGGEDINUSERS')
		BEGIN

		select @PRODUCTID = Id from UNFYD_PRODUCTS where ProductName = 'HUB ADMIN'

			--changes made by snehalk                                                                                          
			SELECT @MaxIncorrectPasswordAttempt = ConfigValue
			FROM AdminConfiguration with (NOLOCK)
			WHERE ConfigName = 'IncorrectAttemptRequiredToLockUser'
				AND ProcessId = @PROCESSID
				--print @MaxIncorrectPasswordAttempt                                                                                         
				;

			WITH cte (
				agentid
				,Created_DateTime
				,Id
				)
			AS (
				SELECT AgentID
					,MAX(Created_DateTime) AS Created_DateTime
					,MAX(Id)
				FROM USER_DISABLE_TRACKING
				WHERE isactive = 0
				GROUP BY AgentID
				)
				,cte1 (
				[user_id]
				,createddate
				,Id
				,loginAttempt
				)
			AS (
				--select [user_id], max(createddate) as Created_DateTime ,max(Id ),max(loginAttempt)                                                                                          
				--from passwordhistory                                                                          
				-- where loginAttempt > @MaxIncorrectPasswordAttempt                    --group by [user_id]                                                                                             
				SELECT [user_id]
					,createddate AS Created_DateTime
					,Id
					,loginAttempt
				FROM passwordhistory 
				WHERE loginAttempt >= @MaxIncorrectPasswordAttempt
					-- group by [user_id]                                                                                                 
					--ORDER BY id DESC  
				)
			SELECT 
			
			--UM.Isloggedin

			   CASE  WHEN um.IsloggedIn = 1
			   THEN 'Logged In'
			   ELSE 'Logged Out' END AS [Login Status]
			     --,CASE  WHEN cte1.ID != 0 THEN 'Locked' ELSE 'Active' END AS [Account Status]
				 ,CASE  WHEN um.IsLock != 0 THEN 'Locked' ELSE 'Active' END AS [Account Status]	
				,CASE 
					WHEN CTE.ID != 0
						THEN CTE.ID
					ELSE '0'
					END AS LockedAgent
				,CASE 
					WHEN cast(cte1.loginAttempt AS INT) >= @MaxIncorrectPasswordAttempt
						THEN cte1.id
					ELSE '0'
					END AS BlockedUser
				,CASE 
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) > @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) != 0
							)
						THEN 'User is locked due to idle behavior and attempt of wrong password.'
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) = 0
							)
						THEN 'User is enabled.'
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) >= @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) = 0
							)
						THEN 'Agent is locked due to attempt exceed of wrong passowrd.'
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) != 0
							)
						THEN 'Agent is locked due to idle behavior.'
					ELSE 'User is enabled.'
					END AS BlockedReason
				,'' [Sr.no]
				,UM.Id as Actionable
				,um.Id
				,um.UserName [Username]
				,um.FirstName [First Name]
				,um.LastName [Last Name]
				,um.AliasName as [Alias Name]
				,um.EmailId as [Email Id]
				,um.ContactNumber as [Contact Number]
				,um.LanguageCode as [Language Code]
				,um.EmployeeId as [Employee Id]
				,um.timezone as [Time Zone]
				,um.starttime as [Start Time]
				,um.endtime as [End Time]
				,pm.Name AgentType
				,Um.CreatedOn CreatedOn1
				,DENSE_RANK() OVER (
					ORDER BY um.Id DESC
					) AS SrNo
				,CASE 
					WHEN um.UserStatus = 1
						THEN 'Active'
					ELSE 'Inactive'
					END UserStatus
				,UC.UserName AS 'Created By'
				,dbo.[unfyd_fn_adm_getdatetime](um.CreatedOn,@PROCESSID,@PRODUCTID) [Created On]

				,UN.UserName AS 'Modified By'
				,dbo.[unfyd_fn_adm_getdatetime](um.ModifiedOn,@PROCESSID,@PRODUCTID) 'Modified On'

				,um.ContactNumber
				,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN SkillName IS NULL
										THEN ''
									ELSE SkillName
									END
							FROM AgentSkillMapping A
							JOIN SkillMaster ON SkillId = SkillMaster.Id
							WHERE A.AgentId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Skill]
				,isnull(stuff((
							SELECT ', ' + GrpMst.GroupName
							FROM GroupMapping GrpMap
							JOIN Group_Master GrpMst ON GrpMap.Groupid = GrpMst.GroupID
							WHERE GrpMap.userid = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Group]
				,isnull((
							SELECT dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName)
							FROM ChannelMapping CMap
							JOIN ChannelMaster CM ON CMap.channelid = CM.Id
							WHERE CMap.userid = um.Id
							FOR XML PATH('')
							), '') AS [Channel]
				,UM.LanguageCode
				,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN [Name] IS NULL
										THEN ''
									ELSE [Name]
									END
							FROM unfyd_user_product_mapping A
							JOIN ProfileMaster B ON A.RoleId = B.Id
							WHERE A.UserId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Role]
				,isnull(stuff((
							SELECT ', ' + pm.ProcessName
							FROM UNFYD_TALK_USERPROCESSMAPPING upm
							JOIN ProcessMaster pm ON upm.ProcessId = pm.ProcessId
							WHERE upm.UserId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS ProcessName
			FROM USERMASTER UM with (NOLOCK)
			LEFT OUTER JOIN PROFILEMASTER PM ON UM.PROFILEID = PM.ID
			LEFT OUTER JOIN USERMASTER UC ON UM.CreatedBy = UC.ID
			LEFT OUTER JOIN USERMASTER UN ON UM.ModifiedBy = UN.Id
			LEFT OUTER JOIN USER_DISABLE_TRACKING T ON UM.Id = T.AgentID
			LEFT OUTER JOIN UNFYD_TALK_USERPROCESSMAPPING UPM ON UPM.UserId = UM.Id
			LEFT OUTER JOIN cte ON cte.agentid = UM.Id
			LEFT OUTER JOIN cte1 ON UM.ID = cte1.[user_id]
			WHERE UM.UserStatus = 1
				AND UM.Id != @AGENTID
				AND UM.UserName != 'unfyd-admin'
				AND UM.ProcessId = @PROCESSID
				AND UM.IsloggedIn = 1
				--AND UM.Id IN (SELECT agentid FROM UNFYD_TALK_REALTIME_AgentDetail WITH (NOLOCK)
				--WHERE CAST(createddatetime AS DATE) = CAST(GETDATE() AS DATE) AND processes = @PROCESSID)
			ORDER BY Um.CreatedOn DESC
		END


		IF (@FLAG = 'GETLOGGEDINUSERS_EXPORT')
		BEGIN
			--changes made by snehalk       
					select @PRODUCTID = Id from UNFYD_PRODUCTS where ProductName = 'HUB ADMIN'

			SELECT @MaxIncorrectPasswordAttempt = ConfigValue
			FROM AdminConfiguration with (NOLOCK)
			WHERE ConfigName = 'IncorrectAttemptRequiredToLockUser'
				AND ProcessId = @PROCESSID
				--print @MaxIncorrectPasswordAttempt                                                                                         
				;

			WITH cte (
				agentid
				,Created_DateTime
				,Id
				)
			AS (
				SELECT AgentID
					,MAX(Created_DateTime) AS Created_DateTime
					,MAX(Id)
				FROM USER_DISABLE_TRACKING
				WHERE isactive = 0
				GROUP BY AgentID
				)
				,cte1 (
				[user_id]
				,createddate
				,Id
				,loginAttempt
				)
			AS (
				--select [user_id], max(createddate) as Created_DateTime ,max(Id ),max(loginAttempt)                                                                                          
				--from passwordhistory                                                                          
				-- where loginAttempt > @MaxIncorrectPasswordAttempt                    --group by [user_id]                                                                                             
				SELECT [user_id]
					,createddate AS Created_DateTime
					,Id
					,loginAttempt
				FROM passwordhistory
				WHERE loginAttempt >= @MaxIncorrectPasswordAttempt
					-- group by [user_id]                                                                                                 
					--ORDER BY id DESC  
				)
			SELECT ROW_NUMBER() OVER (ORDER BY um.Id DESC) [Sr No]
				,CASE 
					WHEN CTE.ID != 0
						THEN CTE.ID
					ELSE '0'
					END AS LockedAgent
				,CASE 
					WHEN cast(cte1.loginAttempt AS INT) >= @MaxIncorrectPasswordAttempt
						THEN cte1.id
					ELSE '0'
					END AS BlockedUser
				,CASE 
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) > @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) != 0
							)
						THEN 'User is locked due to idle behavior and attempt of wrong password.'
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) = 0
							)
						THEN 'User is enabled.'
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) >= @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) = 0
							)
						THEN 'Agent is locked due to attempt exceed of wrong passowrd.'
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) != 0
							)
						THEN 'Agent is locked due to idle behavior.'
					ELSE 'User is enabled.'
					END AS BlockedReason
				--,um.Id
				,um.UserName [Username]
				,um.FirstName [First Name]
				,um.LastName [Last Name]
				,um.AliasName as [Alias Name]
				,um.EmailId as [Email Id]
				--,um.ContactNumber as [Contact Number]
				,um.LanguageCode as [Language Code]
				,um.EmployeeId as [Employee Id]
				,um.timezone as [Time Zone]
				,um.starttime as [Start Time]
				,um.endtime as [End Time]
				,pm.Name AgentType
				--,Um.CreatedOn CreatedOn1
				--,DENSE_RANK() OVER (
				--	ORDER BY um.Id DESC
				--	) AS SrNo
				,CASE 
					WHEN um.UserStatus = 1
						THEN 'Active'
					ELSE 'Inactive'
					END UserStatus


					,UC.UserName AS 'Created By'
				,dbo.[unfyd_fn_adm_getdatetime](um.CreatedOn,@PROCESSID,@PRODUCTID) [Created On]

				,UN.UserName AS 'Modified By'
				,dbo.[unfyd_fn_adm_getdatetime](um.ModifiedOn,@PROCESSID,@PRODUCTID) 'Modified On'


				--,UC.UserName AS 'CreatedBy'
				--,dbo.fngetdateformat(um.CreatedOn) AS CreatedOn
				--,UN.UserName AS 'ModifiedBy'
				--,-- am.ConfigValue as ConfigValue,                                                                                               
				--dbo.fngetdateformat(um.ModifiedOn) AS ModifiedOn




				,um.ContactNumber
				,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN SkillName IS NULL
										THEN ''
									ELSE SkillName
									END
							FROM AgentSkillMapping A
							JOIN SkillMaster ON SkillId = SkillMaster.Id
							WHERE A.AgentId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Skill]
				,isnull(stuff((
							SELECT ', ' + GrpMst.GroupName
							FROM GroupMapping GrpMap
							JOIN Group_Master GrpMst ON GrpMap.Groupid = GrpMst.GroupID
							WHERE GrpMap.userid = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Group]
				,isnull(stuff((
							SELECT ', ' + CM.ChannelName
							FROM ChannelMapping CMap
							JOIN ChannelMaster CM ON CMap.channelid = CM.Id
							WHERE CMap.userid = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Channel]
				,UM.LanguageCode
				,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN [Name] IS NULL
										THEN ''
									ELSE [Name]
									END
							FROM unfyd_user_product_mapping A
							JOIN ProfileMaster B ON A.RoleId = B.Id
							WHERE A.UserId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Role]
				--,isnull(stuff((
				--			SELECT ', ' + pm.ProcessName
				--			FROM UNFYD_TALK_USERPROCESSMAPPING upm
				--			JOIN ProcessMaster pm ON upm.ProcessId = pm.ProcessId
				--			WHERE upm.UserId = um.Id
				--			FOR XML PATH('')
				--			), 1, 1, ''), '') AS ProcessName
			FROM USERMASTER UM with (NOLOCK)
			LEFT OUTER JOIN PROFILEMASTER PM ON UM.PROFILEID = PM.ID
			LEFT OUTER JOIN USERMASTER UC ON UM.CreatedBy = UC.ID
			LEFT OUTER JOIN USERMASTER UN ON UM.ModifiedBy = UN.Id
			LEFT OUTER JOIN USER_DISABLE_TRACKING T ON UM.Id = T.AgentID
			LEFT OUTER JOIN UNFYD_TALK_USERPROCESSMAPPING UPM ON UPM.UserId = UM.Id
			LEFT OUTER JOIN cte ON cte.agentid = UM.Id
			LEFT OUTER JOIN cte1 ON UM.ID = cte1.[user_id]
			WHERE UM.UserStatus = 1
				AND UM.Id != @AGENTID
				AND UM.UserName != 'unfyd-admin'
				AND UM.ProcessId = @PROCESSID
				AND UM.IsloggedIn = 1
				--AND UM.Id IN (SELECT agentid FROM UNFYD_TALK_REALTIME_AgentDetail WITH (NOLOCK)
				--WHERE CAST(createddatetime AS DATE) = CAST(GETDATE() AS DATE) AND processes = @PROCESSID)
			ORDER BY Um.CreatedOn DESC
		END



		IF (@FLAG = 'GETLOCKEDUSERS')
		BEGIN
	
			select @PRODUCTID = Id from UNFYD_PRODUCTS where ProductName = 'HUB ADMIN'

		--changes made by snehalk                                                                                          
			SELECT @MaxIncorrectPasswordAttempt = ConfigValue
			FROM AdminConfiguration with (NOLOCK)
			WHERE ConfigName = 'IncorrectAttemptRequiredToLockUser'
				AND ProcessId = @PROCESSID
				--print @MaxIncorrectPasswordAttempt                                                                                         
				;

			WITH cte (
				agentid
				,Created_DateTime
				,Id
				)
			AS (
				SELECT AgentID
					,MAX(Created_DateTime) AS Created_DateTime
					,MAX(Id)
				FROM USER_DISABLE_TRACKING
				WHERE isactive = 0
				GROUP BY AgentID
				)
				,cte1 (
				[user_id]
				,createddate
				,Id
				,loginAttempt
				)
			AS (
				--select [user_id], max(createddate) as Created_DateTime ,max(Id ),max(loginAttempt)                                                                                          
				--from passwordhistory                                                                          
				-- where loginAttempt > @MaxIncorrectPasswordAttempt                    --group by [user_id]                                                                                             
				SELECT [user_id]
					,createddate AS Created_DateTime
					,Id
					,loginAttempt
				FROM passwordhistory
				WHERE loginAttempt >= @MaxIncorrectPasswordAttempt
					-- group by [user_id]                                                                                                 
					--ORDER BY id DESC  
				)
			SELECT 
			 
			 --UM.Isloggedin
			 CASE  WHEN um.IsloggedIn = 1 --OR ISNULL(US.UserId,'') != ''  
			   THEN 'Logged In'
			   ELSE 'Logged Out' END AS [Login Status]
			    --,CASE  WHEN cte1.ID != 0 THEN 'Locked' ELSE 'Active' END AS [Account Status]
				,CASE  WHEN um.IsLock != 0 THEN 'Locked' ELSE 'Active' END AS [Account Status]
				,CASE 
					WHEN CTE.ID != 0
						THEN CTE.ID
					ELSE '0'
					END AS LockedAgent
				,CASE 
					WHEN cast(cte1.loginAttempt AS INT) >= @MaxIncorrectPasswordAttempt
						THEN cte1.id
					ELSE '0'
					END AS BlockedUser
				,CASE 
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) > @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) != 0
							)
						THEN 'User is locked due to idle behavior and attempt of wrong password.'
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) = 0
							)
						THEN 'User is enabled.'
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) >= @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) = 0
							)
						THEN 'Agent is locked due to attempt exceed of wrong passowrd.'
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) != 0
							)
						THEN 'Agent is locked due to idle behavior.'
					ELSE 'User is enabled.'
					END AS BlockedReason
				,'' [Sr.no]
				,UM.Id as Actionable
				,um.Id
				,um.UserName [Username]
				,um.FirstName [First Name]
				,um.LastName [Last Name]
				,um.AliasName as [Alias Name]
				,um.EmailId as [Email Id]
				,um.ContactNumber as [Contact Number]
				,um.LanguageCode as [Language Code]
				,um.EmployeeId as [Employee Id]
				,um.timezone as [Time Zone]
				,um.starttime as [Start Time]
				,um.endtime as [End Time]
				,pm.Name AgentType
				,Um.CreatedOn CreatedOn1
				,DENSE_RANK() OVER (
					ORDER BY um.Id DESC
					) AS SrNo
				,CASE 
					WHEN um.UserStatus = 1
						THEN 'Active'
					ELSE 'Inactive'
					END UserStatus
				,UC.UserName AS 'Created By'
				--,dbo.fngetdateformat(um.CreatedOn) AS 'Created On'
				,dbo.[unfyd_fn_adm_getdatetime](um.CreatedOn,@PROCESSID,@PRODUCTID) 'Created On'

				,UN.UserName AS 'Modified By'        
				-- am.ConfigValue as ConfigValue,                                                                                               
				--dbo.fngetdateformat(um.ModifiedOn) AS 'Modified On'
				,dbo.[unfyd_fn_adm_getdatetime](um.ModifiedOn,@PROCESSID,@PRODUCTID) 'Modified On'

				,um.ContactNumber
				,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN SkillName IS NULL
										THEN ''
									ELSE SkillName
									END
							FROM AgentSkillMapping A
							JOIN SkillMaster ON SkillId = SkillMaster.Id
							WHERE A.AgentId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Skill]
				,isnull(stuff((
							SELECT ', ' + GrpMst.GroupName
							FROM GroupMapping GrpMap
							JOIN Group_Master GrpMst ON GrpMap.Groupid = GrpMst.GroupID
							WHERE GrpMap.userid = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Group]
				,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN [Name] IS NULL
										THEN ''
									ELSE [Name]
									END
							FROM unfyd_user_product_mapping A
							JOIN ProfileMaster B ON A.RoleId = B.Id
							WHERE A.UserId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Role]
				,isnull((
							SELECT dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName)
							FROM ChannelMapping CMap
							JOIN ChannelMaster CM ON CMap.channelid = CM.Id
							WHERE CMap.userid = um.Id
							FOR XML PATH('')
							), '') AS [Channel]
				,UM.LanguageCode
				,isnull(stuff((
							SELECT ', ' + pm.ProcessName
							FROM UNFYD_TALK_USERPROCESSMAPPING upm
							JOIN ProcessMaster pm ON upm.ProcessId = pm.ProcessId
							WHERE upm.UserId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS ProcessName
			FROM USERMASTER UM with (NOLOCK)
			LEFT OUTER JOIN PROFILEMASTER PM ON UM.PROFILEID = PM.ID
			LEFT OUTER JOIN USERMASTER UC ON UM.CreatedBy = UC.ID
			LEFT OUTER JOIN USERMASTER UN ON UM.ModifiedBy = UN.Id
			LEFT OUTER JOIN USER_DISABLE_TRACKING T ON UM.Id = T.AgentID
			LEFT OUTER JOIN UNFYD_TALK_USERPROCESSMAPPING UPM ON UPM.UserId = UM.Id
			LEFT OUTER JOIN cte ON cte.agentid = UM.Id
			LEFT OUTER JOIN cte1 ON UM.ID = cte1.[user_id]
			WHERE UM.UserStatus = 1
				AND UM.Id != @AGENTID
				AND UM.UserName != 'unfyd-admin'
				AND UM.ProcessId = @PROCESSID
				AND UM.Id IN (SELECT distinct ph.user_id FROM USERMASTER U WITH (NOLOCK) LEFT OUTER JOIN passwordhistory 
				ph WITH (NOLOCK) ON U.Id = ph.user_id  
				where ph.loginAttempt > 0 AND U.ProcessId = @PROCESSID 
				GROUP BY ph.user_id)
			ORDER BY Um.CreatedOn DESC
		--	SELECT 'Unlocked Users' AS 'result'
		END

		IF (@FLAG = 'GETLOCKEDUSERS_EXPORT')
		BEGIN
		--changes made by snehalk                                                                                          
			SELECT @MaxIncorrectPasswordAttempt = ConfigValue
			FROM AdminConfiguration
			WHERE ConfigName = 'IncorrectAttemptRequiredToLockUser'
				AND ProcessId = @PROCESSID
				--print @MaxIncorrectPasswordAttempt                                                                                         
				;

			WITH cte (
				agentid
				,Created_DateTime
				,Id
				)
			AS (
				SELECT AgentID
					,MAX(Created_DateTime) AS Created_DateTime
					,MAX(Id)
				FROM USER_DISABLE_TRACKING
				WHERE isactive = 0
				GROUP BY AgentID
				)
				,cte1 (
				[user_id]
				,createddate
				,Id
				,loginAttempt
				)
			AS (
				--select [user_id], max(createddate) as Created_DateTime ,max(Id ),max(loginAttempt)                                                                                          
				--from passwordhistory                                                                          
				-- where loginAttempt > @MaxIncorrectPasswordAttempt                    --group by [user_id]                                                                                             
				SELECT [user_id]
					,createddate AS Created_DateTime
					,Id
					,loginAttempt
				FROM passwordhistory
				WHERE loginAttempt >= @MaxIncorrectPasswordAttempt
					-- group by [user_id]                                                                                                 
					--ORDER BY id DESC  
				)
			SELECT ROW_NUMBER() OVER (ORDER BY um.Id DESC) [Sr No]
				,CASE 
					WHEN CTE.ID != 0
						THEN CTE.ID
					ELSE '0'
					END AS LockedAgent
				,CASE 
					WHEN cast(cte1.loginAttempt AS INT) >= @MaxIncorrectPasswordAttempt
						THEN cte1.id
					ELSE '0'
					END AS BlockedUser
				,CASE 
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) > @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) != 0
							)
						THEN 'User is locked due to idle behavior and attempt of wrong password.'
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) = 0
							)
						THEN 'User is enabled.'
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) >= @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) = 0
							)
						THEN 'Agent is locked due to attempt exceed of wrong passowrd.'
					WHEN (
							cast(isnull(cte1.loginAttempt, 0) AS INT) < @MaxIncorrectPasswordAttempt
							AND isnull(CTE.ID, 0) != 0
							)
						THEN 'Agent is locked due to idle behavior.'
					ELSE 'User is enabled.'
					END AS BlockedReason
				,um.Id
				,um.UserName [Username]
				,um.FirstName [First Name]
				,um.LastName [Last Name]
				,um.AliasName as [Alias Name]
				,um.EmailId as [Email Id]
				,um.ContactNumber as [Contact Number]
				,um.LanguageCode as [Language Code]
				,um.EmployeeId as [Employee Id]
				,um.timezone as [Time Zone]
				,um.starttime as [Start Time]
				,um.endtime as [End Time]
				,pm.Name AgentType
				,Um.CreatedOn CreatedOn1
				,DENSE_RANK() OVER (
					ORDER BY um.Id DESC
					) AS SrNo
				,CASE 
					WHEN um.UserStatus = 1
						THEN 'Active'
					ELSE 'Inactive'
					END UserStatus
				,UC.UserName AS 'CreatedBy'
				,dbo.fngetdateformat(um.CreatedOn) AS CreatedOn
				,UN.UserName AS 'ModifiedBy'
				,-- am.ConfigValue as ConfigValue,                                                                                               
				dbo.fngetdateformat(um.ModifiedOn) AS ModifiedOn
				,um.ContactNumber
				,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN SkillName IS NULL
										THEN ''
									ELSE SkillName
									END
							FROM AgentSkillMapping A
							JOIN SkillMaster ON SkillId = SkillMaster.Id
							WHERE A.AgentId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Skill]
				,isnull(stuff((
							SELECT ', ' + GrpMst.GroupName
							FROM GroupMapping GrpMap
							JOIN Group_Master GrpMst ON GrpMap.Groupid = GrpMst.GroupID
							WHERE GrpMap.userid = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Group]
				,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN [Name] IS NULL
										THEN ''
									ELSE [Name]
									END
							FROM unfyd_user_product_mapping A
							JOIN ProfileMaster B ON A.RoleId = B.Id
							WHERE A.UserId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Role]
				,isnull(stuff((
							SELECT ', ' + CM.ChannelName
							FROM ChannelMapping CMap
							JOIN ChannelMaster CM ON CMap.channelid = CM.Id
							WHERE CMap.userid = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS [Channel]
				,UM.LanguageCode
				,isnull(stuff((
							SELECT ', ' + pm.ProcessName
							FROM UNFYD_TALK_USERPROCESSMAPPING upm
							JOIN ProcessMaster pm ON upm.ProcessId = pm.ProcessId
							WHERE upm.UserId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS ProcessName
			FROM USERMASTER UM
			LEFT OUTER JOIN PROFILEMASTER PM ON UM.PROFILEID = PM.ID
			LEFT OUTER JOIN USERMASTER UC ON UM.CreatedBy = UC.ID
			LEFT OUTER JOIN USERMASTER UN ON UM.ModifiedBy = UN.Id
			LEFT OUTER JOIN USER_DISABLE_TRACKING T ON UM.Id = T.AgentID
			LEFT OUTER JOIN UNFYD_TALK_USERPROCESSMAPPING UPM ON UPM.UserId = UM.Id
			LEFT OUTER JOIN cte ON cte.agentid = UM.Id
			LEFT OUTER JOIN cte1 ON UM.ID = cte1.[user_id]
			WHERE UM.UserStatus = 1
				AND UM.Id != @AGENTID
				AND UM.UserName != 'unfyd-admin'
				AND UM.ProcessId = @PROCESSID
				AND UM.Id IN (SELECT distinct ph.user_id FROM USERMASTER U WITH (NOLOCK) LEFT OUTER JOIN passwordhistory 
				ph WITH (NOLOCK) ON U.Id = ph.user_id  
				where ph.loginAttempt > 0 AND U.ProcessId = @PROCESSID 
				GROUP BY ph.user_id)
			ORDER BY Um.CreatedOn DESC
			SELECT 'Unlocked Users' AS 'result'
		END

		IF (@FLAG = 'RESETPASSWORD')
		BEGIN
			SELECT @PASSWORD = (SELECT TOP (1) ConfigValue FROM adminconfiguration  WITH (NOLOCK)  WHERE ConfigName = 'DefaultPassword')
			UPDATE UserMaster SET Password = @PASSWORD WHERE Id = @ID AND ProcessId = @PROCESSID
		END

		IF (@FLAG = 'FORCELOGGEDOUT')
		BEGIN
		   UPDATE UserMaster SET IsloggedIn = 0 WHERE Id = @ID AND ProcessId = @PROCESSID
		END

		IF (@FLAG = 'RESETLOCKUSER')
		BEGIN
		   UPDATE passwordhistory SET loginAttempt=0 WHERE user_id = @ID
		END

		IF (@FLAG = 'CHECK_USERNAME')
		BEGIN
			IF NOT EXISTS (SELECT 1 FROM UserMaster  WITH (NOLOCK)  WHERE UserName = @USERNAME)
			BEGIN
				Select 'User does not exists' as result;
			END
			ELSE
			BEGIN
				Select 'User already exists' as result;
			END
		END

		IF (@FLAG = 'LOGOUT_INACTIVE_USER')
		BEGIN
			delete from unfyd_user_session where DATEDIFF(MINUTE,ExpirationDateTime,GETDATE()) > 30
		END

			IF @FLAG ='INSERT'
     BEGIN
	 SET @AUDITREFID = NEWID();
		IF (@PASSWORD in (select EncyptPassword from unfyd_block_password_list WITH (NOLOCK) where processid = @PROCESSID and IsDeleted = 0))
		BEGIN 
			SELECT 'Blocked Password' as result
		END
		ELSE
		BEGIN 
		IF NOT EXISTS (SELECT 1 FROM UserMaster WITH (NOLOCK)  WHERE UserName = @USERNAME AND Processid != @PROCESSID)
		 BEGIN
				IF NOT EXISTS (SELECT 1 FROM UserMaster WITH (NOLOCK)  WHERE UserName = @USERNAME AND [Password] = [Password] AND ProcessId = @PROCESSID )
		  BEGIN
		      IF NOT EXISTS (SELECT 1 FROM UserMaster WITH (NOLOCK)  WHERE EmployeeId = @EMPLOYEEID AND [Password] = [Password] AND ProcessId = @PROCESSID)
               BEGIN
				INSERT INTO UserMaster(processid,
				FirstName,LastName,AliasName,ContactNumber,EmailId,LanguageCode,UserName,[Password],EmployeeId,ProfileId,IsloggedIn,CountryCode,IsDeleted,ProfilePic,CreatedBy,CreatedOn,UserStatus,IsResetPassword,PublicIP,BrowserVersion,BrowserName,ADAuth,MPIN)
				VALUES(@PROCESSID,@FIRSTNAME,@LASTNAME,@ALIASNAME,@CONTACTNUMBER,@EMAILID,@LANGUAGECODE,@USERNAME,@PASSWORD,@EMPLOYEEID,@PROFILEID,0,@COUNTRYCODE,0,@PROFILEPIC,@CREATEDBY,GETDATE(),1,0,@PUBLICIP,@BROWSERVERSION,@BROWSERNAME,@ADAUTH,@MPIN)

			 SET @LID = SCOPE_IDENTITY(); -- Retrieve the ID of the newly inserted user
                
                SET @Langjson = REPLACE(@Langjson, '\"', '"');
                DROP TABLE IF EXISTS #temp;
                
                CREATE TABLE #temp (
                    UserId BIGINT,
                    LanguageCode NVARCHAR(100),
                    LanguageProficiency NVARCHAR(100),
					DefaultLanguage bit,
                    ProcessId INT,
                    Productid INT
                );
                
                INSERT INTO #temp (UserId, LanguageCode, LanguageProficiency,DefaultLanguage, ProcessId, Productid)
                SELECT @ID, LanguageCode, LanguageProficiency,DefaultLanguage, 1, NULL
                FROM OPENJSON(@Langjson)
                WITH (
                    LanguageCode NVARCHAR(100) '$.languagecode',
                    LanguageProficiency NVARCHAR(200) '$.languageProficiency',
					DefaultLanguage NVARCHAR(200) '$.defaultlanguage'
                );
                
                INSERT INTO unfyd_user_lang_mapping (UserId, LanguageCode, LanguageProficiency,IsDefaultLang, ProcessId, Productid, CreatedOn, CreatedBy, PublicIP, PrivateIP, BrowserName, BrowserVersion)
                SELECT @LID, T1.LanguageCode, T1.LanguageProficiency,T1.DefaultLanguage, T1.ProcessId, T1.Productid, GETDATE(), @CREATEDBY, @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION
                FROM #temp T1;

				SET @ID = SCOPE_IDENTITY();
				BEGIN
					insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
					values('Users','INSERT','New Value',Cast((SELECT * FROM UserMaster WITH (NOLOCK) WHERE ID = CAST(@LID as bigint) FOR JSON PATH) as text),@AUDITREFID,@CREATEDBY,GETDATE(),@PUBLICIP,
					@IP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
				END

				SELECT * from UserMaster WITH (NOLOCK)  where Id = @LID;
			   END
			   ELSE
			   BEGIN
                SELECT 'EmployeeId already exists' AS result;
               END
			  END
			  ELSE
			  BEGIN
				SELECT 'Username ' + @USERNAME + ' already exists' AS result;
			  END
		END
		ELSE
		BEGIN
			SELECT 'Username ' + @USERNAME +' already exists for another process' as result;
		END	
	 END
		END


		IF @FLAG ='UPDATE'
		BEGIN
			IF  EXISTS (SELECT 1 FROM UserMaster WHERE Id = @ID)
			BEGIN
				UPDATE UserMaster SET FirstName = @FIRSTNAME,LastName = @LASTNAME,AliasName=@ALIASNAME,
				CountryCode=@COUNTRYCODE,ContactNumber = @CONTACTNUMBER,EmailId = @EMAILID,LanguageCode = @LANGUAGECODE,
				UserName = @USERNAME ,EmployeeId = @EMPLOYEEID,crmid = @CRMID,
				UserStatus = @USERSTATUS,ProfilePic = @PROFILEPIC,ModifiedBy = @MODIFIEDBY,ModifiedOn = GETDATE()
				,EnableChannelwiseCapacity=@EnableChannelwiseCapacity,rmid=@RMID
				,timezone=@TIMEZONE,starttime=@STARTTIME,endtime=@ENDTIME
				WHERE ID = @ID 
				
			
			EXEC [UNFYD_MAPPED_DETAILS] @ID
				,@skillsmap
				,@AUDITREFID
				,'SKILL'
				,@CREATEDBY
				,@ModifiedBy
				,@IP
				,@CHANNELWISECAPACITY,@PUBLICIP, @PRIVATEIP,@BROWSERNAME,@BROWSERVERSION
									 
			EXEC [UNFYD_MAPPED_DETAILS] @ID
				,@GROUPID
				,@AUDITREFID
				,'GROUP'
				,@CREATEDBY
				,@ModifiedBy
				,@IP
				,@CHANNELWISECAPACITY,@PUBLICIP, @PRIVATEIP,@BROWSERNAME,@BROWSERVERSION

			--EXEC [UNFYD_MAPPED_DETAILS] @ID
			--	,@CHANNELID
			--	,@AUDITREFID
			--	,'CHANNEL'
			--	,@ModifiedBy
			--	,@IP
			--	,@CHANNELWISECAPACITY

			IF (@EnableChannelwiseCapacity != 1)
			BEGIN
				DELETE FROM AgentConfigMapping WHERE AgentId = @ID
				delete from ChannelMapping where userid=@ID 

				Insert into ChannelMapping(userid,channelid,activestatus, CreatedBy,CreatedOn)                                  
				select @ID,Data,1,@CREATEDBY,getdate() from [dbo].[FN_SPLIT](@CHANNELID,',') 

				INSERT INTO agentconfigmapping (agentid,configid,configvalue,mappingstatus,createdby,createdon)
				SELECT @ID,CASE WHEN b.configname = 'Capacity' THEN b.id ELSE '0' END AS ConfigID,RTRIM(LTRIM(@Capacity)),1,@CREATEDBY,Getdate()
				FROM unfyd_adminconfig b WHERE b.ProcessId = @PROCESSID AND b.configname = 'Capacity'
			END
			
		DELETE FROM [UNFYD_TALK_REPORTINGMGRMAP] WHERE UserId = @ID

		select @RMID = Designation from [UNFYD_TALK_REPORTINGMGRMAP] where UserId = RMUserID
		
		INSERT INTO [dbo].[UNFYD_TALK_REPORTINGMGRMAP]([UserId],[Designation],[ReportingManager],RMUserID,[CreatedBy],[CreatedOn])
		VALUES (@ID,@DESIGNATION,@RMID,@RMUSERID,@MODIFIEDBY,GETDATE())

				DELETE FROM unfyd_cc_location_user_map WHERE UserId = @ID

				INSERT INTO unfyd_cc_location_user_map(UserId,CCLocationId,ProcessId,ProductId,CreatedBy,CreatedOn,IsDeleted,
				PublicIP,PrivateIP,BrowserName,BrowserVersion)
				VALUES(@ID,@CCLOCATIONID,@PROCESSID,@PRODUCTID,@MODIFIEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
			END
				
			SELECT 'User Updated successfully' AS result;
	 END











	 IF @FLAG ='UPDATE_USER_PERSONALDETAILS'

	  BEGIN
		      IF NOT EXISTS (SELECT 1 FROM UserMaster  WITH (NOLOCK) WHERE EmployeeId = @EMPLOYEEID AND [Password] = [Password] AND ProcessId = @PROCESSID AND Id != @ID)
		BEGIN
		set @AUDITREFID = NEWID();

			IF  EXISTS (SELECT 1 FROM UserMaster WITH (NOLOCK)  WHERE Id = @ID)
			BEGIN
					IF ISNULL(@Id,'') != ''
					BEGIN
						insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
						values('Users','UPDATE','Old Value',Cast((SELECT * FROM UserMaster WITH (NOLOCK) WHERE ID = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
						@IP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
					END
				UPDATE UserMaster SET
				
				--
				--
				--,
				--EnableChannelwiseCapacity=@EnableChannelwiseCapacity
				
				ProfilePic = @PROFILEPIC,FirstName = @FIRSTNAME,LastName = @LASTNAME,AliasName=@ALIASNAME,CountryCode=@COUNTRYCODE,ModifiedBy=@MODIFIEDBY,ModifiedOn=GETDATE(),
				ContactNumber = @CONTACTNUMBER,EmailId = @EMAILID,LanguageCode = @LANGUAGECODE,UserName = @USERNAME ,EmployeeId = @EMPLOYEEID,PublicIP=@PUBLICIP,ADAuth=@ADAUTH,MPIN=@MPIN
				WHERE ID = @ID 
						IF ISNULL(@Id,'') != ''
								BEGIN
									insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
									values('Users','UPDATE','New Value',Cast((SELECT * FROM UserMaster WITH (NOLOCK) WHERE ID = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
									@IP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
								END
			--	UserStatus = @USERSTATUS,crmid = @CRMID,rmid=@RMID,
			--	timezone=@TIMEZONE,starttime=@STARTTIME,endtime=@ENDTIME,
			--	ModifiedBy = @MODIFIEDBY,ModifiedOn = GETDATE()
			--	WHERE ID = @ID 
				
			
			--EXEC [UNFYD_MAPPED_DETAILS] @ID
			--	,@skillsmap
			--	,@AUDITREFID
			--	,'SKILL'
			--	,@ModifiedBy
			--	,@IP
			--	,@CHANNELWISECAPACITY

			--EXEC [UNFYD_MAPPED_DETAILS] @ID
			--	,@GROUPID
			--	,@AUDITREFID
			--	,'GROUP'
			--	,@ModifiedBy
			--	,@IP
			--	,@CHANNELWISECAPACITY

			--EXEC [UNFYD_MAPPED_DETAILS] @ID
			--	,@CHANNELID
			--	,@AUDITREFID
			--	,'CHANNEL'
			--	,@ModifiedBy
			--	,@IP
			--	,@CHANNELWISECAPACITY

			--IF (@EnableChannelwiseCapacity != 1)
			--BEGIN
			--	DELETE FROM AgentConfigMapping WHERE AgentId = @ID
			--	delete from ChannelMapping where userid=@ID 

			--	Insert into ChannelMapping(userid,channelid,activestatus, CreatedBy,CreatedOn)                                  
			--	select @ID,Data,1,@CREATEDBY,getdate() from [dbo].[FN_SPLIT](@CHANNELID,',') 

			--	INSERT INTO agentconfigmapping (agentid,configid,configvalue,mappingstatus,createdby,createdon)
			--	SELECT @ID,CASE WHEN b.configname = 'Capacity' THEN b.id ELSE '0' END AS ConfigID,RTRIM(LTRIM(@Capacity)),1,@CREATEDBY,Getdate()
			--	FROM unfyd_adminconfig b WHERE b.ProcessId = @PROCESSID AND b.configname = 'Capacity'
			--END
			
		--DELETE FROM [UNFYD_TALK_REPORTINGMGRMAP] WHERE UserId = @ID
		
		--INSERT INTO [dbo].[UNFYD_TALK_REPORTINGMGRMAP]([UserId],[Designation],[ReportingManager],[CreatedBy],[CreatedOn])
		--VALUES (@ID,@DESIGNATION,@RMID,@MODIFIEDBY,GETDATE())

		--		DELETE FROM unfyd_cc_location_user_map WHERE UserId = @ID

		--		INSERT INTO unfyd_cc_location_user_map(UserId,CCLocationId,ProcessId,ProductId,CreatedBy,CreatedOn,IsDeleted,
		--		PublicIP,PrivateIP,BrowserName,BrowserVersion)
		--		VALUES(@ID,@CCLOCATIONID,@PROCESSID,@PRODUCTID,@MODIFIEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)


		
							-- Delete all existing records for the given HolidayId
							DELETE FROM unfyd_user_lang_mapping WHERE UserId = @ID;

							-- Replace escaped quotes in the JSON string
							SET @LANGJSON = REPLACE(@LANGJSON, '\"', '"');

							-- Ensure any previous temporary table is dropped
							IF OBJECT_ID('tempdb..#temp2') IS NOT NULL
								DROP TABLE #temp2;

							-- Parse the JSON into a temporary table
							SELECT 
								languagecode AS LanguageCode, 
								languageProficiency AS LanguageProficiency,
								defaultlanguage AS DefaultLanguage
							INTO #temp2 
							FROM OPENJSON(@LANGJSON) 
							WITH (
								languagecode NVARCHAR(100) '$.languagecode',
								languageProficiency NVARCHAR(200) '$.languageProficiency',
								defaultlanguage bit '$.defaultlanguage'
								
							);

							-- Insert new records into the mapping table
							INSERT INTO unfyd_user_lang_mapping
								(UserId, LanguageCode, LanguageProficiency,IsDefaultLang, CreatedOn, CreatedBy, PublicIP, PrivateIP, BrowserName, BrowserVersion)
							SELECT 
								@ID, t.LanguageCode, t.LanguageProficiency,t.DefaultLanguage, GETDATE(), @CREATEDBY, @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION
							FROM #temp2 t;

							-- Drop the temporary table
							DROP TABLE #temp2;

			END
				
			SELECT 'User Updated successfully' AS result;
			END
			 ELSE
			   BEGIN
                SELECT 'EmployeeId already exists' AS result;
               END
			   
	 END

	 
		IF @FLAG ='UPDATE_USER_CCDETAIL'
		BEGIN
			IF  EXISTS (SELECT 1 FROM UserMaster  WITH (NOLOCK) WHERE Id = @ID)
			BEGIN
					SET @AUDITREFID = NEWID();
							----------AUDIT-----------
							--IF ISNULL(@ID,'') != ''
							--BEGIN
							--	insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
							--	values('Users-CCDeatils','UPDATE','Old Value',Cast((SELECT * FROM UserMaster  WITH (NOLOCK) WHERE Id = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
							--	@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
							--END 
							----------AUDIT-----------
						        UPDATE UserMaster SET UserStatus = @USERSTATUS,crmid = @CRMID,rmid=@RMID,
								timezone=@TIMEZONE,starttime=@STARTTIME,endtime=@ENDTIME,
								ModifiedBy = @MODIFIEDBY,ModifiedOn = GETDATE()
								WHERE ID = @ID 

								----------AUDIT-----------
								--IF ISNULL(@ID,'') != ''
								--BEGIN
								--	insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
								--	values('Users-CCDeatils','UPDATE','New Value',Cast((SELECT * FROM UserMaster WITH (NOLOCK) WHERE Id = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
								--	@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
								--END 
								----------AUDIT-----------
                  ---------------------  SKILL && GROUP MAPPING ------------------------------------------------------------------
				    --   EXEC [UNFYD_MAPPED_DETAILS] @Flag ='SKILL',@AgentId = @ID,@MappedId = @skillsmap,@CHANNELWISECAPACITY = @CHANNELWISECAPACITY,@IP = @IP,@AUDITREFID = @AUDITREFID,
					   --@MODIFIEDBY= @MODIFIEDBY,@BROWSERNAME = @BROWSERNAME,@BROWSERVERSION = @BROWSERVERSION,@PUBLICIP =@PUBLICIP,@PRIVATEIP = @PRIVATEIP


        --               EXEC [UNFYD_MAPPED_DETAILS] @Flag ='GROUP',@AgentId = @ID,@MappedId = @GROUPID,@CHANNELWISECAPACITY = @CHANNELWISECAPACITY,@IP = @IP,@AUDITREFID = @AUDITREFID,
					   --@MODIFIEDBY= @MODIFIEDBY,@BROWSERNAME = @BROWSERNAME, @BROWSERVERSION = @BROWSERVERSION,@PUBLICIP =@PUBLICIP,@PRIVATEIP = @PRIVATEIP
                   ---------------------  SKILL && GROUP MAPPING ------------------------------------------------------------------
			
								EXEC [UNFYD_MAPPED_DETAILS] @ID
									,@skillsmap
									,@AUDITREFID
									,'SKILL'
									,@CREATEDBY
									,@ModifiedBy
									,@IP
									,@CHANNELWISECAPACITY
									,''
									,''
									,''
									,''
									,@UNIQUEID
									 
								EXEC [UNFYD_MAPPED_DETAILS] @ID
									,@GROUPID
									,@AUDITREFID
									,'GROUP'
									,@CREATEDBY
									,@ModifiedBy
									,@IP
									,@CHANNELWISECAPACITY
									,''
									,''
									,''
									,''
									,@UNIQUEID

									----------AUDIT-----------
									IF ISNULL(@ID,'') != ''
									BEGIN
										insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
										values('Users-RPManager','DELETE','Soft Delete',Cast((SELECT * FROM [UNFYD_TALK_REPORTINGMGRMAP] WITH (NOLOCK) WHERE UserId = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
										@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)				
									END 
									--------------------------				
									DELETE FROM [UNFYD_TALK_REPORTINGMGRMAP] WHERE UserId = @ID
						 	
									select @RMID = [Designation] from [UNFYD_TALK_REPORTINGMGRMAP] where UserId = @RMUserID
		
									INSERT INTO [dbo].[UNFYD_TALK_REPORTINGMGRMAP]([UserId],[Designation],[ReportingManager],[RMUserID],[CreatedBy],[CreatedOn])
									VALUES (@ID,@DESIGNATION,@RMID,@RMUSERID,@MODIFIEDBY,GETDATE())
									----------AUDIT-----------
									IF ISNULL(@ID,'') != ''
									BEGIN
											insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
											values('Users-RPManager','INSERT','New Value',Cast((SELECT * FROM [UNFYD_TALK_REPORTINGMGRMAP] WITH (NOLOCK) WHERE UserId = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
											@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
									END 
									----------AUDIT-----------


									----------AUDIT-----------
									IF ISNULL(@ID,'') != ''
									BEGIN
										insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
										values('Users-CCLocation','DELETE','Soft Delete',Cast((SELECT * FROM unfyd_cc_location_user_map WITH (NOLOCK) WHERE UserId = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
										@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)				
									END 
									--------------------------
									DELETE FROM unfyd_cc_location_user_map WHERE UserId = @ID

									INSERT INTO unfyd_cc_location_user_map(UserId,CCLocationId,ProcessId,ProductId,CreatedBy,CreatedOn,IsDeleted,
									PublicIP,PrivateIP,BrowserName,BrowserVersion)
									VALUES(@ID,@CCLOCATIONID,@PROCESSID,@PRODUCTID,@MODIFIEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
									----------AUDIT-----------
									IF ISNULL(@ID,'') != ''
									BEGIN
											insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
											values('Users-CCLocation','INSERT','New Value',Cast((SELECT * FROM unfyd_cc_location_user_map WITH (NOLOCK) WHERE UserId = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
											@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
									END 
									----------AUDIT-----------


									----------------shift mapping-----------------------------------
									insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
											values('Users-ShiftMapping','Delete','Old Value',Cast((SELECT * FROM unfyd_user_shift_map WITH (NOLOCK) WHERE UserId = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
											@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)

									DELETE FROM unfyd_user_shift_map  WHERE UserId = @ID

									INSERT INTO unfyd_user_shift_map (UserId,shiftId,ProcessId,CreatedBy,CreatedOn,IsDeleted,
									PublicIP,PrivateIP,BrowserName,BrowserVersion)
									VALUES(@ID,@SHIFTID,@PROCESSID,@MODIFIEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)

									insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
											values('Users-ShiftMapping','INSERT','New Value',Cast((SELECT * FROM unfyd_user_shift_map WITH (NOLOCK) WHERE UserId = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
											@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
									----------------shift mapping-----------------------------------

									----------------department mapping-----------------------------------
									insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
											values('Users-DepartmentMapping','Delete','Old Value',Cast((SELECT * FROM unfyd_user_Department_mapping WITH (NOLOCK) WHERE UserId = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
											@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
									DELETE FROM unfyd_user_Department_mapping  WHERE UserId = @ID

									INSERT INTO unfyd_user_Department_mapping (UserId,DepartmentId,ProcessId,CreatedBy,CreatedOn,IsDeleted,
									PublicIP,PrivateIP,BrowserName,BrowserVersion)
									VALUES(@ID,@DEPARTMENTID,@PROCESSID,@MODIFIEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)

									insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
											values('Users-DepartmentMapping','INSERT','New Value',Cast((SELECT * FROM unfyd_user_Department_mapping WITH (NOLOCK) WHERE UserId = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
											@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
									----------------department mapping-----------------------------------

									----------------organisation structure mapping-----------------------------------
									insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
											values('Users-OrganisationStructureMapping','Delete','Old Value',Cast((SELECT * FROM unfyd_user_organisation_structure_mapping WITH (NOLOCK) WHERE UserId = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
											@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)

									DELETE FROM unfyd_user_organisation_structure_mapping  WHERE UserId = @ID

									INSERT INTO unfyd_user_organisation_structure_mapping (UserId,OrganisationId,ProcessId,CreatedBy,CreatedOn,IsDeleted,
									PublicIP,PrivateIP,BrowserName,BrowserVersion)
									VALUES(@ID,@ORGANISATIONID,@PROCESSID,@MODIFIEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)

									insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
											values('Users-OrganisationStructureMapping','INSERT','New Value',Cast((SELECT * FROM unfyd_user_organisation_structure_mapping WITH (NOLOCK) WHERE UserId = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
											@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
									----------------organisation structure mapping-----------------------------------

									
									-----------------------------lob---------------------------

									insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
											values('Users-UserLOBMapping','Delete','Old Value',Cast((SELECT * FROM unfyd_user_lob_map WITH (NOLOCK) WHERE UserId = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
											@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)

									DELETE FROM unfyd_user_lob_map  WHERE UserId = @ID
									INSERT INTO unfyd_user_lob_map (UserId,LobId,SeekProcessID,ProcessId,CreatedBy,CreatedOn,IsDeleted,
									PublicIP,PrivateIP,BrowserName,BrowserVersion)
									VALUES(@ID,@LOBID,@SEEKPROCESSID,@PROCESSID,@MODIFIEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION)
									
									insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
											values('Users-UserLOBMapping','INSERT','New Value',Cast((SELECT * FROM unfyd_user_lob_map WITH (NOLOCK) WHERE UserId = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
											@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
									-----------------------------lob---------------------------
			END
				
			SELECT 'User Updated successfully' AS result;
	 END


	IF @FLAG ='DELETE'
	 BEGIN
	    	select @USERNAME = UserName from UserMaster where  ID = @ID 
		    UPDATE UserMaster SET userstatus  = 0,isDeleted = 1,DeletedBy = @DELETEDBY,DeletedOn = GETDATE()
		    WHERE ID = @ID 

		  SELECT 'Username ' + @USERNAME + ' deleted successfully' AS result;
	 END

	IF @FLAG ='GETALL'
	BEGIN
	 select * from UserMaster  WITH (NOLOCK) 
	 where IsDeleted = 0 
	END

    IF @FLAG ='GET'
	BEGIN
     select '' as [Sr No],Id as Actionable,
	 UserName,[Password],ProfileId,FirstName,LastName,EmployeeId,UserStatus,
	 IsloggedIn,[IP],[Port],Processid,UniqueUserId,LanguageCode,EmailId,ProfilePic,
	 PrimaryBackupId,SecondaryBackupId,TertiaryBackupId,ContactNumber,IsFirstTimeLogin,
	 IsResetPassword,ProfileType,ProfileSubType,ContactID,EnableChannelwiseCapacity,
	 CreatedBy,IsDeleted,DeletedBy,PublicIP,PrivateIP,BrowserName,BrowserVersion,CountryCode,AliasName
	 from UserMaster 
	 where IsDeleted = 0 and ProcessId =@PROCESSID and ((@ID is null) or (Id=@ID));
	END

	IF @FLAG ='EDIT'
	BEGIN
	Select Id,
	 UM.FirstName,UM.LastName,UM.AliasName,UM.ContactNumber,UM.EmailId,UM.LanguageCode,UM.UserName,UM.[Password],
	 UM.crmid,UM.timezone,UM.starttime,UM.endtime
	 ,isnull(STUFF((
							SELECT ', ' + CASE 
									WHEN SkillName IS NULL
										THEN ''
									ELSE SkillName
									END
							FROM AgentSkillMapping A
							JOIN SkillMaster ON SkillId = SkillMaster.Id
							WHERE A.AgentId = um.Id
							FOR XML PATH('')
							), 1, 1, ''), '') AS Skill
	from UserMaster UM  WITH (NOLOCK) 
	where ((@ID is null) or (Id=@ID));
	END

	IF @FLAG = 'INSERT_CHANNELWISE_CAPACITY'
	BEGIN
		--IF NOT EXISTS (SELECT 1 FROM ChannelMapping WHERE channelid = @CHANNELID AND userid = @AGENTID)
		--BEGIN
			DELETE FROM ChannelMapping WHERE userid = @AGENTID AND channelid = @CHANNELID

			INSERT INTO ChannelMapping (userid,channelid,activestatus,CreatedBy,CreatedOn,InboundCapacity,OutboundCapacity,fullcapacity,
			IsDeleted,PublicIP,PrivateIP,BrowserName,BrowserVersion)		
			SELECT @AGENTID,@CHANNELID,1,@CREATEDBY,getdate(),@INBOUND,@OUTBOUND,@FULLCAPACITY,0,@PUBLICIP,@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION
			
			SELECT 'Users added successfully' as result;
		--END
	END

	IF @FLAG = 'DELETE_CHANNELWISE_CAPACITY'
	BEGIN
		DELETE FROM ChannelMapping WHERE userid = @AGENTID AND channelid = @CHANNELID
	    
		DELETE FROM unfyd_user_channelsource_map WHERE userid = @AGENTID AND channelid = @CHANNELID  AND ChannelSourceId = @CHANNELSOURCEID

		SELECT 'Data deleted successfully' as result;
	END

	IF @FLAG = 'GET_CHANNELWISE_CAPACITY'
	BEGIN
		SELECT * FROM ChannelMapping  WITH (NOLOCK)  WHERE userid = @AGENTID
	END
	
	IF @FLAG = 'GET_CHANNELWISE_CAPACITY_SERIES'
	BEGIN
		SELECT * FROM ChannelMapping  WITH (NOLOCK)  WHERE userid = @AGENTID
		select * from unfyd_user_channelsource_map  WITH (NOLOCK)  where UserId = @AGENTID
		select EnableChannelwiseCapacity from UserMaster  WITH (NOLOCK)  where Id = @AGENTID
		select ConfigValue Capacity from AgentConfigMapping  WITH (NOLOCK)  where AgentId = @AGENTID
		select AccountID ,AccountName from  unfyd_user_link_acc_map WITH (NOLOCK)  where UserId = @AGENTID
		select * from GroupMapping WITH (NOLOCK) where userid=@AGENTID

	END


	 --IF @FLAG = 'GET_USER_PROFILE_DATA'
	 --BEGIN
		--select top(1) tab1.Id,tab1.Username as 'UserName',tab1.Password,tab1.CRMID as 'crmid',tab1.ProfileId,tab1.[FirstName],tab1.[LastName],tab1.[EmployeeId],tab1.[UserStatus],tab1.[CreatedBy],
		--tab1.[CreatedOn] ,tab1.[ModifiedBy] ,tab1.[ModifiedOn] ,tab1.[IsloggedIn] ,tab1.[IP] ,tab1.[Port] ,tab1.[Processid] ,tab1.[UniqueUserId] ,tab1.[LanguageCode] ,tab1.[EmailId] ,
		--tab1.[AgentLoadGroupType],tab1.[ProfilePic] ,tab1.[PrimaryBackupId],tab1.[SecondaryBackupId],tab1.[TertiaryBackupId],tab1.[ContactNumber] ,tab1.[IsResetPassword],
		--tab1.[IsFirstTimeLogin],tab1.[Number],tab1.[ProfileType],tab1.[EnableChannelwiseCapacity],tab1.[IsDeleted],tab1.[PublicIP],
		--tab1.[PrivateIP],tab1.[BrowserName],tab1.[BrowserVersion],tab1.[DeletedBy],tab1.[DeletedOn],tab1.[AliasName],tab1.[CountryCode] ,
		--tab1.[Timezone],tab1.[StartTime] as 'starttime',tab1.[EndTime] as 'endtime' ,tab1.[RMID],tab1.[ProfileSubType] ,tab1.[ContactID],tab1.Capacity,
		--tab2.SkillId, tab3.GroupId,tab4.ChannelId,tab5.ProductId,
		--UCL.CCLocation CCLocationId,URM.Designation,URM.ReportingManager,URM.RMUserID from 
		--(SELECT UM.*,RTRIM(LTRIM(ACM.ConfigValue)) Capacity FROM UserMaster UM WITH (NOLOCK)
		--LEFT OUTER JOIN AgentConfigMapping ACM WITH (NOLOCK) ON UM.Id = ACM.AgentId			
		--WHERE UM.id = @AGENTID)tab1 
		--LEFT OUTER JOIN 
		--(select agentid,string_agg(sm.skillname,',') SkillId from agentskillmapping asm inner join skillmaster sm on asm.skillid = sm.id
		--where agentid = @AGENTID group by agentid) tab2 on tab1.id = tab2.agentid
		--LEFT OUTER JOIN 
		--(select userid,string_agg(gm.GroupName,',') GroupId from GroupMapping gmap inner join Group_Master gm on gmap.GroupID = gm.GroupID
		--where userid = @AGENTID group by userid) tab3 on tab1.id = tab3.userid
		--LEFT OUTER JOIN 
		--(select userid,string_agg(dbo.unfyd_get_channel_icon(cm.ChannelName),'') ChannelId from ChannelMapping cmap inner join channelmaster cm on cmap.channelid = cm.Id
		--where userid = @AGENTID group by userid) tab4 on tab1.Id = tab4.userid
		--LEFT OUTER JOIN 
		--(select UM1.Id,STRING_AGG(UPM.UnfydProductId,',') ProductId from UserMaster UM1 LEFT OUTER JOIN
		--UNFYD_PRODUCTS_USERMAPPING UPM WITH (NOLOCK) ON UM1.Id = UPM.UserId where UM1.Id = @AGENTID group by UM1.Id) tab5 on tab1.Id = tab5.Id
		--LEFT OUTER JOIN unfyd_cc_location_user_map ULM ON tab1.Id = ULM.UserId AND ULM.UserId = @AGENTID
		--LEFT OUTER JOIN unfyd_cc_location UCL ON ULM.CCLocationId = UCL.Id 
		--LEFT OUTER JOIN UNFYD_TALK_REPORTINGMGRMAP URM ON tab1.Id = URM.UserId
		
		
	 --END


	 
	 IF @FLAG = 'GET_USER_PROFILE_DATA'
	 BEGIN
		select top(1) tab1.Id,tab1.Username as 'UserName',tab1.Password,tab1.CRMID as 'crmid',tab1.ProfileId,tab1.[FirstName],tab1.[LastName],tab1.[EmployeeId],tab1.[UserStatus],tab1.[CreatedBy],
		tab1.[CreatedOn] ,tab1.[ModifiedBy] ,tab1.[ModifiedOn] ,tab1.[IsloggedIn] ,tab1.[IP] ,tab1.[Port] ,tab1.[Processid] ,tab1.[UniqueUserId] ,tab1.[LanguageCode] ,tab1.[EmailId] ,
		tab1.[AgentLoadGroupType],tab1.[ProfilePic] ,tab1.[PrimaryBackupId],tab1.[SecondaryBackupId],tab1.[TertiaryBackupId],tab1.[ContactNumber] ,tab1.[IsResetPassword],
		tab1.[IsFirstTimeLogin],tab1.[Number],tab1.[ProfileType],tab1.[EnableChannelwiseCapacity],tab1.[IsDeleted],tab1.[PublicIP],
		tab1.[PrivateIP],tab1.[BrowserName],tab1.[BrowserVersion],tab1.[DeletedBy],tab1.[DeletedOn],tab1.[AliasName],tab1.[CountryCode] ,
		tab1.[Timezone],tab1.[StartTime] as 'starttime',tab1.[EndTime] as 'endtime' ,tab1.[RMID],tab1.[ProfileSubType] ,tab1.[ContactID],tab1.Capacity,
		tab2.SkillId, tab3.GroupId,'' ChannelId,tab4.ChannelSource,tab5.ProductId,
		UCL.CCLocation CCLocationId,URM.Designation,URM.ReportingManager,URM.RMUserID from 
		(SELECT UM.*,RTRIM(LTRIM(ACM.ConfigValue)) Capacity FROM UserMaster UM WITH (NOLOCK)
		LEFT OUTER JOIN AgentConfigMapping ACM WITH (NOLOCK) ON UM.Id = ACM.AgentId			
		WHERE UM.id = @AgentId)tab1 
		LEFT OUTER JOIN 
		(select agentid,string_agg(sm.skillname,',') SkillId from agentskillmapping asm  WITH (NOLOCK) inner join skillmaster sm  WITH (NOLOCK) on asm.skillid = sm.id
		where agentid = @AgentId group by agentid) tab2 on tab1.id = tab2.agentid
		LEFT OUTER JOIN 
		(select userid,string_agg(gm.GroupName,',') GroupId from GroupMapping gmap  WITH (NOLOCK) inner join Group_Master gm  WITH (NOLOCK) on gmap.GroupID = gm.GroupID
		where userid = @AgentId group by userid) tab3 on tab1.id = tab3.userid
		--LEFT OUTER JOIN 
		--(select distinct userid,string_agg(dbo.unfyd_get_channel_icon(cm.ChannelName),'') ChannelId from ChannelMapping cmap inner join channelmaster cm on cmap.channelid = cm.Id
		--where userid = @AgentId group by userid) tab4 on tab1.Id = tab4.userid
		LEFT OUTER JOIN
		(SELECT @AgentId userid,(select cm.ChannelName,STRING_AGG(ChannelSourceNames,',') ChannelSourceName
		from unfyd_user_channelsource_map cmap   WITH (NOLOCK) 
		inner join channelmaster cm  WITH (NOLOCK) on cmap.channelid = cm.Id
		inner join unfyd_talk_channelsource_mst csm  WITH (NOLOCK) on cmap.ChannelSourceId = csm.Id
		where userid = @AgentId group by userid,cm.ChannelName for json path) ChannelSource) tab4 on tab1.Id = tab4.userid
		LEFT OUTER JOIN 
		(select UM1.Id,STRING_AGG(UPM.UnfydProductId,',') ProductId from UserMaster UM1  WITH (NOLOCK) LEFT OUTER JOIN
		UNFYD_PRODUCTS_USERMAPPING UPM WITH (NOLOCK) ON UM1.Id = UPM.UserId where UM1.Id = @AgentId group by UM1.Id) tab5 on tab1.Id = tab5.Id
		LEFT OUTER JOIN unfyd_cc_location_user_map ULM  WITH (NOLOCK) ON tab1.Id = ULM.UserId AND ULM.UserId = @AgentId
		LEFT OUTER JOIN unfyd_cc_location UCL  WITH (NOLOCK) ON ULM.CCLocationId = UCL.Id 
		LEFT OUTER JOIN UNFYD_TALK_REPORTINGMGRMAP URM  WITH (NOLOCK) ON tab1.Id = URM.UserId
		
		
	 END
	 	
		IF (@FLAG = 'BULK_INSERT')
		BEGIN
			DECLARE @ROLE INT;
			DECLARE @GROUP NVARCHAR(MAX);
			DECLARE @CCLOCATION NVARCHAR(MAX);
			DECLARE @SKILLID NVARCHAR(MAX);
			DECLARE @CHANNEL NVARCHAR(MAX);
			PRINT @GROUPID

			SET @PASSWORD  = 'LNkNCUtwG3j6dREdbzLXvg==';
			SELECT @CCLOCATION =  STRING_AGG(CONVERT(nvarchar,Id),',') FROM unfyd_cc_location WITH (NOLOCK)  where CCLocation in (select data from dbo.FN_SPLIT(@CCLOCATIONID,',')) and ProcessId = @PROCESSID and IsDeleted = 0
			SELECT @SKILLID = STRING_AGG(CONVERT(nvarchar,Id),',') FROM SkillMaster WITH (NOLOCK)  WHERE SkillName IN (select data from dbo.FN_SPLIT(@SKILLSMAP,',')) and Processid = @PROCESSID and IsDeleted = 0;
			SELECT @GROUP = STRING_AGG(CONVERT(nvarchar,GroupID),',') FROM Group_Master WITH (NOLOCK)  WHERE GroupName IN (SELECT DATA FROM dbo.FN_SPLIT(@GROUPID,',')) and Processid = @PROCESSID and IsDeleted = 0;
			PRINT @GROUP
		
			SELECT @ROLE = STRING_AGG(CONVERT(nvarchar,Id),',') FROM ProfileMaster WHERE [Name] in (select data from dbo.FN_SPLIT(@PROFILEID,','));
			SELECT @PRODUCTID = ID FROM UNFYD_PRODUCTS  WITH (NOLOCK)  WHERE ProductName = 'WORKS'

			--SELECT @CHANNELID = STRING_AGG(CONVERT(nvarchar,CM.Id),',') FROM UNFYD_TALK_CHANNEL_PROCESS_MAPPING CPM inner join ChannelMaster CM ON CPM.ChannelId = CM.Id
			--WHERE Processid = @PROCESSID and ChannelName in (select data from dbo.FN_SPLIT(@CHANNELID,','));
			--SELECT * FROM unfyd_user_product_mapping
		
			--IF ISNULL(@ROLE,'') = '' BEGIN select 'Role '+ @PROFILEID +' does not exists' as result END
			--ELSE
			IF ISNULL(@GROUP,'') = '' BEGIN select 'Group '+ @GROUPID +' does not exists' as result END
			ELSE IF ISNULL(@SKILLID,'') = '' BEGIN select 'Skill '+ @SKILLSMAP +' does not exists' as result END
		--	ELSE IF ISNULL(@CHANNELID,'') = '' BEGIN select 'Channel '+ @CHANNELID +' does not exists' as result END
			ELSE IF ISNULL(@CCLOCATION,'') = '' BEGIN select 'Contact Center Location ' + @CCLOCATIONID + ' does not exists' as result  END
			ELSE IF ISNULL(@CHANNELSRCJSON,'') = '' BEGIN select 'Channel Source does not exists' as result END
			ELSE 
			BEGIN
				IF NOT EXISTS (SELECT 1 FROM UserMaster WITH (NOLOCK)  WHERE UserName = @USERNAME AND [Password] = [Password] AND ProcessId = @PROCESSID )
				BEGIN
					INSERT INTO UserMaster(processid,
					FirstName,LastName,AliasName,ContactNumber,EmailId,LanguageCode,UserName,[Password],EmployeeId,ProfileId,IsloggedIn,CountryCode,IsDeleted,ProfilePic,timezone,CreatedBy,CreatedOn,UserStatus,IsResetPassword)
					VALUES(@PROCESSID,@FIRSTNAME,@LASTNAME,@ALIASNAME,@CONTACTNUMBER,@EMAILID,@LANGUAGECODE,@USERNAME,@PASSWORD,@EMPLOYEEID,@PROFILEID,0,@COUNTRYCODE,0,@PROFILEPIC,@TIMEZONE,@CREATEDBY,GETDATE(),1,0)

					SET @ID = SCOPE_IDENTITY();
						

					-- CC LOCATION
					DELETE FROM unfyd_cc_location_user_map WHERE UserId = @ID

					INSERT INTO unfyd_cc_location_user_map(UserId,CCLocationId,ProcessId,ProductId,CreatedBy,CreatedOn,IsDeleted,PublicIP,PrivateIP,BrowserName,BrowserVersion)
					SELECT @ID,DATA,@PROCESSID,@PRODUCTID,@MODIFIEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION FROM DBO.FN_SPLIT(@CCLOCATION,',')

					
					-- SKILLS
					DELETE FROM AgentSkillMapping WHERE AgentId = @ID

					INSERT INTO AgentSkillMapping(AgentId,SkillId,MappingStatus,ProcessId,ProductId,CreatedBy,CreatedOn,IsDeleted,PublicIP,PrivateIP,BrowserName,BrowserVersion)
					SELECT @ID,DATA,1,@PROCESSID,@PRODUCTID,@MODIFIEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION FROM DBO.FN_SPLIT(@SKILLID,',')

				
					-- GROUPS
					DELETE FROM GroupMapping WHERE UserId = CAST(@ID as nvarchar(5))

					INSERT INTO GroupMapping(UserId,Groupid,CreatedBy,CreatedOn,IsDeleted,PublicIP,PrivateIP,BrowserName,BrowserVersion)
					SELECT CAST(@ID as nvarchar(5)),CAST(DATA as bigint),@MODIFIEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION FROM DBO.FN_SPLIT(@GROUP,',')
					
				
					-- Access Control
					DELETE FROM unfyd_user_product_mapping WHERE UserId = @ID AND ProductId = @PRODUCTID

					INSERT INTO unfyd_user_product_mapping(ProductId,UserId,RoleId,AccessControlId,Status,CreatedBy,CreatedOn,IsDeleted)
					SELECT @PRODUCTID,@ID,2,2,1,@CREATEDBY,GETDATE(),0
					SET @CHANNELJSON = REPLACE(@CHANNELJSON, '\"', '"')
					SET @CHANNELSRCJSON = REPLACE(@CHANNELSRCJSON, '\"', '"')

					EXEC [usp_unfyd_ChannelWiseCapacity] @FLAG = 'INSERT_BULK_USER_JSON',@ID = @ID,@json = @CHANNELJSON

					EXEC [usp_unfyd_user_channelsource_map] @FLAG = 'INSERT_BULK_USER_JSON',@AGENTID = @ID,@json = @CHANNELSRCJSON	


					SELECT 'Username added successfully' AS result;
				END
				ELSE
				BEGIN
					SELECT 'Username ' + @USERNAME + ' already exists' AS result;
				END

			END

		END


	 IF @FLAG = 'EXPORT_SAMPLE_DATA'
	 BEGIN
		select 'John' [First Name],'Andrews' [Last Name],'John' [Alias Name],'91' [Country Code],'9878767677' [Contact Number],'johna@unfyd.com' [Email ID],'en,hi' [Language],
		'John' [Username],'EMP-101' [Employee ID],'Mumbai,Delhi' [Contact Center Location],'Gen,Prm' [Skill],'Credit Card,Loan' [Agent Group],'(UTC+05:30) Chennai, Kolkata, Mumbai, New Delhi' [Time Zone],'Agent' [Role],
		'Whatsapp^Webchat' [Channel],'RouteMobile^Yashoda' [Channel Source],'1' [Inbound Capacity],'1' [Outbound Capacity],'Yes' [Full Capacity]
	 END

	 
	  IF @FlAG = 'UPDATE_ATTRIBUTE_MAPPING'
	 BEGIN
			IF  EXISTS (SELECT 1 FROM UserMaster  WITH (NOLOCK)  WHERE Id = @ID)
			BEGIN

			SET @AUDITREFID = NEWID();

				----------AUDIT-----------
				IF ISNULL(@ID,'') != ''
				BEGIN
					insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
					values('Users-AdditionalSettings','UPDATE','Old Value',Cast((SELECT * FROM UserMaster  WITH (NOLOCK) WHERE Id = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
					@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
				END 
				----------AUDIT-----------
      
	         UPDATE UserMaster SET AdditionalSetting = @AdditionalSetting,ModifiedBy = @MODIFIEDBY,ModifiedOn = GETDATE()
				WHERE ID = @ID 
					IF ISNULL(@ID,'') != ''
				BEGIN
					insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
					values('Users-AdditionalSettings','UPDATE','New Value',Cast((SELECT * FROM UserMaster  WITH (NOLOCK) WHERE Id = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
					@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
				END 
				END
				SELECT 'User Updated successfully' AS result;
	END


		 
	 IF @FlAG = 'UNLOCK_USER_ACCOUNT'
	 BEGIN
			update UserMaster set IsLock = 0, LoginAttempt = 0,LastLoginTime = GETDATE() where id = @ID and Processid = @PROCESSID
			update unfyd_user_product_mapping set IsLock = 0, LoginAttempt = 0,LastLoginTime = GETDATE(),LockReason = '' where IsLock = 1 and UserId = @ID 
	
			SELECT 'User Account Unlocked' AS result;
	 END

	 IF @FlAG = 'CHECK_EXISTING_USER'
	 BEGIN
			IF EXISTS (Select 1 from UserMaster with(nolock) where UserName = @USERNAME and UserStatus = 1)
			BEGIN
				SELECT 'User already exists' AS result;
			END
			ELSE
			BEGIN
				SELECT 'User does not exists' AS result;
			END
	 END

	  IF @FLAG = 'GET_USERS_APPROVAL'
	 BEGIN
		SELECT 
			Id,
			UserName, 
			ProfilePic, 
			CONCAT(FirstName, ' ', LastName) AS FullName
		FROM 
			UserMaster WITH (NOLOCK)
		WHERE 
			IsDeleted = 0 and Processid = @PROCESSID;
	END




IF @FLAG='INSERT_LOCATION_DATA'
	BEGIN
		insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
					values('Users-Location','Delete','Old Value',Cast((SELECT * FROM unfyd_user_Branch_mapping  WITH (NOLOCK) WHERE UserId = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
					@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)
		IF @TYPE='BRANCH'
			BEGIN
					
					select @ZONEID = Zone ,@AREAID = Area ,@STATEID = StateId, @CITYID = CityId from unfyd_Branch WITH(NOLOCK) where IsDeleted =0 and id = @BRANCHID
					
					DELETE from unfyd_user_Branch_mapping where  UserId = @ID
					insert into unfyd_user_branch_mapping(UserId,ZoneId,RegionId,AreaId,BranchId,ProcessId,ProductId,CreatedBy,createdon,StateId,CityId)
					values(@ID,@ZONEID,@REGIONID,@AREAID,@BRANCHID,@PROCESSID,@PRODUCTID,@CREATEDBY,GETDATE(),@STATEID,@CITYID)
			END
		ELSE
			BEGIN
					DELETE from unfyd_user_Branch_mapping where  UserId = @ID
					insert into unfyd_user_branch_mapping(UserId,ZoneId,RegionId,AreaId,BranchId,ProcessId,ProductId,CreatedBy,createdon,StateId,CityId)
					values(@ID,@ZONEID,@REGIONID,@AREAID,@BRANCHID,@PROCESSID,@PRODUCTID,@CREATEDBY,GETDATE(),@STATEID,@CITYID)
			END
			insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,UniqueId)
					values('Users-Location','INSERT','New Value',Cast((SELECT * FROM unfyd_user_Branch_mapping  WITH (NOLOCK) WHERE UserId = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
					@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@UNIQUEID)


	END



	 



		IF @FLAG ='INSERT_CRM_USER'
		IF (ISJSON(@PASSWORD)>0)
		BEGIN
			SELECT 'Cannot Insert Json in Password Column' as result
		END	
		ELSE
			 BEGIN
			 SET @AUDITREFID = NEWID();
				IF (@PASSWORD in (select EncyptPassword from unfyd_block_password_list WITH (NOLOCK)))
				BEGIN 
					SELECT 'Blocked Password' as result
				END
				ELSE
				BEGIN 

				
				IF EXISTS (SELECT 1 FROM processmaster WITH (NOLOCK)  WHERE ProcessName = @PROCESSID and ProcessStatus = 1)
					BEGIN
					 
						 select @PROCESSID = ProcessId from processmaster  WITH (NOLOCK) WHERE ProcessName = @PROCESSID and ProcessStatus = 1

						 IF NOT EXISTS (SELECT 1 FROM UserMaster WITH (NOLOCK)  WHERE UserName = @USERNAME AND Processid != @PROCESSID)
								BEGIN
								IF NOT EXISTS (SELECT 1 FROM UserMaster WITH (NOLOCK)  WHERE UserName = @USERNAME AND [Password] = [Password] AND ProcessId = @PROCESSID )
						  BEGIN
							  IF NOT EXISTS (SELECT 1 FROM UserMaster WITH (NOLOCK)  WHERE EmployeeId = @EMPLOYEEID AND [Password] = [Password] AND ProcessId = @PROCESSID)
							   BEGIN


								INSERT INTO UserMaster(processid,
								FirstName,LastName,AliasName,ContactNumber,LanguageCode,UserName,EmailId,[Password],EmployeeId,ProfileId,IsloggedIn,CountryCode,IsDeleted,ProfilePic,CreatedBy,CreatedOn,UserStatus,IsResetPassword,PublicIP,BrowserVersion,BrowserName,Timezone,CreatedUser)
								VALUES(@PROCESSID,@FIRSTNAME,@LASTNAME,@ALIASNAME,@CONTACTNUMBER,@LANGUAGECODE,@USERNAME,@EMAILID,'LNkNCUtwG3j6dREdbzLXvg==',@EMPLOYEEID,@PROFILEID,0,@COUNTRYCODE,0,@PROFILEPIC,@CREATEDBY,GETDATE(),1,0,@PUBLICIP,@BROWSERVERSION,@BROWSERNAME,@TIMEZONE,@CREATEDUSER)

							


								SET @ID = SCOPE_IDENTITY();

						
								DECLARE @ACCESSID INT;
								select TOP(1) @ACCESSID = Id from unfyd_access_controls where ControlName = @ACCESSCONTROL and ProductId = @PRODUCTID and RoleId = @ROLEID and ProcessId = @PROCESSID						

								INSERT INTO unfyd_user_product_mapping(ProductId,UserId,RoleId,AccessControlId,Status,CreatedBy,CreatedOn,IsDeleted)
								SELECT @PRODUCTID,@ID,@ROLEID,@ACCESSID,1,@CREATEDBY,GETDATE(),0
								--SELECT 10,@ID,2,2,1,@CREATEDBY,GETDATE(),0

								INSERT INTO unfyd_user_link_acc_map(UserId,AccessControlId,AccountId,AccountName,IsDefault,ProcessId,ProductId,CreatedBy,CreatedOn,IsDeleted)
								SELECT @ID,@ACCESSID,@ACCOUNTID,@ACCOUNTNAME,0,@PROCESSID,@PRODUCTID,@CREATEDBY,GETDATE(),0


								BEGIN
									insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
									values('Users','INSERT','New Value',Cast((SELECT * FROM UserMaster WITH (NOLOCK) WHERE ID = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@CREATEDBY,GETDATE(),@PUBLICIP,
									@IP,@BROWSERNAME,@BROWSERVERSION)
								END

								exec usp_unfyd_user_channelsource_map @flag=N'INSERT_JSON_CRM',@json=@json,@enablechannelwisecapacity=true,@capacity=@CAPACITY,@publicip=@PUBLICIP,
								@browsername=@BROWSERNAME,@browserversion=@BROWSERVERSION,@CreatedBy=@CREATEDBY, @USERID = @ID,
								@PROCESSID = @PROCESSID

						
						
								DROP TABLE IF EXISTS #temp51

								SELECT * INTO #temp51 from SkillMaster WHERE SkillName in (SELECT value FROM string_split(@SKILLS, ',')) and ProcessId = @PROCESSID

								select @SKILLSIDS =  (SELECT string_agg(Id, ',') FROM #temp51)


								--SELECT @mappedid AS Ids

						
								EXEC [UNFYD_MAPPED_DETAILS] @ID
								,@SKILLSIDS
								,@AUDITREFID
								,'SKILL'
								,@CREATEDBY
								,@ModifiedBy
								,@PUBLICIP

								---------Language----------------
								SET @Langjson = REPLACE(@Langjson, '\"', '"');
								DROP TABLE IF EXISTS #temp2l;
                
								CREATE TABLE #temp2l (
									UserId BIGINT,
									LanguageCode NVARCHAR(100),
									LanguageProficiency NVARCHAR(100),
									ProcessId INT,
									Productid INT
								);
                
								INSERT INTO #temp2l (UserId, LanguageCode, LanguageProficiency, ProcessId, Productid)
								SELECT @ID, LanguageCode, LanguageProficiency, 1, NULL
								FROM OPENJSON(@Langjson)
								WITH (
									LanguageCode NVARCHAR(100) '$.languagecode',
									LanguageProficiency NVARCHAR(200) '$.languageProficiency'
								);
                
								INSERT INTO unfyd_user_lang_mapping (UserId, LanguageCode, LanguageProficiency, ProcessId, Productid, CreatedOn, CreatedBy, PublicIP, PrivateIP, BrowserName, BrowserVersion)
								SELECT @ID, T1.LanguageCode, T1.LanguageProficiency, T1.ProcessId, T1.Productid, GETDATE(), @CREATEDBY, @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION
								FROM #temp2l T1;
								-------------------------



							IF EXISTS(select 1 from  Group_Master WHERE groupName IN (SELECT value FROM STRING_SPLIT(@GROUPID, ',')) AND IsDeleted = 0)
							BEGIN

								SELECT @GROUPID = STRING_AGG(CAST(GroupID AS NVARCHAR), ',')
								FROM Group_Master
								WHERE groupName IN (SELECT value FROM STRING_SPLIT(@GROUPID, ',')) 
								AND IsDeleted = 0;

								SET @GROUPID = ISNULL(@GROUPID, '');

								IF @GROUPID <> ''
								BEGIN
										EXEC [UNFYD_MAPPED_DETAILS] @ID
										,@GROUPID
										,@AUDITREFID
										,'GROUP'
										,@CREATEDBY
										,@ModifiedBy
										,@IP
										,@CHANNELWISECAPACITY

								END

							END
						

								  SELECT Id [ID] from UserMaster WITH (NOLOCK)  where Id = @ID;
							   END
							   ELSE
							   BEGIN
								SELECT 'EmployeeId already exists' AS result;
							   END
							  END
							  ELSE
							  BEGIN
								SELECT 'Username ' + @USERNAME + ' already exists' AS result;
							  END
								END
						 ELSE
								BEGIN
									 SELECT 'Username ' + @USERNAME +' already exists for another process' as result;
								END	
					
					END
				
				ELSE
					BEGIN
						 select 'Process name does not exists' as result;
					END

			 END
		END








	IF @FLAG ='UPDATE_CRM_USER'
	BEGIN

			IF EXISTS (SELECT 1 FROM processmaster WITH (NOLOCK)  WHERE ProcessName = @PROCESSID and ProcessStatus = 1)
				BEGIN
					 
					select @PROCESSID = ProcessId from processmaster  WITH (NOLOCK) WHERE ProcessName = @PROCESSID and ProcessStatus = 1
					
					select @ID = Id from UserMaster  WITH (NOLOCK) WHERE EmployeeId = @EMPLOYEEID and ProcessId = @PROCESSID 

				   IF NOT EXISTS (SELECT 1 FROM UserMaster  WITH (NOLOCK) WHERE EmployeeId = @EMPLOYEEID AND [Password] = [Password] AND ProcessId = @PROCESSID AND Id != @ID)
					BEGIN
					set @AUDITREFID = NEWID();

						IF  EXISTS (SELECT 1 FROM UserMaster WITH (NOLOCK)  WHERE Id = @ID)
						BEGIN

								IF ISNULL(@Id,'') != ''
								BEGIN
									insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
									values('Users','UPDATE','Old Value',Cast((SELECT * FROM UserMaster WITH (NOLOCK) WHERE ID = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
									@IP,@BROWSERNAME,@BROWSERVERSION)
								END


							UPDATE UserMaster SET							
							EmailId = @EMAILID ,ProfilePic = @PROFILEPIC,FirstName = @FIRSTNAME,LastName = @LASTNAME,AliasName=@ALIASNAME,ModifiedBy=@MODIFIEDBY,ModifiedOn=GETDATE(),Timezone=@TIMEZONE,
							UserName = @USERNAME  ,ContactNumber = @CONTACTNUMBER,EmployeeId = @EMPLOYEEID,PublicIP=@PUBLICIP,ModifiedUser=@MODIFIEDUSER --,Password = @PASSWORD
							WHERE ID = @ID 

									IF ISNULL(@Id,'') != ''
											BEGIN
												insert into unfyd_mst_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion)
												values('Users','UPDATE','New Value',Cast((SELECT * FROM UserMaster WITH (NOLOCK) WHERE ID = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@MODIFIEDBY,GETDATE(),@PUBLICIP,
												@IP,@BROWSERNAME,@BROWSERVERSION)
											END

	
							IF EXISTS(select 1 from  Group_Master WHERE groupName IN (SELECT value FROM STRING_SPLIT(@GROUPID, ',')) AND IsDeleted = 0)
							BEGIN

								SELECT @GROUPID = STRING_AGG(CAST(GroupID AS NVARCHAR), ',')
								FROM Group_Master
								WHERE groupName IN (SELECT value FROM STRING_SPLIT(@GROUPID, ',')) 
								AND IsDeleted = 0;

								SET @GROUPID = ISNULL(@GROUPID, '');

								IF @GROUPID <> ''
								BEGIN
										EXEC [UNFYD_MAPPED_DETAILS] @ID
										,@GROUPID
										,@AUDITREFID
										,'GROUP'
										,@CREATEDBY
										,@ModifiedBy
										,@IP
										,@CHANNELWISECAPACITY

								END

							END

			

						END
				
						SELECT 'User Updated successfully' AS result;
						END
						 ELSE
				   BEGIN
					SELECT 'EmployeeId already exists' AS result;
				   END
	
				END
			ELSE
				BEGIN
					 select 'Process name does not exists' as result;
				END
	 END





	 IF @FLAG ='EDIT_CRM_USER'
	 BEGIN
				
			Select * from UserMaster WITH(NOLOCK) where Id = @ID   
	 END


	 
	 IF @FLAG ='DELETE_CRM_USER'
	 BEGIN
				
			Update UserMaster Set IsDeleted = 1,UserStatus = 0, 
					DeletedOn = GETDATE(), DeleteByUser = @DELETEBYUSER   where UserName = @USERNAME  
			SELECT 'Data deleted successfully' AS result;

	 END



	 IF @FLAG = 'GET_KOLLECT_TASKS'
	 BEGIN
		select ukt.* from UserMaster um with (nolock)
		inner join unfyd_user_Branch_mapping ubm with (nolock) on um.Id = ubm.UserId
		inner join unfyd_Branch ub with (nolock) on ub.Id = ubm.BranchId
		inner join unfyd_kollect_tasks ukt with (nolock) on  ukt.pin = ub.Pincode
		where um.UserName = @USERNAME
	 END


	IF @FLAG = 'UPDATE_USER_MPIN'
	BEGIN
		IF EXISTS (SELECT 1 FROM USERMASTER WHERE Username = @USERNAME AND ProcessId = @PROCESSID)
		BEGIN
			UPDATE USERMASTER SET MPIN = @MPIN WHERE Username = @USERNAME AND ProcessId = @PROCESSID

			SELECT 'MPIN updated successfully' as result;
		END
		ELSE
		BEGIN
			SELECT 'User does not exists' as result;
		END
	END

	IF @FLAG = 'GET_USER_MPIN'
	BEGIN
		SELECT ISNULL(MPIN,'') MPIN FROM USERMASTER WHERE Username = @USERNAME AND ProcessId = @PROCESSID
	END


	COMMIT TRANSACTION
	END TRY
	BEGIN CATCH
		PRINT ('Inside Catch');
		PRINT (ERROR_MESSAGE());

		IF @@TRANCOUNT > 0
		BEGIN
			ROLLBACK TRANSACTION UserMaster;-- rollback to UserMaster                      
		END

		COMMIT TRANSACTION
	END CATCH
END
GO


