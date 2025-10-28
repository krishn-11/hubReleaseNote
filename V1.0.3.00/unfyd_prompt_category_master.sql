

CREATE TABLE [dbo].[unfyd_prompt_category_master](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[categoryname] [varchar](20) NULL,
	[key] [varchar](150) NULL,
	[ProcessId] [int] NULL,
	[ProductId] [int] NULL,
	[createdBy] [int] NULL,
	[createdOn] [date] NULL,
	[ModifiedBy] [int] NULL,
	[ModifiedOn] [date] NULL,
	[isDeleted] [bit] NOT NULL,
	[deletedBy] [int] NULL,
	[deletedOn] [date] NULL,
	[PublicIP] [nvarchar](100) NULL,
	[PrivateIP] [nvarchar](100) NULL,
	[BrowserName] [nvarchar](100) NULL,
	[BrowserVersion] [nvarchar](100) NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[unfyd_prompt_category_master] ADD  CONSTRAINT [DF_unfyd_prompt_category_master_is_Deleted]  DEFAULT ((0)) FOR [isDeleted]
GO


