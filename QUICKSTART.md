# LdapAuth 快速启动指南

## 📋 前置要求

- Java 21+
- MySQL 8.0+ （已创建 ldapauth 数据库）
- Redis 6.0+ （可选）
- MinIO 或其他对象存储服务

## 🚀 快速启动

### 1. 配置环境变量

环境变量文件已创建并包含自动生成的 JWT 密钥：

```bash
# 查看环境变量配置
cat env.conf

# 根据实际情况修改配置
vim env.conf
```

**重要配置项：**
- `DATABASE_HOST`, `DATABASE_PORT`, `DATABASE_NAME` - 数据库配置
- `DATABASE_USER`, `DATABASE_PWD` - 数据库用户名和密码
- `REDIS_HOST`, `REDIS_PORT`, `REDIS_PASSWORD` - Redis 配置
- `MINIO_ENDPOINT`, `MINIO_ACCESSKEY`, `MINIO_SECRETKEY` - MinIO 配置
- `JWT_SECRET`, `JWT_REFRESH_SECRET` - JWT 密钥（已自动生成）

### 2. 启动 MySQL 数据库

确保 MySQL 已启动并导入数据库结构：

```bash
# 启动 MySQL（如果未启动）
mysql.server start

# 导入数据库
mysql -u root -p < docs/mysql8/sql/1.0.2/ldapauth.sql
```

### 3. 启动 MinIO（可选）

如果需要文件上传功能，启动 MinIO：

```bash
# 使用 Docker 启动 MinIO
docker run -d \
  -p 9000:9000 \
  -p 9001:9001 \
  --name minio \
  -e "MINIO_ROOT_USER=minioadmin" \
  -e "MINIO_ROOT_PASSWORD=minioadmin" \
  -v ~/minio-data:/data \
  minio/minio server /data --console-address ":9001"

# 访问 MinIO 控制台: http://localhost:9001
# 创建 bucket: ldapauth
```

### 4. 启动应用

使用快速启动脚本：

```bash
# 启动应用
./start.sh

# 或手动启动
source env.conf
java -jar ldapauth-web/target/ldapauth-mgt-boot-1.0.2.jar
```

### 5. 访问应用

- 前端管理界面: http://localhost:6500
- 后端 API: http://localhost:6501
- Swagger 文档: http://localhost:6501/swagger-ui/index.html

默认管理员账号：
- 用户名: `admin`
- 密码: 请查看数据库或文档

## 📝 常用命令

### 查看日志

```bash
# 实时查看日志
tail -f logs/ldapauth.log

# 查看启动日志
tail -100 logs/ldapauth.log
```

### 停止应用

```bash
# 使用停止脚本
./stop.sh

# 或手动停止
kill $(cat ldapauth.pid)
```

### 重启应用

```bash
./stop.sh && ./start.sh
```

### 重新编译

```bash
# 编译项目（跳过测试）
mvn clean package -DskipTests

# 编译并启动
mvn clean package -DskipTests && ./start.sh
```

## 🔧 故障排查

### 应用无法启动

1. **检查环境变量**
   ```bash
   source env.conf
   echo $JWT_SECRET  # 应该输出密钥
   ```

2. **查看日志**
   ```bash
   tail -100 logs/ldapauth.log
   ```

3. **检查端口占用**
   ```bash
   lsof -i :6501
   ```

### 数据库连接失败

1. **测试数据库连接**
   ```bash
   mysql -h 127.0.0.1 -u root -p -e "USE ldapauth; SHOW TABLES;"
   ```

2. **检查数据库配置**
   ```bash
   cat env.conf | grep DATABASE
   ```

### Redis 连接失败

1. **测试 Redis 连接**
   ```bash
   redis-cli -h 127.0.0.1 -p 6379 -a "123456" PING
   ```

2. **检查 Redis 状态**
   ```bash
   redis-cli ping
   ```

## 📚 更多文档

- [安全配置指南](SECURITY.md) - 生产环境安全配置
- [部署指南](DEPLOYMENT.md) - 完整的部署流程
- [升级指南](UPGRADE_TO_JAVA21_SPRING3.md) - Java 21 + Spring Boot 3 升级说明

## 🔐 安全提示

⚠️ **重要：生产环境部署前必读！**

1. ✅ JWT 密钥已自动生成在 `env.conf` 中
2. ⚠️ 请修改数据库密码（不要使用默认的 `123456`）
3. ⚠️ 请配置独立的 MinIO 服务
4. ⚠️ 启用 HTTPS
5. ⚠️ 配置防火墙
6. ⚠️ 定期备份数据

详细安全配置请参考 [SECURITY.md](SECURITY.md)

## 📞 获取帮助

- 项目文档: https://ldapauth.com/docs
- GitHub Issues: https://github.com/ldapauth/ldapauth/issues
- 社区支持: support@ldapauth.com

---

最后更新: 2025-11-08
