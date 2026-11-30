using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Hosting;
using Dapper;
using System.Data.SQLite;
using DemoTOTP.Models;

namespace DemoTOTP.Api
{
    public class DataSource
    {
        readonly SQLiteConnection db;

        public DataSource()
        {
            string databasePath = HostingEnvironment.MapPath("~/App_Data/totpsecret.db");
            if (string.IsNullOrEmpty(databasePath))
            {
                throw new InvalidOperationException("無法解析 App_Data 資料庫路徑。");
            }

            db = new SQLiteConnection($"Data Source={databasePath};Version=3;");
        }

        public void CreateUser(string userid, string secret)
        {
            db.Execute("INSERT INTO secret (userid, secret) VALUES (@userid, @srcret)", new { userid, srcret = secret });
        }

        public string GetSecret(string userid)
        {
            return db.QueryFirstOrDefault<string>("SELECT secret FROM secret WHERE userid = @userid", new { userid });
        }

        public List<SecretModel> GetSecretModels()
        {
            return db.Query<SecretModel>("SELECT * FROM secret").ToList();
        }

        public void DeleteUser(string userid)
        {
            db.Execute("DELETE FROM secret WHERE userid = @userid", new { userid });
        }

        public void DeleteAllUsers()
        {
            db.Execute("DELETE FROM secret");
        }   

    }
}