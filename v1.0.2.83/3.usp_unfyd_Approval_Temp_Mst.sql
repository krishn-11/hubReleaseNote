

CREATE OR ALTER PROCEDURE [dbo].[usp_unfyd_Approval_Temp_Mst] 
(
@ID bigint = NULL,
@FORMJSON nvarchar(MAX)=NULL,
@APPROVALID bigint=NULL,
@MODULENAME nvarchar(500)=NULL,
@PARENTREFID nvarchar(500)=NULL,
@REFID nvarchar(500)=NULL,
@PRODUCTID INT = NULL,
@PROCESSID INT = NULL,
@CREATEDBY  bigint = Null,
@MODIFIEDBY bigint = NULL,
@ISDELETED bit = NULL,
@DELETEDBY  bigint = NULL,
@PUBLICIP nvarchar(100) = NULL,
@PRIVATEIP nvarchar(100) = NULL,
@BROWSERNAME nvarchar(250)= NULL,
@BROWSERVERSION nvarchar(100)= NULL,
@CONFIGTYPE nvarchar(100)= NULL,
@FLAG NVARCHAR(50) = '',
@multiid NVARCHAR(MAX) = '',
@APPROVALPROCESSID int=NULL,
@OLDID int=NULL,
@APPROVALSTATUS VARCHAR(20) = '',
@USERID INT = NULL,
@GROUPID BIGINT = NULL,
@NumberOfApprovers INT = null,
@ApprovedOrRejectedCount INT =null,
@TABLENAME nvarchar(500) =null,
@DISPLAYJSON nvarchar(max)=null,
@CompanyInfo NVARCHAR(MAX)=null,
@ProductDetails NVARCHAR(MAX)=null,
@BillingDetails NVARCHAR(MAX)=null,
@UploadLicense NVARCHAR(MAX)=null,
@ProductNameJson NVARCHAR(MAX)=null,
@ChannelNameJson NVARCHAR(MAX)=null,
@LanguageJson NVARCHAR(MAX)=null,
@ShipCountryId INT=null,
@ShipStateId INT=null,
@ShipDistrictId INT = null,
@BillCountryId INT = null,
@BILLStateId INT=null,
@BILLDistrictId INT =null,
@CompanyCountryCode INT = null,
@ProductIDsJson nvarchar(max)=null,
@ProductMap nvarchar(max)=null
,@PASSWORD NVARCHAR(200) = ''
,@USERNAME NVARCHAR(50) = ''
,@EMPLOYEEID NVARCHAR(50) = ''
,@ACTION NVARCHAR(50) = ''
,@REMARKS NVARCHAR(250) = ''
,@EXISTINGDATAJSON  nvarchar(max)=null
)
AS
  BEGIN   
  
  BEGIN TRANSACTION;
  SAVE TRANSACTION unfyd_Approval_Temp_Mst;      
  BEGIN TRY


IF @FLAG = 'INSERT' 
BEGIN
    --SET @PARENTREFID = NEWID();
    INSERT INTO unfyd_Approval_Temp_Mst (
        formJson, approvalid, modulename, parentrefid, refid, 
        ProductId, ProcessId, CreatedBy, CreatedOn, IsDeleted, 
        PublicIP, PrivateIP, BrowserName, BrowserVersion,Configtype
    )
    VALUES (
        @FORMJSON, @APPROVALID, @MODULENAME, @PARENTREFID,null, 
        @PRODUCTID, @PROCESSID, @CREATEDBY, GETDATE(), 0, 
        @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION,@CONFIGTYPE
    );

    SELECT 'Data added successfully' AS result, parentrefid 
    FROM unfyd_Approval_Temp_Mst 
    WHERE parentrefid = @PARENTREFID;
END

IF @FLAG = 'INSERT_CHANNEL' 
BEGIN
    
    INSERT INTO unfyd_Approval_Temp_Mst (
        formJson, approvalid, modulename, parentrefid, refid, 
        ProductId, ProcessId, CreatedBy, CreatedOn, IsDeleted, 
        PublicIP, PrivateIP, BrowserName, BrowserVersion,Configtype,ApprovalProcessId,OldId
    )
    VALUES (
        @FORMJSON, @APPROVALID, @MODULENAME, @PARENTREFID,null, 
        @PRODUCTID, @PROCESSID, @CREATEDBY, GETDATE(), 0, 
        @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION,@CONFIGTYPE,@APPROVALPROCESSID,@OLDID
    );
	INSERT INTO unfyd_approvals_user_status 
		    (ApprovalId,ApprovalProcessId,UserId,Status)
		Select @APPROVALID,@APPROVALPROCESSID,UserId,'Pending' from unfyd_approver_mapping where ApprovalProcessId = @APPROVALPROCESSID

    SELECT 'Data added successfully' AS result
END

IF @FLAG = 'INSERT_MODULE' 
BEGIN
    --SET @PARENTREFID = NEWID();
    INSERT INTO unfyd_Approval_Temp_Mst (
        formJson, approvalid, modulename, parentrefid, refid, 
        ProductId, ProcessId, CreatedBy, CreatedOn, IsDeleted, 
        PublicIP, PrivateIP, BrowserName, BrowserVersion,Configtype,ApprovalProcessId,OldId,Displayjson,ExistingDataJson
    )
    VALUES (
        @FORMJSON, @APPROVALID, @MODULENAME, @PARENTREFID,@REFID, 
        @PRODUCTID, @PROCESSID, @CREATEDBY, GETDATE(), 0, 
        @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION,@CONFIGTYPE,@APPROVALPROCESSID,@OLDID,@DISPLAYJSON,@EXISTINGDATAJSON
    );
  
		SELECT 'Data added successfully' AS result, @REFID AS refid;
END

IF @FLAG = 'INSERT_MODULE_TAB_WISE' 
BEGIN
    --SET @PARENTREFID = NEWID();
    INSERT INTO unfyd_Approval_Temp_Mst (
        formJson, approvalid, modulename, parentrefid, refid, 
        ProductId, ProcessId, CreatedBy, CreatedOn, IsDeleted, 
        PublicIP, PrivateIP, BrowserName, BrowserVersion,Configtype,ApprovalProcessId,OldId,Displayjson
    )
    VALUES (
        @FORMJSON, @APPROVALID, @MODULENAME, @PARENTREFID,@REFID, 
        @PRODUCTID, @PROCESSID, @CREATEDBY, GETDATE(), 0, 
        @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION,@CONFIGTYPE,@APPROVALPROCESSID,@OLDID,@DISPLAYJSON
    );

	--INSERT INTO unfyd_approvals_user_status 
	--	    (ApprovalId,ApprovalProcessId,UserId,Status, ApprovalLevel, Sequence,LevelSequence)
	--	Select @APPROVALID,@APPROVALPROCESSID,am.UserId,'Pending',am.LevelId,am.Sequence,al.Sequence as LevelSequence FROM unfyd_approver_mapping am
	--	JOIN unfyd_approval_levels al ON am.LevelId = al.Id where am.ApprovalProcessId = @APPROVALPROCESSID AND al.ApprovalProcessId = @APPROVALPROCESSID;    
		SELECT 'Data added successfully' AS result, @REFID AS refid;
END



IF @FLAG = 'INSERT_MODULE_SEEK' 
BEGIN
    --SET @PARENTREFID = NEWID();
    INSERT INTO unfyd_Approval_Temp_Mst (
        formJson, approvalid, modulename, parentrefid, refid, 
        ProductId, ProcessId, CreatedBy, CreatedOn, IsDeleted, 
        PublicIP, PrivateIP, BrowserName, BrowserVersion,Configtype,ApprovalProcessId,OldId,Displayjson
    )
    VALUES (
        @FORMJSON, @APPROVALID, @MODULENAME, @PARENTREFID,@REFID, 
        @PRODUCTID, @PROCESSID, @CREATEDBY, GETDATE(), 0, 
        @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION,@CONFIGTYPE,@APPROVALPROCESSID,@OLDID,@DISPLAYJSON
    );

	INSERT INTO unfyd_approvals_user_status 
		    (ApprovalId,ApprovalProcessId,UserId,Status, ApprovalLevel, Sequence)
		Select @APPROVALID,@APPROVALPROCESSID,UserId,'Pending',LevelId,Sequence from unfyd_approver_mapping where ApprovalProcessId = @APPROVALPROCESSID
    SELECT 'Data added successfully' AS result, @REFID AS refid;
END

IF @FLAG='CHANNEL_INSERT'
BEGIN
	INSERT INTO unfyd_Approval_Temp_Mst (
        formJson, approvalid, modulename, parentrefid, refid, 
        ProductId, ProcessId, CreatedBy, CreatedOn, IsDeleted, 
        PublicIP, PrivateIP, BrowserName, BrowserVersion,ApprovalProcessId,OldId
    )
    VALUES (
        @FORMJSON, @APPROVALID, @MODULENAME, null,@REFID, 
        @PRODUCTID, @PROCESSID, @CREATEDBY, GETDATE(), 0, 
        @PUBLICIP, @PRIVATEIP, @BROWSERNAME, @BROWSERVERSION,@APPROVALPROCESSID,@OLDID
    );
    SELECT 'Data added successfully' AS result
	
END


IF @FLAG='EDIT'
BEGIN
	select * from unfyd_Approval_Temp_Mst where  Modulename = @MODULENAME and Refid = @REFID;
END

IF @FLAG='GETAPPROVALPROCESSID'
BEGIN
	select Id,ApprovalId, ApprovalProcessId from unfyd_Approval_Temp_Mst with(nolock) where  APPROVALID= @APPROVALID;
END

IF @FLAG='EDIT_MODULE_SEEK'
BEGIN

	SELECT UM.Id,UM.UserName, UM.FirstName, UM.LastName, UAS.Status,UAS.ApprovalLevel,UAL.Sequence,UAL.UserId,UAS.Remarks,STRING_AGG(pm.role, ', ') AS Roles
		FROM UserMaster UM WITH (NOLOCK)
		INNER JOIN unfyd_approvals_user_status UAS WITH (NOLOCK) 
			ON UM.Id = UAS.UserId
        INNER JOIN unfyd_user_product_mapping uupm WITH (NOLOCK) on UM.Id = uupm.UserId
        INNER JOIN ProfileMaster pm WITH (NOLOCK) on pm.Id  =uupm.RoleId 
		LEFT JOIN unfyd_approval_levels UAL WITH (NOLOCK) 
			ON UAS.ApprovalLevel = UAL.Id
		WHERE UAS.ApprovalId = @APPROVALID and uupm.ProductId = 15
        GROUP BY 
        UM.Id,UM.UserName, UM.FirstName, UM.LastName, UAS.Status,UAS.ApprovalLevel,UAL.Sequence,UAL.UserId,UAS.Remarks
		SELECT Id, Formjson 
		FROM unfyd_Approval_Temp_Mst 
		WHERE Modulename = @MODULENAME AND ApprovalId = @APPROVALID;
END

IF @FLAG='EDIT_SINGLE_SEEK'
BEGIN

	SELECT 
    UM.Id,
    UM.UserName, 
    UM.FirstName, 
    UM.LastName, 
    UAS.Status,
    UAS.ApprovalLevel,
    UAL.Sequence,
    UAL.UserId,
    UAS.Remarks
FROM unfyd_approvals_user_status UAS WITH (NOLOCK)
LEFT JOIN unfyd_approval_levels UAL WITH (NOLOCK) 
    ON UAL.Id = UAS.ApprovalLevel
