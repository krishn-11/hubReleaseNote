 --Please Execute one by one all query

 --alter table CannedMessageMaster add CannedType nvarchar(100) null


--UPDATE CannedMessageMaster SET CannedType = 'Collection' where ParentId is NULL


--UPDATE child
--SET child.CannedType = 'Article'
--FROM CannedMessageMaster parent WITH (NOLOCK)
--INNER JOIN CannedMessageMaster child WITH (NOLOCK)
--    ON child.ParentId = parent.Id
--WHERE parent.CannedType = 'Collection'
--  AND parent.IsDeleted = 0
--  AND child.IsDeleted = 0


--UPDATE CannedMessageMaster SET CannedType = 'Message' where CannedType is NULL

