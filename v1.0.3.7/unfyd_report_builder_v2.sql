
GO

ALTER TABLE [dbo].[unfyd_report_builder_v2] DROP CONSTRAINT [DF__unfyd_rep__isena__0202F243]
GO

ALTER TABLE [dbo].[unfyd_report_builder_v2] DROP CONSTRAINT [DF__unfyd_rep__isdel__010ECE0A]
GO

ALTER TABLE [dbo].[unfyd_report_builder_v2] DROP CONSTRAINT [DF__unfyd_rep__creat__001AA9D1]
GO

/****** Object:  Table [dbo].[unfyd_report_builder_v2]    Script Date: 24-09-2025 20:06:53 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[unfyd_report_builder_v2]') AND type in (N'U'))
DROP TABLE [dbo].[unfyd_report_builder_v2]
GO

/****** Object:  Table [dbo].[unfyd_report_builder_v2]    Script Date: 24-09-2025 20:06:53 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[unfyd_report_builder_v2](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[productid] [int] NOT NULL,
	[processid] [int] NOT NULL,
	[category] [int] NULL,
	[name] [varchar](100) NULL,
	[description] [nvarchar](200) NULL,
	[type] [varchar](10) NULL,
	[tablemode] [nvarchar](max) NULL,
	[expertmode] [nvarchar](max) NULL,
	[querymode] [nvarchar](max) NULL,
	[spmode] [nvarchar](max) NULL,
	[createdby] [int] NULL,
	[createdon] [datetime] NULL,
	[modifiedby] [int] NULL,
	[modifiedon] [datetime] NULL,
	[deletedby] [int] NULL,
	[deletedon] [datetime] NULL,
	[isdeleted] [bit] NULL,
	[isenabled] [bit] NULL,
	[enabledby] [int] NULL,
	[enabledon] [datetime] NULL,
	[dap] [int] NULL,
	[privilege] [varchar](100) NULL,
	[isexportallow] [bit] NULL,
PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[unfyd_report_builder_v2] ADD  DEFAULT (getdate()) FOR [createdon]
GO

ALTER TABLE [dbo].[unfyd_report_builder_v2] ADD  DEFAULT ((0)) FOR [isdeleted]
GO

ALTER TABLE [dbo].[unfyd_report_builder_v2] ADD  DEFAULT ((0)) FOR [isenabled]
GO


