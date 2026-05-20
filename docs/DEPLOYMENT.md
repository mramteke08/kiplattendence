# Deployment Guide

## AWS EC2

1. Launch an Ubuntu EC2 instance.
2. Open security groups for `22`, `80`, `443`, and your temporary API port `5000`.
3. Install Node.js, MySQL, Nginx, and PM2.

```bash
sudo apt update
sudo apt install -y nginx mysql-server
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt install -y nodejs
sudo npm install -g pm2
```

4. Clone or upload the project, then install dependencies.

```bash
npm install
cp .env.example .env
npm run db:seed
```

5. Start with PM2.

```bash
pm2 start server.js --name kiplpunch-api
pm2 save
pm2 startup
```

6. Configure Nginx reverse proxy.

```bash
sudo cp nginx/kiplpunch.conf /etc/nginx/sites-available/kiplpunch.conf
sudo ln -s /etc/nginx/sites-available/kiplpunch.conf /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

7. Add HTTPS with Certbot.

```bash
sudo apt install -y certbot python3-certbot-nginx
sudo certbot --nginx -d your-domain.com
```

## Docker

```bash
docker compose up --build
```

The API will be available at `http://localhost:5000`.

## Flutter Release

Android:

```bash
cd mobile_app
flutter build apk --release --dart-define=API_BASE_URL=https://your-domain.com/api
```

iOS:

```bash
cd mobile_app
flutter build ios --release --dart-define=API_BASE_URL=https://your-domain.com/api
```