LEFT JOIN UserMaster UM WITH (NOLOCK) 
    ON UM.Id = UAS.UserId
WHERE UAS.ApprovalId = @APPROVALID
  AND UAL.Id IN (
      SELECT ApprovalLevel 
      FROM unfyd_approvals_user_status WITH (NOLOCK)
      WHERE UserId = @USERID
  );
 
		SELECT Id, Formjson 
		FROM unfyd_Approval_Temp_Mst WITH (NOLOCK)
		WHERE Modulename = @MODULENAME AND ApprovalId = @APPROVALID;
END

IF @FLAG='EDIT_MODULE_NEW'
BEGIN
	Select @OLDID = OldId from unfyd_Approval_Temp_Mst with (nolock) where ApprovalId = @APPROVALID;
	Select @MODULENAME= Modulename from unfyd_Approval_Temp_Mst WHERE ApprovalId = @APPROVALID;

	If EXISTS (select 1 from unfyd_Approval_Temp_Mst with (nolock) where OldId is Null and ApprovalId = @APPROVALID)
	BEGIN
	print '1'
	SELECT 
    UM.Id,
    UM.UserName, 
    UM.FirstName, 
    UM.LastName, 
    UAS.Status,
    UAS.ApprovalLevel,
    UAL.Sequence,
    UAL.UserId,
    UAS.Remarks
FROM unfyd_approvals_user_status UAS WITH (NOLOCK)
LEFT JOIN unfyd_approval_levels UAL WITH (NOLOCK) 
    ON UAL.Id = UAS.ApprovalLevel
LEFT JOIN UserMaster UM WITH (NOLOCK) 
    ON UM.Id = UAS.UserId
WHERE UAS.ApprovalId = @APPROVALID;

	select Id,Formjson,Displayjson,ExistingDataJson from unfyd_Approval_Temp_Mst where  Modulename = @MODULENAME and APPROVALID= @APPROVALID;
	END
	ELSE
	BEGIN
	print '2'
	SELECT 
    UM.Id,
    UM.UserName, 
    UM.FirstName, 
    UM.LastName, 
    UAS.Status,
    UAS.ApprovalLevel,
    UAL.Sequence,
    UAL.UserId,
    UAS.Remarks
FROM unfyd_approvals_user_status UAS WITH (NOLOCK)
LEFT JOIN unfyd_approval_levels UAL WITH (NOLOCK) 
    ON UAL.Id = UAS.ApprovalLevel
LEFT JOIN UserMaster UM WITH (NOLOCK) 
    ON UM.Id = UAS.UserId
