
--Read un-processed entries from the StockOutwardMaster table
SELECT * FROM [SALDESK_L1].[STKOUT].[StockOutwardMaster] where OutwardType = 'BO' and ProcessedStatus = 'N'  

-- get the stock outward transactions
select * from [SALDESK_L1].[STKOUT].[StockOutwardTran] where OutwardNumber = 31143

--
Select * from [SALDESK_L1].[STKOUT].[StockOutwardMaster] 


--iF THE RECORD STATUS IS N THEN 
select * from STKOUT.StockOutwardTran

--
 SELECT * FROM  [STOCKS].StockLedger

 --
 SELECT * FROM [STKOUT].StockBatchOutwardTrack

 --
 SELECT * FROM 