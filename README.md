# DemoTOTP

這是一個以 **ASP.NET Web Forms / .NET Framework 4.8.1** 建立的 TOTP（Time-based One-Time Password）示範系統。系統展示使用者登入後，如何完成驗證器 App 綁定、掃描 QR Code，以及在後續登入時驗證 6 位數動態密碼。

> 本專案目前屬於教學與概念驗證用途。帳號密碼、AES 金鑰與初始化向量仍寫在原始碼中，不應直接作為正式環境的安全實作。

## 主要功能

- 使用者名稱與密碼登入
- 為尚未綁定 TOTP 的使用者建立隨機密鑰
- 產生符合 `otpauth://` 格式的 QR Code
- 支援 Google Authenticator、Microsoft Authenticator 等驗證器 App
- 驗證 6 位數 TOTP 動態密碼
- 使用 SQLite 儲存使用者與 TOTP 密鑰
- 使用 ASP.NET Forms Authentication 維持登入狀態

## 使用技術

| 項目 | 技術或套件 |
| --- | --- |
| Web 框架 | ASP.NET Web Forms |
| 目標框架 | .NET Framework 4.8.1 |
| TOTP | Otp.NET 1.4.1 |
| QR Code | QRCoder 1.9.0 |
| 資料存取 | Dapper 2.1.100 |
| 資料庫 | SQLite 3 |
| 驗證狀態 | ASP.NET Forms Authentication |
| 密鑰暫存加密 | AES-256-CBC / PKCS7 |

## 專案結構

```text
DemoTOTP/
├─ Api/
│  ├─ AESCryptoProvider.cs   # AES 加密與解密
│  └─ DataSource.cs          # SQLite 資料存取
├─ App_Data/
│  └─ totpsecret.db          # TOTP 密鑰資料庫
├─ Models/
│  └─ SecretModel.cs         # 使用者密鑰資料模型
├─ Login.aspx                # 登入、首次綁定及 TOTP 驗證畫面
├─ Login.aspx.cs             # 登入與 TOTP 流程
├─ qrcode.ashx               # QR Code HTTP Handler
├─ qrcode.ashx.cs            # otpauth URI 與 QR Code 產生邏輯
├─ Default.aspx              # 登入成功後的預設頁面
├─ Web.config                # Forms Authentication 與應用程式設定
└─ packages.config           # NuGet 套件清單
```

## TOTP 是什麼？

TOTP 是依據「共享密鑰」與「目前時間」計算的一次性密碼。伺服器與使用者手機上的驗證器 App 持有相同密鑰，因此雙方可以在相同時間區段產生相同的驗證碼。

本專案採用的 TOTP 參數如下：

| 參數 | 設定 |
| --- | --- |
| 演算法 | SHA-1 |
| 驗證碼長度 | 6 位數 |
| 更新週期 | 30 秒 |
| 密鑰格式 | Base32 |
| 驗證容許範圍 | 前後各一個時間區段（約 ±30 秒） |

QR Code 中使用的 URI 格式：

```text
otpauth://totp/{帳戶標籤}?secret={Base32密鑰}&issuer={系統名稱}&algorithm=SHA1&digits=6&period=30
```

## 系統整體流程

```mermaid
flowchart TD
	A[開啟受保護頁面] --> B{是否已通過 Forms Authentication?}
	B -- 否 --> C[導向 Login.aspx]
	B -- 是 --> Z[進入 Default.aspx]
	C --> D[輸入使用者名稱與密碼]
	D --> E{帳號密碼正確?}
	E -- 否 --> F[登入失敗]
	E -- 是 --> G[從 SQLite 查詢使用者的 TOTP 密鑰]
	G --> H{是否已有 TOTP 密鑰?}
	H -- 否 --> I[進入首次綁定流程]
	H -- 是 --> J[進入 TOTP 驗證流程]
	I --> K[產生密鑰與 QR Code]
	K --> L[使用驗證器 App 掃描並輸入驗證碼]
	L --> M{驗證碼正確?}
	M -- 否 --> L
	M -- 是 --> N[將密鑰寫入 SQLite]
	N --> O[建立 Forms Authentication Cookie]
	J --> P[輸入驗證器 App 顯示的驗證碼]
	P --> Q{驗證碼正確?}
	Q -- 否 --> P
	Q -- 是 --> O
	O --> Z
```

## 首次綁定流程

當使用者通過帳號密碼驗證，但 SQLite 中尚未存在該使用者的 TOTP 密鑰時，系統會執行以下步驟：

