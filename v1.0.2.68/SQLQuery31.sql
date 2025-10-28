
CREATE OR ALTER PROCEDURE [dbo].[USP_UNFYD_HSMReports]
    @FLAG NVARCHAR(50),
	@REPORTNAME nvarchar(200)=NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @FLAG = 'Get'
    BEGIN
        SELECT Id, ReportName, ReportSP
        FROM HSMReports;
    END

	 IF @FLAG = 'Get_SP'
    BEGIN
        SELECT ReportSP from HSMReports with(NOLOCK) where ReportName=@REPORTNAME
    END
END
GO