WHERE UAS.ApprovalId = @APPROVALID;

	---------Existing Value-----------------
			IF(@MODULENAME = 'Intent' OR @MODULENAME = 'Intents')
			BEGIN
			print @OLDID
			 SELECT
					ci.*, -- Select all columns from unfyd_converse_intents
					uct.CaseType as CaseTypeName,
					ucst.CaseSubType as CaseSubTypeName,
					(
						SELECT
							Id as 'RuleId',
							Message,
							RuleName,
							Prompt,
							Sequence,
							ConditionJson,
							[Parameters]
						FROM
							unfyd_converse_intents_rule cir_inner WITH (NOLOCK)
						WHERE
							cir_inner.IntentId = ci.Id and cir_inner.IsDeleted = 0
						FOR JSON PATH
					) AS IntentRuleData
				FROM
					unfyd_converse_intents ci WITH (NOLOCK)
					left join unfyd_converse_case_type uct WITH (NOLOCK) on ci.CaseType = uct.Id
					left join unfyd_converse_case_sub_type ucst WITH (NOLOCK) on ci.CaseSubType = ucst.Id
				WHERE
					ci.Id = @OLDID
					AND ci.ProcessId = @PROCESSID
					AND ci.IsDeleted = 0;
			END

			IF(@MODULENAME = 'Skills')
			BEGIN

				SELECT 
					SM.*, 
					(
						SELECT 
							'[' + STRING_AGG(CONVERT(varchar, ASM.AgentId), ',') + ']'
						FROM AgentSkillMapping ASM WITH (NOLOCK)
						WHERE ASM.SkillId = SM.Id
					) AS AgentId
				FROM SkillMaster SM WITH (NOLOCK)
				WHERE SM.Id = @OLDID;

			END
			
			IF(@MODULENAME = 'UserGroup')
			BEGIN

				SELECT 
					SM.GroupID,SM.GroupName,SM.CreatedBy,SM.CreatedOn,SM.ModifiedOn,SM.ModifiedBy,SM.Groupstatus
					,SM.Processid,SM.GroupDesc,SM.ProductId,SM.IsDeleted,SM.DeletedBy,SM.DeletedOn,SM.PublicIP,SM.PrivateIP
					,SM.BrowserName,SM.BrowserVersion,SM.CreatedUser,SM.ModifiedUser,SM.ApprovalStatus,SM.DeleteByUser, 
					(
						SELECT 
							'[' + STRING_AGG(CONVERT(varchar, ASM.userid), ',') + ']'
						FROM GroupMapping ASM WITH (NOLOCK)
						WHERE ASM.Groupid = SM.groupid
					) AS AgentId
				FROM Group_Master SM WITH (NOLOCK)
				WHERE SM.GroupID = @OLDID;

			END

			IF(@MODULENAME = 'Email-Notification')
			BEGIN
				select * from unfyd_Email_Notification with(nolock) where id = @OLDID
			END
			
			IF(@MODULENAME = 'PromptManager')
			BEGIN
				select * from unfyd_converse_products with(nolock) where Id = @OLDID
			END

			IF(@MODULENAME = 'ACCOUNTS')
			BEGIN
				select * from unfyd_accounts with (nolock) where accountid=@OLDID
			END

			--IF(@MODULENAME = 'CaseType')
			--BEGIN
			--	select * from unfyd_converse_case_type with (nolock) where Id=@OLDID
			--	select * from unfyd_converse_case_sub_type with (nolock) where caseTypeId=@OLDID
			--END

			IF(@MODULENAME = 'Users')
			BEGIN
								 

				SET @UserId = @OLDID;
				DECLARE @UserPersonalDetails2 NVARCHAR(MAX);
				DECLARE @UserContactDetails2 NVARCHAR(MAX);
				DECLARE @UserChannelMappingDetails2 NVARCHAR(MAX);
				DECLARE @UserRoleMappingDetails2 NVARCHAR(MAX);
				DECLARE @UserAdditionalSettingDetails2 NVARCHAR(MAX);


					   SET @UserPersonalDetails2 =  (
								SELECT 
									UM.Processid AS processid,
									UM.Id AS id,
									ISNULL(UM.ProfilePic, '') AS ProfilePic,
									UM.FirstName,
									UM.LastName,
									UM.AliasName,
									UM.CountryCode,
									UM.ContactNumber,
									UM.EmailId,
									UM.ADAuth,
									ISNULL(UM.LanguageCode, '') AS languagecode,
									UM.UserName,
									UM.EmployeeId,
                    
									ISNULL(
										(
											SELECT 
												CONCAT(
													'[', 
													STRING_AGG(
														CONCAT(
															'{"languageProficiency":"',
															ISNULL(LM.LanguageProficiency, ''),
															'","languagecode":"',
															ISNULL(LM.LanguageCode, ''),
															'","defaultlanguage":',
														    --ISNULL(LM.IsDefaultLang, ''),															
															ISNULL(CASE WHEN LM.IsDefaultLang = 1 THEN 'true' ELSE 'false' END, ''),
															'}'
														), 
														','
													),
													']'
												)
											FROM unfyd_user_lang_mapping LM
											WHERE LM.UserId = UM.Id
										),
										'[]'
									) AS langjson
                    
								FROM UserMaster UM WITH(NOLOCK)
								WHERE UM.Id = @UserId
								FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
							)

				--select @UserPersonalDetails2


				--------------- USER CONTACT DETAILS -------------

					SET @UserContactDetails2 =  (
					SELECT 
						UM.Id AS Id,
						ISNULL(UBM.ZoneId, '') AS ZONEID,
						ISNULL(ulmz.ZoneName, '') AS ZONENAME,

						ISNULL(UBM.StateId, '') AS STATEID,
						ISNULL(ulstat.State, '') AS STATENAME,

						ISNULL(UBM.CityId, '') AS CITYID,
						ISNULL(ulcit.City, '') AS CITYNAME,

						ISNULL(UBM.AreaId, '') AS AREAID,
						ISNULL(ulma.area, '') AS AREANAME,

						ISNULL(UBM.BranchId, '') AS BRANCHID,
						ISNULL(UB1.BranchName, '') AS BRANCHNAME,

						ISNULL(UDM.DepartmentId, '') AS DEPARTMENTID,

						--(SELECT TOP(1) DepartmentName FROM unfyd_Department WITH(NOLOCK) where ID = TRY_CAST(UDM.DepartmentId AS BIGINT)) AS DEPARTMENTNAME,
						ISNULL((
							SELECT 
								JSON_QUERY('[' + STRING_AGG('"' + DepartmentName + '"', ',') + ']')
							FROM unfyd_Department WITH (NOLOCK)
							WHERE 
								ID IN (
									SELECT TRY_CAST(value AS BIGINT)
									FROM STRING_SPLIT(UDM.DepartmentId, ',')
									WHERE TRY_CAST(value AS BIGINT) IS NOT NULL
								)
						), JSON_QUERY('[]')) AS DEPARTMENTNAME,


						ISNULL(URM.Designation, '') AS DESIGNATIONID,
						--(SELECT distinct TOP(1) Title   FROM unfyd_hierarchy  WITH (NOLOCK)
						--WHERE ProcessId = 1 and Department in (UDM.DepartmentId)  and IsDeleted = 0 and Id = URM.Designation) AS DESIGNATIONNAME,
						ISNULL((SELECT TOP(1) Title   FROM unfyd_hierarchy  WITH (NOLOCK)
						WHERE Id = URM.Designation), '') AS DESIGNATIONNAME,
		
		
						URM.RMUserID AS RMID,
						ISNULL((SELECT TOP(1) Username FROM UserMaster WITH(NOLOCK) where ID = URM.RMUserID), '') AS RMNAME,

						uulob.LOBId AS LOBDROPDOWN,
						uulob.SeekProcessId AS PROCESSDROPDOWN,
		
						(		
							SELECT STRING_AGG(CAST(GroupId AS VARCHAR(10)), ',') 
							FROM GroupMapping WITH (NOLOCK)
							WHERE UserId = UM.Id
						) AS USERGROUPID,
		
						(
							SELECT STRING_AGG(CAST(SkillId AS VARCHAR(10)), ',') 
							FROM AgentSkillMapping WITH (NOLOCK) 
							WHERE AgentId = UM.Id
						) AS SKILLID,

						ISNULL(USM.shiftID, '') AS SHIFTID,
		
						ISNULL((
							SELECT 
								JSON_QUERY('[' + STRING_AGG('"' + SkillName + '"', ',') + ']')
							FROM AgentSkillMapping SM3 WITH (NOLOCK)
							LEFT JOIN SkillMaster USM WITH (NOLOCK) ON USM.Id = SM3.SkillId
							WHERE SM3.AgentId = UM.Id
						), JSON_QUERY('[]')) AS SKILLNAME,


						ISNULL((
							SELECT 
								JSON_QUERY('[' + STRING_AGG('"' + GroupName + '"', ',') + ']')
							FROM GroupMapping GM WITH (NOLOCK)
							INNER JOIN Group_Master UGM WITH (NOLOCK) ON UGM.GroupId = GM.GroupId
							WHERE GM.UserId = UM.Id
						), JSON_QUERY('[]')) AS GROUPNAME


	 		

					FROM UserMaster UM WITH (NOLOCK) 
					LEFT OUTER JOIN unfyd_cc_location_user_map ULM WITH (NOLOCK) ON UM.Id = ULM.UserId AND ULM.UserId = @UserId
					LEFT OUTER JOIN UNFYD_TALK_REPORTINGMGRMAP URM WITH (NOLOCK) ON UM.Id = URM.UserId
					LEFT OUTER JOIN unfyd_user_organisation_structure_mapping OSM WITH (NOLOCK) on UM.Id = OSM.userId
					LEFT OUTER JOIN unfyd_user_Department_mapping  UDM WITH (NOLOCK) on UM.Id = UDM.UserId
					LEFT OUTER JOIN unfyd_user_shift_map USM WITH (NOLOCK) on UM.Id = USM.UserId
					LEFT OUTER JOIN unfyd_user_Branch_mapping UBM WITH(NOLOCK) on UM.Id = UBM.UserId
					LEFT OUTER JOIN unfyd_location_map_zone ulmz WITH(NOLOCK) on UBM.ZoneId=ulmz.Id					
					LEFT OUTER JOIN unfyd_location_map_area ulma WITH (NOLOCK) on UBM.AreaId = ulma.Id
					LEFT OUTER JOIN unfyd_location_map_state ulstat WITH (NOLOCK) on UBM.StateId = ulstat.Id
					LEFT OUTER JOIN unfyd_location_map_city ulcit WITH (NOLOCK) on UBM.CityId = ulcit.Id			
					LEFT OUTER JOIN unfyd_Branch UB1 WITH (NOLOCK) on UBM.BranchId = UB1.Id
					LEFT OUTER JOIN unfyd_user_lob_map uulob with (nolock) on UM.Id= uulob.userId
					LEFT OUTER JOIN unfyd_Lob UL with (nolock) on uulob.LobId = UL.id
					LEFT OUTER JOIN unfyd_seek_process USEK with(noLock) on uulob.SeekProcessId = USEK.id

					WHERE UM.Id = @UserId
					FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
					)

				--select @UserContactDetails2



				-------------- CHANNEL MAPPING DETAILS -------------

				SET @UserChannelMappingDetails2 = (
				SELECT 
					UM.Id AS ID,
					UM.EnableChannelwiseCapacity,
					ACM.ConfigValue AS Capacity,     
					ISNULL((
						SELECT 
							'[' + STRING_AGG(
								'{"ChannelId":' + CAST(CSM.ChannelId AS NVARCHAR) +
								',"ChannelSourceId":"' + CAST(CSM.ChannelSourceId AS NVARCHAR) + '"' +
								',"InboundCapacity":' + CAST(ISNULL(CSM.InboundCapacity, 0) AS NVARCHAR) +
								',"OutboundCapacity":' + CAST(ISNULL(CSM.OutboundCapacity, 0) AS NVARCHAR) +
								',"FullCapacity":' + CASE WHEN CSM.FullCapacity = 1 THEN 'true' ELSE 'false' END +
								',"UserId":"' + CAST(CSM.UserId AS NVARCHAR) + '"' +
								--',"IsDeleted":' + CAST(ISNULL(CSM.IsDeleted, 0) AS NVARCHAR) +
								--',"CreatedBy":"' + CAST(ISNULL(CSM.CreatedBy, '') AS NVARCHAR) + '"' +
								--',"PublicIP":"' + ISNULL(CSM.PublicIP, '') + '"' +
								--',"PrivateIP":"' + ISNULL(CSM.PrivateIP, '') + '"' +
								--',"BrowserName":"' + ISNULL(CSM.BrowserName, '') + '"' +
								',"VoiceExtension":"' + ISNULL(CSM.VoiceExtension, '') + '"' +
								',"VoiceChannelSrcName":"' + ISNULL(CSM.VoiceChannelSrcName, '') + '"' +
								',"VoiceAdapter":"' + ISNULL(CSM.VoiceAdapter, '') + '"' +
								',"VoiceSrNumber":"' + ISNULL(CSM.VoiceSrNumber, '') + '"' +
								',"sequence":"' + CAST(ISNULL(CSM.Sequence, 0) AS NVARCHAR) + '"' +
								',"AccountID":' + ISNULL('"' + CAST(CSM.AccountID AS NVARCHAR) + '"', 'null') +
								',"AccountName":' + ISNULL('"' + CAST(CSM.AccountName AS NVARCHAR) + '"', 'null') + '}',
								','
							) + ']'
						FROM unfyd_user_channelsource_map CSM WITH(NOLOCK)
						WHERE CSM.UserId = UM.Id
					), '[]') AS ChannelJson,

     
					ISNULL((
						SELECT 
							'[' + STRING_AGG(
								'{"ChannelId":' + CAST(CSM.ChannelId AS NVARCHAR) +
								',"ChannelSourceId":"' + CAST(CSM.ChannelSourceId AS NVARCHAR) + '"' +
								',"ChannelSourceName":"' + ISNULL(CSMST.ChannelSourceNames, '') + '"}',
								','
							) + ']'
						FROM unfyd_user_channelsource_map CSM WITH(NOLOCK)
						LEFT JOIN UNFYD_TALK_CHANNELSOURCE_MST CSMST WITH(NOLOCK) ON CSM.ChannelSourceId = CSMST.Id
						WHERE CSM.UserId = UM.Id
					), '[]') AS ChannelJsonApprovalDisplay

				FROM UserMaster UM WITH(NOLOCK)
				left outer join  AgentConfigMapping ACM WITH(NOLOCK) on ACM.AgentId =  UM.Id and ACM.IsDeleted = 0
				WHERE UM.Id = @UserId
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
				) 


				--select @UserChannelMappingDetails2




				------------Role Mapping Details -------------


				DECLARE @ProductJsonRole2 NVARCHAR(MAX);
				DECLARE @ProductJsonApproval2 NVARCHAR(MAX);

				DECLARE @AdminAccess2 NVARCHAR(MAX);
				SELECT @AdminAccess2 = STRING_AGG(CAST(ProductId AS NVARCHAR), ',')
				FROM unfyd_user_product_mapping WITH (NOLOCK)
				WHERE UserId = @UserId AND AdminAccess = 1;


				SET @ProductJsonRole2 = (
					SELECT 
						'[' + STRING_AGG(
							'{"productid":' + CAST(UPM.ProductId AS NVARCHAR) + 
							',"roleid":' + CAST(UPM.RoleId AS NVARCHAR) + 
							',"accesscontrolid":"' + CAST(UPM.AccessControlId AS NVARCHAR) + '"' +
							',"AllowMobileApp":' + CASE WHEN UPM.AllowMobileApp = 1 THEN 'true' ELSE 'false' END +
							',"products":[' +   CASE 
									WHEN UPM.ProductId = 11 THEN ISNULL(@AdminAccess2, '')
									ELSE ''
								END + ']' +
							'}', 
						',') + ']'
					FROM unfyd_user_product_mapping UPM  WITH(NOLOCK)
					WHERE UPM.UserId = @UserId AND UPM.AdminAccess IS NULL
				);


				SET @ProductJsonApproval2 = (
					SELECT 
						'[' + STRING_AGG(
							'{"productid":' + CAST(UPM.ProductId AS NVARCHAR) + 
							',"roleid":' + CAST(UPM.RoleId AS NVARCHAR) + 
							',"products":"' + ISNULL(PROD.ProductName, '') + '"' + 
							',"roles":"' + ISNULL(ROLES.Name, '') + '"' +
							',"accessControl":"' + ISNULL(ACCESS.ControlName, '') + '"' + 
							'}', 
						',') + ']'
					FROM unfyd_user_product_mapping UPM WITH(NOLOCK)
					LEFT JOIN UNFYD_PRODUCTS PROD  WITH(NOLOCK) ON UPM.ProductId = PROD.Id
					LEFT JOIN ProfileMaster ROLES  WITH(NOLOCK) ON UPM.RoleId = ROLES.Id
					LEFT JOIN unfyd_access_controls ACCESS  WITH(NOLOCK) ON UPM.AccessControlId = ACCESS.Id
					WHERE UPM.UserId = @UserId AND UPM.AdminAccess IS NULL
				);



				SET @UserRoleMappingDetails2 = (
						SELECT     
							CAST(@UserId AS NVARCHAR) AS ID,
							@ProductJsonRole2 AS ProductJson,
							@ProductJsonApproval2 AS ProductJsonApproval
						FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)


				--select @UserRoleMappingDetails2


				------------Additional Setting Details -------------

				SET @UserAdditionalSettingDetails2 =  
				(
					SELECT 
						UPM.Processid AS processid,
						UPM.Id AS Id,
						UPM.AdditionalSetting AS AdditionalSetting
					FROM usermaster UPM WITH (NOLOCK)
					WHERE UPM.Id = @UserId
					FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
				)

				--select @UserAdditionalSettingDetails2

					SELECT
							@OLDID AS Id,
							  (
								SELECT
									JSON_QUERY(@UserPersonalDetails2) AS UserPersonalDetails,
									JSON_QUERY(@UserContactDetails2) AS UserContactCenterDetails,
									JSON_QUERY(@UserChannelMappingDetails2) AS UserChannelMappingDetails,
									JSON_QUERY(@UserRoleMappingDetails2) AS UserRolePermissionDetails,
									JSON_QUERY(@UserAdditionalSettingDetails2) AS UserAdditionalSettingDetails
								FOR JSON PATH
							  ) AS Formjson

			END
			-------------------

			----Updated Value-----
			select Id,Formjson,OldId,Displayjson,ExistingDataJson from unfyd_Approval_Temp_Mst with(nolock) where  Modulename = @MODULENAME and APPROVALID= @APPROVALID;
			---------
	
	END
END

