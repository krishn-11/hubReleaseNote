
/****** Object:  Table [dbo].[HSMReports]    Script Date: 30-07-2025 19:08:03 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[HSMReports]') AND type in (N'U'))
DROP TABLE [dbo].[HSMReports]
GO

/****** Object:  Table [dbo].[HSMReports]    Script Date: 30-07-2025 19:08:03 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[HSMReports](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[ReportName] [nvarchar](200) NULL,
	[ReportSP] [nvarchar](200) NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO


