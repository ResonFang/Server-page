#!/bin/bash
set -e

server="hkproxy"

cd ~/Documents/Server-page

echo "===== 1. 在本地安装前端依赖 ====="
npm ci

echo "===== 2. 在本地构建前端 ====="
NEXT_PUBLIC_API_BASE_URL='' npm run build

echo "===== 3. 更新服务器代码和后端依赖 ====="
ssh "$server" '
  cd ~/Server-page &&
  git pull --ff-only origin main &&
  backend/.venv/bin/python -m pip install -r backend/requirements.txt
'

echo "===== 4. 上传前端静态文件 ====="
rsync -avz --delete out/ "$server:Server-page/out/"

echo "===== 5. 发布网页 ====="
ssh -t "$server" '
  sudo cp -a ~/Server-page/out/. /var/www/zero-to-tech/ &&
  sudo systemctl restart zero-backend &&
  sudo systemctl is-active zero-backend
'

echo "===== 6. 部署完成 ====="
echo "网站地址：https://2026043.xyz"
