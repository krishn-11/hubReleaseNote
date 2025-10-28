
GO

/****** Object:  Table [dbo].[unfyd_adm_login_logout]    Script Date: 08-10-2025 13:16:39 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[unfyd_adm_login_logout](
	[Id] [bigint] IDENTITY(1,1) NOT NULL,
	[LoginTime] [datetime] NULL,
	[LogOutTime] [datetime] NULL,
	[Processid] [int] NULL,
	[PublicIP] [nvarchar](100) NULL,
	[PrivateIP] [nvarchar](100) NULL,
	[BrowserVersion] [nvarchar](100) NULL,
	[BrowserName] [nvarchar](100) NULL,
	[Latitude] [nvarchar](100) NULL,
	[Longitude] [nvarchar](100) NULL,
	[ISTTime] [nvarchar](100) NULL,
	[Role] [nvarchar](100) NULL,
	[Country] [nvarchar](100) NULL,
	[State] [nvarchar](100) NULL,
	[City] [nvarchar](100) NULL,
	[PinCode] [bigint] NULL,
	[SessionId] [nvarchar](100) NULL,
	[OS] [nvarchar](100) NULL,
	[OsVersion] [nvarchar](100) NULL,
	[DeviceType] [nvarchar](100) NULL,
	[Orientation] [nvarchar](100) NULL,
	[Device] [nvarchar](100) NULL,
	[UserName] [nvarchar](100) NULL,
	[Password] [nvarchar](100) NULL,
	[Reason] [varchar](255) NULL,
	[IsSuccess] [bit] NULL,
	[Action] [nvarchar](40) NULL
) ON [PRIMARY]
GO


