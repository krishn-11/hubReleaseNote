

CREATE OR ALTER PROCEDURE [dbo].[usp_unfyd_approval_process] (
	@ID BIGINT = NULL
	,@NAME NVARCHAR(200) = NULL
	,@TYPE VARCHAR(100) = NULL
	,@DEPARTMENT INT = NULL
	,@TEAM INT = NULL
	,@NUMBEROFAPPROVERS INT = NULL
	,@PERMISSIBLEACTIONSAPPROVAL VARCHAR(200) = NULL
	,@PERMISSIBLEREAPPROVALATTEMPTS INT = NULL
	,@SENDFORREAPPROVAL VARCHAR(200) = NULL
	,@CREATEDBY BIGINT = NULL
	,@MODIFIEDBY BIGINT = NULL
	,@PROCESSID INT = NULL
	,@PRODUCTID INT = NULL
	,@ISDELETED BIT = NULL
	,@DELETEDBY BIGINT = NULL
	,@PUBLICIP NVARCHAR(100) = NULL
	,@PRIVATEIP NVARCHAR(100) = NULL
	,@BROWSERNAME NVARCHAR(100) = NULL
	,@BROWSERVERSION NVARCHAR(100) = NULL
	,@FLAG NVARCHAR(50) = NULL
	,@MULTIID NVARCHAR(MAX) = NULL
	,@LOBID INT = NULL
	,@SEEKPROCESSID INT = NULL
	,@DESCRIPTION NVARCHAR(MAX) = NULL
	,@APPROVALPROCESSID INT = NULL
	,@USERID VARCHAR(MAX) = NULL
	)
