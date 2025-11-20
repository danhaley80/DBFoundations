--*************************************************************************--
-- Title: Assignment06
-- Author: DHaley
-- Desc: This file demonstrates how to use Views
-- Change Log: When,Who,What
-- 2017-01-01,DHaley,Created File
--**************************************************************************--
Begin Try
	Use Master;
	If Exists(Select Name From SysDatabases Where Name = 'Assignment06DB_DHaley')
	 Begin 
	  Alter Database [Assignment06DB_DHaley] set Single_user With Rollback Immediate;
	  Drop Database Assignment06DB_DHaley;
	 End
	Create Database Assignment06DB_DHaley;
End Try
Begin Catch
	Print Error_Number();
End Catch
go
Use Assignment06DB_DHaley;

-- Create Tables (Module 01)-- 
Create Table Categories
([CategoryID] [int] IDENTITY(1,1) NOT NULL 
,[CategoryName] [nvarchar](100) NOT NULL
);
go

Create Table Products
([ProductID] [int] IDENTITY(1,1) NOT NULL 
,[ProductName] [nvarchar](100) NOT NULL 
,[CategoryID] [int] NULL  
,[UnitPrice] [mOney] NOT NULL
);
go

Create Table Employees -- New Table
([EmployeeID] [int] IDENTITY(1,1) NOT NULL 
,[EmployeeFirstName] [nvarchar](100) NOT NULL
,[EmployeeLastName] [nvarchar](100) NOT NULL 
,[ManagerID] [int] NULL  
);
go

Create Table Inventories
([InventoryID] [int] IDENTITY(1,1) NOT NULL
,[InventoryDate] [Date] NOT NULL
,[EmployeeID] [int] NOT NULL -- New Column
,[ProductID] [int] NOT NULL
,[Count] [int] NOT NULL
);
go

-- Add Constraints (Module 02) -- 
Begin  -- Categories
	Alter Table Categories 
	 Add Constraint pkCategories 
	  Primary Key (CategoryId);

	Alter Table Categories 
	 Add Constraint ukCategories 
	  Unique (CategoryName);
End
go 

Begin -- Products
	Alter Table Products 
	 Add Constraint pkProducts 
	  Primary Key (ProductId);

	Alter Table Products 
	 Add Constraint ukProducts 
	  Unique (ProductName);

	Alter Table Products 
	 Add Constraint fkProductsToCategories 
	  Foreign Key (CategoryId) References Categories(CategoryId);

	Alter Table Products 
	 Add Constraint ckProductUnitPriceZeroOrHigher 
	  Check (UnitPrice >= 0);
End
go

Begin -- Employees
	Alter Table Employees
	 Add Constraint pkEmployees 
	  Primary Key (EmployeeId);

	Alter Table Employees 
	 Add Constraint fkEmployeesToEmployeesManager 
	  Foreign Key (ManagerId) References Employees(EmployeeId);
End
go

Begin -- Inventories
	Alter Table Inventories 
	 Add Constraint pkInventories 
	  Primary Key (InventoryId);

	Alter Table Inventories
	 Add Constraint dfInventoryDate
	  Default GetDate() For InventoryDate;

	Alter Table Inventories
	 Add Constraint fkInventoriesToProducts
	  Foreign Key (ProductId) References Products(ProductId);

	Alter Table Inventories 
	 Add Constraint ckInventoryCountZeroOrHigher 
	  Check ([Count] >= 0);

	Alter Table Inventories
	 Add Constraint fkInventoriesToEmployees
	  Foreign Key (EmployeeId) References Employees(EmployeeId);
End 
go

-- Adding Data (Module 04) -- 
Insert Into Categories 
(CategoryName)
Select CategoryName 
 From Northwind.dbo.Categories
 Order By CategoryID;
go

Insert Into Products
(ProductName, CategoryID, UnitPrice)
Select ProductName,CategoryID, UnitPrice 
 From Northwind.dbo.Products
  Order By ProductID;
go

Insert Into Employees
(EmployeeFirstName, EmployeeLastName, ManagerID)
Select E.FirstName, E.LastName, IsNull(E.ReportsTo, E.EmployeeID) 
 From Northwind.dbo.Employees as E
  Order By E.EmployeeID;
go

