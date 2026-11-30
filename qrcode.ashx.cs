using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using QRCoder;
namespace DemoTOTP
{
    /// <summary>
    /// qrcode 的摘要描述
    /// </summary>
    public class qrcode : IHttpHandler
    {

        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "image/png";
            var secret = new AESCryptoProvider().Decrypt(context.Request.QueryString["secret"]);
            var uid = context.Request.QueryString["uid"];
            var v1 = HttpUtility.UrlEncode(string.Format("XX系統:{0}@xxxxxx.edu.tw", uid));
            var v2 = HttpUtility.UrlEncode("XX系統");
            var url = string.Format("otpauth://totp/{0}?secret={1}&issuer={2}&algorithm=SHA1&digits=6&period=30", v1, secret, v2);
            var imgBytes = PngByteQRCodeHelper.GetQRCode(url, QRCodeGenerator.ECCLevel.Q, 20);
            context.Response.BinaryWrite(imgBytes);            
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