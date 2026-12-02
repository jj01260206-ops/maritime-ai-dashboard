# 航港物流 AI 大數據分析平台與教學手冊

本專案專為「航運行政人員 AI 初學者」設計，展示如何運用 AI Agent（如 Gemini / Codex）針對航港物流多工作表 Excel 資料進行關聯分析，並建置具備參數可調控功能的互動式數位儀表板。

## 專案檔案清單
- `index.htm`：示範案例互動式數位儀表板（海宇航運 Q2 亞太航線營運診斷，對應 `demo.xlsx`）
- `demo.xlsx`：示範案例 Excel 關聯式資料檔（4 張工作表，合計 172 筆資料）
- `index2.html`：練習案例互動式數位儀表板（高港冷鏈特種物流中心，對應 `ex.xlsx`）
- `ex.xlsx`：練習案例 Excel 關聯式資料檔（4 張工作表，合計 308 筆資料）
- `run.bat`：Windows 11 自動啟動與關閉網站腳本（支援 CMD 與 PowerShell）
- `server.js` / `server.ps1`：本地靜態網頁伺服器（優先使用 Node.js，無 Node.js 時自動切換至 PowerShell 內建伺服器）
- `航港物流AI大數據分析教學手冊.docx`：完整教學文件（含封面、章節目錄、圖表目錄、頁碼、提示詞框線區塊與實測截圖）

## 本機快速啟動
在專案目錄下執行（CMD 或 PowerShell 皆可）：
```powershell
.\run.bat start
```
關閉伺服器：
```powershell
.\run.bat stop
```
