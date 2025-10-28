
GO

/****** Object:  Table [dbo].[unfyd_converse_retry_configuration]    Script Date: 20-08-2025 20:15:54 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[unfyd_converse_retry_configuration](
	[Id] [bigint] IDENTITY(1,1) NOT NULL,
	[ApiId] [bigint] NULL,
	[Duration] [nvarchar](50) NULL,
	[Action] [nvarchar](500) NULL,
	[CustomMessage] [nvarchar](max) NULL,
	[Sequence] [int] NULL,
	[ProcessId] [int] NULL,
	[ProductId] [int] NULL,
	[CreatedBy] [bigint] NULL,
	[CreatedOn] [datetime] NULL,
	[ModifiedBy] [bigint] NULL,
	[ModifiedOn] [datetime] NULL,
	[IsDeleted] [bit] NULL,
	[DeletedBy] [bigint] NULL,
	[DeletedOn] [datetime] NULL,
	[PublicIP] [nvarchar](50) NULL,
	[PrivateIP] [nvarchar](50) NULL,
	[BrowserName] [nvarchar](100) NULL,
	[BrowserVersion] [nvarchar](50) NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


