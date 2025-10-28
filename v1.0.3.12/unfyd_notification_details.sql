
GO

/****** Object:  Table [dbo].[unfyd_notification_details]    Script Date: 08-10-2025 13:07:42 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[unfyd_notification_details](
	[Id] [bigint] IDENTITY(1,1) NOT NULL,
	[RequesterId] [bigint] NULL,
	[ApprovalProcessId] [bigint] NULL,
	[ApproverId] [nvarchar](500) NULL,
	[Message] [nvarchar](max) NULL,
	[RouteLink] [nvarchar](max) NULL,
	[ProcessId] [bigint] NULL,
	[ProductId] [bigint] NULL,
	[CreatedBy] [bigint] NULL,
	[CreatedOn] [datetime] NULL,
	[ModifiedBy] [bigint] NULL,
	[ModifiedOn] [datetime] NULL,
	[IsDeleted] [bit] NULL,
	[DeletedBy] [bigint] NULL,
	[DeletedOn] [datetime] NULL,
	[PublicIP] [varchar](50) NULL,
	[PrivateIP] [varchar](50) NULL,
	[BrowserName] [varchar](50) NULL,
	[BrowserVersion] [varchar](50) NULL,
	[docid] [bigint] NULL,
	[IsRead] [bit] NOT NULL,
	[ModifiedOnServer] [datetime] NULL,
	[ApprovalId] [bigint] NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[unfyd_notification_details] ADD  DEFAULT ((0)) FOR [IsRead]
GO