IF @FLAG='EDIT_MODULE'
BEGIN
	Select @OLDID = OldId from unfyd_Approval_Temp_Mst with (nolock) where ApprovalId = @APPROVALID;
	Select @MODULENAME= Modulename from unfyd_Approval_Temp_Mst WHERE ApprovalId = @APPROVALID;

	If EXISTS (select 1 from unfyd_Approval_Temp_Mst with (nolock) where OldId is Null and ApprovalId = @APPROVALID)
	BEGIN
	SELECT UM.Id, UM.FirstName, UM.LastName, UAS.Status ,um.UserName
			FROM UserMaster UM WITH (NOLOCK)
			INNER JOIN unfyd_approvals_user_status UAS WITH (NOLOCK) 
				ON UM.Id = UAS.UserId
			WHERE UAS.ApprovalId = @APPROVALID;

	select Id,Formjson from unfyd_Approval_Temp_Mst where  Modulename = @MODULENAME and APPROVALID= @APPROVALID;

	IF(@MODULENAME = 'Tenant')
		BEGIN
			SELECT @formjson = Formjson 
			FROM unfyd_Approval_Temp_Mst 
			WHERE Modulename = @MODULENAME AND APPROVALID = @APPROVALID;

			SET @CompanyInfo = JSON_VALUE(@formjson, '$.CompanyInfo');
			SET @ProductDetails = JSON_QUERY(@formjson, '$.ProductDetails');
			print @ProductDetails

			SET @BillingDetails = JSON_QUERY(@formjson, '$.BillingDetails');
			SET @UploadLicense = JSON_QUERY(@formjson, '$.UploadLicense');
			SET @ProductIDsJson = JSON_QUERY(@ProductDetails, '$[1]'); 

			SELECT @CompanyCountryCode = countrycode
			FROM OPENJSON(@CompanyInfo)
			WITH (countrycode INT);

			SET @LanguageJson = JSON_QUERY(@ProductDetails, '$[2]');

			SET @ChannelNameJson = JSON_QUERY(@ProductDetails, '$[1]');

			SELECT 
				@ShipCountryId = SHIPCOUNTRY,
				@ShipStateId = SHIPSTATE,
				@ShipDistrictId = SHIPDISTRICT,
				@BillCountryId = BILLCOUNTRY,
				@BILLStateId = BILLSTATE,
				@BILLDistrictId = BILLDISTRICT
			FROM OPENJSON(@BillingDetails)
			WITH (
				sameShipAddress BIT,
				SHIPADDRESS NVARCHAR(200),
				SHIPCOUNTRY INT,
				SHIPZIPCODE NVARCHAR(50),
				SHIPDISTRICT INT,
				SHIPSTATE INT,
				BILLADDRESS NVARCHAR(200),
				BILLCOUNTRY INT,
				BILLZIPCODE NVARCHAR(50),
				BILLDISTRICT INT,
				BILLSTATE INT,
				RECIPIENTEMAILID NVARCHAR(100)
			);

			SELECT 
				(SELECT CountryName FROM Countries WHERE CountryID = @ShipCountryId) AS ShipCountryName,
				(SELECT StateName FROM States WHERE StateID = @ShipStateId) AS ShipStateName,
				(SELECT DistrictName FROM district WHERE DistrictId = @ShipDistrictId) AS ShipDistrictName,
				(SELECT CountryName FROM Countries WHERE CountryID = @BillCountryId) AS BillCountryName,
				(SELECT StateName FROM States WHERE StateID = @BILLStateId) AS BillStateName,
				(SELECT DistrictName FROM district WHERE DistrictId = @BILLDistrictId) AS BillDistrictName,
				(SELECT TOP 1 CountryName FROM Countries WHERE CountryCode = @CompanyCountryCode) AS CompanyCountryName,
				(SELECT TOP 1 LICENSEUPLOAD FROM OPENJSON(@UploadLicense) WITH (LICENSEUPLOAD NVARCHAR(MAX))) AS LicenseUpload,

				(
					SELECT STRING_AGG(p.ProductName, ', ') 
					FROM OPENJSON(@ProductIDsJson) WITH (productId INT '$') AS productIds
					JOIN unfyd_products p ON p.Id = productIds.productId
				) AS ProductNames,

		
				(
					SELECT STRING_AGG(c.ChannelName, ', ')
					FROM OPENJSON(@ChannelNameJson) WITH (channelId INT '$') AS channelIds
					JOIN ChannelMaster c ON c.Id = channelIds.channelId
				) AS ChannelNames,

	
					(
				  SELECT STRING_AGG(p.name, ', ')
				  FROM OPENJSON(@ProductDetails, '$[0]') AS product
				  CROSS APPLY OPENJSON(product.[value], '$.user.userid') WITH (userid INT '$')
				  JOIN ProfileMaster p ON p.Id = userid
				) AS UserNames,

		
				(
					SELECT STRING_AGG(dbo.UNFYD_GET_CHANNEL_ICON(c.ChannelName), ', ')
					FROM OPENJSON(@ChannelNameJson) WITH (channelId INT '$') AS channelIds
					JOIN ChannelMaster c ON c.Id = channelIds.channelId
				) AS ChannelIcons,
		
	
				(
					SELECT STRING_AGG(l.Language, ', ')
					FROM OPENJSON(@LanguageJson) WITH (langcode NVARCHAR(10) '$') AS langs
					JOIN UNFYD_TALK_LANG_MST l ON l.langcode = langs.langcode
				) AS Languages
		END
		END

	ELSE
		BEGIN
		print 1
			SELECT UM.Id, UM.FirstName, UM.LastName, UAS.Status
				FROM UserMaster UM WITH (NOLOCK)
				INNER JOIN unfyd_approvals_user_status UAS WITH (NOLOCK) 
					ON UM.Id = UAS.UserId
				WHERE UAS.ApprovalId = @APPROVALID;		
			IF(@MODULENAME = 'Broadcast')
			BEGIN
				 select * from unfyd_broadcast where id=@OLDID
			END
			IF(@MODULENAME = 'Hierarchy')
			BEGIN
				select * from unfyd_hierarchy with(nolock) where Id = @OLDID
			END
			IF(@MODULENAME = 'UserGroup')
			BEGIN
				select * from Group_Master with(nolock) where GroupID = @OLDID
			END
			IF(@MODULENAME = 'Skills')
			BEGIN
				select * from SkillMaster with(nolock) where id = @OLDID
				select * from AgentSkillMapping with(noLock) where SkillId = @OLDID
			END
			IF(@MODULENAME = 'MaskingRule')
			BEGIN
				select * from unfyd_masking_rule with(nolock) where id = @OLDID
			END
			IF(@MODULENAME = 'Email-Notification')
			BEGIN
				select * from unfyd_Email_Notification with(nolock) where id = @OLDID
			END

			IF(@MODULENAME = 'HubModules')
			BEGIN
				SELECT 
				fm.Module,
				fm.DisplayName,
				fm.ModuleURL,
				fm.ModuleGroupping,
				fm.Description,
				fm.icon,
				fm.SubModuleGroupping,
				fm.spname,
				fm.ReportBuilderId,
				STRING_AGG(mp.ActionList, ',') AS ActionList
			FROM unfyd_form_module fm
			INNER JOIN unfyd_module_action_list mp ON fm.Id = mp.ModuleId
			WHERE mp.ModuleId = @OLDID
			GROUP BY 
				fm.Module,
				fm.DisplayName,
				fm.ModuleURL,
				fm.ModuleGroupping,
				fm.Description,
				fm.icon,
				fm.SubModuleGroupping,
				fm.spname,
				fm.ReportBuilderId;

					END
			IF(@MODULENAME = 'AlertMessage')
			BEGIN
				select Id, AlertMsg, AlertMsgType, AlertMsgSubType, AlertMsgPosition, AlertMsgDuration, 
					Remarks, MsgBody, ButtonType, PopUpIconUrl as alertPopupIcon from unfyd_alert_msg_config with(nolock) where id=@OLDID
			END
			IF(@MODULENAME = 'Tenant')
			BEGIN
			SELECT * FROM ProcessMaster WHERE ProcessId = @OLDID;
			DECLARE @ProductJson NVARCHAR(MAX);
			DECLARE @BillingJson NVARCHAR(MAX);
			DECLARE @LicenseJson NVARCHAR(MAX);
  
			SET @CompanyInfo = (
				SELECT 
					p.FirstName,
					p.LastName,
					p.Designation,
					p.ProcessName,
					p.EmployeeStrength AS employeestrength,
					p.Country,
					p.CountryCode,
					p.MobileNo,
					p.EmailId,
					p.ContractType,
					NULL AS ParentProcessId,
					CONVERT(VARCHAR, p.CreatedOn, 120) AS startDate,
					CONVERT(VARCHAR, DATEADD(DAY, 10, p.CreatedOn), 120) AS endDate,
					p.TimeZoneOffset AS TIMEZONEOFFSET,
					p.ProcessId AS Id,
					pr.UnfydProductId AS PRODUCTID,
					p.CreatedBy AS CREATEDBY,
					l.PublicIP,
					l.BrowserName,
					l.BrowserVersion
				FROM ProcessMaster p
				JOIN UNFYD_PRODUCTS_PROCESSMAPPING pr ON pr.ProcessId = p.ProcessId
				LEFT JOIN UNFYD_TALK_LANG_PROCESS_MAPPING l ON l.ProcessId = p.ProcessId
				WHERE p.ProcessId = @OLDID
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
			);

			SET @ProductJson = (
				SELECT
					pr.UnfydProductId AS [key],
					(
						SELECT
							pr.UnfydProductId AS ProductID,
							pr.SubscriptionType AS [subscription.value],
							IIF(pr.SubscriptionType='basic',1,0) AS [subscription.basic],
							IIF(pr.SubscriptionType='standard',1,0) AS [subscription.standard],
							IIF(pr.SubscriptionType='enterprise',1,0) AS [subscription.enterprise],
							IIF(pr.SubscriptionType='custom',1,0) AS [subscription.custom],
							pr.AllowLOB AS lob,
							(
								SELECT ch.ChannelId
								FROM UNFYD_TALK_CHANNEL_PROCESS_MAPPING ch
								WHERE ch.ProcessId = pr.ProcessId AND ch.UnfydProductId = pr.UnfydProductId
								FOR JSON PATH
							) AS [channel.channelid],
							(
								SELECT ch.ChannelId AS value
								FROM UNFYD_TALK_CHANNEL_PROCESS_MAPPING ch
								WHERE ch.ProcessId = pr.ProcessId AND ch.UnfydProductId = pr.UnfydProductId
								FOR JSON PATH
							) AS [channel.channelIdValue],
							(
								SELECT usr.ChannelId
								FROM UNFYD_TALK_CHANNEL_PROCESS_MAPPING usr
								WHERE usr.ProcessId = pr.ProcessId AND usr.UnfydProductId = pr.UnfydProductId
								FOR JSON PATH
							) AS [user.userid],
							(
								SELECT 1 AS value
								FROM UNFYD_TALK_CHANNEL_PROCESS_MAPPING usr
								WHERE usr.ProcessId = pr.ProcessId AND usr.UnfydProductId = pr.UnfydProductId
								FOR JSON PATH
							) AS [user.useridValue],
							NULL AS workcampaign,
							NULL AS worktransaction,
							(
								SELECT LanguageCode AS lang
								FROM UNFYD_TALK_LANG_PROCESS_MAPPING lp
								WHERE lp.ProcessId = pr.ProcessId AND lp.ProcessId = pr.UnfydProductId
								FOR JSON PATH
							) AS Language
						FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
					) AS value
				FROM UNFYD_PRODUCTS_PROCESSMAPPING pr
				WHERE pr.ProcessId = @OLDID
				FOR JSON PATH
			);

			SET @BillingJson = (
				SELECT
					pm.SameShipAddress AS sameShipAddress,
					pm.ShipAddress AS SHIPADDRESS,
					pm.ShipCountry AS SHIPCOUNTRY,
					pm.ShipZipCode AS SHIPZIPCODE,
					pm.ShipDistrict AS SHIPDISTRICT,
					pm.ShipState AS SHIPSTATE,
					pm.BillAddress AS BILLADDRESS,
					pm.BillCountry AS BILLCOUNTRY,
					pm.BillZipCode AS BILLZIPCODE,
					pm.BillDistrict AS BILLDISTRICT,
					pm.BillState AS BILLSTATE,
					pm.RecipientEmailId AS RECIPIENTEMAILID
				FROM ProcessMaster pm
				WHERE pm.ProcessId = @OLDID
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
			);

			SET @LicenseJson = (
				SELECT
					ul.LicenseUpload AS LICENSEUPLOAD
				FROM ProcessMaster ul
				WHERE ul.ProcessId = @OLDID
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
			);

			SELECT
			  (
				SELECT
					JSON_QUERY(@CompanyInfo) AS CompanyInfo,
					JSON_QUERY(@ProductJson) AS ProductDetails,
					JSON_QUERY(@BillingJson) AS BillingDetails,
					JSON_QUERY(@LicenseJson) AS UploadLicense
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
			  ) AS productDetailsJSON;

		END
			IF(@MODULENAME = 'Tenant')
			BEGIN
			SELECT @formjson = Formjson 
			FROM unfyd_Approval_Temp_Mst 
			WHERE Modulename = @MODULENAME AND APPROVALID = @APPROVALID;
 
			SET @CompanyInfo = JSON_VALUE(@formjson, '$.CompanyInfo');
			SET @ProductDetails = JSON_QUERY(@formjson, '$.ProductDetails');
			SET @BillingDetails = JSON_QUERY(@formjson, '$.BillingDetails');
			SET @UploadLicense = JSON_QUERY(@formjson, '$.UploadLicense');
			SET @ProductIDsJson = JSON_QUERY(@ProductDetails, '$[1]');
 
			SELECT @CompanyCountryCode = countrycode
			FROM OPENJSON(@CompanyInfo)
			WITH (countrycode INT);
			SET @LanguageJson = JSON_QUERY(@ProductDetails, '$[2]');
			SET @ChannelNameJson = JSON_QUERY(@ProductDetails, '$[1]');
 
			SELECT 
				@ShipCountryId = SHIPCOUNTRY,
				@ShipStateId = SHIPSTATE,
				@ShipDistrictId = SHIPDISTRICT,
				@BillCountryId = BILLCOUNTRY,
				@BILLStateId = BILLSTATE,
				@BILLDistrictId = BILLDISTRICT
			FROM OPENJSON(@BillingDetails)

			WITH (

				sameShipAddress BIT,

				SHIPADDRESS NVARCHAR(200),

				SHIPCOUNTRY INT,

				SHIPZIPCODE NVARCHAR(50),

				SHIPDISTRICT INT,

				SHIPSTATE INT,

				BILLADDRESS NVARCHAR(200),

				BILLCOUNTRY INT,

				BILLZIPCODE NVARCHAR(50),

				BILLDISTRICT INT,

				BILLSTATE INT,

				RECIPIENTEMAILID NVARCHAR(100)

			);
 
			SELECT 
			(SELECT CountryName FROM Countries WHERE CountryID = @ShipCountryId) AS ShipCountryName,
			(SELECT StateName FROM States WHERE StateID = @ShipStateId) AS ShipStateName,
			(SELECT DistrictName FROM district WHERE DistrictId = @ShipDistrictId) AS ShipDistrictName,
			(SELECT CountryName FROM Countries WHERE CountryID = @BillCountryId) AS BillCountryName,
			(SELECT StateName FROM States WHERE StateID = @BILLStateId) AS BillStateName,
			(SELECT DistrictName FROM district WHERE DistrictId = @BILLDistrictId) AS BillDistrictName,
			(SELECT TOP 1 CountryName FROM Countries WHERE CountryCode = @CompanyCountryCode) AS CompanyCountryName,
			(SELECT TOP 1 LICENSEUPLOAD FROM OPENJSON(@UploadLicense) WITH (LICENSEUPLOAD NVARCHAR(MAX))) AS LicenseUpload,
			(
				SELECT STRING_AGG(p.ProductName, ', ') 
				FROM OPENJSON(@ProductIDsJson) WITH (productId INT '$') AS productIds
				JOIN unfyd_products p ON p.Id = productIds.productId
			) AS ProductNames,

			(
				SELECT STRING_AGG(c.ChannelName, ', ')
				FROM OPENJSON(@ChannelNameJson) WITH (channelId INT '$') AS channelIds
				JOIN ChannelMaster c ON c.Id = channelIds.channelId
			) AS ChannelNames,
 
			(
			  SELECT STRING_AGG(p.name, ', ')
			  FROM OPENJSON(@ProductDetails, '$[0]') AS product
			  CROSS APPLY OPENJSON(product.[value], '$.user.userid') WITH (userid INT '$')
			  JOIN ProfileMaster p ON p.Id = userid
			) AS UserNames,
			(
				SELECT STRING_AGG(dbo.UNFYD_GET_CHANNEL_ICON(c.ChannelName), ', ')
				FROM OPENJSON(@ChannelNameJson) WITH (channelId INT '$') AS channelIds
				JOIN ChannelMaster c ON c.Id = channelIds.channelId
			) AS ChannelIcons,
			(
				SELECT STRING_AGG(l.Language, ', ')
				FROM OPENJSON(@LanguageJson) WITH (langcode NVARCHAR(10) '$') AS langs
				JOIN UNFYD_TALK_LANG_MST l ON l.langcode = langs.langcode
			) AS Languages
	END
			IF(@MODULENAME = 'Users')
			BEGIN
								 

				SET @UserId = @OLDID;
				DECLARE @UserPersonalDetails NVARCHAR(MAX);
				DECLARE @UserContactDetails NVARCHAR(MAX);
				DECLARE @UserChannelMappingDetails NVARCHAR(MAX);
				DECLARE @UserRoleMappingDetails NVARCHAR(MAX);
				DECLARE @UserAdditionalSettingDetails NVARCHAR(MAX);


					   SET @UserPersonalDetails =  (
								SELECT 
									UM.Processid AS processid,
									UM.Id AS id,
									ISNULL(UM.ProfilePic, '') AS ProfilePic,
									UM.FirstName,
									UM.LastName,
									UM.AliasName,
									UM.CountryCode,
									UM.ContactNumber,
									UM.EmailId,
									UM.ADAuth,
									ISNULL(UM.LanguageCode, '') AS languagecode,
									UM.UserName,
									UM.EmployeeId,
                    
									ISNULL(
										(
											SELECT 
												CONCAT(
													'[', 
													STRING_AGG(
														CONCAT(
															'{"languageProficiency":"',
															ISNULL(LM.LanguageProficiency, ''),
															'","languagecode":"',
															ISNULL(LM.LanguageCode, ''),
															'","defaultlanguage":',
														    --ISNULL(LM.IsDefaultLang, ''),															
															ISNULL(CASE WHEN LM.IsDefaultLang = 1 THEN 'true' ELSE 'false' END, ''),
															'}'
														), 
														','
													),
													']'
												)
											FROM unfyd_user_lang_mapping LM
											WHERE LM.UserId = UM.Id
										),
										'[]'
									) AS langjson
                    
								FROM UserMaster UM WITH(NOLOCK)
								WHERE UM.Id = @UserId
								FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
							)

				--select @UserPersonalDetails


				--------------- USER CONTACT DETAILS -------------

					SET @UserContactDetails =  (
					SELECT 
						UM.Id AS Id,
						UBM.ZoneId AS ZONEID,
						ulmz.ZoneName AS ZONENAME,

						UBM.StateId AS STATEID,
						ulstat.State AS STATENAME,

						UBM.CityId AS CITYID,
						ulcit.City AS CITYNAME,

						UBM.AreaId AS AREAID,
						ulma.area AS AREANAME,

						UBM.BranchId AS BRANCHID,
						UB1.BranchName AS BRANCHNAME,

						UDM.DepartmentId AS DEPARTMENTID,
						--(SELECT TOP(1) DepartmentName FROM unfyd_Department WITH(NOLOCK) where ID = TRY_CAST(UDM.DepartmentId AS BIGINT)) AS DEPARTMENTNAME,
						ISNULL((
							SELECT 
								JSON_QUERY('[' + STRING_AGG('"' + DepartmentName + '"', ',') + ']')
							FROM unfyd_Department WITH (NOLOCK)
							WHERE 
								ID IN (
									SELECT TRY_CAST(value AS BIGINT)
									FROM STRING_SPLIT(UDM.DepartmentId, ',')
									WHERE TRY_CAST(value AS BIGINT) IS NOT NULL
								)
						), JSON_QUERY('[]')) AS DEPARTMENTNAME,


						URM.Designation AS DESIGNATIONID,
						--(SELECT distinct TOP(1) Title   FROM unfyd_hierarchy  WITH (NOLOCK)
						--WHERE ProcessId = 1 and Department in (UDM.DepartmentId)  and IsDeleted = 0 and Id = URM.Designation) AS DESIGNATIONNAME,
						(SELECT TOP(1) Title   FROM unfyd_hierarchy  WITH (NOLOCK)
						WHERE Id = URM.Designation) AS DESIGNATIONNAME,
		
		
						URM.RMUserID AS RMID,
						(SELECT TOP(1) Username FROM UserMaster WITH(NOLOCK) where ID = URM.RMUserID) AS RMNAME,

						uulob.LOBId AS LOBDROPDOWN,
						uulob.SeekProcessId AS PROCESSDROPDOWN,
		
						(		
							SELECT STRING_AGG(CAST(GroupId AS VARCHAR(10)), ',') 
							FROM GroupMapping WITH (NOLOCK)
							WHERE UserId = UM.Id
						) AS USERGROUPID,
		
						(
							SELECT STRING_AGG(CAST(SkillId AS VARCHAR(10)), ',') 
							FROM AgentSkillMapping WITH (NOLOCK) 
							WHERE AgentId = UM.Id
						) AS SKILLID,

						USM.shiftID AS SHIFTID,
		

						ISNULL((
							SELECT 
								JSON_QUERY('[' + STRING_AGG('"' + SkillName + '"', ',') + ']')
							FROM AgentSkillMapping SM3 WITH (NOLOCK)
							LEFT JOIN SkillMaster USM WITH (NOLOCK) ON USM.Id = SM3.SkillId
							WHERE SM3.AgentId = UM.Id
						), JSON_QUERY('[]')) AS SKILLNAME,


						ISNULL((
							SELECT 
								JSON_QUERY('[' + STRING_AGG('"' + GroupName + '"', ',') + ']')
							FROM GroupMapping GM WITH (NOLOCK)
							INNER JOIN Group_Master UGM WITH (NOLOCK) ON UGM.GroupId = GM.GroupId
							WHERE GM.UserId = UM.Id
						), JSON_QUERY('[]')) AS GROUPNAME


	 		

					FROM UserMaster UM WITH (NOLOCK) 
					LEFT OUTER JOIN unfyd_cc_location_user_map ULM WITH (NOLOCK) ON UM.Id = ULM.UserId AND ULM.UserId = @UserId
					LEFT OUTER JOIN UNFYD_TALK_REPORTINGMGRMAP URM WITH (NOLOCK) ON UM.Id = URM.UserId
					LEFT OUTER JOIN unfyd_user_organisation_structure_mapping OSM WITH (NOLOCK) on UM.Id = OSM.userId
					LEFT OUTER JOIN unfyd_user_Department_mapping  UDM WITH (NOLOCK) on UM.Id = UDM.UserId
					LEFT OUTER JOIN unfyd_user_shift_map USM WITH (NOLOCK) on UM.Id = USM.UserId
					LEFT OUTER JOIN unfyd_user_Branch_mapping UBM WITH(NOLOCK) on UM.Id = UBM.UserId
					LEFT OUTER JOIN unfyd_location_map_zone ulmz WITH(NOLOCK) on UBM.ZoneId=ulmz.Id					
					LEFT OUTER JOIN unfyd_location_map_area ulma WITH (NOLOCK) on UBM.AreaId = ulma.Id
					LEFT OUTER JOIN unfyd_location_map_state ulstat WITH (NOLOCK) on UBM.StateId = ulstat.Id
					LEFT OUTER JOIN unfyd_location_map_city ulcit WITH (NOLOCK) on UBM.CityId = ulcit.Id			
					LEFT OUTER JOIN unfyd_Branch UB1 WITH (NOLOCK) on UBM.BranchId = UB1.Id
					LEFT OUTER JOIN unfyd_user_lob_map uulob with (nolock) on UM.Id= uulob.userId
					LEFT OUTER JOIN unfyd_Lob UL with (nolock) on uulob.LobId = UL.id
					LEFT OUTER JOIN unfyd_seek_process USEK with(noLock) on uulob.SeekProcessId = USEK.id

					WHERE UM.Id = @UserId
					FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
					)

				--select @UserContactDetails



				-------------- CHANNEL MAPPING DETAILS -------------

				SET @UserChannelMappingDetails = (
				SELECT 
					UM.Id AS ID,
					UM.EnableChannelwiseCapacity,
					ACM.ConfigValue AS Capacity,     
					ISNULL((
						SELECT 
							'[' + STRING_AGG(
								'{"ChannelId":' + CAST(CSM.ChannelId AS NVARCHAR) +
								',"ChannelSourceId":"' + CAST(CSM.ChannelSourceId AS NVARCHAR) + '"' +
								',"InboundCapacity":' + CAST(ISNULL(CSM.InboundCapacity, 0) AS NVARCHAR) +
								',"OutboundCapacity":' + CAST(ISNULL(CSM.OutboundCapacity, 0) AS NVARCHAR) +
								',"FullCapacity":' + CASE WHEN CSM.FullCapacity = 1 THEN 'true' ELSE 'false' END +
								',"UserId":"' + CAST(CSM.UserId AS NVARCHAR) + '"' +
								--',"IsDeleted":' + CAST(ISNULL(CSM.IsDeleted, 0) AS NVARCHAR) +
								--',"CreatedBy":"' + CAST(ISNULL(CSM.CreatedBy, '') AS NVARCHAR) + '"' +
								--',"PublicIP":"' + ISNULL(CSM.PublicIP, '') + '"' +
								--',"PrivateIP":"' + ISNULL(CSM.PrivateIP, '') + '"' +
								--',"BrowserName":"' + ISNULL(CSM.BrowserName, '') + '"' +
								',"VoiceExtension":"' + ISNULL(CSM.VoiceExtension, '') + '"' +
								',"VoiceChannelSrcName":"' + ISNULL(CSM.VoiceChannelSrcName, '') + '"' +
								',"VoiceAdapter":"' + ISNULL(CSM.VoiceAdapter, '') + '"' +
								',"VoiceSrNumber":"' + ISNULL(CSM.VoiceSrNumber, '') + '"' +
								',"sequence":"' + CAST(ISNULL(CSM.Sequence, 0) AS NVARCHAR) + '"' +
								',"AccountID":' + ISNULL('"' + CAST(CSM.AccountID AS NVARCHAR) + '"', 'null') +
								',"AccountName":' + ISNULL('"' + CAST(CSM.AccountName AS NVARCHAR) + '"', 'null') + '}',
								','
							) + ']'
						FROM unfyd_user_channelsource_map CSM WITH(NOLOCK)
						WHERE CSM.UserId = UM.Id
					), '[]') AS ChannelJson,

     
					ISNULL((
						SELECT 
							'[' + STRING_AGG(
								'{"ChannelId":' + CAST(CSM.ChannelId AS NVARCHAR) +
								',"ChannelSourceId":"' + CAST(CSM.ChannelSourceId AS NVARCHAR) + '"' +
								',"ChannelSourceName":"' + ISNULL(CSMST.ChannelSourceNames, '') + '"}',
								','
							) + ']'
						FROM unfyd_user_channelsource_map CSM WITH(NOLOCK)
						LEFT JOIN UNFYD_TALK_CHANNELSOURCE_MST CSMST WITH(NOLOCK) ON CSM.ChannelSourceId = CSMST.Id
						WHERE CSM.UserId = UM.Id
					), '[]') AS ChannelJsonApprovalDisplay

				FROM UserMaster UM WITH(NOLOCK)
				left outer join  AgentConfigMapping ACM WITH(NOLOCK) on ACM.AgentId =  UM.Id and ACM.IsDeleted = 0
				WHERE UM.Id = @UserId
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
				) 


				--select @UserChannelMappingDetails




				------------Role Mapping Details -------------


				DECLARE @ProductJsonRole NVARCHAR(MAX);
				DECLARE @ProductJsonApproval NVARCHAR(MAX);

				DECLARE @AdminAccess NVARCHAR(MAX);
				SELECT @AdminAccess = STRING_AGG(CAST(ProductId AS NVARCHAR), ',')
				FROM unfyd_user_product_mapping WITH (NOLOCK)
				WHERE UserId = @UserId AND AdminAccess = 1;


				SET @ProductJsonRole = (
					SELECT 
						'[' + STRING_AGG(
							'{"productid":' + CAST(UPM.ProductId AS NVARCHAR) + 
							',"roleid":' + CAST(UPM.RoleId AS NVARCHAR) + 
							',"accesscontrolid":"' + CAST(UPM.AccessControlId AS NVARCHAR) + '"' +
							',"AllowMobileApp":' + CASE WHEN UPM.AllowMobileApp = 1 THEN 'true' ELSE 'false' END +
							',"products":[' +   CASE 
									WHEN UPM.ProductId = 11 THEN ISNULL(@AdminAccess, '')
									ELSE ''
								END + ']' +
							'}', 
						',') + ']'
					FROM unfyd_user_product_mapping UPM  WITH(NOLOCK)
					WHERE UPM.UserId = @UserId AND UPM.AdminAccess IS NULL
				);


				SET @ProductJsonApproval = (
					SELECT 
						'[' + STRING_AGG(
							'{"productid":' + CAST(UPM.ProductId AS NVARCHAR) + 
							',"roleid":' + CAST(UPM.RoleId AS NVARCHAR) + 
							',"products":"' + ISNULL(PROD.ProductName, '') + '"' + 
							',"roles":"' + ISNULL(ROLES.Name, '') + '"' +
							',"accessControl":"' + ISNULL(ACCESS.ControlName, '') + '"' + 
							'}', 
						',') + ']'
					FROM unfyd_user_product_mapping UPM WITH(NOLOCK)
					LEFT JOIN UNFYD_PRODUCTS PROD  WITH(NOLOCK) ON UPM.ProductId = PROD.Id
					LEFT JOIN ProfileMaster ROLES  WITH(NOLOCK) ON UPM.RoleId = ROLES.Id
					LEFT JOIN unfyd_access_controls ACCESS  WITH(NOLOCK) ON UPM.AccessControlId = ACCESS.Id
					WHERE UPM.UserId = @UserId AND UPM.AdminAccess IS NULL
				);



				SET @UserRoleMappingDetails = (
						SELECT     
							CAST(@UserId AS NVARCHAR) AS ID,
							@ProductJsonRole AS ProductJson,
							@ProductJsonApproval AS ProductJsonApproval
						FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)


				--select @UserRoleMappingDetails


				------------Additional Setting Details -------------

				SET @UserAdditionalSettingDetails =  
				(
					SELECT 
						UPM.Processid AS processid,
						UPM.Id AS Id,
						UPM.AdditionalSetting AS AdditionalSetting
					FROM usermaster UPM WITH (NOLOCK)
					WHERE UPM.Id = @UserId
					FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
				)

				--select @UserAdditionalSettingDetails

					SELECT
							@OLDID AS Id,
							  (
								SELECT
									JSON_QUERY(@UserPersonalDetails) AS UserPersonalDetails,
									JSON_QUERY(@UserContactDetails) AS UserContactCenterDetails,
									JSON_QUERY(@UserChannelMappingDetails) AS UserChannelMappingDetails,
									JSON_QUERY(@UserRoleMappingDetails) AS UserRolePermissionDetails,
									JSON_QUERY(@UserAdditionalSettingDetails) AS UserAdditionalSettingDetails
								FOR JSON PATH
							  ) AS Formjson

			END
			IF(@MODULENAME = 'Intent' OR @MODULENAME = 'Intents')
			Begin
			print @OLDID
			SELECT
						ci.*, -- Select all columns from unfyd_converse_intents
						(
							SELECT
								Id as 'RuleId',
								Message,
								RuleName,
								Prompt,
								Sequence,
								ConditionJson,
								[Parameters]
							FROM
								unfyd_converse_intents_rule cir_inner WITH (NOLOCK)
							WHERE
								cir_inner.IntentId = ci.Id and cir_inner.IsDeleted = 0
							FOR JSON PATH
						) AS IntentRuleData
					FROM
						unfyd_converse_intents ci WITH (NOLOCK)
					WHERE
						ci.Id = @OLDID
						AND ci.ProcessId = @PROCESSID
						AND ci.IsDeleted = 0;
			END
			select Id,Formjson,OldId from unfyd_Approval_Temp_Mst with(nolock) where  Modulename = @MODULENAME and APPROVALID= @APPROVALID;
		END
