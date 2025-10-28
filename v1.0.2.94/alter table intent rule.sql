-- OfflineAction column
IF COL_LENGTH('unfyd_converse_intents_rule', 'OfflineAction') IS NULL
BEGIN
    ALTER TABLE unfyd_converse_intents_rule ADD OfflineAction NVARCHAR(200) NULL;
END;

-- DependentOn column
IF COL_LENGTH('unfyd_converse_intents_rule', 'DependentOn') IS NULL
BEGIN
    ALTER TABLE unfyd_converse_intents_rule ADD DependentOn NVARCHAR(200) NULL;
END;

-- Whom column
IF COL_LENGTH('unfyd_converse_intents_rule', 'Whom') IS NULL
BEGIN
    ALTER TABLE unfyd_converse_intents_rule ADD Whom NVARCHAR(200) NULL;
END;

-- ActionValue column
IF COL_LENGTH('unfyd_converse_intents_rule', 'ActionValue') IS NULL
BEGIN
    ALTER TABLE unfyd_converse_intents_rule ADD ActionValue NVARCHAR(200) NULL;
END;
