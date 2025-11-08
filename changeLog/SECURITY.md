# 安全配置指南

## ⚠️ 上线前必读

本文档说明了在生产环境部署 LdapAuth 之前必须完成的安全配置。

## 🔐 必须修改的配置

### 1. JWT 密钥 (高危)

**当前状态**: 使用了硬编码的默认密钥  
**风险**: 攻击者可以伪造 JWT Token，绕过身份验证  
**修改方法**:

```bash
# 生成新的JWT密钥
export JWT_SECRET=$(openssl rand -base64 256 | tr -d '\n')
export JWT_REFRESH_SECRET=$(openssl rand -base64 256 | tr -d '\n')

# 在启动应用时传入
java -jar ldapauth-mgt-boot.jar \
  -DJWT_SECRET="$JWT_SECRET" \
  -DJWT_REFRESH_SECRET="$JWT_REFRESH_SECRET"
```

### 2. MinIO 存储凭证 (高危)

**当前状态**: 开发环境使用默认凭证  
**风险**: 文件存储可能被未授权访问  
**修改方法**:

```bash
# 设置强密码
export MINIO_ENDPOINT="https://minio.your-domain.com"
export MINIO_ACCESSKEY="your-secure-access-key"  # 至少20位
export MINIO_SECRETKEY="your-secure-secret-key"  # 至少40位
export MINIO_BUCKETNAME="ldapauth-prod"
```

### 3. 数据库密码 (高危)

**当前状态**: 开发环境使用弱密码 `123456`  
**风险**: 数据库可能被入侵  
**修改方法**:

```bash
export DATABASE_HOST="your-db-host"
export DATABASE_PORT="3306"
export DATABASE_NAME="ldapauth"
export DATABASE_USER="ldapauth_user"
export DATABASE_PWD="your-strong-password"  # 至少16位，包含大小写字母、数字、特殊字符
```

### 4. Redis 密码 (中危)

**当前状态**: 开发环境使用弱密码或无密码  
**风险**: 缓存数据可能被窃取  
**修改方法**:

```bash
export REDIS_HOST="your-redis-host"
export REDIS_PORT="6379"
export REDIS_PASSWORD="your-strong-redis-password"
```

## 📋 生产环境配置清单

### 启动前检查

- [ ] 已生成新的 JWT 密钥
- [ ] 已修改 MinIO 访问凭证
- [ ] 已修改数据库密码（不使用默认的 `123456`）
- [ ] 已配置 Redis 密码
- [ ] 已启用 HTTPS/TLS
- [ ] 已禁用 Swagger UI（`ldapauth.swagger.enable=false`）
- [ ] 已配置防火墙规则
- [ ] 已设置文件上传大小限制

### 网络安全

```bash
# 防火墙配置示例（仅开放必要端口）
# 允许HTTPS
ufw allow 443/tcp
# 允许应用端口（如果需要）
ufw allow 6501/tcp
# 拒绝其他入站连接
ufw default deny incoming
ufw default allow outgoing
ufw enable
```

### 配置文件安全

```bash
# 生产环境配置文件权限设置
chmod 600 application-prod.properties
chown ldapauth:ldapauth application-prod.properties

# 确保敏感文件不被提交到版本控制
echo "application-prod.properties" >> .gitignore
echo "*.key" >> .gitignore
echo "*.pem" >> .gitignore
```

## 🚀 推荐的启动方式

### 使用环境变量（推荐）

```bash
#!/bin/bash
# start-ldapauth.sh

# 加载环境变量（从安全的位置）
source /etc/ldapauth/env.conf

# 启动应用
java -jar ldapauth-mgt-boot.jar \
  --spring.profiles.active=prod \
  -DJWT_SECRET="$JWT_SECRET" \
  -DJWT_REFRESH_SECRET="$JWT_REFRESH_SECRET" \
  -DDATABASE_HOST="$DATABASE_HOST" \
  -DDATABASE_PWD="$DATABASE_PWD" \
  -DREDIS_HOST="$REDIS_HOST" \
  -DREDIS_PASSWORD="$REDIS_PASSWORD" \
  -DMINIO_ENDPOINT="$MINIO_ENDPOINT" \
  -DMINIO_ACCESSKEY="$MINIO_ACCESSKEY" \
  -DMINIO_SECRETKEY="$MINIO_SECRETKEY"
```

### 使用 Docker（推荐）

```yaml
# docker-compose.yml
version: '3.8'

services:
  ldapauth:
    image: ldapauth:latest
    environment:
      - SPRING_PROFILES_ACTIVE=prod
      - JWT_SECRET=${JWT_SECRET}
      - JWT_REFRESH_SECRET=${JWT_REFRESH_SECRET}
      - DATABASE_HOST=mysql
      - DATABASE_PWD=${DATABASE_PWD}
      - REDIS_HOST=redis
      - REDIS_PASSWORD=${REDIS_PASSWORD}
      - MINIO_ENDPOINT=${MINIO_ENDPOINT}
      - MINIO_ACCESSKEY=${MINIO_ACCESSKEY}
      - MINIO_SECRETKEY=${MINIO_SECRETKEY}
    ports:
      - "6501:6501"
    secrets:
      - jwt_secret
      - db_password
    depends_on:
      - mysql
      - redis

secrets:
  jwt_secret:
    external: true
  db_password:
    external: true
```

## 🔍 安全审计

### 定期检查

1. **依赖库漏洞扫描**
   ```bash
   mvn dependency-check:check
   ```

2. **日志审计**
   ```bash
   # 检查异常登录
   grep "Authentication failed" /var/log/ldapauth/ldapauth.log
   
   # 检查可疑访问
   grep "401\|403\|500" /var/log/ldapauth/access.log
   ```

3. **数据库安全**
   ```sql
   -- 检查弱密码账户
   SELECT username FROM users WHERE password_strength < 3;
   
   -- 检查长时间未登录账户
   SELECT username FROM users WHERE last_login < DATE_SUB(NOW(), INTERVAL 90 DAY);
   ```

## 📞 安全问题报告

如发现安全漏洞，请发送邮件至: security@ldapauth.com

**请勿在公开的 Issue 中讨论安全问题！**

## 📚 更多资源

- [Spring Security 最佳实践](https://spring.io/guides/topicals/spring-security-architecture/)
- [OWASP 安全指南](https://owasp.org/www-project-web-security-testing-guide/)
- [MySQL 安全配置](https://dev.mysql.com/doc/refman/8.0/en/security-guidelines.html)

---

最后更新: 2025-11-08
