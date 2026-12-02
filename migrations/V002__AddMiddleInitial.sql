SET NUMERIC_ROUNDABORT OFF
GO
SET ANSI_PADDING, ANSI_WARNINGS, CONCAT_NULL_YIELDS_NULL, ARITHABORT, QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
PRINT N'Altering [Person].[Person]'
GO
ALTER TABLE [Person].[Person] ADD
[MiddleInitial] [nvarchar] (1) NULL
GO
PRINT N'Refreshing [HumanResources].[vEmployee]'
GO
EXEC sp_refreshview N'[HumanResources].[vEmployee]'
GO
PRINT N'Refreshing [HumanResources].[vEmployeeDepartment]'
GO
EXEC sp_refreshview N'[HumanResources].[vEmployeeDepartment]'
GO
PRINT N'Refreshing [HumanResources].[vEmployeeDepartmentHistory]'
GO
EXEC sp_refreshview N'[HumanResources].[vEmployeeDepartmentHistory]'
GO
PRINT N'Refreshing [Person].[vAdditionalContactInfo]'
GO
EXEC sp_refreshview N'[Person].[vAdditionalContactInfo]'
GO
PRINT N'Refreshing [Purchasing].[vVendorWithContacts]'
GO
EXEC sp_refreshview N'[Purchasing].[vVendorWithContacts]'
GO
PRINT N'Refreshing [Sales].[vIndividualCustomer]'
GO
EXEC sp_refreshview N'[Sales].[vIndividualCustomer]'
GO
PRINT N'Refreshing [Sales].[vPersonDemographics]'
GO
EXEC sp_refreshview N'[Sales].[vPersonDemographics]'
GO
PRINT N'Refreshing [Sales].[vSalesPerson]'
GO
EXEC sp_refreshview N'[Sales].[vSalesPerson]'
GO
PRINT N'Refreshing [Sales].[vSalesPersonSalesByFiscalYears]'
GO
EXEC sp_refreshview N'[Sales].[vSalesPersonSalesByFiscalYears]'
GO
PRINT N'Refreshing [Sales].[vStoreWithContacts]'
GO
EXEC sp_refreshview N'[Sales].[vStoreWithContacts]'
GO

