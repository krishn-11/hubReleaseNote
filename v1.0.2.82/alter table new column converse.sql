-- Add column: Department
IF COL_LENGTH('unfyd_converse_products', 'Department') IS NULL
BEGIN
    ALTER TABLE unfyd_converse_products
    ADD Department INT NULL;
END;

-- Add column: blobId
IF COL_LENGTH('unfyd_converse_products', 'blobId') IS NULL
BEGIN
    ALTER TABLE unfyd_converse_products
    ADD blobId INT NULL;
END;

-- Add column: GlobalParallelAPICallsAllowed
IF COL_LENGTH('unfyd_converse_products', 'GlobalParallelAPICallsAllowed') IS NULL
BEGIN
    ALTER TABLE unfyd_converse_products
    ADD GlobalParallelAPICallsAllowed INT NULL;
END;

-- Add column: ParallelCallsperEndpoint
IF COL_LENGTH('unfyd_converse_products', 'ParallelCallsperEndpoint') IS NULL
BEGIN
    ALTER TABLE unfyd_converse_products
    ADD ParallelCallsperEndpoint INT NULL;
END;

-- Add column: NumberofEndpoints
IF COL_LENGTH('unfyd_converse_products', 'NumberofEndpoints') IS NULL
BEGIN
    ALTER TABLE unfyd_converse_products
    ADD NumberofEndpoints INT NULL;
END;

-- Add column: IsParallelThreading
IF COL_LENGTH('unfyd_converse_products', 'IsParallelThreading') IS NULL
BEGIN
    ALTER TABLE unfyd_converse_products
    ADD IsParallelThreading BIT NULL;
END;


-- Add column: Department
IF COL_LENGTH('unfyd_updated_converse_products', 'Department') IS NULL
BEGIN
    ALTER TABLE unfyd_updated_converse_products
    ADD Department INT NULL;
END;

-- Add column: blobId
IF COL_LENGTH('unfyd_updated_converse_products', 'blobId') IS NULL
BEGIN
    ALTER TABLE unfyd_updated_converse_products
    ADD blobId INT NULL;
END;

-- Add column: GlobalParallelAPICallsAllowed
IF COL_LENGTH('unfyd_updated_converse_products', 'GlobalParallelAPICallsAllowed') IS NULL
BEGIN
    ALTER TABLE unfyd_updated_converse_products
    ADD GlobalParallelAPICallsAllowed INT NULL;
END;

-- Add column: ParallelCallsperEndpoint
IF COL_LENGTH('unfyd_updated_converse_products', 'ParallelCallsperEndpoint') IS NULL
BEGIN
    ALTER TABLE unfyd_updated_converse_products
    ADD ParallelCallsperEndpoint INT NULL;
END;

-- Add column: NumberofEndpoints
IF COL_LENGTH('unfyd_updated_converse_products', 'NumberofEndpoints') IS NULL
BEGIN
    ALTER TABLE unfyd_updated_converse_products
    ADD NumberofEndpoints INT NULL;
END;

-- Add column: IsParallelThreading
IF COL_LENGTH('unfyd_updated_converse_products', 'IsParallelThreading') IS NULL
BEGIN
    ALTER TABLE unfyd_updated_converse_products
    ADD IsParallelThreading BIT NULL;
END;


-- Add column: Department
IF COL_LENGTH('unfyd_converse_intents', 'Department') IS NULL
BEGIN
    ALTER TABLE unfyd_converse_intents
    ADD Department BIGINT NULL;
END;

-- Add column: AutoSend
IF COL_LENGTH('unfyd_converse_intents', 'AutoSend') IS NULL
BEGIN
    ALTER TABLE unfyd_converse_intents
    ADD AutoSend VARCHAR(20) NULL;
END;

-- Add column: InputCollection
IF COL_LENGTH('unfyd_converse_intents', 'InputCollection') IS NULL
BEGIN
    ALTER TABLE unfyd_converse_intents
    ADD InputCollection NVARCHAR(MAX) NULL;
END;

-- Add column: IsAutoSend
IF COL_LENGTH('unfyd_converse_intents', 'IsAutoSend') IS NULL
BEGIN
    ALTER TABLE unfyd_converse_intents
    ADD IsAutoSend BIT NULL;
END;

-- Add column: BlobId
IF COL_LENGTH('unfyd_converse_intents', 'BlobId') IS NULL
BEGIN
    ALTER TABLE unfyd_converse_intents
    ADD BlobId INT NULL;
END;

-- Add column: Temperature
IF COL_LENGTH('unfyd_converse_intents', 'Temperature') IS NULL
BEGIN
    ALTER TABLE unfyd_converse_intents
    ADD Temperature NVARCHAR(40) NULL;
END;

-- Add column: IsBlob
IF COL_LENGTH('unfyd_converse_intents', 'IsBlob') IS NULL
BEGIN
    ALTER TABLE unfyd_converse_intents
    ADD IsBlob BIT NULL;
END;


-- Add column Sequence
IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = N'Sequence' 
      AND Object_ID = Object_ID(N'unfyd_converse_intents_rule')
)
BEGIN
    ALTER TABLE unfyd_converse_intents_rule ADD Sequence INT NULL;
END;

-- Add column Parameters
IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = N'Parameters' 
      AND Object_ID = Object_ID(N'unfyd_converse_intents_rule')
)
BEGIN
    ALTER TABLE unfyd_converse_intents_rule ADD Parameters NVARCHAR(1000) NULL;
END;

-- Add column OldId
IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = N'OldId' 
      AND Object_ID = Object_ID(N'unfyd_converse_intents_rule')
)
BEGIN
    ALTER TABLE unfyd_converse_intents_rule ADD OldId BIGINT NULL;
END;

-- Add column Action
IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = N'Action' 
      AND Object_ID = Object_ID(N'unfyd_converse_intents_rule')
)
BEGIN
    ALTER TABLE unfyd_converse_intents_rule ADD Action NVARCHAR(200) NULL;
END;

-- Add column ResponseType
IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = N'ResponseType' 
      AND Object_ID = Object_ID(N'unfyd_converse_intents_rule')
)
BEGIN
    ALTER TABLE unfyd_converse_intents_rule ADD ResponseType NVARCHAR(200) NULL;
END;

-- Add column GenerationType
IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = N'GenerationType' 
      AND Object_ID = Object_ID(N'unfyd_converse_intents_rule')
)
BEGIN
    ALTER TABLE unfyd_converse_intents_rule ADD GenerationType NVARCHAR(200) NULL;
END;
