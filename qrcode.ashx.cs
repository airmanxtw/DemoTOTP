using QRCoder;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.SessionState;
namespace DemoTOTP
{
    /// <summary>
    /// qrcode 的摘要描述
    /// </summary>
    public class qrcode : IHttpHandler, IReadOnlySessionState
    {

        public void ProcessRequest(HttpContext context)
        {
            try
            {
                context.Response.ContentType = "image/png";
                //var secret = new AESCryptoProvider().Decrypt(context.Request.QueryString["secret"]);
                var secret = context.Session["Secret"]?.ToString();
                
                //var secret = context.Request.QueryString["secret"];
                // 這裡要再去檢查 secret 是否存在於資料庫中,如果在資料庫中不存在,就不要產生 QRCode,避免被惡意使用者去產生 QRCode
                var uid = context.Request.QueryString["uid"];
                var v1 = HttpUtility.UrlEncode(string.Format("XX系統:{0}@xxxxxx.edu.tw", uid));
                var v2 = HttpUtility.UrlEncode("XX系統");
                var url = string.Format("otpauth://totp/{0}?secret={1}&issuer={2}&algorithm=SHA1&digits=6&period=30", v1, secret, v2);
                var imgBytes = PngByteQRCodeHelper.GetQRCode(url, QRCodeGenerator.ECCLevel.Q, 20);
                context.Response.BinaryWrite(imgBytes);
            }
            catch(Exception ex)
            {
                context.Response.ContentType = "text/plain";
                context.Response.Write(ex.Message);
            }
                     
        }

        public bool IsReusable
        {
            get
            {
                return false;
            }
        }
    }
}