1. `LoginButton_Click` 使用 `KeyGeneration.GenerateRandomKey(20)` 建立 20 bytes 隨機密鑰。
2. 使用 `Base32Encoding.ToString` 將密鑰轉成驗證器 App 可使用的 Base32 字串。
3. 使用 `AESCryptoProvider.Encrypt` 暫時加密 Base32 密鑰。
4. 將加密值存入 `FirstKeyHiddenField`，並傳給 `qrcode.ashx`。
5. `qrcode.ashx` 解密密鑰並組合 `otpauth://` URI。
6. QRCoder 將 URI 轉成 PNG QR Code，顯示於頁面上。
7. 使用者以驗證器 App 掃描 QR Code，再輸入 App 顯示的 6 位數驗證碼。
8. `TOTPButton_Click` 驗證動態密碼。
9. 驗證成功後，使用者與 Base32 密鑰會寫入 SQLite，並建立登入狀態。

```mermaid
sequenceDiagram
	actor User as 使用者
	participant Login as Login.aspx
	participant OtpNet as Otp.NET
	participant QR as qrcode.ashx
	participant App as 驗證器 App
	participant DB as SQLite

	User->>Login: 輸入帳號與密碼
	Login->>DB: GetSecret(userId)
	DB-->>Login: 找不到密鑰
	Login->>OtpNet: GenerateRandomKey(20)
	OtpNet-->>Login: 隨機密鑰
	Login->>Login: Base32 編碼並暫時加密
	Login->>QR: 請求 QR Code（加密密鑰、使用者 ID）
	QR->>QR: 解密並建立 otpauth URI
	QR-->>Login: PNG QR Code
	Login-->>User: 顯示 QR Code
	User->>App: 掃描 QR Code
	App-->>User: 顯示 6 位數驗證碼
	User->>Login: 輸入驗證碼
	Login->>OtpNet: VerifyTotp(code)
	OtpNet-->>Login: 驗證成功
	Login->>DB: CreateUser(userId, secret)
	Login-->>User: 登入並導向 Default.aspx
```

## 已綁定使用者的登入流程

1. 使用者輸入帳號與密碼。
2. `DataSource.GetSecret` 從 SQLite 取得 Base32 TOTP 密鑰。
3. 系統顯示 6 位數 TOTP 驗證畫面。
4. 使用者輸入驗證器 App 當下顯示的驗證碼。
5. `TOTPButton2_Click` 使用 `Totp.VerifyTotp` 驗證。
6. 驗證成功後，呼叫 `FormsAuthentication.RedirectFromLoginPage` 建立驗證 Cookie 並導向原始頁面或 `Default.aspx`。

```mermaid
sequenceDiagram
	actor User as 使用者
	participant Login as Login.aspx
	participant DB as SQLite
	participant App as 驗證器 App
	participant OtpNet as Otp.NET
	participant Forms as Forms Authentication

	User->>Login: 輸入帳號與密碼
	Login->>DB: GetSecret(userId)
	DB-->>Login: 回傳既有密鑰
	Login-->>User: 顯示 TOTP 驗證畫面
	App-->>User: 顯示 6 位數驗證碼
	User->>Login: 輸入驗證碼
	Login->>OtpNet: VerifyTotp(code, window ±1)
	alt 驗證成功
		OtpNet-->>Login: true
		Login->>Forms: RedirectFromLoginPage
		Forms-->>User: 導向受保護頁面
	else 驗證失敗
		OtpNet-->>Login: false
		Login-->>User: 顯示 Invalid TOTP code
	end
```

## 資料儲存

資料庫檔案位於：

```text
App_Data/totpsecret.db
```

`DataSource` 會存取 `secret` 資料表，使用的主要欄位如下：

| 欄位 | 用途 |
| --- | --- |
| `userid` | 使用者識別碼 |
| `secret` | Base32 格式的 TOTP 共享密鑰 |

概念上的資料表結構如下；現有專案已包含 SQLite 資料庫檔案：

```sql
CREATE TABLE secret (
	userid TEXT NOT NULL,
	secret TEXT NOT NULL
);
```

## 建置與執行

### 必要環境

- Windows
- Visual Studio 2022 或更新版本，並安裝 **ASP.NET 與網頁程式開發** 工作負載
- .NET Framework 4.8.1 Developer Pack
- IIS Express
- NuGet 套件還原功能
- 手機上的 Google Authenticator、Microsoft Authenticator 或其他相容 TOTP App

### 執行步驟

1. 使用 Visual Studio 開啟 `DemoTOTP.slnx`。
2. 還原 `packages.config` 中的 NuGet 套件。
3. 確認 `App_Data/totpsecret.db` 存在，且執行網站的帳號具有讀寫權限。
4. 將 `DemoTOTP` 設為啟始專案。
5. 執行建置。
6. 使用 IIS Express 啟動網站。
7. 瀏覽 `Login.aspx` 並完成登入及 TOTP 綁定。

專案目前的 IIS Express SSL 開發網址為：

