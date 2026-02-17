select LocationID,DBName from [MASTERS].[MasterLocation];

SELECT *  FROM [STKINW].[StockInwardMaster]   where InwardType = 'PI' and  ProcessedStatus = 'N'--fetch unprocesssed stock inwaerd records 

SELECT *  FROM [SALDESK_L1].[STKINW].[StockInwardTran] where InwardNumber = 1 

--update closing balance
MERGE INTO [STOCKS].[LocationStocks] AS target
USING (SELECT @ProductCode AS ProductCode, 1 AS StockLocationID, @Quantity AS Quantity) AS source
ON target.ProductCode = source.ProductCode AND target.StockLocationID = source.StockLocationID
WHEN MATCHED THEN 
    UPDATE SET target.ClosingBalance = target.ClosingBalance + source.Quantity
WHEN NOT MATCHED THEN 
    INSERT (ProductCode, StockLocationID, ClosingBalance) 
    VALUES (source.ProductCode, source.StockLocationID, source.Quantity);

INSERT INTO [STOCKS].[StockBatch] (ProductCode, Quantity, StockLocationID, BatchNumber)
VALUES (@ProductCode, @Quantity, 1, NEWID()); -- FIFO batch tracking

INSERT INTO [STOCKS].[StockLedger] (ProductCode, InwardQty, StockLocationID, Inward_Outward_No, LedgerDate)
VALUES (@ProductCode, @Quantity, 1, @InwardNumber, GETDATE());--insert into stockledger

SELECT *                     -- Reverse Stock from StockLedger
FROM [STOCKS].[StockLedger] 
WHERE InwardQty > 0 
AND Inward_Outward_No = @InwardNumber;

UPDATE [STOCKS].[LocationStocks]                         --Reduce Closing Balance in LocationStocks
SET ClosingBalance = ClosingBalance - @InwardQty 
WHERE ProductCode = @ProductCode 
AND StockLocationID = 1;

DELETE FROM [STOCKS].[StockBatch] --Delete Old StockBatch Entries for This Inward Number
WHERE InwardNumber = @InwardNumber;

DELETE FROM [STOCKS].[StockLedger]    --4.4 Delete Old Stock Ledger Entry
WHERE Inward_Outward_No = @InwardNumber;

UPDATE [STKINW].[StockInwardMaster]   --5. Mark the Processed Entries as ‘Y’

SET ProcessedStatus = 'Y'
WHERE InwardNumber = @InwardNumber;

