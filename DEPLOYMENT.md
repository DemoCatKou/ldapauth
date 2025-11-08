# 生产环境部署指南

## 🚀 快速开始

### 1. 环境准备

确保已安装以下软件：
- Java 21+
- MySQL 8.0+
- Redis 6.0+
- MinIO 或其他对象存储

### 2. 配置数据库

```sql
-- 创建数据库
CREATE DATABASE ldapauth CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 创建用户并授权
CREATE USER 'ldapauth'@'localhost' IDENTIFIED BY '你的强密码';
GRANT ALL PRIVILEGES ON ldapauth.* TO 'ldapauth'@'localhost';
FLUSH PRIVILEGES;

-- 导入数据库结构
USE ldapauth;
SOURCE docs/mysql8/sql/1.0.2/ldapauth.sql;
```

### 3. 配置环境变量

```bash
# 复制环境变量模板
cp env.conf.example env.conf

# 编辑配置（修改所有密码和敏感信息）
vim env.conf

# 设置安全权限
chmod 600 env.conf

# 加载环境变量
source env.conf
```

### 4. 配置 MinIO

```bash
# 启动 MinIO
docker run -d \
  -p 9000:9000 \
  -p 9001:9001 \
  --name minio \
  -e "MINIO_ROOT_USER=$MINIO_ACCESSKEY" \
  -e "MINIO_ROOT_PASSWORD=$MINIO_SECRETKEY" \
  -v /data/minio:/data \
  minio/minio server /data --console-address ":9001"

# 创建 bucket
docker exec minio mc mb /data/ldapauth
```

### 5. 启动应用

#### 方式一：直接启动

```bash
# 编译项目
mvn clean package -DskipTests

# 启动应用
java -jar ldapauth-web/target/ldapauth-mgt-boot-1.0.2.jar \
  --spring.profiles.active=prod
```

#### 方式二：使用启动脚本

```bash
# 创建启动脚本
cat > start.sh << 'EOF'
#!/bin/bash
cd /opt/ldapauth
source env.conf
nohup java -jar ldapauth-mgt-boot-1.0.2.jar \
  --spring.profiles.active=prod \
  > logs/ldapauth.log 2>&1 &
echo $! > ldapauth.pid
echo "LdapAuth 已启动，PID: $(cat ldapauth.pid)"
EOF

chmod +x start.sh
./start.sh
```

#### 方式三：使用 systemd

```bash
# 创建 systemd 服务文件
sudo tee /etc/systemd/system/ldapauth.service > /dev/null << 'EOF'
[Unit]
Description=LdapAuth Service
After=network.target mysql.service redis.service

[Service]
Type=simple
User=ldapauth
WorkingDirectory=/opt/ldapauth
EnvironmentFile=/opt/ldapauth/env.conf
ExecStart=/usr/bin/java -jar /opt/ldapauth/ldapauth-mgt-boot-1.0.2.jar --spring.profiles.active=prod
SuccessExitStatus=143
TimeoutStopSec=10
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

# 启动服务
sudo systemctl daemon-reload
sudo systemctl enable ldapauth
sudo systemctl start ldapauth
sudo systemctl status ldapauth
```

### 6. 配置 Nginx 反向代理

```nginx
# /etc/nginx/sites-available/ldapauth
upstream ldapauth_backend {
    server 127.0.0.1:6501;
}

server {
    listen 80;
    server_name sso.your-domain.com;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name sso.your-domain.com;

    ssl_certificate /etc/nginx/ssl/your-domain.crt;
    ssl_certificate_key /etc/nginx/ssl/your-domain.key;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;

    client_max_body_size 10M;

    location / {
        proxy_pass http://ldapauth_backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    # 健康检查
    location /actuator/health {
        proxy_pass http://ldapauth_backend;
        access_log off;
    }
}
```

启用配置：
```bash
sudo ln -s /etc/nginx/sites-available/ldapauth /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

### 7. 验证部署

```bash
# 检查应用状态
curl http://localhost:6501/actuator/health

# 查看日志
tail -f /var/log/ldapauth/ldapauth.log

# 访问管理界面
# https://sso.your-domain.com
```

## 🔐 安全加固

### 1. 防火墙配置

```bash
# 使用 ufw
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 22/tcp  # SSH
sudo ufw default deny incoming
sudo ufw enable

# 或使用 firewalld
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --permanent --add-service=https
sudo firewall-cmd --permanent --add-service=ssh
sudo firewall-cmd --reload
```

### 2. 数据库安全

```sql
-- 限制数据库用户权限
REVOKE ALL PRIVILEGES ON *.* FROM 'ldapauth'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON ldapauth.* TO 'ldapauth'@'localhost';
FLUSH PRIVILEGES;

