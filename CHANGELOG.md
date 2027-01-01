# 版本紀錄

## 1.0.0

首次正式版的玩法與操作請見[作者的功能介紹](release_notes/v1.0.0.md)。下載與更新步驟請見 [README](README.md#玩家下載與更新)。

### 角色互動

- 桌寵被滑鼠點醒或被合唱吵醒時，都會播放低心情的起床動作，實際心情分數維持不變。自然醒來時仍依當下心情選擇動作。

### 相容性與建置

- 程式版本改為 `1.0.0`。新增更新器測試，確認使用 `0.11.0-beta` 的玩家能選到正式版。
- Windows 和 macOS 的建置與 CI 改用 Python 3.13 與 PyInstaller 6.22.3。圖示工具改用既有的 PyQt6，兩個平台都不再需要安裝 Pillow。Windows 使用 PyQt6 6.12.2 和 pynput 1.8.2，macOS 保留 PyQt6 6.10.2。
- Windows 建置會隔離舊工作區的 Python 套件。兩個平台的角色資料只封裝動畫 GIF 和執行時使用的 JSON，排除編輯用試算表及其暫存檔。

### 文件

- 新增[素材來源調查](docs/asset_provenance/TANUKI_ANIMATION_ORIGINS_ZH_TW.md)與[生成式 AI 使用說明](README.md#生成式-ai-使用說明)。素材的使用限制請見[授權聲明](ASSET_NOTICE.md)。

## 早期測試版

各版說明保存在 [release_notes](release_notes/)，包含 [v0.11.0-beta](release_notes/v0.11.0-beta.md)。
