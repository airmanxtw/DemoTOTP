using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace DemoTOTP.Models
{
    public class SecretModel
    {
        public string UserId { get; set; }
        public string Secret { get; set; }
    }
}