END


IF @FLAG = 'EDIT_MODULE_TEST'
BEGIN
	
	SELECT @OLDID = OldId 
	FROM unfyd_Approval_Temp_Mst WITH (NOLOCK) 
	WHERE ApprovalId = @APPROVALID;

	IF EXISTS (
		SELECT 1 
		FROM unfyd_Approval_Temp_Mst WITH (NOLOCK) 
		WHERE OldId IS NULL AND ApprovalId = @APPROVALID
	)
	BEGIN
		
		SELECT UM.Id, UM.FirstName, UM.LastName, UAS.Status
		FROM UserMaster UM WITH (NOLOCK)
		INNER JOIN unfyd_approvals_user_status UAS WITH (NOLOCK) 
			ON UM.Id = UAS.UserId
		WHERE UAS.ApprovalId = @APPROVALID;

		SELECT Id, Formjson 
		FROM unfyd_Approval_Temp_Mst 
		WHERE Modulename = @MODULENAME AND ApprovalId = @APPROVALID;
	END
	ELSE
	BEGIN
		
		SELECT UM.Id, UM.FirstName, UM.LastName, UAS.Status
		FROM UserMaster UM WITH (NOLOCK)
		INNER JOIN unfyd_approvals_user_status UAS WITH (NOLOCK) 
			ON UM.Id = UAS.UserId
		WHERE UAS.ApprovalId = @APPROVALID;

		
		IF @TABLENAME IS NOT NULL AND @OLDID IS NOT NULL
		BEGIN
			DECLARE @SQL NVARCHAR(MAX);
			SET @SQL = N'SELECT * FROM ' + QUOTENAME(@TABLENAME) + ' WITH (NOLOCK) WHERE Id = @OLDID';
			EXEC sp_executesql @SQL, N'@OLDID INT', @OLDID = @OLDID;
		END

		SELECT Id, Formjson 
		FROM unfyd_Approval_Temp_Mst WITH (NOLOCK) 
		WHERE Modulename = @MODULENAME AND ApprovalId = @APPROVALID;
	END
