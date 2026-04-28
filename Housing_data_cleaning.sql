-------		DATA CLEANING IN SQL QUERIES		-------

SELECT *
FROM dbo.[Nashville Housing Data for Data Cleaning]

--------------------------------------------------------
---///Check the SaleDate format and fix it///---

SELECT SaleDate AS Original_format ,
	   CONVERT(Date,SaleDate) AS Edit_date_format
FROM dbo.[Nashville Housing Data for Data Cleaning]

---UPDATING---
---Because of the SaleDate data type is nvarchar so we need a new column with Date data type---
ALTER TABLE [Nashville Housing Data for Data Cleaning]
ADD SaleDateConvert Date;

UPDATE dbo.[Nashville Housing Data for Data Cleaning]
SET SaleDateConvert=CONVERT(Date,SaleDate)

---Checking if the SaleConvert contain Null---
SELECT *
FROM dbo.[Nashville Housing Data for Data Cleaning]
WHERE SaleDateConvert is NULL

---///PropertyAddress1///---
---Checking if the PropertyAddress contain Null---

SELECT *
FROM dbo.[Nashville Housing Data for Data Cleaning]
WHERE PropertyAddress is NULL

---Checking with another column to find out any relationship---

SELECT *
FROM dbo.[Nashville Housing Data for Data Cleaning]
WHERE PropertyAddress is NULL
ORDER BY ParcelID

---Seeing that there are some similar UniqueID and ParcelID rows. The reason may be from data entry step. Let check it---

SELECT a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress
FROM dbo.[Nashville Housing Data for Data Cleaning] AS a
JOIN dbo.[Nashville Housing Data for Data Cleaning] AS b
ON a.ParcelID=b.ParcelID
AND a.UniqueID <> b.UniqueID --the same data but different ID---
WHERE a.PropertyAddress is NULL

---By using self join see that each null property address has its information---
---UPDATING---

UPDATE a 
SET a.PropertyAddress= ISNULL(a.PropertyAddress,b.PropertyAddress)
FROM dbo.[Nashville Housing Data for Data Cleaning] AS a
JOIN dbo.[Nashville Housing Data for Data Cleaning] AS b
	ON a.ParcelID=b.ParcelID
	AND a.UniqueID <> b.UniqueID --the same data but different ID---
WHERE a.PropertyAddress is NULL

SELECT *
FROM dbo.[Nashville Housing Data for Data Cleaning]
WHERE PropertyAddress is NULL

---///PropertyAddress2///---
---The address is complex to see, let split it---

SELECT SUBSTRING(PropertyAddress,1,CHARINDEX(',',PropertyAddress )-1) AS PropertyStreetAdress,
	   SUBSTRING(PropertyAddress,CHARINDEX(',',PropertyAddress )+1,LEN(PropertyAddress)) AS PropertyCityAdress
FROM dbo.[Nashville Housing Data for Data Cleaning]

---UPDATING---
ALTER TABLE [Nashville Housing Data for Data Cleaning]
ADD PropertyStreetAdress nvarchar(255)

ALTER TABLE [Nashville Housing Data for Data Cleaning]
ADD PropertyCityAdress nvarchar(255)

UPDATE dbo.[Nashville Housing Data for Data Cleaning]
SET PropertyStreetAdress=SUBSTRING(PropertyAddress,1,CHARINDEX(',',PropertyAddress )-1)


UPDATE dbo.[Nashville Housing Data for Data Cleaning]
SET PropertyCityAdress=SUBSTRING(PropertyAddress,CHARINDEX(',',PropertyAddress )+1,LEN(PropertyAddress))

---///Doing the same with OwnerAdress with another way///---
---Splitting---

SELECT
PARSENAME(REPLACE(OwnerAddress,',','.'),3) AS OwnerStreetAddress,
PARSENAME(REPLACE(OwnerAddress,',','.'),2) AS OwnerCityAddress,
PARSENAME(REPLACE(OwnerAddress,',','.'),1) AS OwnerStateAddress
FROM dbo.[Nashville Housing Data for Data Cleaning]

---UPDATING---

ALTER TABLE [Nashville Housing Data for Data Cleaning]
ADD OwnerStreetAddress nvarchar(255)

UPDATE dbo.[Nashville Housing Data for Data Cleaning]
SET OwnerStreetAddress=PARSENAME(REPLACE(OwnerAddress,',','.'),3)

ALTER TABLE [Nashville Housing Data for Data Cleaning]
ADD OwnerCityAddress nvarchar(255)

UPDATE dbo.[Nashville Housing Data for Data Cleaning]
SET OwnerCityAddress=PARSENAME(REPLACE(OwnerAddress,',','.'),2)

ALTER TABLE [Nashville Housing Data for Data Cleaning]
ADD OwnerStateAddress nvarchar(255)

UPDATE dbo.[Nashville Housing Data for Data Cleaning]
SET OwnerStateAddress=PARSENAME(REPLACE(OwnerAddress,',','.'),1)

---//Cleaning the duplication///---
---Checking duplicate by using CTE row_number---
WITH RowNumCTE AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY ParcelID,
                            PropertyAddress,
                            SalePrice,
                            SaleDate,
                            LegalReference
               ORDER BY UniqueID
           ) AS row_num
    FROM dbo.[Nashville Housing Data for Data Cleaning]
)
SELECT * FROM RowNumCTE
WHERE row_num > 1 
ORDER BY PropertyAddress

---Deleting them---

WITH RowNumCTE AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY ParcelID,
                            PropertyAddress,
                            SalePrice,
                            SaleDate,
                            LegalReference
               ORDER BY UniqueID
           ) AS row_num
    FROM dbo.[Nashville Housing Data for Data Cleaning]
)
DELETE
FROM RowNumCTE
WHERE row_num > 1 

---///Dropping unuse columns///---

ALTER TABLE dbo.[Nashville Housing Data for Data Cleaning]
DROP COLUMN SaleDate, PropertyAddress, OwnerAddress

---///Getting cleaned dataset///---

SELECT *
FROM dbo.[Nashville Housing Data for Data Cleaning]
