
GO
/****** Object:  StoredProcedure [dbo].[unfyd_hub_user_dashboard]    Script Date: 07-10-2025 12:38:14 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[unfyd_hub_user_dashboard]
	@FLAG nvarchar(20),
	@UserID bigint = NULL,
	@PRODUCTID bigint = NULL,
	@PROCESSID bigint = NULL
AS
BEGIN

IF @FLAG = 'UserDashboardDetails'
BEGIN

-- User Details
print 1;
WITH FlattenedMapping AS (
    SELECT 
        UserId,
        TRY_CAST(value AS BIGINT) AS DepartmentId
    FROM unfyd_user_department_mapping
    CROSS APPLY STRING_SPLIT(DepartmentId, ',')
)
SELECT 
    UM.FirstName,
    UM.LastName,
    UM.UserName,
    UM.UserStatus AS active,
    UM.EmailId AS email,
    UM.ContactNumber AS phone,
    h.Title AS designation,
    STRING_AGG(CAST(D.DepartmentName AS NVARCHAR(MAX)), ', ') AS department,
    MAX(PH.createddate) AS PasswordLastChanged
FROM UserMaster UM
    LEFT JOIN unfyd_TALK_REPORTINGMGRMAP RM
        ON UM.Id = RM.UserId 
    LEFT JOIN unfyd_hierarchy h 
        ON TRY_CAST(RM.Designation AS BIGINT) = h.Id
    LEFT JOIN FlattenedMapping DM
        ON UM.Id = DM.UserId 
    LEFT JOIN unfyd_Department D 
        ON DM.DepartmentId = D.Id
    LEFT JOIN passwordhistory PH 
        ON UM.Id = TRY_CAST(PH.user_id AS INT)
WHERE UM.Id = @UserID
GROUP BY 
    UM.FirstName,
    UM.LastName,
    UM.UserName,
    UM.UserStatus,
    UM.EmailId,
    UM.ContactNumber,
    h.Title;

	print 2;
-- Login Detail
SELECT 
    TOP 2 AL.LoginTime, 
    AL.PublicIP,
    AL.City,
    COUNT(CASE WHEN AL.IsSuccess = 1 OR AL.IsSuccess IS  NULL THEN 1 END) OVER (PARTITION BY AL.UserName) AS SuccessCount,
    COUNT(CASE WHEN AL.IsSuccess = 0 THEN 1 END) OVER (PARTITION BY AL.UserName) AS FailedCount
FROM unfyd_adm_login_logout AL
INNER JOIN UserMaster UM
    ON AL.UserName = UM.UserName
WHERE UM.Id = @UserID
ORDER BY AL.LoginTime DESC;

-- Tenants Dropdown
-- SELECT PM.ProcessId, PM.ProcessName, PM.CompanyName, PM.ParentProcessId FROM ProcessMaster PM LEFT JOIN UserMaster UM ON PM.ParentProcessID = UM.Processid WHERE UM.Id=@UserID;
SELECT 
    PM.ProcessId, 
    PM.ProcessName, 
    PM.CompanyName, 
    PM.ParentProcessId,
    ISNULL(Apps.Applications, 0) AS Applications,
    ISNULL(Channels.Channels, 0) AS Channels,
    ISNULL(Roles.LicenseCount, 0) AS LicenseCount
FROM ProcessMaster PM
LEFT JOIN UserMaster UM ON PM.ParentProcessID = UM.ProcessId
LEFT JOIN (
    SELECT ProcessId, COUNT(Id) AS Applications
    FROM UNFYD_PRODUCTS_PROCESSMAPPING
    GROUP BY ProcessId
) Apps ON PM.ProcessId = Apps.ProcessId
LEFT JOIN (
    SELECT ProcessId, SUM(LicenseCount) AS Channels
    FROM UNFYD_TALK_CHANNEL_PROCESS_MAPPING
    GROUP BY ProcessId
) Channels ON PM.ProcessId = Channels.ProcessId
LEFT JOIN (
    SELECT ProcessId, SUM(LicenseCount) AS LicenseCount
    FROM UNFYD_ROLE_PROCESS_MAPPING
    GROUP BY ProcessId
) Roles ON PM.ProcessId = Roles.ProcessId
WHERE UM.Id = @UserID;

-- My Products
SELECT 
	P.Id,
	P.ProductName AS name,
	PM.role
FROM unfyd_user_product_mapping UP 
	INNER JOIN UNFYD_PRODUCTS P 
		ON UP.ProductId = P.Id 
	INNER JOIN ProfileMaster PM 
		ON UP.RoleId = PM.Id 
WHERE UP.UserId=@UserID; 

-- Approval Requests
select   
	ND.Id,ND.ApprovalId,UA.ModuleName,UA.Category,UA.Action,ND.RouteLink,ND.ProductId, ND.CreatedOn, 
	UM.FirstName + ' ' + UM.LastName AS RequestedBy
from unfyd_notification_details ND WITH(NOLOCK) 
	left outer join unfyd_approvals UA WITH(NOLOCK) on ND.ApprovalId = UA.Id
	left outer join unfyd_approvals_user_status AUS WITH(NOLOCK) on AUS.ApprovalId = ND.ApprovalId and AUS.ApprovalProcessId = ND.ApprovalProcessId AND AUS.UserId = ND.ApproverId
	left outer join UserMaster UM WITH(NOLOCK) on ND.RequesterId = UM.Id
where 
	ND.ApprovalId IS NOT NULL 
	AND AUS.Status <> 'Approved'
	AND (ND.ApproverId = @UserID)
	and ND.IsDeleted = 0
	and IsRead = 0
order by ND.CreatedOn desc;

-- My Activity
SELECT 
	TOP 10
	Id,
	ModuleName,
	ActionType
FROM unfyd_mst_audit
WHERE ActionBy=@UserID
ORDER BY Id desc;

-- Security & Access
WITH RankedLogins AS (
    SELECT 
        ADL.Id,
        ADL.UserName,
        ADL.PublicIP,
        ADL.reason,
        ADL.IsSuccess,
        UM.Processid,
        LAG(ADL.PublicIP) OVER (PARTITION BY ADL.UserName ORDER BY ADL.Id) AS PreviousIP
    FROM unfyd_adm_login_logout ADL
    LEFT JOIN UserMaster UM ON ADL.UserName = UM.UserName
)
SELECT 
    COUNT(RL.Id) AS FailedLoginAttempts,
    COUNT(CASE 
              WHEN RL.reason = 'User is logging in from a blocked location' 
              THEN 1 
         END) AS SuspiciousLoginAttempts,
    COUNT(CASE 
              WHEN RL.PublicIP IS NOT NULL 
                   AND RL.PreviousIP IS NOT NULL 
                   AND RL.PublicIP <> RL.PreviousIP 
              THEN 1 
         END) AS PublicIPChangeCount
FROM RankedLogins RL
WHERE RL.Processid =  (SELECT Processid From UserMaster WHERE id=@UserID ) 
  AND RL.IsSuccess = 0;

-- Security Alerts
 SELECT 
        ADL.Id,
		ADL.LoginTime,
        ADL.UserName,
        ADL.PublicIP,
        ADL.reason,
        ADL.IsSuccess,
        UM.Processid
 FROM unfyd_adm_login_logout ADL
    LEFT JOIN UserMaster UM 
		ON ADL.UserName = UM.UserName
 WHERE UM.Id = @UserID 
	AND ADL.IsSuccess = 0
 ORDER BY ADL.Id DESC;

 -- Global Activity
 SELECT 
	TOP 10
	UMA.Id,
	UMA.ModuleName,
	UMA.ActionType
FROM unfyd_mst_audit UMA
LEFT JOIN UserMaster UM
	ON UMA.ActionBy = UM.Id
WHERE UM.Processid = (SELECT Processid FROM UserMaster WHERE Id = @UserID)
ORDER BY UMA.Id desc;

-- Department
----SELECT h.Title FROM unfyd_TALK_REPORTINGMGRMAP RM INNER JOIN unfyd_hierarchy h ON RM.Designation = h.Id WHERE RM.UserId = @UserID;
-- Designation
----SELECT D.DepartmentName FROM unfyd_user_department_mapping DM INNER JOIN unfyd_Department D ON DM.DepartmentId = D.Id WHERE DM.UserId = @UserID;
END


IF @FLAG='ProductDetailsById'
BEGIN

-- Channels
	  SELECT 
		cpm.UnfydProductId,
	    cpm.ChannelId,
	    cpm.LicenseCount,
		CM.ChannelName
	  FROM UNFYD_TALK_CHANNEL_PROCESS_MAPPING cpm WITH (NOLOCK)
			LEFT JOIN channelmaster CM
				ON CM.Id = cpm.ChannelId
	  WHERE cpm.ProcessId = @PROCESSID 
		AND cpm.IsDeleted = 0;

	-- Users 
	  SELECT 
		rpm.UnfydProductId,
	    rpm.RoleId,
		PM.role,
	    rpm.LicenseCount
	  FROM UNFYD_ROLE_PROCESS_MAPPING rpm 
		LEFT JOIN ProfileMaster PM
			ON PM.Id = rpm.RoleId
	  WHERE rpm.ProcessId = @PROCESSID
		AND rpm.UnfydProductId = @PRODUCTID
	    AND rpm.IsDeleted = 0;

	-- Additional Details
		SELECT 
			upp.UnfydProductId,
	        upp.SubscriptionType,
			PM.EndDate 
	    FROM UNFYD_PRODUCTS_PROCESSMAPPING upp WITH (NOLOCK)
			LEFT JOIN ProcessMaster PM
				ON PM.ProcessId = upp.ProcessId
	    WHERE upp.ProcessId = @PROCESSID AND upp.UnfydProductId = @PRODUCTID 
	        AND upp.IsDeleted = 0
			
END

IF @FLAG='TenantDetailsById'
BEGIN
	
	SELECT 
		PM.ProcessId,
		PM.ProcessName,
		PM.CompanyName,
		PM.ParentProcessId,
		PM.FirstName,
		PM.LastName,
		PM.Designation,
		PM.MobileNo,
		PM.EmailId,
		PM.ContractType,
		PM.StartDate,
		PM.EndDate,
		PM.EmployeeStrength,
		PM.ShortCode,
		PM.AllowLOB,

		(
			SELECT 
				UPP.UnfydProductId AS ProductId,
				UPP.SubscriptionType,
				P.ProductName,

				-- Channels for this product
				(
					SELECT 
						CPM.ChannelId,
						CM.ChannelName,
						CPM.LicenseCount
					FROM UNFYD_TALK_CHANNEL_PROCESS_MAPPING CPM
					LEFT JOIN ChannelMaster CM ON CM.Id = CPM.ChannelId
					WHERE CPM.ProcessId = PM.ProcessId
					  AND CPM.UnfydProductId = UPP.UnfydProductId
					  AND CPM.IsDeleted = 0
					FOR JSON PATH
				) AS Channels,

				-- Users for this product
				(
					SELECT 
						RPM.RoleId,
						PRM.Role,
						RPM.LicenseCount
					FROM UNFYD_ROLE_PROCESS_MAPPING RPM
					LEFT JOIN ProfileMaster PRM ON PRM.Id = RPM.RoleId
					WHERE RPM.ProcessId = PM.ProcessId
					  AND RPM.UnfydProductId = UPP.UnfydProductId
					  AND RPM.IsDeleted = 0
					FOR JSON PATH
				) AS Users

			FROM UNFYD_PRODUCTS_PROCESSMAPPING UPP
			  INNER JOIN UNFYD_PRODUCTS P 
			  ON UPP.UnfydProductId = P.Id 
			WHERE UPP.ProcessId = PM.ProcessId
			  AND UPP.IsDeleted = 0
			FOR JSON PATH
		) AS Products,

				-- LOBs For the channel
				-- 🔹 LOBs for the channel
			(
				SELECT 
					PM2.ProcessId,
					PM2.ProcessName,
					PM2.EmployeeStrength,
					PM2.Designation,
					ISNULL(SubLob.SubLOBs, 0) AS subLOBCount
				FROM ProcessMaster PM2
				LEFT JOIN (
					SELECT ParentProcessId, COUNT(*) AS SubLOBs
					FROM ProcessMaster
					GROUP BY ParentProcessId
				) SubLob ON PM2.ProcessId = SubLob.ParentProcessId
				WHERE PM2.ParentProcessId = @PROCESSID
				  AND PM2.ProcessId <> @PROCESSID
				  AND PM2.IsDeleted = 0
				FOR JSON PATH
			) AS LOBs


	FROM ProcessMaster PM
	WHERE PM.ProcessId = @PROCESSID
	  AND PM.IsDeleted = 0
	FOR JSON PATH, WITHOUT_ARRAY_WRAPPER

END
END