-- 启用审计日志
SET GLOBAL general_log = 'ON';
SET GLOBAL log_output = 'TABLE';
```

### 3. Redis 安全

```bash
# 编辑 redis.conf
sudo vim /etc/redis/redis.conf

# 添加以下配置：
bind 127.0.0.1
requirepass "你的强密码"
protected-mode yes
maxmemory 256mb
maxmemory-policy allkeys-lru
```

### 4. 备份策略

```bash
# 创建备份脚本
cat > /opt/ldapauth/backup.sh << 'EOF'
#!/bin/bash
BACKUP_DIR=/backup/ldapauth
DATE=$(date +%Y%m%d_%H%M%S)

# 备份数据库
mysqldump -u ldapauth -p'密码' ldapauth | gzip > $BACKUP_DIR/db_$DATE.sql.gz

# 备份配置文件
tar -czf $BACKUP_DIR/config_$DATE.tar.gz /opt/ldapauth/*.conf /opt/ldapauth/*.properties

# 删除7天前的备份
find $BACKUP_DIR -type f -mtime +7 -delete

echo "备份完成: $DATE"
EOF

chmod +x /opt/ldapauth/backup.sh

# 添加到 crontab（每天凌晨2点执行）
echo "0 2 * * * /opt/ldapauth/backup.sh" | crontab -
```

## 📊 监控与日志

### 1. 日志配置

在 `application-prod.properties` 中配置：

```properties
# 日志级别
logging.level.root=INFO
logging.level.com.ldapauth=INFO

# 日志文件
logging.file.path=/var/log/ldapauth
logging.file.name=${logging.file.path}/ldapauth.log

# 日志轮转
logging.logback.rollingpolicy.max-file-size=100MB
logging.logback.rollingpolicy.max-history=30
logging.logback.rollingpolicy.total-size-cap=3GB
```

### 2. 健康检查

```bash
# 添加健康检查脚本
cat > /opt/ldapauth/healthcheck.sh << 'EOF'
#!/bin/bash
HEALTH_URL="http://localhost:6501/actuator/health"
RESPONSE=$(curl -s $HEALTH_URL)

if [[ $RESPONSE == *"UP"* ]]; then
    echo "✅ LdapAuth 运行正常"
    exit 0
else
    echo "❌ LdapAuth 异常: $RESPONSE"
    # 发送告警（可集成邮件、短信等）
    exit 1
fi
EOF

chmod +x /opt/ldapauth/healthcheck.sh

# 添加到 crontab（每5分钟检查一次）
echo "*/5 * * * * /opt/ldapauth/healthcheck.sh" | crontab -
```

## 🔄 更新与维护

### 更新应用

```bash
# 1. 备份当前版本
cp ldapauth-mgt-boot-1.0.2.jar ldapauth-mgt-boot-1.0.2.jar.backup

# 2. 停止应用
sudo systemctl stop ldapauth

# 3. 替换新版本
mv ldapauth-mgt-boot-new.jar ldapauth-mgt-boot-1.0.2.jar

# 4. 启动应用
sudo systemctl start ldapauth

# 5. 验证
sudo systemctl status ldapauth
tail -f /var/log/ldapauth/ldapauth.log
```

## 🐛 故障排查

### 应用无法启动

```bash
# 查看日志
tail -100 /var/log/ldapauth/ldapauth.log

# 检查端口占用
sudo netstat -tulpn | grep 6501

# 检查 Java 进程
ps aux | grep ldapauth
```

### 数据库连接失败

```bash
# 测试数据库连接
mysql -h 127.0.0.1 -u ldapauth -p -e "USE ldapauth; SHOW TABLES;"

# 检查数据库状态
sudo systemctl status mysql
```

### Redis 连接失败

```bash
# 测试 Redis 连接
redis-cli -h 127.0.0.1 -p 6379 -a "密码" PING

# 检查 Redis 状态
sudo systemctl status redis
```

## 📝 常见问题

**Q: 如何重置管理员密码？**

```sql
-- 连接数据库
mysql -u ldapauth -p ldapauth

-- 重置密码（BCrypt加密的"Admin@123"）
UPDATE users SET password = '$2a$10$5X8w.YvOGrfGXcL3Yd.GxOV1J1C7e.GrKfU6nR4ld4gP.wQ7V6K5G' 
WHERE username = 'admin';
```

**Q: 如何更改应用端口？**

修改 `application-prod.properties`:
```properties
server.port=8080
```

**Q: 如何启用HTTPS？**

```properties
server.ssl.enabled=true
server.ssl.key-store=classpath:keystore.p12
server.ssl.key-store-password=your-password
server.ssl.key-store-type=PKCS12
```

---

需要帮助？请访问: https://ldapauth.com/docs
