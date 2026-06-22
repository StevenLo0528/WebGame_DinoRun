# WebGame_DinoRun

LÖVE2D 製作的橫向跑酷遊戲，靈感來自 Chrome 內建的 Dinosaur Game。

## 玩法

- 遊戲開始後角色會自動向右奔跑
- 按下 **SPACE**、**↑（上鍵）**，或**滑鼠左鍵點擊**畫面，即可跳躍
- 撞到地面的箱子或空中飛過的鳥就會死亡，畫面顯示 GAME OVER
- 分數隨時間持續累積，分數越高，地板與障礙物的移動速度也會越快
- 在 START / GAME OVER 畫面按下同樣的按鍵（SPACE/↑/滑鼠左鍵）即可開始或重新開始遊戲

## 在瀏覽器中執行

專案已內建編譯好的網頁版本於 `build/web/`，本機沒有安裝 Node.js 也可以用任何靜態伺服器啟動，例如：

```bash
# 方式一：使用 npx serve（需要安裝 Node.js）
npx serve build/web

# 方式二：使用 Python 內建的伺服器
cd build/web
python -m http.server 8000
```

啟動後，在瀏覽器打開終端機顯示的網址（通常是 `http://localhost:3000` 或 `http://localhost:8000`），即可開始遊玩。

> 網頁版由 [`love.js`](https://github.com/Davidobot/love.js) 將 `game.love` 編譯為 WebAssembly + Canvas 執行，純前端靜態檔案即可運作，不需要後端伺服器邏輯。

## 在桌面執行（LÖVE2D）

1. 安裝 [LÖVE 11.x](https://love2d.org/)
2. 在專案根目錄執行：
   ```bash
   love .
   ```
   或直接執行已打包好的 `game.love`：
   ```bash
   love game.love
   ```

## 重新打包

若修改了程式碼或素材，需要重新產生 `game.love` 與網頁版本：

```bash
# 重新打包 game.love（需要 zip 或 7z）
bash build.sh   # Linux/Mac
build.bat       # Windows

# 重新編譯網頁版本（需要 Node.js）
npx love.js game.love build/web -t WebGame_DinoRun -c
```

## 專案結構

- `main.lua` / `conf.lua`：LÖVE2D 啟動進入點與視窗設定
- `src/systems/`：遊戲邏輯（玩家、障礙物、地圖、分數、音效、渲染等）
- `src/data/`：可調整的數值與素材路徑映射表
- `assets/raw/`：原始素材（角色、地圖磚塊、鳥、音效）
- `build/web/`：編譯好的網頁版本