```text
https://localhost:44358/
```

### Demo 登入資料

目前 `Login.aspx.cs` 內的示範帳密為：

```text
使用者名稱：airmanx
密碼：123456
```

這些資料只適合本機 Demo。正式環境必須改用既有身分驗證服務、資料庫帳號、Active Directory、OpenID Connect 或其他安全的帳號驗證方式。

## Forms Authentication

`Web.config` 使用 Forms Authentication：

- 未登入使用者預設不可存取受保護頁面。
- `Login.aspx` 與 `qrcode.ashx` 允許匿名存取。
- 登入成功後預設導向 `Default.aspx`。
- 驗證逾時設定為 40 分鐘。
- `Default.aspx` 的登出按鈕會呼叫 `FormsAuthentication.SignOut()`，再導回登入頁。

## 重要安全注意事項

目前實作適合展示流程，但正式上線前至少應處理以下事項：

1. **移除硬編碼帳密**  
   `Login.aspx.cs` 中的帳號與密碼應改由安全的身分來源驗證，密碼必須使用適當的密碼雜湊演算法保存。

2. **不要把 AES 金鑰與 IV 寫在原始碼**  
   `AESCryptoProvider.cs` 目前將金鑰及 IV 寫死。應改用 Windows DPAPI、憑證、環境變數或集中式祕密管理服務。

3. **不要重複使用固定 IV**  
   AES-CBC 應在每次加密時產生新的隨機 IV，並將 IV 與密文一起保存；此外應使用具完整性驗證的加密設計，避免密文遭竄改。

4. **資料庫目前保存可直接使用的 TOTP 密鑰**  
   TOTP 驗證需要取得原始共享密鑰，因此不能只做單向雜湊；正式環境應在資料庫欄位層級加密，並限制資料庫及金鑰存取權限。

5. **不要將密鑰放在 URL Query String**  
   即使目前傳遞的是加密值，Query String 仍可能出現在瀏覽器歷程、伺服器記錄或監控系統。建議改以伺服器端 Session、短期一次性識別碼或其他安全通道傳遞。

6. **限制 QR Code Handler 的存取**  
   `qrcode.ashx` 目前允許匿名呼叫。正式環境應要求已通過第一階段身分驗證、加入防重放機制，並限制 QR Code 的有效時間與使用次數。

7. **保護管理與除錯功能**  
   顯示所有使用者密鑰及刪除全部使用者的功能只適合開發測試，正式環境應完全移除或限定管理員使用。

8. **強制使用 HTTPS**  
   登入、QR Code 及 TOTP 驗證全程都必須透過 HTTPS，驗證 Cookie 亦應設定 `Secure`、`HttpOnly` 與適當的 `SameSite` 屬性。

9. **加入嘗試次數限制與稽核**  
   對帳密及 TOTP 失敗應實作速率限制、暫時鎖定、事件記錄及異常告警，避免暴力嘗試。

10. **確保系統時間同步**  
	TOTP 依賴時間。Web 伺服器與手機時間應自動同步；正式環境伺服器建議使用可靠的 NTP 來源。

## 常見問題

### 驗證碼一直失敗

- 確認手機已啟用自動設定日期與時間。
- 確認伺服器時間與標準時間同步。
- 等待下一組 6 位數驗證碼後重試。
- 確認使用者掃描的是目前帳號最新產生的 QR Code。
- 確認資料庫中的密鑰未被更換或損毀。

### QR Code 無法顯示

- 確認 `qrcode.ashx` 可被應用程式存取。
- 確認 QRCoder 套件已成功還原。
- 確認 AES 金鑰與 IV 未在流程中途更換。
- 確認傳入的加密密鑰仍可由 `AESCryptoProvider` 解密。

### SQLite 發生寫入錯誤

- 確認 `App_Data/totpsecret.db` 存在。
- 確認 IIS Express 或 IIS Application Pool 身分對 `App_Data` 具有讀寫權限。
- 確認 SQLite 原生元件已隨 NuGet 套件正確部署。

## 後續改善方向

- 將帳密驗證抽換為正式身分驗證服務
- 將 TOTP 密鑰加密後再寫入資料庫
- 每次加密產生獨立 IV，並加入密文完整性驗證
- 以伺服器端暫存取代 HiddenField 與 Query String 中的敏感資料
- 加入備援碼、重設 TOTP 與遺失裝置處理流程
- 加入登入失敗限制、稽核記錄與安全事件告警
- 移除測試用的密鑰顯示及全部刪除功能
- 為 TOTP 綁定與登入流程加入自動化測試

## 授權與用途

此專案為 TOTP 流程示範。部署至正式環境前，請依組織的資安政策、個資規範及風險評估完成安全強化與程式碼審查。
