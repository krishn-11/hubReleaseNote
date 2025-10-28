
GO

/****** Object:  Table [dbo].[unfyd_converse_intents_api_mapping]    Script Date: 20-08-2025 18:54:09 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[unfyd_converse_intents_api_mapping](
	[Id] [bigint] IDENTITY(1,1) NOT NULL,
	[IntentId] [int] NULL,
	[IntentRuleId] [int] NULL,
	[APIID] [int] NULL,
	[Sequence] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO


