INSERT [dbo].[unfyd_alert_msg_config] ([AlertMsg], [AlertMsgType], [LanguageCode], [AlertMsgPosition], [AlertMsgDuration], [Remarks], [PopupIcon], [MsgHead], [MsgBody], [ButtonType], [ProcessId], [ProductId], [CreatedBy], [CreatedOn], [ModifiedBy], [ModifiedOn], [IsDeleted], [DeletedBy], [DeletedOn], [PublicIP], [PrivateIP], [BrowserName], [BrowserVersion], [PopUpIconUrl], [AlertMsgSubType], [ButtonCategory], [TranslatedLabel], [FormID]) 
select N'UserAccountCreated', N'toaster', N'en', N'top-right', N'3', N'User Account Created Sucessfully', 0, N'', N'User Account Created Sucessfully', N'',  pro.ProcessId, 11, 276, CAST(N'2025-08-22T17:16:49.830' AS DateTime), 276, CAST(N'2025-08-22T17:39:47.670' AS DateTime), 0, NULL, NULL, N'114.143.247.122', N'', N'Chrome', N'139.0.0.0', N'assets/images/icons/thumb-up.png', N'success', N'', N'', NULL
FROM ProcessMaster pro
WHERE NOT EXISTS (
    SELECT 1 
    FROM unfyd_alert_msg_config c
    WHERE c.AlertMsg = 'UserAccountCreated'
      AND c.ProcessId = pro.ProcessId
);

INSERT [dbo].[unfyd_alert_msg_config] ([AlertMsg], [AlertMsgType], [LanguageCode], [AlertMsgPosition], [AlertMsgDuration], [Remarks], [PopupIcon], [MsgHead], [MsgBody], [ButtonType], [ProcessId], [ProductId], [CreatedBy], [CreatedOn], [ModifiedBy], [ModifiedOn], [IsDeleted], [DeletedBy], [DeletedOn], [PublicIP], [PrivateIP], [BrowserName], [BrowserVersion], [PopUpIconUrl], [AlertMsgSubType], [ButtonCategory], [TranslatedLabel], [FormID]) 
select N'UserAccountUpdated', N'toaster', N'en', N'top-right', N'3', N'User Account Updated Sucessfully', 0, N'', N'User Account Updated Sucessfully', N'', pro.ProcessId, 11, 276, CAST(N'2025-08-22T17:38:38.193' AS DateTime), 276, CAST(N'2025-08-22T17:39:33.120' AS DateTime), 0, NULL, NULL, N'114.143.247.122', N'', N'Chrome', N'139.0.0.0', N'assets/images/icons/thumb-up.png', N'success', N'', N'', NULL
FROM ProcessMaster pro
WHERE NOT EXISTS (
    SELECT 1 
    FROM unfyd_alert_msg_config c
    WHERE c.AlertMsg = 'UserAccountUpdated'
      AND c.ProcessId = pro.ProcessId
)

INSERT [dbo].[unfyd_alert_msg_config] ([AlertMsg], [AlertMsgType], [LanguageCode], [AlertMsgPosition], [AlertMsgDuration], [Remarks], [PopupIcon], [MsgHead], [MsgBody], [ButtonType], [ProcessId], [ProductId], [CreatedBy], [CreatedOn], [ModifiedBy], [ModifiedOn], [IsDeleted], [DeletedBy], [DeletedOn], [PublicIP], [PrivateIP], [BrowserName], [BrowserVersion], [PopUpIconUrl], [AlertMsgSubType], [ButtonCategory], [TranslatedLabel], [FormID]) 
select N'ConfirmationToDeactivate', N'popup', N'en', N'center', N'', N'You want to deactivate the data ?', 1, N'Are you sure ?', N'You want to deactivate the data ?', N'Yes & No',  pro.ProcessId, 11, 1, CAST(N'2025-08-24T00:33:48.553' AS DateTime), NULL, NULL, 0, NULL, NULL, N'114.143.247.122', N'', N'Chrome', N'139.0.0.0', N'assets/images/icons/delete.png', N'information', N'Existing', NULL, NULL
FROM ProcessMaster pro
WHERE NOT EXISTS (
    SELECT 1 
    FROM unfyd_alert_msg_config c
    WHERE c.AlertMsg = 'ConfirmationToDeactivate'
      AND c.ProcessId = pro.ProcessId
)

INSERT [dbo].[unfyd_alert_msg_config] ([AlertMsg], [AlertMsgType], [LanguageCode], [AlertMsgPosition], [AlertMsgDuration], [Remarks], [PopupIcon], [MsgHead], [MsgBody], [ButtonType], [ProcessId], [ProductId], [CreatedBy], [CreatedOn], [ModifiedBy], [ModifiedOn], [IsDeleted], [DeletedBy], [DeletedOn], [PublicIP], [PrivateIP], [BrowserName], [BrowserVersion], [PopUpIconUrl], [AlertMsgSubType], [ButtonCategory], [TranslatedLabel], [FormID]) 
select N'DeactivateUserRecord', N'toaster', N'en', N'top-right', N'3', N'User account deactivated', 0, N'', N'User account deactivated', N'',  pro.ProcessId, 11, 1, CAST(N'2025-08-24T01:13:43.640' AS DateTime), NULL, NULL, 0, NULL, NULL, N'114.143.247.122', N'', N'Chrome', N'139.0.0.0', N'assets/images/icons/thumb-up.png', N'error', N'', N'', N''
FROM ProcessMaster pro
WHERE NOT EXISTS (
    SELECT 1 
    FROM unfyd_alert_msg_config c
    WHERE c.AlertMsg = 'DeactivateUserRecord'
      AND c.ProcessId = pro.ProcessId
);