AS
BEGIN
	DECLARE @AuditRefId NVARCHAR(200)

	BEGIN TRY
		BEGIN TRANSACTION

		IF @FLAG = 'GET'
		BEGIN
			SELECT ROW_NUMBER() OVER (
					ORDER BY Id DESC
					) AS 'Sr No'
				,Id AS Actionable
				,Name
				,Type
				,Department
				,Team
				,NumberOfApprovers
				,PermissibleActionsApproval
				,PermissibleReapprovalAttempts
				,SendForReapproval
				,Processid
				,ProductId
				,PublicIP
				,PrivateIP
				,BrowserName
				,BrowserVersion
			FROM unfyd_approval_process
			WHERE IsDeleted = 0
				AND Processid = @PROCESSID
				AND ProductId = @PRODUCTID
			ORDER BY Id DESC;
		END

		IF @FLAG = 'GET_FORM'
		BEGIN
			SELECT Id
				,Name
				,Type
				,NumberOfApprovers
			FROM unfyd_approval_process WITH (NOLOCK)
			WHERE IsDeleted = 0
				AND Processid = @PROCESSID
			ORDER BY Id DESC;
		END

		IF @FLAG = 'GET_FORM2'
		BEGIN
			SELECT Id
				,Name
				,Description
				,CreatedOn
			FROM unfyd_approval_process WITH (NOLOCK)
			WHERE IsDeleted = 0
				AND Processid = @PROCESSID
				AND ProductId = @PRODUCTID
			ORDER BY Id DESC;
		END

		IF @FLAG = 'GET_FORM3'
		BEGIN
			SELECT uap.Id
				,uap.Name
				,uap.Description
				,uap.CreatedOn
			FROM unfyd_approval_process uap WITH (NOLOCK)
			WHERE uap.IsDeleted = 0
				AND uap.Processid = @PROCESSID
				AND uap.ProductId = @PRODUCTID
				AND NOT EXISTS (
					SELECT 1
					FROM unfyd_approval_levels ual WITH (NOLOCK)
					CROSS APPLY STRING_SPLIT(ual.UserId, ',') AS SplitIds
					WHERE ual.ApprovalProcessId = uap.Id
						AND LTRIM(RTRIM(SplitIds.value)) = @USERID
					)
			ORDER BY uap.Id DESC;
		END

		IF @FLAG = 'GETBYID'
		BEGIN
			SELECT *
			FROM unfyd_approval_process WITH (NOLOCK)
			WHERE IsDeleted = 0
				AND Processid = @PROCESSID
				AND Id = @ID;
		END

		IF @FLAG = 'GETPROCESSTYPE'
		BEGIN
			SELECT [Type]
			FROM unfyd_approval_process WITH (NOLOCK)
			WHERE IsDeleted = 0
				AND Processid = @PROCESSID
				AND Id = @ID;
		END

		IF @FLAG = 'GET_TEAMS'
		BEGIN
			SELECT GroupID
				,GroupName
			FROM Group_Master WITH (NOLOCK)
			WHERE GroupID IN (
					SELECT TRY_CAST(value AS BIGINT)
					FROM unfyd_Department WITH (NOLOCK)
					CROSS APPLY STRING_SPLIT(UserGroup, ',')
					WHERE ProcessId = @PROCESSID
						AND IsDeleted = 0
						AND Id = @ID
					)
				AND IsDeleted = 0
				AND ProcessId = @PROCESSID
		END

		IF @FLAG = 'GET_TEAMS_USER'
		BEGIN
			SELECT DISTINCT GM.userid AS UserId
				,UM.UserName
			FROM GroupMapping GM WITH (NOLOCK)
			LEFT JOIN UserMaster UM ON UM.Id = GM.userid
			WHERE GM.Groupid IN (
					SELECT data
					FROM dbo.FN_SPLIT(@MULTIID, ',')
					)
				AND UM.IsDeleted = 0
				AND GM.activestatus = 1
			order by GM.userid
		END

		IF @FLAG = 'INSERT'
		BEGIN
			IF NOT EXISTS (
					SELECT 1
					FROM unfyd_approval_process
					WHERE Name = @NAME
						AND Type = @TYPE
						AND Processid = @PROCESSID
					)
			BEGIN
				INSERT INTO unfyd_approval_process (
					Name
					,Type
					,Department
					,Team
					,NumberOfApprovers
					,PermissibleActionsApproval
					,PermissibleReapprovalAttempts
					,SendForReapproval
					,CreatedBy
					,CreatedOn
					,Processid
					,ProductId
					,IsDeleted
					,PublicIP
					,PrivateIP
					,BrowserName
					,BrowserVersion
					,lobId
					,seekProcessId
					)
				VALUES (
					@NAME
					,@TYPE
					,@DEPARTMENT
					,@TEAM
					,@NUMBEROFAPPROVERS
					,@PERMISSIBLEACTIONSAPPROVAL
					,@PERMISSIBLEREAPPROVALATTEMPTS
					,@SENDFORREAPPROVAL
					,@CREATEDBY
					,GETDATE()
					,@PROCESSID
					,@PRODUCTID
					,0
					,@PUBLICIP
					,@PRIVATEIP
					,@BROWSERNAME
					,@BROWSERVERSION
					,@LOBID
					,@SEEKPROCESSID
					);

				SET @Id = SCOPE_IDENTITY();
				----------AUDIT-----------
				SET @AUDITREFID = NEWID();

				IF ISNULL(@Id, '') != ''
				BEGIN
					INSERT INTO unfyd_mst_audit (
						ModuleName
						,ActionType
						,ActionValue
						,JsonData
						,RefID
						,ActionBy
						,ActionOn
						,PublicIP
						,PrivateIP
						,BrowserName
						,BrowserVersion
						)
					VALUES (
						'approvalprocess'
						,'INSERT'
						,'New Value'
						,Cast((
								SELECT *
								FROM unfyd_approval_process WITH (NOLOCK)
								WHERE ID = CAST(@Id AS BIGINT)
								FOR JSON PATH
								) AS TEXT)
						,@AUDITREFID
						,@CREATEDBY
						,GETDATE()
						,@PUBLICIP
						,@PRIVATEIP
						,@BROWSERNAME
						,@BROWSERVERSION
						)
				END

				----------AUDIT-----------
				SELECT 'Data added successfully' AS result
					,@Id AS ID
				FROM unfyd_approval_process WITH (NOLOCK)
				WHERE Id = @Id;
			END
			ELSE
			BEGIN
				SELECT 'Data already exists' AS result
					,IsDeleted AS 'Status'
				FROM unfyd_approval_process
				WHERE Name = @NAME
					AND Type = @TYPE
					AND Processid = @PROCESSID;
			END
		END

		IF @FLAG = 'INSERT_APPROVAL'
		BEGIN
			IF NOT EXISTS (
					SELECT 1
					FROM unfyd_approval_process
					WHERE Name = @NAME
						AND Processid = @PROCESSID
					)
			BEGIN
				INSERT INTO unfyd_approval_process (
					Name
					,Description
					,PermissibleActionsApproval
					,PermissibleReapprovalAttempts
					,SendForReapproval
					,CreatedBy
					,CreatedOn
					,Processid
					,ProductId
					,IsDeleted
					,PublicIP
					,PrivateIP
					,BrowserName
					,BrowserVersion
					)
				VALUES (
					@NAME
					,@DESCRIPTION
					,@PERMISSIBLEACTIONSAPPROVAL
					,@PERMISSIBLEREAPPROVALATTEMPTS
					,@SENDFORREAPPROVAL
					,@CREATEDBY
					,GETDATE()
					,@PROCESSID
					,@PRODUCTID
					,0
					,@PUBLICIP
					,@PRIVATEIP
					,@BROWSERNAME
					,@BROWSERVERSION
					);

				SET @Id = SCOPE_IDENTITY();
				----------AUDIT-----------
				SET @AUDITREFID = NEWID();

				IF ISNULL(@Id, '') != ''
				BEGIN
					INSERT INTO unfyd_mst_audit (
						ModuleName
						,ActionType
						,ActionValue
						,JsonData
						,RefID
						,ActionBy
						,ActionOn
						,PublicIP
						,PrivateIP
						,BrowserName
						,BrowserVersion
						)
					VALUES (
						'approvalprocess'
						,'INSERT'
						,'New Value'
						,Cast((
								SELECT *
								FROM unfyd_approval_process WITH (NOLOCK)
								WHERE ID = CAST(@Id AS BIGINT)
								FOR JSON PATH
								) AS TEXT)
						,@AUDITREFID
						,@CREATEDBY
						,GETDATE()
						,@PUBLICIP
						,@PRIVATEIP
						,@BROWSERNAME
						,@BROWSERVERSION
						)
				END

				----------AUDIT-----------
				SELECT 'Data added successfully' AS result
					,@Id AS ID
				FROM unfyd_approval_process WITH (NOLOCK)
				WHERE Id = @Id;
			END
			ELSE
			BEGIN
				SELECT 'Data already exists' AS result
					,IsDeleted AS 'Status'
				FROM unfyd_approval_process
				WHERE Name = @NAME
					AND Processid = @PROCESSID;
			END
		END

		IF @FLAG = 'UPDATE'
		BEGIN
			UPDATE unfyd_approval_process
			SET Name = @NAME
				,Type = @TYPE
				,Department = @DEPARTMENT
				,Team = @TEAM
				,NumberOfApprovers = @NUMBEROFAPPROVERS
				,PermissibleActionsApproval = @PERMISSIBLEACTIONSAPPROVAL
				,PermissibleReapprovalAttempts = @PERMISSIBLEREAPPROVALATTEMPTS
				,SendForReapproval = @SENDFORREAPPROVAL
				,ModifiedBy = @MODIFIEDBY
				,ModifiedOn = GETDATE()
				,PublicIP = @PUBLICIP
				,PrivateIP = @PRIVATEIP
				,BrowserName = @BROWSERNAME
				,BrowserVersion = @BROWSERVERSION
				,lobId = @LOBID
				,SeekProcessID = @SEEKPROCESSID
			WHERE Id = @ID
				AND IsDeleted = 0;

			SELECT 'Data updated successfully' AS result;
		END

		IF @FLAG = 'UPDATE_APPROVAL'
		BEGIN
			SET @AUDITREFID = NEWID();

			----------AUDIT-----------
			IF ISNULL(@ID, '') != ''
			BEGIN
				INSERT INTO unfyd_mst_audit (
					ModuleName
					,ActionType
					,ActionValue
					,JsonData
					,RefID
					,ActionBy
					,ActionOn
					,PublicIP
					,PrivateIP
					,BrowserName
					,BrowserVersion
					)
				VALUES (
					'approvalprocess'
					,'UPDATE'
					,'Old Value'
					,Cast((
							SELECT *
							FROM unfyd_approval_process WITH (NOLOCK)
							WHERE Id = CAST(@Id AS BIGINT)
							FOR JSON PATH
							) AS TEXT)
					,@AUDITREFID
					,@MODIFIEDBY
					,GETDATE()
					,@PUBLICIP
					,@PRIVATEIP
					,@BROWSERNAME
					,@BROWSERVERSION
					)
			END

			----------AUDIT-----------
			UPDATE unfyd_approval_process
			SET Name = @NAME
				,Description = @DESCRIPTION
				,PermissibleActionsApproval = @PERMISSIBLEACTIONSAPPROVAL
				,PermissibleReapprovalAttempts = @PERMISSIBLEREAPPROVALATTEMPTS
				,SendForReapproval = @SENDFORREAPPROVAL
				,ModifiedBy = @MODIFIEDBY
				,ModifiedOn = GETDATE()
				,PublicIP = @PUBLICIP
				,PrivateIP = @PRIVATEIP
				,BrowserName = @BROWSERNAME
				,BrowserVersion = @BROWSERVERSION
			WHERE Id = @ID
				AND IsDeleted = 0;

			----------AUDIT-----------
			IF ISNULL(@Id, '') != ''
			BEGIN
				INSERT INTO unfyd_mst_audit (
					ModuleName
					,ActionType
					,ActionValue
					,JsonData
					,RefID
					,ActionBy
					,ActionOn
					,PublicIP
					,PrivateIP
					,BrowserName
					,BrowserVersion
					)
				VALUES (
					'approvalprocess'
					,'UPDATE'
					,'New Value'
					,Cast((
							SELECT *
							FROM unfyd_approval_process WITH (NOLOCK)
							WHERE Id = CAST(@Id AS BIGINT)
							FOR JSON PATH
							) AS TEXT)
					,@AUDITREFID
					,@MODIFIEDBY
					,GETDATE()
					,@PUBLICIP
					,@PRIVATEIP
					,@BROWSERNAME
					,@BROWSERVERSION
					)
			END

			----------AUDIT-----------
			SELECT 'Data updated successfully' AS result;
		END

		IF @FLAG = 'DELETE'
		BEGIN
			UPDATE unfyd_approval_process
			SET IsDeleted = 1
				,DeletedBy = @DELETEDBY
				,DeletedOn = GETDATE()
			WHERE Id = @ID;

			----------AUDIT-----------
			SET @AUDITREFID = NEWID();

			IF ISNULL(@ID, '') != ''
			BEGIN
				INSERT INTO unfyd_mst_audit (
					ModuleName
					,ActionType
					,ActionValue
					,JsonData
					,RefID
					,ActionBy
					,ActionOn
					,PublicIP
					,PrivateIP
					,BrowserName
					,BrowserVersion
					)
				VALUES (
					'approvalprocess'
					,'DELETE'
					,'Soft Delete'
					,Cast((
							SELECT *
							FROM unfyd_approval_process WITH (NOLOCK)
							WHERE ID = CAST(@ID AS BIGINT)
							FOR JSON PATH
							) AS TEXT)
					,@AUDITREFID
					,@DELETEDBY
					,GETDATE()
					,@PUBLICIP
					,@PRIVATEIP
					,@BROWSERNAME
					,@BROWSERVERSION
					)
			END

			--------------------------
			SELECT 'Data deleted successfully' AS result;
		END

		IF @FLAG = 'EDIT'
		BEGIN
			SELECT uap.Name
				,uap.Type
				,uap.Department
				,uap.Team
				,uap.NumberOfApprovers
				,uap.PermissibleActionsApproval
				,uap.PermissibleReapprovalAttempts
				,uap.SendForReapproval
				,(
					SELECT uam.Id
						,uam.UserId
						,uam.TimeForApproval
						,uam.TimeUnit
						,uam.ReminderTemplate
						,UM.UserName
						,UM.FirstName
						,UM.LastName
					FROM unfyd_approver_mapping uam
					INNER JOIN UserMaster UM ON UAM.UserId = UM.Id
					WHERE uam.ApprovalProcessId = uap.Id
						AND uam.IsDeleted = 0
					FOR JSON PATH
					) AS ApproversMapping
			FROM unfyd_approval_process uap
			WHERE uap.Id = @ID
				AND uap.IsDeleted = 0;
		END

		IF @FLAG = 'EDIT_TEST'
		BEGIN
			SELECT uap.Name
				,uap.Type
				,uap.Department
				,uap.Team
				,uap.NumberOfApprovers
				,uap.PermissibleActionsApproval
				,uap.PermissibleReapprovalAttempts
				,uap.lobid
				,uap.SendForReapproval
				,USEK.department
				,uap.SeekProcessId
				,UL.lobname
				,(
					SELECT uam.Id
						,uam.UserId
						,uam.TimeForApproval
						,uam.TimeUnit
						,uam.ReminderTemplate
						,uam.ReminderBefore
						,uam.ReminderSendTo
						,uam.EscalationAfter
						,uam.EscalationSendTo
						,uam.EscalationTemplate
						,uam.ReminderTimeForApproval
						,UM.UserName
					FROM unfyd_approver_mapping uam
					INNER JOIN UserMaster UM ON UAM.UserId = UM.Id
					WHERE uam.ApprovalProcessId = uap.Id
						AND uam.IsDeleted = 0
					FOR JSON PATH
					) AS ApproversMapping
			FROM unfyd_approval_process uap
			LEFT JOIN unfyd_LOB UL ON UL.Id = uap.lobId
			LEFT JOIN unfyd_seek_process USEK ON USEK.Id = uap.seekProcessID
			WHERE uap.Id = @ID
				AND uap.IsDeleted = 0;
		END

		IF @FLAG = 'EDIT_APPROVAL'
		BEGIN
			SELECT *
			FROM unfyd_approval_process WITH (NOLOCK)
			WHERE Id = @ID;

			SELECT *
			FROM unfyd_approval_levels WITH (NOLOCK)
			WHERE ApprovalProcessId = @ID;

			SELECT *
			FROM unfyd_approver_mapping WITH (NOLOCK)
			WHERE ApprovalProcessId = @ID;
		END

		IF @FLAG = 'GET_DATA_IGNITE'
		BEGIN
			SELECT uam.TimeForApproval
				,uam.ReminderTemplate
				,uam.ReminderBefore
				,uam.ReminderSendTo
				,uam.EscalationAfter
				,uam.EscalationTemplate
				,uam.EscalationSendTo
				,uam.ReminderTimeForApproval
				,UM.UserName
				,UM.EmailId
				,uam.UserId [ApproverId]
				,ual.Sequence
				,UA.ID AS ApprovalId
				,UA.CreatedOn
				,UA.RequestedBy
				,uatm.ApprovalProcessId
			FROM unfyd_approver_mapping uam WITH (NOLOCK)
			LEFT JOIN UserMaster UM WITH (NOLOCK) ON uam.UserId = UM.Id
			LEFT JOIN unfyd_approvals UA WITH (NOLOCK) ON UA.Id = @ID
			LEFT JOIN unfyd_Approval_Temp_Mst uatm WITH (NOLOCK) ON uatm.ApprovalProcessId = @APPROVALPROCESSID
				AND uatm.ApprovalId = @ID
			LEFT JOIN unfyd_approval_levels ual WITH (NOLOCK) ON ual.ApprovalProcessId = uam.ApprovalProcessId
				AND ual.Id = uam.LevelId
			WHERE uam.ApprovalProcessId = @APPROVALPROCESSID
				--select 
				--uam.TimeForApproval,uam.ReminderTemplate,uam.ReminderBefore,
				--uam.ReminderSendTo,uam.EscalationAfter,uam.EscalationTemplate,uam.EscalationSendTo,
				--uam.ReminderTimeForApproval,UM.UserName,UM.EmailId,
				--uam.UserId [ApproverId],ual.Sequence,UA.ID as ApprovalId,UA.CreatedOn,
				--UA.RequestedBy, uatm.ApprovalProcessId
				--	from unfyd_approver_mapping uam with(nolock) 
				--left join UserMaster UM with(nolock) on uam.UserId = UM.Id
				--left join unfyd_approvals UA with(nolock) on UA.Id = 35354
				--left join unfyd_Approval_Temp_Mst uatm with(nolock) on uatm.ApprovalProcessId = 214 and uatm.ApprovalId = 35354
				--left join unfyd_approval_levels ual with(nolock) on ual.ApprovalProcessId = uam.ApprovalProcessId and ual.Id = uam.LevelId
				--where uam.ApprovalProcessId = 214
		END

		IF @FLAG = 'ACTIVATE'
		BEGIN
			UPDATE unfyd_approval_process
			SET IsDeleted = 0
				,ModifiedBy = @MODIFIEDBY
				,ModifiedOn = GETDATE()
			WHERE Name = @NAME	AND Processid = @PROCESSID  

			----------AUDIT-----------
			SELECT @Id = Id
			FROM unfyd_approval_process WITH (NOLOCK)
			WHERE Name = @NAME AND Processid = @PROCESSID
			print @Id
			SET @AUDITREFID = NEWID();

			IF ISNULL(@ID, '') != ''
			BEGIN
				INSERT INTO unfyd_mst_audit (
					ModuleName
					,ActionType
					,ActionValue
					,JsonData
					,RefID
					,ActionBy
					,ActionOn
					,PublicIP
					,PrivateIP
					,BrowserName
					,BrowserVersion
					)
				VALUES (
					'approvalprocess'
					,'ACTIVATE'
					,'Old Value'
					,Cast((
							SELECT *
							FROM unfyd_approval_process WITH (NOLOCK)
							WHERE ID = CAST(@ID AS BIGINT)
							FOR JSON PATH
							) AS TEXT)
					,@AUDITREFID
					,@DELETEDBY
					,GETDATE()
					,@PUBLICIP
					,@PRIVATEIP
					,@BROWSERNAME
					,@BROWSERVERSION
					)
			END

			----------AUDIT-----------
			SELECT 'Data activated successfully' AS result;
		END

		IF @FLAG = 'BULKDELETE'
		BEGIN
			UPDATE unfyd_approval_process
			SET IsDeleted = 1
				,DeletedBy = @DELETEDBY
				,DeletedOn = GETDATE()
			WHERE Id IN (
					SELECT VALUE
					FROM STRING_SPLIT(@MULTIID, ',')
					);

			SELECT 'Data bulk deleted successfully' AS result;
		END

		IF @FLAG = 'GETAPPROVALPROCESS'
		BEGIN
			SELECT uap.Id
				,uap.Name
				,uap.Type
				,uap.Department
				,uap.Team
				,uap.NumberOfApprovers
				,uap.PermissibleActionsApproval
				,uap.PermissibleReapprovalAttempts
				,uap.SendForReapproval
				,(
					SELECT uam.Id
						,uam.UserId
						,uam.TimeForApproval
						,uam.TimeUnit
						,uam.ReminderTemplate
					FROM unfyd_approver_mapping uam
					WHERE uam.ApprovalProcessId = uap.Id
						AND uam.IsDeleted = 0
					FOR JSON PATH
					) AS ApproversMapping
			FROM unfyd_approval_process uap
			WHERE uap.IsDeleted = 0
				AND uap.Processid = @PROCESSID;
		END

		IF @FLAG = 'GETAPPROVALPROCESSDATA'
		BEGIN
			SELECT ap.*
				,(
					SELECT al.*
						,(
							SELECT am.*
							FROM unfyd_approver_mapping am WITH (NOLOCK)
							WHERE am.ApprovalProcessId = ap.Id
								AND am.LevelId = al.Id
							FOR JSON PATH
							) AS ApproverMappings
					FROM unfyd_approval_levels al WITH (NOLOCK)
					WHERE al.ApprovalProcessId = ap.Id
					FOR JSON PATH
					) AS ApprovalLevels
			FROM unfyd_approval_process ap WITH (NOLOCK)
			WHERE ap.Id = @ID
		END

		IF @FLAG = 'GET_BOTAPPROVAL'
		BEGIN
			SELECT ap.Name
				,ap.Description
				,ap.PermissibleActionsApproval
				,ap.PermissibleReapprovalAttempts
				,ap.SendForReapproval
				,(
					SELECT al.Id
						,al.LevelName
						,al.Sequence
						,(
							SELECT STRING_AGG(d.DepartmentName, ', ')
							FROM STRING_SPLIT(al.Department, ',') AS s
							JOIN unfyd_Department d WITH (NOLOCK) ON d.Id = TRY_CAST(s.value AS INT)
							) AS Department
						,(
							SELECT STRING_AGG(d.GroupName, ', ')
							FROM STRING_SPLIT(al.Team, ',') AS s
							JOIN Group_Master d WITH (NOLOCK) ON d.GroupID = TRY_CAST(s.value AS INT)
							) AS Team
						,al.NumberOfApprovers
						,al.MinimumApprovers
						,al.UserId
						,(
							SELECT am.Id
								,am.Sequence
								,(
									SELECT d.UserName
									FROM UserMaster d WITH (NOLOCK)
									WHERE d.Id = am.UserId
									) AS UserId
								,(
									SELECT d.UserName
										,d.ProfilePic
										,d.ProfileId
									FROM UserMaster d WITH (NOLOCK)
									WHERE d.Id = am.UserId
									FOR JSON PATH
									) AS UserDetails
								,am.TimeForApproval
								,am.ReminderTemplate
								,am.EscalationAfter
								,am.ReminderTimeForApproval
								,am.EscalationTemplate
								,am.EscalationSendTo
								,am.ReminderBefore
							FROM unfyd_approver_mapping am WITH (NOLOCK)
							WHERE am.ApprovalProcessId = ap.Id
								AND am.ApprovalProcessId = ap.Id
                                 AND am.LevelId = al.Id
							FOR JSON PATH
							) AS ApproversArray
					FROM unfyd_approval_levels al WITH (NOLOCK)
					WHERE al.ApprovalProcessId = ap.Id
					FOR JSON PATH
					) AS levels
			FROM unfyd_approval_process ap WITH (NOLOCK)
			WHERE ap.Id = @ID
		END

		IF @FLAG = 'GETAPPROVALPROCESSDATA1'
		BEGIN
			SELECT ap.*
				,(
					SELECT al.*
						,ud.DepartmentName AS 'DepartmentName'
						,gm.GroupName AS 'TeamName'
						,(
							SELECT am.Id
								,am.UserId
								,am.TimeForApproval
								,am.TimeUnit
								,am.ReminderTemplate
								,UM.UserName
								,UM.FirstName
								,UM.LastName
								,STRING_AGG(pm.ROLE, ', ') AS Roles
							FROM unfyd_approver_mapping am
							INNER JOIN UserMaster UM WITH (NOLOCK) ON am.UserId = UM.Id
							INNER JOIN unfyd_user_product_mapping uupm WITH (NOLOCK) ON am.UserId = uupm.UserId
							INNER JOIN ProfileMaster pm WITH (NOLOCK) ON pm.Id = uupm.RoleId
							WHERE am.ApprovalProcessId = ap.Id
								AND am.LevelId = al.Id
								AND uupm.ProductId = @PRODUCTID
							GROUP BY am.Id
								,am.UserId
								,am.TimeForApproval
								,am.TimeUnit
								,am.ReminderTemplate
								,UM.UserName
								,UM.FirstName
								,UM.LastName
							FOR JSON PATH
							) AS ApproverMappings
					FROM unfyd_approval_levels al WITH (NOLOCK)
					LEFT JOIN unfyd_Department ud WITH (NOLOCK) ON ud.Id = al.Department
					LEFT JOIN group_master gm WITH (NOLOCK) ON gm.Groupid = al.Team
					WHERE al.ApprovalProcessId = ap.Id
					ORDER BY al.[Sequence]
					FOR JSON PATH
					) AS ApprovalLevels
			FROM unfyd_approval_process ap WITH (NOLOCK)
			WHERE ap.Id = @ID
		END

		COMMIT TRANSACTION
	END TRY

	BEGIN CATCH
		ROLLBACK TRANSACTION;

		SELECT ERROR_MESSAGE() AS ErrorMessage;
	END CATCH
END;
GO


