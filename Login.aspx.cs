using OtpNet;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net.Sockets;
using System.Web;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;
namespace DemoTOTP
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if(!IsPostBack)
            {
                DataBind();
            }
        }

        protected void Login1_Authenticate(object sender, AuthenticateEventArgs e)
        {
           
        }

        protected void Button1_Click(object sender, EventArgs e)
        {
            Api.DataSource ds = new Api.DataSource();
            ds.DeleteAllUsers();
            DataBind();
        }

        public override void DataBind()
        {
            Api.DataSource ds = new Api.DataSource();
            var secrets = ds.GetSecretModels();
            Literal1.Text = string.Empty;
            if (secrets != null && secrets.Count > 0)
            {
                Literal1.Text = string.Join("<br/>", secrets.Select(s => $"UserId: {s.UserId}, Secret: {s.Secret}"));
            }

        }

        protected void LoginButton_Click(object sender, EventArgs e)
        {
            if(UserName.Text == "airmanx" && PassWord.Text == "123456")
            {
                Api.DataSource ds = new Api.DataSource();
                var secret = ds.GetSecret(UserName.Text);
                if (secret == null)
                {
                    var newSecret = KeyGeneration.GenerateRandomKey(20);
                    //var EncSSecret = new AESCryptoProvider().Encrypt(Base32Encoding.ToString(newSecret));                    
                    Session["Secret"] = Base32Encoding.ToString(newSecret);
                    //FirstKeyHiddenField.Value = Session["Secret"].ToString();
                    //secretImage.ImageUrl = string.Format("~/qrcode.ashx?secret={0}&uid={1}", FirstKeyHiddenField.Value, UserName.Text.ToLower());
                    secretImage.ImageUrl = string.Format("~/qrcode.ashx?uid={0}", UserName.Text.ToLower());
                    MultiView1.ActiveViewIndex = 1;
                }
                else
                {
                    //FirstKeyHiddenField.Value = secret;
                    Session["Secret"] = secret;
                    MultiView1.ActiveViewIndex = 2;
                }
                                
            }
            else
            {
                //ErrorLabel.Text = "Invalid username or password.";
            }
        }

        protected void TOTPButton_Click(object sender, EventArgs e)
        {
            //var secret = new AESCryptoProvider().Decrypt(FirstKeyHiddenField.Value);
            //var secret = FirstKeyHiddenField.Value;
            var secret = Session["Secret"]?.ToString();
            var base32Bytes = Base32Encoding.ToBytes(secret);
            var totp = new Totp(base32Bytes);
            if (totp.VerifyTotp(TOTPTextBox.Text, out _, new VerificationWindow(1, 1)))
            {
                Api.DataSource ds = new Api.DataSource();
                ds.CreateUser(UserName.Text, secret);                
                FormsAuthentication.RedirectFromLoginPage(UserName.Text, false);
            }
            else
            {
                TOTPMSGLabel.Text = "Invalid TOTP code.";
            }
        }

        protected void TOTPButton2_Click(object sender, EventArgs e)
        {
            //  var secret = new AESCryptoProvider().Decrypt(FirstKeyHiddenField.Value);
            //var secret = FirstKeyHiddenField.Value;
            var secret = Session["Secret"]?.ToString();
            var base32Bytes = Base32Encoding.ToBytes(secret);
            var totp = new Totp(base32Bytes);
            if (totp.VerifyTotp(TOTPTextBox2.Text, out _, new VerificationWindow(1, 1)))
            {               
                FormsAuthentication.RedirectFromLoginPage(UserName.Text, false);
            }
            else
            {
                TOTPMSGLabel2.Text = "Invalid TOTP code.";
            }
        }
    }
}