END

IF @FLAG='UPDATE'
BEGIN
	UPDATE unfyd_Approval_Temp_Mst SET FormJson = @FORMJSON, ApprovalId = @APPROVALID,OldId=@OLDID WHERE refid = @REFID

		--IF (@APPROVALID IS NOT NULL AND @APPROVALID <> 0)
		--BEGIN
		--	INSERT INTO unfyd_approvals_user_status (ApprovalId,ApprovalProcessId,UserId,Status, ApprovalLevel, Sequence,LevelSequence)
		--		Select @APPROVALID,@APPROVALPROCESSID,am.UserId,'Pending',am.LevelId,am.Sequence,al.Sequence as LevelSequence FROM unfyd_approver_mapping am
		--		JOIN unfyd_approval_levels al ON am.LevelId = al.Id where am.ApprovalProcessId = @APPROVALPROCESSID AND al.ApprovalProcessId = @APPROVALPROCESSID;    
		--END

	SELECT 'Data updated successfully' AS result, Id [TempMstId],ApprovalId,Modulename,Refid,ProcessId,ProductId,ApprovalProcessId from unfyd_Approval_Temp_Mst WHERE refid = @REFID
END

IF @FLAG='CHANNEL_EDIT'
BEGIN

	Select @REFID = refId from unfyd_Approval_Temp_Mst with (noLock) where ApprovalId =@APPROVALID AND  refId IS NOT NULL
	Select @OLDID = OldId from unfyd_Approval_Temp_Mst with (nolock) where ApprovalId = @APPROVALID;
	If EXISTS (select 1 from unfyd_Approval_Temp_Mst with (nolock) where OldId is Null and ApprovalId = @APPROVALID)
	BEGIN
	print 'if'
	SELECT UM.Id, UM.FirstName, UM.LastName, UAS.Status
			FROM UserMaster UM WITH (NOLOCK)
			INNER JOIN unfyd_approvals_user_status UAS WITH (NOLOCK) 
				ON UM.Id = UAS.UserId
			WHERE UAS.ApprovalId = @APPROVALID;
	Select * from unfyd_Approval_Temp_Mst with(nolock) where ApprovalId = @APPROVALID
	--SELECT FormJson AS ChannelJson FROM unfyd_Approval_Temp_Mst WHERE ApprovalId = @APPROVALID AND Parentrefid IS NULL
	END
	ELSE
	BEGIN
	print 'else'
		SELECT UM.Id, UM.FirstName, UM.LastName, UAS.Status
			FROM UserMaster UM WITH (NOLOCK)
			INNER JOIN unfyd_approvals_user_status UAS WITH (NOLOCK) 
				ON UM.Id = UAS.UserId
			WHERE UAS.ApprovalId = @APPROVALID;

			--select * from unfyd_channel_config with(noLock) where ChannelSrcID = @OLDID

		SELECT JSON_QUERY( 
    (SELECT category AS category,  
            (  
                SELECT CHANNELID, CHANNELNAME, ConfigKey, ConfigValue, processid, category  
                FROM unfyd_channel_config AS sub  
                WHERE sub.category = main.category AND sub.ChannelSrcID = @OLDID 
                FOR JSON PATH  
            ) AS categorydata  
		 FROM unfyd_channel_config AS main  
		 WHERE ChannelSrcID =@OLDID  
		 GROUP BY category  
		 FOR JSON PATH)  
	) AS ConfigJSON;


			--SELECT FormJson AS ChannelJson FROM unfyd_Approval_Temp_Mst WHERE ApprovalId = @APPROVALID AND Parentrefid IS NULL
			Select * from unfyd_Approval_Temp_Mst with(nolock) where ApprovalId = @APPROVALID
	END

