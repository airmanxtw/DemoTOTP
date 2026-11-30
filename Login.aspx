<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="DemoTOTP.Login" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
<meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>系統登入</title>
    <style type="text/css">
        * {
            box-sizing: border-box;
        }

        body {
            min-height: 100vh;
            margin: 0;
            font-family: "Microsoft JhengHei", "Segoe UI", sans-serif;
            color: #1f2937;
            background: linear-gradient(135deg, #e0e7ff 0%, #f8fafc 48%, #dbeafe 100%);
        }

        .login-page {
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 24px;
        }

        .login-card {
            width: 100%;
            max-width: 420px;
            padding: 40px;
            border: 1px solid rgba(255, 255, 255, .75);
            border-radius: 20px;
            background: rgba(255, 255, 255, .94);
            box-shadow: 0 24px 60px rgba(30, 64, 175, .16);
        }

        .login-title {
            margin: 0 0 8px;
            color: #172554;
            font-size: 30px;
            text-align: center;
        }

        .login-subtitle {
            margin: 0 0 30px;
            color: #64748b;
            text-align: center;
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-label {
            display: block;
            margin-bottom: 8px;
            color: #334155;
            font-size: 15px;
            font-weight: 700;
        }

        .form-control {
            width: 100%;
            height: 48px;
            padding: 0 14px;
            border: 1px solid #cbd5e1;
            border-radius: 10px;
            background: #fff;
            color: #0f172a;
            font-size: 16px;
            outline: none;
            transition: border-color .2s, box-shadow .2s;
        }

        .form-control:focus {
            border-color: #2563eb;
            box-shadow: 0 0 0 4px rgba(37, 99, 235, .12);
        }

        .login-button {
            width: 100%;
            height: 50px;
            margin-top: 6px;
            border: 0;
            border-radius: 10px;
            color: #fff;
            background: linear-gradient(135deg, #2563eb, #1d4ed8);
            box-shadow: 0 10px 22px rgba(37, 99, 235, .24);
            cursor: pointer;
            font-size: 16px;
            font-weight: 700;
            transition: transform .2s, box-shadow .2s;
        }

        .login-button:hover {
            transform: translateY(-1px);
            box-shadow: 0 13px 28px rgba(37, 99, 235, .3);
        }

        .totp-card {
            width: calc(100% - 48px);
            max-width: 920px;
            margin: 40px auto;
            padding: 40px;
            border: 1px solid rgba(255, 255, 255, .8);
            border-radius: 20px;
            background: rgba(255, 255, 255, .96);
            box-shadow: 0 24px 60px rgba(30, 64, 175, .16);
            line-height: 1.75;
        }

        .totp-card h2 {
            margin: 0 0 18px;
            padding-bottom: 14px;
            border-bottom: 1px solid #e2e8f0;
            color: #172554;
            font-size: 28px;
        }

        .totp-card h3 {
            margin: 24px 0 8px !important;
            color: #1d4ed8;
            font-size: 19px;
        }

        .totp-card li {
            margin-bottom: 7px;
        }

        .verify-page {
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 24px;
        }

        .verify-card {
            width: 100%;
            max-width: 560px;
            padding: 40px;
            border: 1px solid rgba(255, 255, 255, .8);
            border-radius: 20px;
            background: rgba(255, 255, 255, .96);
            box-shadow: 0 24px 60px rgba(30, 64, 175, .16);
            text-align: center;
        }

        .verify-card h2 {
            margin: 0 0 28px;
            color: #172554;
            font-size: 25px;
            line-height: 1.5;
        }

        .verify-actions {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 12px;
            flex-wrap: wrap;
        }

        .verify-input {
            width: 190px;
            height: 54px;
            padding: 0 14px;
            border: 1px solid #cbd5e1;
            border-radius: 10px;
            color: #0f172a;
            font-size: 28px;
            letter-spacing: 6px;
            text-align: center;
            outline: none;
        }

        .verify-input:focus {
            border-color: #2563eb;
            box-shadow: 0 0 0 4px rgba(37, 99, 235, .12);
        }

        .verify-button {
            height: 54px;
            padding: 0 26px;
            border: 0;
            border-radius: 10px;
            color: #fff;
            background: linear-gradient(135deg, #2563eb, #1d4ed8);
            cursor: pointer;
            font-size: 18px;
            font-weight: 700;
        }

        .verify-message {
            display: block;
            width: 100%;
            margin-top: 8px;
            color: #dc2626;
            font-weight: 700;
        }

        @media (max-width: 480px) {
            .login-card {
                padding: 30px 22px;
            }

            .totp-card {
                width: calc(100% - 32px);
                margin: 16px auto;
                padding: 26px 20px;
            }

            .totp-card h2 {
                font-size: 23px;
            }

            .verify-card {
                padding: 30px 20px;
            }

            .verify-input,
            .verify-button {
                width: 100%;
            }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div>
            
            <asp:MultiView ID="MultiView1" runat="server" ActiveViewIndex="0">
                <asp:View ID="View1" runat="server">
                    <div class="login-page">
                        <asp:Panel ID="LoginPanel" runat="server" CssClass="login-card" DefaultButton="LoginButton">
                            <h1 class="login-title">歡迎回來</h1>
                            <p class="login-subtitle">請輸入帳號與密碼以登入系統</p>

                            <div class="form-group">
                                <asp:Label ID="UserNameLabel" runat="server" AssociatedControlID="UserName" CssClass="form-label" Text="使用者名稱" />
                                <asp:TextBox ID="UserName" runat="server" CssClass="form-control" autocomplete="username" placeholder="請輸入使用者名稱" />
                            </div>

                            <div class="form-group">
                                <asp:Label ID="PassWordLabel" runat="server" AssociatedControlID="PassWord" CssClass="form-label" Text="密碼" />
                                <asp:TextBox ID="PassWord" runat="server" CssClass="form-control" TextMode="Password" autocomplete="current-password" placeholder="請輸入密碼" />
                            </div>

                            <asp:Button ID="LoginButton" runat="server" CssClass="login-button" Text="登入" OnClick="LoginButton_Click" />
                        </asp:Panel>
                    </div>
                </asp:View>
                <asp:View ID="View2" runat="server">
                    <div id="qrcodeDiv" class="totp-card">
                        <h2 style="margin-top:10px">Time-based One-Time Password</h2>
                        <div style="margin-top:20px;text-align:left ">
                            近年來駭客攻擊與釣魚手法層出不窮，即使您的密碼設定得再複雜，一旦在外部網站外洩或遭到竊取，帳號仍有極高風險被盜用。為了全面守護撥款系統的資料安全，強烈建議<strong>會計室人員</strong>帳號啟用 TOTP 動態密碼驗證，<strong>預計2027年3月1日需TOTP動態密碼驗證才能登入系統</strong>。
                        </div>
                        <div style="text-align:left">
                            整個過程只需要約 1 分鐘，請準備好您的手機跟著以下步驟操作設定TOTP驗證：
                            <h3 style="margin:0px;margin-top:10px">步驟 1：在手機下載免費的「驗證器 App」</h3>
                            <div>請打開手機的 App Store (iPhone) 或 Google Play 商店 (Android)，搜尋並下載以下任一款免費 App（擇一即可）：</div>
                            <ul style="margin-top:5px;margin-bottom:5px">
                                <li>
                                    Google Authenticator
                                </li>
                                <li>
                                    Microsoft Authenticator
                                </li>
                            </ul>
                            <div>
                                <strong>
                                    <small style="color:red">
                                        (小提醒：請認明開發者為 Google LLC 或 Microsoft Corporation 的官方正版 App，切勿下載需要付費的廣告軟體。)
                                    </small>                                
                                </strong>                            
                            </div>
                            <h3 style="margin:0px;margin-top:10px">步驟 2：掃描 QR Code 並輸入 6 位數驗證碼</h3>
                            <ol style="margin-top:5px;margin-bottom:5px">
                                <li>打開剛剛下載的驗證器 App，點擊畫面上的 「+」（或「新增帳戶」），選擇 「掃描 QR 圖碼」。</li>
                                <li>用手機鏡頭對準電腦螢幕上的 QR Code 掃描。
                                    <div style="margin-top:5px">
                                        <asp:Image ID="secretImage" runat="server" Width="180px" />
                                        <asp:HiddenField ID="secretHF" runat="server" />
                                    </div>
                                </li>
                                <li>
                                    掃描成功後，App 畫面上會出現一組 6 位數的動態數字（每 30 秒會自動更新一次）。
                                </li>
                                <li>
                                    將這組 6 位數數字輸入回電腦畫面的驗證欄中，點擊「確認」即完成綁定！
                                    <div style="margin-top:5px">
                                        <asp:TextBox ID="TOTPTextBox" runat="server" BorderStyle="Solid" BorderWidth="1px" Font-Size="XX-Large" MaxLength="6" Width="180px"></asp:TextBox>
                                        <span style="margin-left:5px">
                                            <asp:Button ID="TOTPButton" runat="server" BorderStyle="Solid" BorderWidth="1px" Font-Size="XX-Large" Text="確定" OnClick="TOTPButton_Click"  />  
                                            <span style="margin-left:5px">
                                                <asp:Label ID="TOTPMSGLabel" EnableViewState="False" runat="server" Font-Bold="True" Font-Size="X-Large" ForeColor="Red"></asp:Label>
                                            </span>  
                                        </span>                                    
                                    </div>
                                </li>
                            </ol>
                       
                        </div>
                    </div>                
                </asp:View>
                <asp:View ID="View3" runat="server">
                    <div class="verify-page">
                        <div class="verify-card">
                            <h2>請開啟手機上的驗證器 App，並輸入 6 位數驗證碼</h2>
                            <div class="verify-actions">
                                <asp:TextBox ID="TOTPTextBox2" runat="server" CssClass="verify-input" MaxLength="6" inputmode="numeric" autocomplete="one-time-code" />
                                <asp:Button ID="TOTPButton2" runat="server" CssClass="verify-button" Text="確定" OnClick="TOTPButton2_Click" />
                                <asp:Label ID="TOTPMSGLabel2" EnableViewState="False" runat="server" CssClass="verify-message" />
                            </div>
                        </div>
                    </div>
                </asp:View>
            </asp:MultiView>
        </div>
        <asp:HiddenField ID="FirstKeyHiddenField" runat="server" />
        <div style="margin-top:50px">
            <asp:Literal ID="Literal1" runat="server"></asp:Literal>
            <br />
            <asp:Button ID="Button1" runat="server" Text="delete all" OnClick="Button1_Click" />
        </div>
        
    </form>
</body>
</html>
