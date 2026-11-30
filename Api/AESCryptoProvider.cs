using System;
using System.Collections.Generic;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Web;

/// <summary>
/// AES 加密
/// 這是Demo用，實務上請使用更安全的方式來產生金鑰。
/// </summary>
public class AESCryptoProvider
{
    /// <summary>
    /// AES-256 金鑰，需要 32 bytes。
    /// 這是Demo用，實務上請使用更安全的方式來產生金鑰。
    /// </summary>
    private string Innerkey
    {
        get
        {
            return "yYDwsZsNC8U7DRIMHE6HcaPIUDUAmc79";
        }
    }
    /// <summary>
    /// AES 初始化向量，需要 16 bytes。
    /// 這是Demo用，實務上請使用更安全的方式來產生金鑰。
    /// </summary>
    private string Inneriv
    {
        get
        {
            return "jDJ/XZOMcH3B7cGl";
        }
    }

    /// <summary>
    /// 加密
    /// </summary>
    /// <param name="source"></param>
    /// <returns></returns>
    public string Encrypt(string source)
    {

        byte[] sourceBytes = Encoding.UTF8.GetBytes(source);
        var aes = new RijndaelManaged
        {
            Key = Encoding.UTF8.GetBytes(Innerkey),
            IV = Encoding.UTF8.GetBytes(Inneriv),
            Mode = CipherMode.CBC,
            Padding = PaddingMode.PKCS7
        };
        ICryptoTransform transform = aes.CreateEncryptor();
        return Convert.ToBase64String(transform.TransformFinalBlock(sourceBytes, 0, sourceBytes.Length));
    }

    /// <summary>
    /// 解密
    /// </summary>
    /// <param name="encryptData"></param>
    /// <returns></returns>
    public string Decrypt(string encryptData)
    {
        var encryptBytes = Convert.FromBase64String(encryptData);
        var aes = new RijndaelManaged
        {
            Key = Encoding.UTF8.GetBytes(Innerkey),
            IV = Encoding.UTF8.GetBytes(Inneriv),
            Mode = CipherMode.CBC,
            Padding = PaddingMode.PKCS7
        };
        ICryptoTransform transform = aes.CreateDecryptor();
        return Encoding.UTF8.GetString(transform.TransformFinalBlock(encryptBytes, 0, encryptBytes.Length));
    }
}