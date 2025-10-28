
GO

/****** Object:  StoredProcedure [dbo].[GetUserDetails]    Script Date: 18-09-2025 17:20:51 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE OR ALTER Procedure [dbo].[GetUserDetails]  
(  
 @username varchar(100),  
 @password varchar(100),  
 @ProductName varchar(100) = NULL
)  
AS BEGIN

-------------------------
DECLARE @USERID BIGINT = NULL;
DECLARE @PRODUCTID BIGINT = NULL;
DECLARE @USERID2 BIGINT = NULL;
DECLARE @REMAININGCOUNT BIGINT = NULL;

SELECT TOP(1) @USERID = Id from UserMaster WITH (NOLOCK) where UserName = @username and Password = @password
SELECT TOP(1) @PRODUCTID = Id from UNFYD_PRODUCTS WITH (NOLOCK) where ProductName = 'HUB ADMIN'
SELECT TOP(1) @USERID2 = Id from UserMaster WITH (NOLOCK) where UserName = @username 

		 DECLARE @PROCESSID2 INT;
		 SELECT @PROCESSID2 = ProcessId FROM UserMaster WITH (NOLOCK) where UserName = @username


		Declare @LOGINATTEMPTCOUNT INT = 0
		SET @LOGINATTEMPTCOUNT = (select TOP(1) LoginAttempt FROM unfyd_user_product_mapping WITH (NOLOCK)  WHERE UserId = @USERID2  AND ProductId = @PRODUCTID  AND AdminAccess IS NULL)
					  
		Declare @LOGINMAXATTEMPT INT = 0
		SET @LOGINMAXATTEMPT =( select TOP(1)  case  when ISNULL(ConfigValue,'') = '' then '' when ConfigValue like '%,%' then ConfigValue else JSON_VALUE(replace(replace(ConfigValue,'[',''),']',''),'$.Text') end as ConfigValue
					  								from unfyd_security_compliance USC  WITH (NOLOCK) where ProcessId = @PROCESSID2 and ProductId = 11 AND USC.ConfigKey IS NOT NULL AND USC.ConfigKey != '' AND ConfigKey = 'MaxFailedAttempts' AND Status = 1)

		SELECT @REMAININGCOUNT = @LOGINMAXATTEMPT - @LOGINATTEMPTCOUNT
	
	IF EXISTS(SELECT TOP(1) 1  FROM unfyd_user_product_mapping WITH (NOLOCK) WHERE  UserId = @USERID2  AND ProductId = @PRODUCTID  AND AdminAccess IS NULL AND IsLock = 1 AND @USERID2 <> 1)
		 BEGIN
			SELECT LockReason as result, 'true' as ShowMessage FROM unfyd_user_product_mapping WITH (NOLOCK)  WHERE  UserId = @USERID2   AND ProductId = @PRODUCTID  AND AdminAccess IS NULL AND IsLock = 1
		 END
	 ELSE
		BEGIN
			IF NOT EXISTS (select TOP(1) 1 from unfyd_user_product_mapping WITH (NOLOCK) where UserId = @USERID and ProductId = @PRODUCTID and AdminAccess IS NULL)
				BEGIN
					IF @REMAININGCOUNT = 2
					BEGIN
						Select 'Username or Password is incorrect. LAST attempt before account lock' as result ,'usernameincorrect' as result2,'Test1A' as result3
					END
					ELSE IF @REMAININGCOUNT = 1
					BEGIN
					    Select 'Username or Password is incorrect. Your account may now be locked.' as result ,'usernameincorrect' as result2,'Test1A' as result3
					END
					ELSE 
					BEGIN
						Select 'Username or Password is incorrect '+ CAST(@REMAININGCOUNT as varchar(5)) +' attempts remaining' as result ,'usernameincorrect' as result2,'Test1A' as result3
					END
				END
			ELSE
				BEGIN
					IF EXISTS(SELECT TOP(1)  1 FROM UserMaster WITH (NOLOCK) WHERE username = @username AND UserStatus = 0)
						BEGIN 
						 select 'User is Inactive' as result;
						END
					ELSE
						BEGIN
						IF  NOT EXISTS(SELECT TOP(1) 1 FROM UserMaster WITH (NOLOCK) WHERE username = @username AND UserStatus = 1)
							BEGIN		
									Select 'Username or Password is incorrect' as result ,'usernameincorrect' as result2 ,'Test12' as result3
							END
						ELSE IF exists(select TOP(1)  1 from UserMaster WITH (NOLOCK) where UserName = @username  AND UserStatus = 1)
							BEGIN		
								IF ( @password != (select TOP(1) Password from UserMaster WITH (NOLOCK) where UserName = @username AND UserStatus = 1))
									BEGIN					
										Select 'Username or Password is incorrect' as result ,'passwordincorrect' as result2,'Test13' as result3 	
									END	
							END
	
				END
	END


-------------------------
 --IF EXISTS(select TOP(1) username from UserMaster WITH (NOLOCK) where UserName = @username and Password = @password)  
 IF EXISTS( SELECT TOP(1) 1 FROM UserMaster UM WITH (NOLOCK)
					JOIN unfyd_user_product_mapping UP WITH (NOLOCK) ON UM.Id = UP.UserId
				 WHERE UM.UserName = @username
					  AND UM.Password = @password
					  AND UP.ProductId = @PRODUCTID
					  AND UP.AdminAccess IS NULL)  
   

   BEGIN  
   
   DECLARE @PROCESSID INT;
	SELECT TOP(1) @PROCESSID = ProcessId FROM UserMaster WITH (NOLOCK) where UserName = @username and Password = @password;

	 DECLARE @PRODUCTID_FOR_LICENSE_LIMIT BIGINT = NULL, @TotalUserLicenseCount INT = NULL, @TotalLoggedInUserCount INT = NULL;
	--   SELECT TOP(1) @PRODUCTID_FOR_LICENSE_LIMIT = ProductId from unfyd_user_product_mapping WITH (NOLOCK) where UserId = @USERID and AdminAccess is not null and ProductId <> 11 order by ProductId desc
  
			select @TotalLoggedInUserCount =  COUNT(1) from
					(select UserId, MAX(LoginDateTime) MaxLoginDateTime 
							from unfyd_user_session WITH(NOLOCK) 
							where ProcessId = @PROCESSID and roleid = 1 
							group by UserId
					) tab

			select  @TotalUserLicenseCount = SUM(ISNULL(LicenseCount,0)) 
					from unfyd_role_process_mapping rpm  WITH(NOLOCK)
				where roleid = 1 --Admin RoleId
				and ProcessId = @PROCESSID --and UnfydProductId = @PRODUCTID_FOR_LICENSE_LIMIT

	
	 IF EXISTS(SELECT TOP(1) 1 FROM [unfyd_user_session] WITH (NOLOCK) WHERE UserId = (select TOP(1) Id from UserMaster WITH (NOLOCK) where UserName = @username and Password = @password))
		 BEGIN
			Select 'User is already loggedIn' as result , @USERID as Id, @username as UserName;
		 END

	 ELSE if(select TOP(1) isresetpassword from usermaster WITH (NOLOCK) where UserName = @username and Password = @password) = 1
		 BEGIN
		  if(select TOP(1) Password from UserMaster WITH (NOLOCK) where  UserName = @username and Password = @password) = (select TOP(1) ConfigValue from unfyd_adminconfig WITH (NOLOCK) where ConfigName = 'DefaultPassword' and ProcessId=@PROCESSID)	 		
			 BEGIN
				Select 'true' as result,'PasswordReset' as result2, Id,UserName,Password,UserStatus,Processid from UserMaster WITH (NOLOCK)  where UserName = @username and Password = @password				
				
			 END
		 END

	 ELSE IF @USERID <> 1 AND NOT ((SELECT (select TOP(1) LastLoginTime from unfyd_user_product_mapping WITH (NOLOCK)  WHERE UserId = @USERID  AND ProductId = @PRODUCTID  AND AdminAccess IS NULL  ) + CAST((select TOP(1) case  when ISNULL(ConfigValue,'') = '' then '' when ConfigValue like '%,%' then ConfigValue else
			JSON_VALUE(replace(replace(ConfigValue,'[',''),']',''),'$.Text') end as ConfigValue from unfyd_security_compliance USC WITH (NOLOCK)
			where ProcessId = @PROCESSID and ProductId = 11 AND USC.ConfigKey IS NOT NULL AND USC.ConfigKey = 'MaxNumberOffInactiveDaysToLock' AND USC.Status = 1) AS INT))  
			>=  (select  GETDATE() )) --- Max number off Inactive days to lock
		BEGIN
			update unfyd_user_product_mapping set IsLock = 1,LockReason = 'InactivityUserLock' WHERE UserId = @USERID  AND ProductId = @PRODUCTID  AND AdminAccess IS NULL
			
			insert into [unfyd_lock_user_audit]([ProductId],[UserId],[UserName],[EnteredPassword],[CreatedOn],[IsLock],[LoginAttempt],[LastLoginTime],[LockReason])
						values(11,@USERID,@username,@password,GETDATE(),1,NULL,GETDATE(),'InactivityUserLock')

			Select 'InactivityUserLock' as result,'true' as ShowMessage; ; 
		END
		
	 ELSE IF(@TotalLoggedInUserCount >= @TotalUserLicenseCount)
		 BEGIN
			Select 'You have exceeded the maximum number of license procured' as result,'true' as ShowMessage; ; 
		 END	
	 ELSE
			 BEGIN 

				DECLARE @EXPIRYTIME INT;
				
				select TOP(1) @PRODUCTID = Id from UNFYD_PRODUCTS WITH (NOLOCK) where ProductName = 'HUB ADMIN';				

				select STRING_AGG(Groupid,',') GroupId,gm.userid into #grptmp from UserMaster um  WITH (NOLOCK)
				inner join GroupMapping gm WITH (NOLOCK) on um.Id = gm.userid 
				where UserName = @username and [Password] = @password  group by userid

				select top(1) UM.Id,UM.UserName,UPM.RoleId ProfileId,UM.FirstName,UM.LastName,UM.EmailId,EmployeeId,UM.Processid,
				UPM.ProductId,'Admin' as [Role],URS.SubType as [RoleType],UPM.AccessControlId, 
				UPM.RoleId ProfileType,UM.ProfilePic,CAST(case when UL.DayEndActivity = 'Day End' THEN 1 ELSE 0 END AS BIT) DayEndStatus ,pro.AllowLOB,'true' as result,IsSuperAdmin,ADAuth,pro.ProcessName,GM.GroupId
				from UserMaster UM   WITH (NOLOCK) 
				LEFT OUTER JOIN unfyd_role_subtype URS  WITH (NOLOCK) on UM.ProfileType = URS.Id  
				LEFT OUTER JOIN unfyd_login_logout UL  WITH (NOLOCK)  on UM.Id = UL.UserId and CAST(LogoutDateTime as date) = CAST(GETDATE() as date)
				LEFT OUTER JOIN unfyd_user_product_mapping UPM  WITH (NOLOCK)  on UM.Id = UPM.UserId
				LEFT OUTER JOIN Processmaster pro  WITH (NOLOCK)  on UM.Processid = pro.ProcessId
				LEFT OUTER JOIN #grptmp GM ON UM.Id = GM.userid
				where UserName = @username and [Password] = @password and UserStatus = 1 and UPM.RoleId = 1
				order by UL.Id desc


				SELECT TOP(1) @EXPIRYTIME = CONVERT(int,ConfigValue) FROM unfyd_adminconfig WITH (NOLOCK) WHERE ConfigName = 'LoginExpirationTime' and ProcessId = @PROCESSID and ProductId = @PRODUCTID

				INSERT INTO [dbo].[unfyd_user_session](ProcessId,ProductId,UserId,AuthToken,LoginDateTime,ExpirationDateTime,PublicIP,PrivateIP,BrowserName,Username,FirstName,LastName,RoleId)
				SELECT Processid,1,Id,'',GETDATE(),DATEADD(SECOND,@EXPIRYTIME,GETDATE()),'','','',UserName,FirstName,LastName,1  FROM UserMaster WITH (NOLOCK) where UserName = @username and Password = @password
		
				update unfyd_user_product_mapping set    Islock = 0,LoginAttempt = 0,LastLoginTime = GETDATE(), LockReason = NULL  WHERE UserId = @USERID  AND ProductId = @PRODUCTID  AND AdminAccess IS NULL
	
			 END
	   END  
 ELSE
		BEGIN 

		SELECT 'Username or Password is Incorrect' as result,'Test22' as result1;

		IF(@USERID2 <> 1)
		BEGIN
			IF EXISTS(SELECT TOP(1) 1  FROM UserMaster WITH (NOLOCK) WHERE username = @username AND UserStatus = 1 )
			BEGIN	--- Maximum failed login attempts

				IF EXISTS(select TOP(1) IsLock from unfyd_user_product_mapping WITH (NOLOCK)  WHERE UserId = @USERID2  AND ProductId = @PRODUCTID  AND AdminAccess IS NULL   AND IsLock = 0)
				BEGIN
				   
				   SELECT TOP(1)  @PROCESSID2 = ProcessId FROM UserMaster WITH (NOLOCK) where UserName = @username
				   select @PROCESSID2 as '@PROCESSID2'
		
					 DECLARE @LOGINCOUNT INT = 0
					 SET @LOGINCOUNT = (select ISNULL((SELECT TOP(1) LoginAttempt FROM unfyd_user_product_mapping WITH (NOLOCK)  WHERE UserId = @USERID2  AND ProductId = @PRODUCTID  AND AdminAccess IS NULL ),0) + 1  )
					 update unfyd_user_product_mapping set LoginAttempt = @LOGINCOUNT WHERE UserId = @USERID2  AND ProductId = @PRODUCTID  AND AdminAccess IS NULL

					 select @LOGINCOUNT as '@@LOGINCOUNT'

					 IF(@LOGINCOUNT > 1)
					 BEGIN
						  IF EXISTS(SELECT TOP(1) USC.Status from unfyd_security_compliance USC WITH (NOLOCK) where ProcessId = @PROCESSID2 and ProductId = 11 AND USC.ConfigKey IS NOT NULL AND USC.ConfigKey != '' AND ConfigKey = 'MaxFailedAttempts' AND Status = 1)
						  BEGIN
							SET @LOGINATTEMPTCOUNT = (select TOP(1) LoginAttempt FROM unfyd_user_product_mapping WITH (NOLOCK)  WHERE UserId = @USERID2  AND ProductId = @PRODUCTID  AND AdminAccess IS NULL)
					  
					  		SET @LOGINMAXATTEMPT =( select TOP(1) case  when ISNULL(ConfigValue,'') = '' then '' when ConfigValue like '%,%' then ConfigValue else JSON_VALUE(replace(replace(ConfigValue,'[',''),']',''),'$.Text') end as ConfigValue
					  								from unfyd_security_compliance USC  WITH (NOLOCK) where ProcessId = @PROCESSID2 and ProductId = 11 AND USC.ConfigKey IS NOT NULL AND USC.ConfigKey != '' AND ConfigKey = 'MaxFailedAttempts' AND Status = 1)
					  
					  		IF(@LOGINATTEMPTCOUNT >= @LOGINMAXATTEMPT)
					  		BEGIN

								update unfyd_user_product_mapping set IsLock = 1,LockReason = 'AccountLocked' WHERE UserId = @USERID2  AND ProductId = @PRODUCTID  AND AdminAccess IS NULL

								insert into [unfyd_lock_user_audit]([ProductId],[UserId],[UserName],[EnteredPassword],[CreatedOn],[IsLock],[LoginAttempt],[LastLoginTime],[LockReason])
											values(@PRODUCTID,@USERID2,@username,@password,GETDATE(),1,@LOGINCOUNT,GETDATE(),'AccountLocked')


					  		END

						  END
					 END

				END

			END
		END 


		END
	END
  
END

GO


