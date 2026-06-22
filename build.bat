@echo off
echo === LOVE2D Runner Build Script ===
echo.

echo 1. Creating .love file...
if exist game.love del game.love

zip -r game.love . -x ".git/*" -x ".claude/*" -x "build/*" -x "*.bat" -x "*.sh"

if exist game.love (
  echo .love file created successfully
) else (
  echo Failed to create .love file
  exit /b 1
)

echo.
echo 2. Copying .love into web build...
if not exist build\web mkdir build\web
copy /Y game.love build\web\game.love

echo.
echo 3. Web build ready in build\web\
echo    (requires love.js runtime files alongside build\web\index.html - see love2d.org/wiki/love.js)
echo.
echo To deploy web version:
echo   - Copy build\web\ contents to web server
echo   - Or use: npx serve build/web
echo.
echo Build complete!
pause
