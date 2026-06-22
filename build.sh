#!/bin/bash
echo "=== LOVE2D Runner Build Script ==="
echo

echo "1. Creating .love file..."
rm -f game.love

zip -r game.love . -x ".git/*" -x ".claude/*" -x "build/*" -x "*.bat" -x "*.sh"

if [ -f game.love ]; then
  echo ".love file created successfully"
else
  echo "Failed to create .love file"
  exit 1
fi

echo
echo "2. Copying .love into web build..."
mkdir -p build/web
cp game.love build/web/game.love

echo
echo "3. Web build ready in build/web/"
echo "   (requires love.js runtime files alongside build/web/index.html - see love2d.org/wiki/love.js)"
echo
echo "To deploy web version:"
echo "  - Copy build/web/ contents to web server"
echo "  - Or use: npx serve build/web"
echo
echo "Build complete!"
