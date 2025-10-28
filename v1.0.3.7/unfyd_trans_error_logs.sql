
GO

/****** Object:  Table [dbo].[unfyd_trans_error_logs]    Script Date: 24-09-2025 20:05:55 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[unfyd_trans_error_logs](
	[Id] [bigint] IDENTITY(1,1) NOT NULL,
	[ProcedureName] [varchar](300) NULL,
	[ErrorLine] [int] NULL,
	[ErrorMsg] [nvarchar](max) NULL,
	[ErrorNumber] [int] NULL,
	[ErrorProcedure] [varchar](300) NULL,
	[ErrorSeverity] [int] NULL,
	[ErrorState] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