Insert Into Inventories
(InventoryDate, EmployeeID, ProductID, [Count])
Select '20170101' as InventoryDate, 5 as EmployeeID, ProductID, UnitsInStock
From Northwind.dbo.Products
UNIOn
Select '20170201' as InventoryDate, 7 as EmployeeID, ProductID, UnitsInStock + 10 -- Using this is to create a made up value
From Northwind.dbo.Products
UNIOn
Select '20170301' as InventoryDate, 9 as EmployeeID, ProductID, UnitsInStock + 20 -- Using this is to create a made up value
From Northwind.dbo.Products
Order By 1, 2
go

-- Show the Current data in the Categories, Products, and Inventories Tables
Select * From Categories;
go
Select * From Products;
go
Select * From Employees;
go
Select * From Inventories;
go

/********************************* Questions and Answers *********************************/
print 
'NOTES------------------------------------------------------------------------------------ 
 1) You can use any name you like for you views, but be descriptive and consistent
 2) You can use your working code from assignment 5 for much of this assignment
 3) You must use the BASIC views for each table after they are created in Question 1
------------------------------------------------------------------------------------------'

-- Question 1 (5% pts): How can you create BACIC views to show data from each table in the database.
-- NOTES: 1) Do not use a *, list out each column!
--        2) Create one view per table!
--		  3) Use SchemaBinding to protect the views from being orphaned!

go

--create view of Categories Table
create 
view vCategories
with schemabinding 
AS
Select CategoryID, CategoryName
From dbo.Categories;

go
--create view of Products Table
create
view vProducts
with schemabinding
AS
Select ProductID, ProductName, CategoryID, UnitPrice
From dbo.Products;

go

--create view of Employees Table
create
view vEmployees
with schemabinding
AS
Select EmployeeID, EmployeeFirstName, EmployeeLastName, ManagerID
From dbo.Employees;

go

--create view of Inventories table
create
view vInventories
with schemabinding
AS
Select InventoryID, InventoryDate, EmployeeID, ProductID, Count
From dbo.Inventories;

go

--view of views created
Select * from vCategories;
go
Select * from vProducts;
go
Select * from vEmployees;
go
Select * from vInventories;


go

--test schemabinding works by trying to remove a column in Categories table

--alter table Categories
--Drop Column CategoryName;

--go





-- Question 2 (5% pts): How can you set permissions, so that the public group CANNOT select data 
-- from each table, but can select data from each view?

use Assignment06DB_DHaley
--deny select access to tables
Deny select on Categories to Public;
go
Deny select on Products to Public;
go
Deny select on Inventories to Public;
go
Deny select on Employees to Public;
go
--grant access to views
Grant select on vCategories to Public;
go
Grant select on vProducts to Public;
go
Grant select on vInventories to Public;
go
Grant select on vEmployees to Public;
go

--test Public Access to run select statement on Public Tables and Views
--Select * From Categories;
--Select * from vCategories;



-- Question 3 (10% pts): How can you create a view to show a list of Category and Product names, 
-- and the price of each product?
-- Order the result by the Category and Product!

create view vProductsByCategories as
select Top 10000000
CategoryName, ProductName, UnitPrice
from vCategories
Inner join vProducts 
on vCategories.CategoryID = vProducts.CategoryID
order by CategoryName, ProductName
;

go




-- Question 4 (10% pts): How can you create a view to show a list of Product names 
-- and Inventory Counts on each Inventory Date?
-- Order the results by the Product, Date, and Count!

create view vInventoriesByProductsByDates as 
select top 10000000
ProductName, InventoryDate, Count
from vProducts
Inner join vInventories
on vProducts.ProductID = vInventories.ProductID
order by ProductName, InventoryDate, Count
;

go




-- Question 5 (10% pts): How can you create a view to show a list of Inventory Dates 
-- and the Employee that took the count?
-- Order the results by the Date and return only one row per date!


create view vInventoriesByEmployeesByDates as 
select top 10000000
InventoryDate, MIN(EmployeeFirstName + ' ' + EmployeeLastName) AS EmployeeFullName
from vInventories
Inner join vEmployees
on vInventories.EmployeeID = vEmployees.EmployeeID
group by InventoryDate
order by InventoryDate
;

go


-- Here is are the rows selected from the view:

-- InventoryDate	EmployeeName
-- 2017-01-01	    Steven Buchanan
-- 2017-02-01	    Robert King
-- 2017-03-01	    Anne Dodsworth

-- Question 6 (10% pts): How can you create a view show a list of Categories, Products, 
-- and the Inventory Date and Count of each product?
-- Order the results by the Category, Product, Date, and Count!

create view vInventoriesByProductsByCategories as 
select top 10000000
CategoryName, ProductName, InventoryDate, Count
from vCategories