END

IF @FLAG = 'APPROVER_DATA' 
BEGIN
print 'start'
    -- Update approval status
    UPDATE unfyd_approvals_user_status 
    SET STATUS = @APPROVALSTATUS 
    WHERE UserId = @USERID 
      AND ApprovalId = @APPROVALID 
      AND ApprovalProcessId = @APPROVALPROCESSID;
	  print @APPROVALSTATUS 

    PRINT '1';

    -- Get the number of approvers for the process
    SELECT @NumberOfApprovers = NumberOfApprovers
    FROM unfyd_approval_process
    WHERE Id = @APPROVALPROCESSID;

    PRINT @NumberOfApprovers;

    SELECT @ApprovedOrRejectedCount = COUNT(Status)
    FROM unfyd_approvals_user_status
    WHERE ApprovalId = @APPROVALID
      AND Status = @APPROVALSTATUS;

    PRINT @ApprovedOrRejectedCount;
    SELECT TOP(1) @ParentRefId = Parentrefid 
    FROM unfyd_Approval_Temp_Mst 
    WHERE ApprovalId = @APPROVALID;


	--update unfyd_notification_details set IsDeleted = 1 where ApprovalProcessId = @ApprovalId and ApproverId = @USERID

    IF (@NumberOfApprovers = @ApprovedOrRejectedCount)
      BEGIN
        SELECT 
            FormJson  ,oldId
        FROM unfyd_Approval_Temp_Mst 
        WHERE ApprovalId = @APPROVALID;
    END
	
END

--IF @FLAG = 'APPROVER_LEVEL_DATA' 
--BEGIN
--		DECLARE @levelseq INT,
--		        @approvedcount INT,
--		        @minimumapprover INT,
--				@user_notification varchar(max) = '';		

--    -- Update approval status
--    UPDATE unfyd_approvals_user_status 
--    SET STATUS = @APPROVALSTATUS 
--    WHERE UserId = @USERID 
--      AND ApprovalId = @APPROVALID 
--      AND ApprovalProcessId = @APPROVALPROCESSID;
--	  print @APPROVALSTATUS 


--	---Insert next level notification
	
--		select @levelseq = levelsequence from unfyd_approvals_user_status with(nolock) where ApprovalId = @APPROVALID and userid = @USERID

--		SELECT @approvedcount = COUNT(*) FROM unfyd_approvals_user_status WHERE ApprovalId = @approvalId AND Status = 'approved' AND LevelSequence = @levelseq

--		SELECT @minimumapprover = al.MinimumApprovers FROM unfyd_approval_levels al INNER JOIN unfyd_approvals up ON al.approvalprocessid = up.approvalprocessid
--		WHERE up.Id = @approvalId AND Sequence = @levelseq

--		IF (@approvedcount >= @minimumapprover) 
--		and ((select COUNT(1) from unfyd_approvals_user_status us with(nolock) 
--			  inner join unfyd_notification_details ud with(nolock)  on us.userid = ud.ApproverId and us.ApprovalId = ud.ApprovalId
--			  where us.ApprovalId = @APPROVALID and levelsequence = @levelseq + 1 and us.status = 'Pending'
--			  ) = 0)
--		BEGIN
--			print 1
--			INSERT INTO unfyd_notification_details (
--			RequesterId,ApprovalProcessId,ApproverId,Message,RouteLink,ProcessId,ProductId,CreatedBy,CreatedOn,IsDeleted,PublicIP,PrivateIP,BrowserName,BrowserVersion,ApprovalId)
--			select NULL,ApprovalProcessId,UserId,'','masters/approvals',@PROCESSID,@PRODUCTID,@MODIFIEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,
--			@BROWSERNAME,@BROWSERVERSION,ApprovalId from unfyd_approvals_user_status with(nolock) where ApprovalId = @APPROVALID and levelsequence = @levelseq + 1

--			select @user_notification = STRING_AGG(UserId,',') from unfyd_approvals_user_status with(nolock) where levelsequence = @levelseq + 1 and  ApprovalId = @APPROVALID
--		END

--    --Approve status in unfyd_approvals table

--    -- Get the number of approvers for the process
--	SELECT @NumberOfApprovers = Count(Id)
--    FROM unfyd_approver_mapping
--    WHERE ApprovalProcessId = @APPROVALPROCESSID;

--    PRINT @NumberOfApprovers;

--    SELECT @ApprovedOrRejectedCount = COUNT(Status)
--    FROM unfyd_approvals_user_status
--    WHERE ApprovalId = @APPROVALID
--      AND Status = 'Approved';

--    PRINT @ApprovedOrRejectedCount;
--    SELECT TOP(1) @ParentRefId = Parentrefid 
--    FROM unfyd_Approval_Temp_Mst 
--    WHERE ApprovalId = @APPROVALID;


--	--update unfyd_notification_details set IsDeleted = 1 where ApprovalProcessId = @ApprovalId and ApproverId = @USERID

--    IF (@NumberOfApprovers = @ApprovedOrRejectedCount)
--      BEGIN
--	  IF (@ACTION = 'delete')
--	  BEGIN
--	  UPDATE unfyd_approvals
--		SET ApprovalStatus = @APPROVALSTATUS , ModifiedBy = @MODIFIEDBY, ModifiedOn = GETDATE()
--		WHERE Id = @APPROVALID;

--        Select 'Data deleted successfully' as result, oldId  FROM unfyd_Approval_Temp_Mst 
--        WHERE ApprovalId = @APPROVALID;
--		END
--		ELSE
--		BEGIN
--		UPDATE unfyd_approvals
--		SET ApprovalStatus = @APPROVALSTATUS , ModifiedBy = @MODIFIEDBY, ModifiedOn = GETDATE()
--		WHERE Id = @APPROVALID;

--        SELECT 
--            FormJson  ,oldId
--        FROM unfyd_Approval_Temp_Mst 
--        WHERE ApprovalId = @APPROVALID;
--		END
--    END


--	select @user_notification as UserNotification
	
--END


IF @FLAG = 'APPROVER_LEVEL_DATA' 
BEGIN
		DECLARE @levelseq INT,
		        @approvedcount INT,
		        @minimumapprover INT,
				@user_notification varchar(max) = '';		

    -- Update approval status
    UPDATE unfyd_approvals_user_status 
    SET STATUS = @APPROVALSTATUS 
    WHERE UserId = @USERID 
      AND ApprovalId = @APPROVALID 
      AND ApprovalProcessId = @APPROVALPROCESSID;
	  print @APPROVALSTATUS 


	---Insert next level notification
	
		select @levelseq = levelsequence from unfyd_approvals_user_status with(nolock) where ApprovalId = @APPROVALID and userid = @USERID

		SELECT @approvedcount = COUNT(*) FROM unfyd_approvals_user_status WHERE ApprovalId = @approvalId AND Status = 'approved' AND LevelSequence = @levelseq

		SELECT @minimumapprover = al.MinimumApprovers FROM unfyd_approval_levels al INNER JOIN unfyd_approvals up ON al.approvalprocessid = up.approvalprocessid
		WHERE up.Id = @approvalId AND Sequence = @levelseq

		IF (@approvedcount >= @minimumapprover) 
		and ((select COUNT(1) from unfyd_approvals_user_status us with(nolock) 
			  inner join unfyd_notification_details ud with(nolock)  on us.userid = ud.ApproverId and us.ApprovalId = ud.ApprovalId
			  where us.ApprovalId = @APPROVALID and levelsequence = @levelseq + 1 and us.status = 'Pending'
			  ) = 0)
		BEGIN
			print 1
			INSERT INTO unfyd_notification_details (
			RequesterId,ApprovalProcessId,ApproverId,Message,RouteLink,ProcessId,ProductId,CreatedBy,CreatedOn,IsDeleted,PublicIP,PrivateIP,BrowserName,BrowserVersion,ApprovalId)
			select NULL,ApprovalProcessId,UserId,'','masters/approvals',@PROCESSID,@PRODUCTID,@MODIFIEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,
			@BROWSERNAME,@BROWSERVERSION,ApprovalId from unfyd_approvals_user_status with(nolock) where ApprovalId = @APPROVALID and levelsequence = @levelseq + 1

			select @user_notification = STRING_AGG(UserId,',') from unfyd_approvals_user_status with(nolock) where levelsequence = @levelseq + 1 and  ApprovalId = @APPROVALID
		END


		DECLARE @MaxLevel INT;
		SELECT @MaxLevel = MAX(LevelSequence) FROM unfyd_approvals_user_status with(nolock) WHERE ApprovalId = @APPROVALID;

		IF (@levelseq = @MaxLevel AND @approvedcount >= @minimumapprover  AND EXISTS ( SELECT TOP (1) 1 FROM unfyd_approvals with(nolock) WHERE Id = @APPROVALID AND ApprovalStatus <> 'Approved'))
		  BEGIN
		  IF (@ACTION = 'delete')
		  BEGIN
		  UPDATE unfyd_approvals
			SET ApprovalStatus = @APPROVALSTATUS , ModifiedBy = @MODIFIEDBY, ModifiedOn = GETDATE()
			WHERE Id = @APPROVALID;

			Select 'Data deleted successfully' as result, FormJson, oldId  FROM unfyd_Approval_Temp_Mst 
			WHERE ApprovalId = @APPROVALID;
			END
			ELSE
			BEGIN
			UPDATE unfyd_approvals
			SET ApprovalStatus = @APPROVALSTATUS , ModifiedBy = @MODIFIEDBY, ModifiedOn = GETDATE()
			WHERE Id = @APPROVALID;

			SELECT 
				FormJson  ,oldId
			FROM unfyd_Approval_Temp_Mst 
			WHERE ApprovalId = @APPROVALID;
			END
		END


	select @user_notification as UserNotification
	
