update unfyd_form_module set Sequence = NULL 
where ModuleURL like '%masters/channel-configuration%' and ProcessId = 1 and Module not like '%ChannelConfiguration%'