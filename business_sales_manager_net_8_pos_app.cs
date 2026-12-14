/* 10 December 2026
   Started writing the C# shop app right after wiring up the SQL view.
   At first I used System.Data.SqlClient and kept getting connection certificate errors
   on localhost, so I switched to Microsoft.Data.SqlClient with TrustServerCertificate=True.
   Also kept everything in one straightforward Program class without extra wrapper layers
   so I don't repeat variables across files. */

using System;
using System.Data;
using System.Threading.Tasks;
using Microsoft.Data.SqlClient;

namespace ManDataTechzini.SalesManager
{
    class Program
    {
        static string dbConn = "Server=localhost;Database=SalesManagerDB;Trusted_Connection=True;TrustServerCertificate=True;";

        static async Task Main()
        {
            Console.WriteLine("ManDATA TECHzini - Business Sales Manager");

            try
            {
                // Testing a valid sale for Lethabo Manzini buying 1 Dell Latitude laptop
                await RecordSale(101, 1, 1, "Sun");

                // Testing the oversell guard: ordering 10 Samsung monitors when only 3 are left
                await RecordSale(104, 2, 10, "Sun");
            }
            catch (InvalidOperationException ex)
            {
                Console.WriteLine("Blocked by stock check: " + ex.Message);
                // Restocking +5 units on Product 2 just like the Power BI dashboard button
                await RestockItem(2, 5);
            }
            catch (SqlException ex)
            {
                Console.WriteLine("SQL connection issue (check if SQL Server is started): " + ex.Message);
            }
        }

        /* 11 December 2026
           Had a nasty bug here where an order went through even when stock was 0, which crashed
           the SQL CHECK constraint. Fixed it by reading StockQty first inside a transaction
           with UPDLOCK so two cashiers can't sell the last item at the exact same second. */
        static async Task RecordSale(int custId, int prodId, int qty, string day)
        {
            if (qty <= 0) throw new ArgumentException("Quantity must be at least 1.");

            await using var conn = new SqlConnection(dbConn);
            await conn.OpenAsync();
            await using var tx = (SqlTransaction)await conn.BeginTransactionAsync(IsolationLevel.Serializable);

            try
            {
                string itemName = "";
                decimal price = 0;
                int stock = 0;

                await using (var cmd = new SqlCommand("SELECT ProductName, UnitPrice, StockQty FROM dbo.Products WITH (UPDLOCK) WHERE ProductID = @id", conn, tx))
                {
                    cmd.Parameters.AddWithValue("@id", prodId);
                    await using var r = await cmd.ExecuteReaderAsync();
                    if (!await r.ReadAsync()) throw new Exception("Product not found.");
                    itemName = r.GetString(0);
                    price = r.GetDecimal(1);
                    stock = r.GetInt32(2);
                }

                if (qty > stock)
                    throw new InvalidOperationException($"Not enough {itemName} in stock (asked for {qty}, only {stock} left).");

                decimal total = price * qty;

                /* 11 December 2026
                   Used OUTPUT INSERTED.SaleID instead of SELECT MAX(SaleID) because MAX gave me
                   the wrong receipt number when testing rapid inserts. */
                string insertSql = @"INSERT INTO dbo.Sales (SaleDate, SaleDay, CustomerID, ProductID, Quantity, TotalAmount)
                                     OUTPUT INSERTED.SaleID
                                     VALUES (CAST(SYSDATETIME() AS DATE), @day, @cid, @pid, @qty, @tot)";

                int saleId;
                await using (var cmd = new SqlCommand(insertSql, conn, tx))
                {
                    cmd.Parameters.AddWithValue("@day", day);
                    cmd.Parameters.AddWithValue("@cid", custId);
                    cmd.Parameters.AddWithValue("@pid", prodId);
                    cmd.Parameters.AddWithValue("@qty", qty);
                    cmd.Parameters.AddWithValue("@tot", total);
                    saleId = (int)(await cmd.ExecuteScalarAsync() ?? 0);
                }

                await using (var cmd = new SqlCommand("UPDATE dbo.Products SET StockQty = StockQty - @qty WHERE ProductID = @pid", conn, tx))
                {
                    cmd.Parameters.AddWithValue("@qty", qty);
                    cmd.Parameters.AddWithValue("@pid", prodId);
                    await cmd.ExecuteNonQueryAsync();
                }

                await tx.CommitAsync();
                Console.WriteLine($"Sale #{saleId} saved -> {qty}x {itemName} = R{total:N2}");
            }
            catch
            {
                await tx.RollbackAsync();
                throw;
            }
        }

        /* 12 December 2026
           Added this quick restock helper after realizing I had no way to replenish low stock
           without opening SQL Management Studio and running manual UPDATE queries. */
        static async Task RestockItem(int prodId, int addQty)
        {
            await using var conn = new SqlConnection(dbConn);
            await conn.OpenAsync();

            await using var cmd = new SqlCommand("UPDATE dbo.Products SET StockQty = StockQty + @q WHERE ProductID = @id", conn);
            cmd.Parameters.AddWithValue("@q", addQty);
            cmd.Parameters.AddWithValue("@id", prodId);
            await cmd.ExecuteNonQueryAsync();

            Console.WriteLine($"Added +{addQty} units back into stock for Product #{prodId}.");
        }
    }
}