
GO

/****** Object:  StoredProcedure [dbo].[usp_unfyd_converse_config]    Script Date: 25-09-2025 19:47:13 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE OR ALTER PROCEDURE [dbo].[usp_unfyd_converse_config] 
(
    @ID bigint = NULL,
    @PROMPTNAME nvarchar(200) = NULL,
    @PERSONAISACTIVE bit = NULL,
	@FINALPROMPTISACTIVE bit = NULL,
	@DESCRIPTION nvarchar(500) = NULL,
    @DEFAULTPROMPT nvarchar(MAX) = NULL,
    @FINALPROMPT nvarchar(MAX) = NULL,
    @PRODUCTID INT = NULL,
    @PROCESSID INT = NULL,
    @CREATEDBY bigint = NULL,
    @MODIFIEDBY bigint = NULL,
    @ISDELETED bit = NULL,
    @DELETEDBY bigint = NULL,
    @PUBLICIP nvarchar(100) = NULL,
    @PRIVATEIP nvarchar(100) = NULL,
    @BROWSERNAME nvarchar(250) = NULL,
    @BROWSERVERSION nvarchar(100) = NULL,
	@OPTIONVAL nvarchar(MAX)=NULL,
	@FLAG NVARCHAR(50) = '',
	@TYPECONVERSE nvarchar(100) = NULL,
	@CONVERSEID INT = NULL,
	@PERSONA nvarchar(200) = NULL,
	@PROMPTTOGGLE bit = NULL,
	@MERGERTOGGLE bit = NULL,
	@SEQUENCE int = null,
	@CHOOSEPROMPT nvarchar(200) = NULL, 
	@INPUT nvarchar(200) = NULL,
	@USERMESSAGE nvarchar(MAX)=NULL,
	@SYSTEMMESSAGE nvarchar(MAX)=NULL,
	@TEMPERATURE decimal(3,2)=NULL,
	@TOP_P decimal(3,2)=NULL,
	@TRANSLATETOGGLE bit = NULL,
	@COUNT1 int = NULL,
	@COUNT2 int = NULL,
	@COUNT3 int = NULL,
	@COUNT4 int = NULL,
	@VALUE1 int = NULL,
	@VALUE2 int = NULL,
	@VALUE3 int = NULL,
	@VALUE4 int = NULL,
	@PROMPTIDARRAY NVARCHAR(MAX) = '',
	@KEY NVARCHAR(25)='',
	@STATUS BIT=NULL,
	@APPLICATION nvarchar(200) = null,
	@SERVICE nvarchar(200) = null,
	@TOKEN nvarchar(max) = null,
	@STRICT INT = NULL,
	@MAXTOKEN INT = NULL,
	@PASTMESSAGES INT = NULL

)
AS
BEGIN
Declare @AUDITREFID nvarchar(200)   
	BEGIN TRY
		BEGIN TRANSACTION
			IF @FLAG ='GET'
				BEGIN
					Select * from unfyd_converse_config with (nolock) Where IsDeleted = 0;
				END

			IF @FLAG ='GETFORSCOR'
				BEGIN
					SELECT ucc.SystemMessage, ucc.UserMessage, CC.EndPointURL, CC.EndPointKey, ucc.Top_P, ucc.Temperature
					FROM unfyd_converse_config ucc
					INNER JOIN ConverseConfigManager CC ON ucc.Service = CC.Name
					WHERE ucc.IsDeleted = 0
					  AND CC.IsDeleted = 0
					  AND ucc.ConverseId = @CONVERSEID;
				END

			IF @FLAG ='GETALLPROMPT'
				BEGIN
					SELECT uc.*,
					(SELECT (SELECT Id,[Option],IsActive,IncludeList,Sequence,Description,ConverseId FROM 
							 unfyd_converse_system_options uco with (nolock) WHERE uc.ConverseId = uco.ConverseId or uco.SystemType = 'Global'
								FOR JSON PATH
							) AS matchingObjects
						FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
					) AS matchingObjects 
					FROM 
					unfyd_converse_config uc with (nolock)
				WHERE 
					uc.IsDeleted = 0 
					AND uc.ConverseId = @CONVERSEID 
					AND uc.ProcessId = @PROCESSID;


				END


				IF @FLAG ='GETPROMPT'
				BEGIN
					SELECT Id, PromptName
					FROM 
					unfyd_converse_config uc with (nolock)
				WHERE 
					uc.IsDeleted = 0 
					AND uc.ConverseId = @CONVERSEID 
					AND uc.ProcessId = @PROCESSID;


				END

				IF @FLAG ='GETSERVICE'
				BEGIN
					SELECT CC.Id, uc.Service,CC.EndPointKey,CC.EndPointURL
					FROM 
					unfyd_converse_config uc with (nolock)
					left join ConverseConfigManager CC on uc.Service = CC.Name and CC.ProcessId = @PROCESSID
				WHERE 
					uc.IsDeleted = 0 
					AND uc.Id = @ID 
					AND uc.ProcessId = @PROCESSID;
				END

		     IF @FLAG ='INSERT'
				BEGIN
					INSERT INTO [dbo].[unfyd_converse_config] (
						[PromptName],[PersonaIsActive],FinalPromptIsActive,[ConverseId],[DefaultPrompt],[FinalPrompt],[TypeConverse],
						[OptionVal],[ProductId],[ProcessId],[CreatedBy],[CreatedOn],[IsDeleted],PromptToggle,MergerToggle,
						[PublicIP],[PrivateIP],[BrowserName],[BrowserVersion],Persona,Sequence,ChoosePrompt,Input,SystemMessage,
						UserMessage,Temperature,Top_P,Translatetoggle,status,Service,Token,Strict,PastMessages,MaxToken
					)
					VALUES (
						@PROMPTNAME,@PERSONAISACTIVE,@FINALPROMPTISACTIVE,@CONVERSEID,@DEFAULTPROMPT,@FINALPROMPT,@TYPECONVERSE,
						@OPTIONVAL,@PRODUCTID,@PROCESSID,@CREATEDBY,GETDATE(),0,@PROMPTTOGGLE,@MERGERTOGGLE,
						@PUBLICIP,@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,@PERSONA,@SEQUENCE,@CHOOSEPROMPT,@INPUT,@SYSTEMMESSAGE,
						@USERMESSAGE,@TEMPERATURE,@TOP_P,@TRANSLATETOGGLE,@STATUS,@SERVICE,@TOKEN,@STRICT,@PASTMESSAGES,@MAXTOKEN
					);
					SET @Id = SCOPE_IDENTITY();
									----------AUDIT-----------
									SET @AUDITREFID = NEWID();
									IF ISNULL(@Id,'') != ''
									BEGIN
											insert into unfyd_mst_cia_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,SubModuleName,SetID)
											values('PromptManager','INSERT','New Value',Cast((SELECT * FROM unfyd_converse_config WITH (NOLOCK) WHERE ID = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@CREATEDBY,GETDATE(),@PUBLICIP,
											@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,'unfyd_converse_config',(select SetID from unfyd_converse_products where ID = @CONVERSEID))
									END 
									----------AUDIT-----------
					SELECT 'Data added successfully' AS result, @Id as Id from unfyd_converse_config with(nolock) Where [ConverseId] = @CONVERSEID AND ProcessId = @PROCESSID;
				END;


			IF @FLAG = 'UPDATE'
				BEGIN
				SET @AUDITREFID = NEWID();

									----------AUDIT-----------
									IF ISNULL(@ID,'') != ''
									BEGIN
											insert into unfyd_mst_cia_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,SubModuleName,SetID)
											values('unfyd_converse_config','UPDATE','Old Value',Cast((SELECT * FROM unfyd_converse_config WITH (NOLOCK) WHERE ID = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@CREATEDBY,GETDATE(),@PUBLICIP,
											@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,'unfyd_converse_config',(select SetID from unfyd_converse_products where ID = @CONVERSEID))
									END 
									----------AUDIT-----------
				 UPDATE [dbo].[unfyd_converse_config]
						SET
							[PromptName] = @PROMPTNAME,[PersonaIsActive] = @PERSONAISACTIVE,[DefaultPrompt] = @DEFAULTPROMPT,FinalPromptIsActive = @FINALPROMPTISACTIVE,
							[FinalPrompt] = @FINALPROMPT,[OptionVal] = @OPTIONVAL,[ProductId] = @PRODUCTID,
							[ProcessId] = @PROCESSID,[ModifiedBy] = @MODIFIEDBY,[ModifiedOn] = GETDATE(),
							[PublicIP] = @PUBLICIP,[PrivateIP] = @PRIVATEIP,[BrowserName] = @BROWSERNAME,
							[BrowserVersion] = @BROWSERVERSION,Persona = @PERSONA,Sequence = @SEQUENCE,
							ChoosePrompt = @CHOOSEPROMPT, Input = @INPUT,SystemMessage = @SYSTEMMESSAGE,
							UserMessage = @USERMESSAGE, Temperature = @TEMPERATURE, Top_P = @TOP_P,
							Translatetoggle = @TRANSLATETOGGLE,Service = @SERVICE,Token = @TOKEN,
							Strict=@STRICT,MaxToken=@MAXTOKEN,PastMessages = @PASTMESSAGES
						WHERE [Id] = @ID;

						----------AUDIT-----------
									IF ISNULL(@ID,'') != ''
									BEGIN
											insert into unfyd_mst_cia_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,SubModuleName,SetID)
											values('unfyd_converse_config','UPDATE','New Value',Cast((SELECT * FROM unfyd_converse_config WITH (NOLOCK) WHERE ID = CAST(@Id as bigint) FOR JSON PATH) as text),@AUDITREFID,@CREATEDBY,GETDATE(),@PUBLICIP,
											@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,'unfyd_converse_config',(select SetID from unfyd_converse_products where ID = @CONVERSEID))
									END  
									----------AUDIT-----------

						SELECT 'Data updated successfully' AS result,  Id from unfyd_converse_config Where Id=@ID AND [ProcessId]=@PROCESSID;
				END

			IF @FLAG ='EDIT'
				BEGIN
					 select * from unfyd_converse_config with (nolock)  where IsDeleted = 0 and ConverseId = @CONVERSEID and ProcessId=@PROCESSID ;
				END


				If @FLAG ='GETPROMPTEMAILAUTO'
				BEGIN
				SELECT ucc.*, CC.EndPointURL, CC.EndPointKey, CC.EndPointHeader
									FROM unfyd_converse_config ucc
									INNER JOIN unfyd_converse_products ucp ON ucc.ConverseId = ucp.Id
									INNER JOIN ConverseConfigManager CC ON ucc.Service = CC.Name and CC.ProcessId = @PROCESSID
									WHERE ucp.IsDeleted = 0
									  AND ucc.IsDeleted = 0
									  AND CC.IsDeleted = 0
									  AND ucp.Id = @CONVERSEID;
			    END

			IF @FLAG ='DELETE'
				BEGIN
					UPDATE unfyd_converse_config set IsDeleted = 1,DeletedBy = @DELETEDBY, PublicIP = @PUBLICIP WHERE Id = @ID and ProcessId = @PROCESSID;
					----------AUDIT-----------
					SET @AUDITREFID = NEWID();
					IF ISNULL(@ID,'') != ''
					BEGIN
						insert into unfyd_mst_cia_audit  (ModuleName,ActionType,ActionValue,JsonData,RefID,ActionBy,ActionOn,PublicIP,PrivateIP,BrowserName,BrowserVersion,SubModuleName)
						values('unfyd_converse_config','DELETE','Soft Delete',Cast((SELECT * FROM unfyd_converse_config WITH (NOLOCK) WHERE Id = CAST(@ID as bigint) FOR JSON PATH) as text),@AUDITREFID,@DELETEDBY,GETDATE(),@PUBLICIP,
						@PRIVATEIP,@BROWSERNAME,@BROWSERVERSION,(SELECT Name FROM unfyd_converse_products WITH (NOLOCK) WHERE ID = (select ConverseId from unfyd_converse_config where Id = @ID)))
					END 
					--------------------------
					SELECT 'Data deleted successfully' as result; ;
				END
			IF(@FLAG='PromptStatus')
				BEGIN
					UPDATE unfyd_converse_config set PromptToggle = @PROMPTTOGGLE,
					PublicIP=@PUBLICIP,PrivateIP = @PRIVATEIP,BrowserName=@BROWSERNAME,BrowserVersion=@BROWSERVERSION,
					DeletedBy = null, DeletedOn = null,ModifiedBy=cast(@MODIFIEDBY as int), ModifiedOn=getdate()
					where Id = @ID and Processid = @PROCESSID
				END

			IF(@FLAG='MergerStatus')
				BEGIN
					UPDATE unfyd_converse_config set MergerToggle = @MERGERTOGGLE,
					PublicIP=@PUBLICIP,PrivateIP = @PRIVATEIP,BrowserName=@BROWSERNAME,BrowserVersion=@BROWSERVERSION,
					DeletedBy = null, DeletedOn = null,ModifiedBy=cast(@MODIFIEDBY as int), ModifiedOn=getdate()
					where Id = @ID and Processid = @PROCESSID
				END

			IF(@FLAG='GETEXPORTPROMPT')
				BEGIN
					SELECT @COUNT1 = COUNT(Id) 
					FROM unfyd_converse_system_options 
					WHERE ConverseId IN (SELECT data FROM [dbo].[FN_SPLIT](@PROMPTIDARRAY, ',')) and IsDeleted = 0;
    
					IF @COUNT1 > 0
					BEGIN
						SELECT @VALUE1 = 1;
					END

					SELECT @COUNT2 = COUNT(Id) 
					FROM unfyd_converse_intents 
					WHERE PromptId IN (SELECT data FROM [dbo].[FN_SPLIT](@PROMPTIDARRAY, ',')) and IsDeleted = 0;
    
					IF @COUNT2 > 0
					BEGIN
						SELECT @VALUE2 = 1;
					END

					SELECT @COUNT3 = COUNT(Id) 
					FROM unfyd_scor_template 
					WHERE PromptId IN (SELECT data FROM [dbo].[FN_SPLIT](@PROMPTIDARRAY, ',')) and IsDeleted = 0;
    
					IF @COUNT3 > 0
					BEGIN
						SELECT @VALUE3 = 1;
					END

					SELECT @COUNT4 = COUNT(Id) 
					FROM UNFYD_BusinessOrchestration 
					WHERE PromptManger IN (SELECT data FROM [dbo].[FN_SPLIT](@PROMPTIDARRAY, ',')) and IsDeleted = 0;
    
					IF @COUNT4 > 0
					BEGIN
						SELECT @VALUE4 = 1;
					END

					SELECT @VALUE1 as ConfigManager, @VALUE2 as Intent, @VALUE3 as ScorecardTemplate, @VALUE4 as BusinessOrchestration;
				END

			IF(@FLAG='EXPORTDROPDOWNVALUE')
				BEGIN
				 IF (@KEY = 'ConfigManager')
				 BEGIN
					SELECT * 
					FROM unfyd_converse_system_options 
					WHERE ConverseId IN (SELECT data FROM [dbo].[FN_SPLIT](@PROMPTIDARRAY, ',')) and IsDeleted = 0;
				 END
				 ELSE IF (@KEY = 'Intent')
				 BEGIN
					SELECT * 
					FROM unfyd_converse_intents 
					WHERE PromptId IN (SELECT data FROM [dbo].[FN_SPLIT](@PROMPTIDARRAY, ',')) and IsDeleted = 0;
				 END
				ELSE IF (@KEY = 'ScorecardTemplate')
				 BEGIN
					SELECT * 
					FROM unfyd_scor_template 
					WHERE PromptId IN (SELECT data FROM [dbo].[FN_SPLIT](@PROMPTIDARRAY, ',')) and IsDeleted = 0;
				 END
				ELSE IF (@KEY = 'BusinessOrchestration')
				BEGIN
					SELECT * 
					FROM UNFYD_BusinessOrchestration 
					WHERE PromptManger IN (SELECT data FROM [dbo].[FN_SPLIT](@PROMPTIDARRAY, ',')) and IsDeleted = 0;
				END
				END

				IF @FLAG = 'GETPROMPTNAMEBYIDS'
				BEGIN
				 Select Id,Name from unfyd_converse_products where Id in (SELECT data FROM [dbo].[FN_SPLIT](@PROMPTIDARRAY, ',')) and IsDeleted = 0;
				END

				IF @FLAG ='GETINTENT_EXPORT'
				BEGIN
					 SELECT 
						ROW_NUMBER() OVER(ORDER BY ci.Id DESC) AS 'Sr No',ci.Id AS Actionable,ci.IntentName,uct.Process,
						uct.CaseType,ucst.CaseSubType,ci.PromptId,ci.ApplicableToAll,ci.CRM_URL,ci.TableType,
						ci.CRM_API_NAME,dbo.[unfyd_fn_adm_getdatetime](ci.CreatedOn, @PROCESSID, @PRODUCTID) AS [Created On],
						dbo.[unfyd_fn_adm_getdatetime](ci.ModifiedOn, @PROCESSID, @PRODUCTID) AS [Modified On],um.[UserName] AS 'CreatedBy',
						um1.UserName AS 'ModifiedBy',ci.Status,Application,ucp.Name as 'PromptName',
						(
							SELECT Id AS 'RuleId',Message,RuleName,Prompt,Sequence,ConditionJson,[Parameters],
								(
									SELECT ipom.RuleId,ipom.OptionId,ipom.Status,ipom.Sequence,IntentId,ucso.[Option]
									FROM unfyd_converse_intent_prompt_option_map ipom WITH (NOLOCK) 
									INNER JOIN unfyd_converse_system_options ucso on ucso.Id = ipom.OptionId
									WHERE ipom.RuleId = cir_inner.Id AND ipom.IsDeleted = 0
									FOR JSON PATH
								) AS IntentPromptOptionMap
							FROM 
								unfyd_converse_intents_rule cir_inner WITH (NOLOCK)
							WHERE
								cir_inner.IntentId = ci.Id AND cir_inner.IsDeleted = 0
							FOR JSON PATH
						) AS IntentRuleData,
						(
							SELECT 
								*
							FROM 
								unfyd_converse_options_mapping_api coma WITH (NOLOCK)
							WHERE
								coma.IntentId = ci.Id AND coma.IsDeleted = 0
							FOR JSON PATH
						) AS IntentSpecificAPI
					FROM
						unfyd_converse_intents ci WITH (NOLOCK)
						LEFT JOIN [UserMaster] um WITH (NOLOCK) ON um.[Id] = ci.CreatedBy                            
						LEFT JOIN [UserMaster] um1 WITH (NOLOCK) ON um1.[Id] = ci.ModifiedBy
						LEFT JOIN unfyd_converse_case_type uct WITH (NOLOCK) ON uct.[Id] = TRY_CAST(ci.CaseType AS bigint)
						LEFT JOIN unfyd_converse_case_sub_type ucst WITH (NOLOCK) ON ucst.[Id] = TRY_CAST(ci.CaseSubType AS bigint)    
						LEFT JOIN [unfyd_converse_products] ucp WITH (NOLOCK) ON ucp.[Id] = ci.PromptId
					WHERE
						ci.ProcessId = @PROCESSID AND ci.IsDeleted = 0 AND Application = @APPLICATION
						AND ci.PromptId IN (SELECT CAST(data AS bigint) FROM [dbo].[FN_SPLIT](@PROMPTIDARRAY, ','));

				END
				

				IF @FLAG ='GETPROMPT_EXPORT'
				BEGIN
				WITH ConfigData AS (
				   SELECT ucc.Id as PromptId,ucc.PromptName,ucc.PersonaIsActive,ucc.FinalPromptIsActive,ucc.DefaultPrompt,ucc.FinalPrompt,
				   ucc.OptionVal,ucc.TypeConverse,ucc.ConverseId,ucc.Persona,ucc.PromptToggle,ucc.MergerToggle,
				   ucc.Sequence,ucc.ChoosePrompt,ucc.Input,ucc.SystemMessage,ucc.UserMessage,ucc.Temperature,
				   ucc.Top_P,ucc.Translatetoggle,
					(
						SELECT pom.ConverseId,pom.PromptId,pom.OptionId,pom.Status,pom.Sequence,ucsp.[Option]
									FROM unfyd_converse_prompt_option_map pom WITH (NOLOCK) 
									JOIN unfyd_converse_system_options ucsp WITH (NOLOCK)
									ON pom.OptionId = ucsp.Id
									WHERE ucc.Id = pom.PromptId AND pom.IsDeleted = 0 
									AND pom.ProcessId = @PROCESSID
									FOR JSON PATH
								) AS PromptOptionMap
							FROM unfyd_converse_config ucc WITH (NOLOCK)
							JOIN unfyd_converse_products ucp WITH (NOLOCK)
							ON ucc.ConverseId = ucp.Id
							WHERE ucc.IsDeleted = 0 AND ucc.ProcessId = @PROCESSID
						),
						-- Derived table for System Options Data
						SystemOptionsData AS (
							SELECT Id,[Option],Description,IncludeList,0 AS IsActive,[Sequence],APIID,ConverseId,Placeholder,SystemType,Application
							FROM unfyd_converse_system_options WITH (NOLOCK) WHERE IsDeleted = 0 
							--AND SystemType = 'unfyd_converse_config' 
							AND Application = @APPLICATION
							AND ConverseId IN (SELECT CAST(data AS bigint) FROM [dbo].[FN_SPLIT](@PROMPTIDARRAY, ','))
							AND ProcessId = @PROCESSID

							UNION ALL

							SELECT Id,[Option],Description,IncludeList,0 AS IsActive,[Sequence],APIID,ConverseId,Placeholder,SystemType,Application
							FROM unfyd_converse_system_options WITH (NOLOCK) WHERE IsDeleted = 0 
							AND SystemType = 'Global' 
							AND Application = @APPLICATION
							AND ProcessId = @PROCESSID
						),
						ConverseConfigManagerData AS (
							SELECT Name, Region, EndPointKey, EndPointURL, Sequence, IsActive, OEM, Country, ServiceType, Application
							FROM ConverseConfigManager WITH (NOLOCK)
							WHERE IsDeleted = 0 AND Application = @APPLICATION
							AND ProcessId = @PROCESSID
						),
						ConverseAdminConfig AS (
							SELECT ConfigName, ConfigValue, controltype, Category, Description, Sequence, Application
							FROM unfyd_cia_config_data WITH (NOLOCK)
							WHERE IsDeleted = 0 AND Application = @APPLICATION
							AND ProcessId = @PROCESSID
						),
						ConditionalValue AS (
							SELECT ConditionalValue, Application
							FROM unfyd_converseconditional_value WITH (NOLOCK)
							WHERE IsDeleted = 0 AND Application = @APPLICATION
							AND ProcessId = @PROCESSID
						),
						APILIST AS (
							SELECT ApiName,Method,RequestUrl,Header,Body,ResponseMapping,Params,Auth,RequestParam,TokenGeneration,
							Format,Description,Application
							FROM unfyd_converse_options_api WITH (NOLOCK)
							WHERE IsDeleted = 0 AND Application = @APPLICATION
							AND ProcessId = @PROCESSID
						)
						-- Main query combining results from derived tables
						SELECT ROW_NUMBER() OVER(ORDER BY ucp.Id DESC) AS 'Sr No',ucp.Id AS Actionable,ucp.Name,ucp.CIAService,
							ucp.Description,ucp.TokenValue,ucp.MergerApplicable,ucp.ApplicationType,
							(
								SELECT ConfigData.* FROM ConfigData WHERE ConfigData.ConverseId = ucp.Id
								FOR JSON PATH
							) AS PromptData,
							(
								SELECT SystemOptionsData.*FROM SystemOptionsData
								FOR JSON PATH
							) AS SystemOption,
							(
								SELECT ConverseConfigManagerData.*
								FROM ConverseConfigManagerData
								FOR JSON PATH
							) AS AIService,
							(
								SELECT ConverseAdminConfig.*
								FROM ConverseAdminConfig
								FOR JSON PATH
							) AS ConverseAdminConfig,
							(
								SELECT ConditionalValue.*
								FROM ConditionalValue
								FOR JSON PATH
							) AS ConditionalValue,
							(
								SELECT APILIST.*
								FROM APILIST
								FOR JSON PATH
							) AS APILIST
						FROM unfyd_converse_products ucp WITH (NOLOCK)
						WHERE ucp.Id IN (SELECT CAST(data AS bigint) FROM [dbo].[FN_SPLIT](@PROMPTIDARRAY, ','))
						AND ucp.IsDeleted = 0
						AND ucp.ProcessId = @PROCESSID;
				END

				IF @FLAG = 'GETSYSTEMOPTION_EXPORT' 
				BEGIN 
					SELECT ROW_NUMBER() OVER(ORDER BY uco.Id DESC) AS 'Sr No', uco.Id AS Actionable, 
					uco.[Option], uco.Description,uco.IncludeList, uco.IsActive, uco.ProductId,
					uco.Sequence, uco.APIID,uco.Placeholder,uco.SystemType,uco.Application, 
					dbo.[unfyd_fn_adm_getdatetime](uco.CreatedOn, @PROCESSID, @PRODUCTID) AS [Created On], 
					dbo.[unfyd_fn_adm_getdatetime](uco.ModifiedOn, @PROCESSID, @PRODUCTID) AS [Modified On], 
					um.[UserName] AS 'Created By', 
					um1.[UserName] AS 'Modified By' 
					FROM unfyd_converse_system_options uco WITH (NOLOCK) 
					LEFT JOIN [UserMaster] um WITH (NOLOCK) ON um.[Id] = uco.CreatedBy 
					LEFT JOIN [UserMaster] um1 WITH (NOLOCK) ON um1.[Id] = uco.ModifiedBy 
					WHERE uco.Isdeleted = 0 
					AND uco.ProcessId = @PROCESSID 
					AND uco.Application = @APPLICATION 
					AND uco.ConverseId IN (SELECT CAST(data AS bigint) FROM [dbo].[FN_SPLIT](@PROMPTIDARRAY, ',')) 
					ORDER BY uco.CreatedOn DESC; 
				END

				IF @FLAG = 'GETBUSINESSORCH_EXPORT'
				BEGIN
					Select UBO.ProductId,RuleName,UBO.Description,
					Blacklist,CustomerProfile,HolidayBusinessHour,RoutingCondition,UBO.Nlp,UBO.Priority,AppName,Channel,UBO.PromptManger,Application,ucp.Name as 'PromptName',
					UM.UserName [Created By],dbo.[unfyd_fn_adm_getdatetime](UBO.CreatedOn,@PROCESSID,@PRODUCTID) [Created On],
					UM1.UserName [Modified By],dbo.[unfyd_fn_adm_getdatetime](UBO.ModifiedOn,@PROCESSID,@PRODUCTID) [Modified On] from UNFYD_BusinessOrchestration UBO    
					LEFT OUTER JOIN UserMaster UM ON UM.Id  = UBO.CreatedBy      
					LEFT OUTER JOIN UserMaster UM1 ON UM1.Id = UBO.ModifiedBy    
					LEFT OUTER JOIN ChannelMaster CM ON UBO.Channel = CM.Id
					LEFT OUTER JOIN unfyd_converse_products ucp ON ucp.Id = UBO.PromptManger
					left outer join UNFYD_TALK_CHANNELSOURCE_MST CSM on CSM.Id = UBO.ChannelSource
					where  UBO.IsDeleted = 0 and UBO.ProcessId = @PROCESSID and UBO.ProductId = @ProductId
					AND UBO.PromptManger IN (SELECT CAST(data AS bigint) FROM [dbo].[FN_SPLIT](@PROMPTIDARRAY, ',')) 
					and UBO.Application = @APPLICATION order by UBO.ID desc  
			   END

				IF (@FLAG = 'GETSCORECARD_EXPORT')
				 BEGIN
				select @PRODUCTID = Id from UNFYD_PRODUCTS where ProductName = 'HUB ADMIN'

				select '' [Sr No], ST.Id as Actionable ,
				dbo.[UNFYD_GET_CHANNEL_ICON](CM.ChannelName) as 'Channel' ,
				TemplateName as 'Template Name',TemplateDesc as 'Description',
				um.[UserName] as 'Created By',
				dbo.[unfyd_fn_adm_getdatetime](ST.CreatedOn,@PROCESSID,@PRODUCTID) 'Created On',
				um1.UserName as 'Modified By',
				dbo.[unfyd_fn_adm_getdatetime](ST.ModifiedOn,@PROCESSID,@PRODUCTID) 'Modified On',
				ST.SummaryForm
				from unfyd_scor_template ST with (nolock)
				LEFT OUTER JOIN UserMaster UM ON ST.CreatedBy = UM.ID
				LEFT OUTER JOIN UserMaster UM1 ON ST.ModifiedBy = UM1.ID
				LEFT OUTER JOIN ChannelMaster CM ON ST.ChannelId = CM.Id  
				where ST.IsDeleted = 0 and ST.ProcessId =@PROCESSID and 
				ST.PromptId IN (SELECT CAST(data AS bigint) FROM [dbo].[FN_SPLIT](@PROMPTIDARRAY, ','));
				END
		COMMIT TRANSACTION
	END TRY
	BEGIN CATCH
		SELECT ERROR_MESSAGE() AS	ERROR
		ROLLBACK TRANSACTION; 
	END CATCH
END
GO


