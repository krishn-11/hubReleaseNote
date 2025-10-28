IF COL_LENGTH('unfyd_prompt_category_master', 'PublicIP') IS NULL
BEGIN
    alter table unfyd_prompt_category_master
	add PublicIP nvarchar(100) null
END


	IF COL_LENGTH('unfyd_prompt_category_master', 'PrivateIP') IS NULL
BEGIN
    alter table unfyd_prompt_category_master
	add PrivateIP nvarchar(100) null
END

	IF COL_LENGTH('unfyd_prompt_category_master', 'BrowserName') IS NULL
BEGIN
    alter table unfyd_prompt_category_master
	add BrowserName nvarchar(100) null
END 

	IF COL_LENGTH('unfyd_prompt_category_master', 'BrowserVersion') IS NULL
BEGIN
    alter table unfyd_prompt_category_master
	add BrowserVersion nvarchar(100) null
END