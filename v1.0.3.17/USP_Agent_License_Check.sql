
GO
/****** Object:  StoredProcedure [dbo].[USP_Agent_License_Check]    Script Date: 08-10-2025 18:36:51 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER Procedure [dbo].[USP_Agent_License_Check] @USERNAME VARCHAR(100)
AS
BEGIN

DECLARE 
@TotalUserLicenseCount INT = NULL,
@TotalLoggedInUserCount INT = NULL,
@ROLEID INT = 0;

DECLARE @USERID BIGINT = NULL;
DECLARE @PRODUCTID BIGINT = NULL;
DECLARE @PASSWORD NVARCHAR(500) = NULL;
DECLARE @PROCESSID BIGINT = NULL;

		select TOP(1) @USERID = Id,@PROCESSID = Processid  from UserMaster WITH (NOLOCK) where UserName = @username
		select TOP(1) @PRODUCTID = Id from UNFYD_PRODUCTS WITH (NOLOCK) where ProductName = 'WORKS'
		select TOP(1) @ROLEID = RoleId from unfyd_user_product_mapping WITH (NOLOCK)  where UserId = @USERID and ProductId = @PRODUCTID and AdminAccess IS NULL

	select @TotalLoggedInUserCount = COUNT(*) from usermaster um WITH (NOLOCK) 
	left outer join unfyd_user_product_mapping pm WITH (NOLOCK)  on pm.userid  = um.id
	where 
	um.isloggedin = 1 and pm.AdminAccess IS NULL
	and um.Processid = @PROCESSID
	and pm.roleid = @ROLEID
	and pm.productid =@PRODUCTID  

--	select @TotalLoggedInUserCount '@@TotalLoggedInUserCount'

	select  TOP(1) @TotalUserLicenseCount = LicenseCount from unfyd_role_process_mapping rpm
	where roleid = @ROLEID and ProcessId = @PROCESSID and UnfydProductId = @PRODUCTID

--	select @TotalUserLicenseCount '@@TotalUserLicenseCount'

	IF(@TotalLoggedInUserCount >= @TotalUserLicenseCount)
		BEGIN
			Select 'You have exceeded the maximum number of license procured' as result,'true' as ShowMessage; ; 
		END
	ELSE
		BEGIN
			Select 'U can login'
		END

END