Inner join vProducts 
on vCategories.CategoryID = vProducts.CategoryID
Inner Join vInventories
on vProducts.ProductID = vInventories.ProductID

order by CategoryName, ProductName, InventoryDate, Count 
;

go





-- Question 7 (10% pts): How can you create a view to show a list of Categories, Products, 
-- the Inventory Date and Count of each product, and the EMPLOYEE who took the count?
-- Order the results by the Inventory Date, Category, Product and Employee!

create view vInventoriesByProductsByEmployees as
select top 10000000
CategoryName, ProductName, InventoryDate, Count, (EmployeeFirstName + ' ' + EmployeeLastName) AS EmployeeFullName
from vCategories

Inner join vProducts 
on vCategories.CategoryID = vProducts.CategoryID
Inner Join vInventories
on vProducts.ProductID = vInventories.ProductID
Inner Join vEmployees
on vInventories.EmployeeID = vEmployees.EmployeeID

order by InventoryDate, CategoryName, ProductName, EmployeeFullName

;

go










-- Question 8 (10% pts): How can you create a view to show a list of Categories, Products, 
-- the Inventory Date and Count of each product, and the Employee who took the count
-- for the Products 'Chai' and 'Chang'? 

create view vInventoriesForChaiAndChangByEmployees as 
select top 1000000000
C.CategoryName, P.ProductName, I.InventoryDate, I.Count, (E.EmployeeFirstName + ' ' + E.EmployeeLastName) AS EmployeeFullName
	from   (select PRODUCTID, CategoryID, ProductName
			FROM vProducts
			where ProductID in (1,2)) AS P

Inner join vInventories AS I
on P.ProductID = I.ProductID
Inner Join vEmployees AS E
on I.EmployeeID = E.EmployeeID
Inner join vCategories AS C
on P.CategoryID = C.CategoryID

order by InventoryDate, CategoryName, ProductName
;

go






-- Question 9 (10% pts): How can you create a view to show a list of Employees and the Manager who manages them?
-- Order the results by the Manager's name!

create view vEmployeesByManager as
select top 10000000

M.EmployeeFirstName + ' ' + M.EmployeeLastName AS ManagerFullName,
E.EmployeeFirstName + ' ' + E.EmployeeLastName AS EmployeeFullName 
from vEmployees as E
inner join vEmployees AS M
on E.ManagerID = M.EmployeeID
order by ManagerFullName, EmployeeFullName
;

go






-- Question 10 (20% pts): How can you create one view to show all the data from all four 
-- BASIC Views? Also show the Employee's Manager Name and order the data by 
-- Category, Product, InventoryID, and Employee.

--create a drop view to change view as i make changes to the view
--drop view vInventoriesByProductsByCategoriesByEmployees

create view
vInventoriesByProductsByCategoriesByEmployees as

SELECT top 10000000

    c.CategoryID,
    c.CategoryName,
    p.ProductID,
    p.ProductName,
	p.UnitPrice,
	i.InventoryID,
    i.InventoryDate,
	i.Count,
    e.EmployeeID,
    e.EmployeeFirstName + ' ' + e.EmployeeLastName AS EmployeeName,
	m.EmployeeFirstName + ' ' + m.EmployeeLastName AS ManagerName




FROM vCategories c
LEFT JOIN vProducts p 
    ON c.CategoryID = p.CategoryID
LEFT JOIN vInventories i 
    ON p.ProductID = i.ProductID
LEFT JOIN vEmployees e
    ON i.EmployeeID = e.EmployeeID
LEFT JOIN vEmployees m
    ON e.ManagerID = m.EmployeeID

order by c.CategoryName, p.ProductID, i.InventoryID, EmployeeName
;
go









-- Test your Views (NOTE: You must change the your view names to match what I have below!)
Print 'Note: You will get an error until the views are created!'
Select * From [dbo].[vCategories]
Select * From [dbo].[vProducts]
Select * From [dbo].[vInventories]
Select * From [dbo].[vEmployees]


--
Select * From [dbo].[vProductsByCategories]
Select * From [dbo].[vInventoriesByProductsByDates]
Select * From [dbo].[vInventoriesByEmployeesByDates]
Select * From [dbo].[vInventoriesByProductsByCategories]
Select * From [dbo].[vInventoriesByProductsByEmployees]
Select * From [dbo].[vInventoriesForChaiAndChangByEmployees]
Select * From [dbo].[vEmployeesByManager]
Select * From [dbo].[vInventoriesByProductsByCategoriesByEmployees]

/***************************************************************************************/