END

IF @FLAG = 'APPROVER_LEVEL_DATA_REJECT' 
BEGIN
		DECLARE @levelseqRej INT,
		        @approvedcountRej INT,
				@RejectedCount INT,
		        @minimumapproverRej INT,
				@TotalapproverRej INT,
				@user_notificationRej varchar(max) = '',
				@RequesterId NVARCHAR(50) = '';
				

    -- Update approval status
		UPDATE unfyd_approvals_user_status 
		SET STATUS = @APPROVALSTATUS , Remarks = @REMARKS
		WHERE UserId = @USERID 
		  AND ApprovalId = @APPROVALID 
		  AND ApprovalProcessId = @APPROVALPROCESSID;
		  print @APPROVALSTATUS 


	---Insert next level notification
	
		select @levelseqRej = levelsequence from unfyd_approvals_user_status with(nolock) where ApprovalId = @APPROVALID and userid = @USERID

		SELECT 
			@approvedcountRej = SUM(CASE WHEN Status = 'approved' THEN 1 ELSE 0 END),
			@RejectedCount = SUM(CASE WHEN Status = 'Rejected' THEN 1 ELSE 0 END)
		FROM unfyd_approvals_user_status WITH (NOLOCK) WHERE ApprovalId = @approvalId AND LevelSequence = @levelseqRej;

		SELECT @minimumapproverRej = al.MinimumApprovers , @TotalapproverRej = al.NumberOfApprovers FROM unfyd_approval_levels al with(nolock)  INNER JOIN unfyd_approvals up with(nolock) ON al.approvalprocessid = up.approvalprocessid
		WHERE up.Id = @approvalId AND Sequence = @levelseqRej

		DECLARE @pendingUserCount INT = @TotalapproverRej - @approvedcountRej - @RejectedCount;

		IF (@approvedcountRej + @pendingUserCount) < @minimumapproverRej
			BEGIN
				
				select @RequesterId = CreatedBy from unfyd_approvals WITH(NOLOCK)  WHERE Id = @APPROVALID;

				INSERT INTO unfyd_notification_details (
				RequesterId,ApprovalProcessId,ApproverId,Message,RouteLink,ProcessId,ProductId,CreatedBy,CreatedOn,IsDeleted,PublicIP,PrivateIP,BrowserName,BrowserVersion,ApprovalId)
				select @RequesterId,ApprovalProcessId,UserId,'Rejected','masters/approvals',@PROCESSID,@PRODUCTID,@MODIFIEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,
				@BROWSERNAME,@BROWSERVERSION,ApprovalId from unfyd_approvals_user_status with(nolock) where ApprovalId = @APPROVALID and levelsequence <= @levelseqRej - 1
				
				IF NOT EXISTS (
					SELECT 1 
					FROM unfyd_notification_details WITH (NOLOCK)
					WHERE ApprovalId = @APPROVALID AND ApproverId = @RequesterId
				)
				BEGIN
					INSERT INTO unfyd_notification_details (
					RequesterId,ApprovalProcessId,ApproverId,Message,RouteLink,ProcessId,ProductId,CreatedBy,CreatedOn,IsDeleted,PublicIP,PrivateIP,BrowserName,BrowserVersion,ApprovalId)
					select TOP(1) @RequesterId,ApprovalProcessId,@RequesterId --UserId
					,'Rejected','masters/approvals',@PROCESSID,@PRODUCTID,@MODIFIEDBY,GETDATE(),0,@PUBLICIP,@PRIVATEIP,
					@BROWSERNAME,@BROWSERVERSION,ApprovalId from unfyd_approvals_user_status with(nolock) where ApprovalId = @APPROVALID and levelsequence = @levelseqRej -- + 1
				
				END
				

				UPDATE unfyd_approvals
					SET ApprovalStatus = @APPROVALSTATUS , ModifiedBy = @MODIFIEDBY, ModifiedOn = GETDATE()
				WHERE Id = @APPROVALID;

				
				DECLARE @Final_notifi_List NVARCHAR(MAX);

				SELECT @user_notificationRej = STRING_AGG(CAST(UserId AS NVARCHAR), ',')
				FROM unfyd_approvals_user_status WITH (NOLOCK)
				WHERE ApprovalId = @APPROVALID and levelsequence <= @levelseqRej - 1
				
				SELECT @RequesterId = CAST(CreatedBy AS NVARCHAR)
				FROM unfyd_approvals WITH (NOLOCK)
				WHERE Id = @APPROVALID;

				IF @user_notificationRej IS NULL OR CHARINDEX(@RequesterId, @user_notificationRej) = 0
					SET @Final_notifi_List = ISNULL(@user_notificationRej + ',', '') + @RequesterId;
				ELSE
					SET @Final_notifi_List = @user_notificationRej;
						

				select @Final_notifi_List  as UserNotification , 'Approval Process Rejected' as result

			END
		ELSE
			BEGIN

				select @user_notificationRej as UserNotification  , 'Other Approver is pending' as result
				
			END

	
END



IF @FLAG = 'TENANT_APPRVAL_DATA'
BEGIN
SELECT @formjson = Formjson 
FROM unfyd_Approval_Temp_Mst 
WHERE modulename = @MODULENAME AND approvalid = @APPROVALID;
SET @CompanyInfo = JSON_VALUE(@formjson, '$.CompanyInfo');
SET @ProductDetails = JSON_QUERY(@formjson, '$.ProductDetails');
SET @BillingDetails = JSON_QUERY(@formjson, '$.BillingDetails');
SET @UploadLicense = JSON_QUERY(@formjson, '$.UploadLicense');
SELECT 
    @ProductNameJson = productName,
    @ChannelNameJson = channelName,
    @LanguageJson = Language
FROM OPENJSON(@ProductDetails)
WITH (
    productName NVARCHAR(MAX) AS JSON,
    channelName NVARCHAR(MAX) AS JSON,
    channelIDVal NVARCHAR(MAX) AS JSON,
    userID NVARCHAR(MAX) AS JSON,
    Language NVARCHAR(MAX) AS JSON,
    subscription NVARCHAR(MAX) AS JSON,
    userIDValues NVARCHAR(MAX) AS JSON,
    PRODUCTID INT,
    CREATEDBY INT,
    PUBLICIP NVARCHAR(100),
    BROWSERNAME NVARCHAR(50),
    BROWSERVERSION NVARCHAR(50)
);
SELECT 
    @ShipCountryId = SHIPCOUNTRY,
    @ShipStateId = SHIPSTATE,
    @ShipDistrictId = SHIPDISTRICT,
    @BillCountryId = BILLCOUNTRY,
    @BILLStateId = BILLSTATE,
    @BILLDistrictId = BILLDISTRICT
FROM OPENJSON(@BillingDetails)
WITH (
    sameShipAddress BIT,
    SHIPADDRESS NVARCHAR(200),
    SHIPCOUNTRY INT,
    SHIPZIPCODE NVARCHAR(50),
    SHIPDISTRICT INT,
    SHIPSTATE INT,
    BILLADDRESS NVARCHAR(200),
    BILLCOUNTRY INT,
    BILLZIPCODE NVARCHAR(50),
    BILLDISTRICT INT,
    BILLSTATE INT,
    RECIPIENTEMAILID NVARCHAR(100)
);
SELECT 
    (SELECT CountryName FROM Countries WHERE CountryID = @ShipCountryId) AS ShipCountryName,
    (SELECT StateName FROM States WHERE StateID = @ShipStateId) AS ShipStateName,
    (SELECT DistrictName FROM district WHERE DistrictId = @ShipDistrictId) AS ShipDistrictName,

    -- Bill Info
    (SELECT CountryName FROM Countries WHERE CountryID = @BillCountryId) AS BillCountryName,
    (SELECT StateName FROM States WHERE StateID = @BILLStateId) AS BillStateName,
    (SELECT DistrictName FROM district WHERE DistrictId = @BILLDistrictId) AS BillDistrictName,

    -- Upload License (Optional)
    (SELECT TOP 1 LICENSEUPLOAD FROM OPENJSON(@UploadLicense) WITH (LICENSEUPLOAD NVARCHAR(MAX))) AS LicenseUpload,

    -- Product Names (Comma-separated)
    (
        SELECT STRING_AGG(p.ProductName, ', ') 
        FROM OPENJSON(@ProductNameJson) WITH (productId INT '$') AS productIds
        JOIN unfyd_products p ON p.Id = productIds.productId
    ) AS ProductNames,

    -- Channel Names (Comma-separated)
    (
        SELECT STRING_AGG(c.ChannelName, ', ')
        FROM OPENJSON(@ChannelNameJson) WITH (channelId INT '$') AS channelIds
        JOIN ChannelMaster c ON c.Id = channelIds.channelId
    ) AS ChannelNames,

    -- Language Names (Comma-separated)
    (
        SELECT STRING_AGG(l.Language, ', ')
        FROM OPENJSON(@LanguageJson) WITH (langcode NVARCHAR(10) '$') AS langs
        JOIN UNFYD_TALK_LANG_MST l ON l.langcode = langs.langcode
    ) AS Languages;
END


IF @FLAG = 'USER_INSERT_CHECK' 
BEGIN
	IF (@PASSWORD in (select EncyptPassword from unfyd_block_password_list WITH (NOLOCK)))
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
							SELECT 'Data can be Inserted' AS result;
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

COMMIT TRANSACTION
END TRY
BEGIN CATCH
	PRINT ('Inside Catch');
	PRINT (ERROR_MESSAGE());

	IF @@TRANCOUNT > 0
	BEGIN
		ROLLBACK TRANSACTION unfyd_Approval_Temp_Mst;                    
	END

	COMMIT TRANSACTION
END CATCH



END
