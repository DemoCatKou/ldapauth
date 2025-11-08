# LdapAuth 升级到 JDK 21 和 Spring Boot 3.5.6

## 升级概览

本次升级将项目从 **JDK 8 + Spring Boot 2.7.18** 升级到 **JDK 21 + Spring Boot 3.5.6**

## 已完成的 POM 配置升级

### 1. 核心版本升级

#### Java 版本
- ✅ `java.version`: 1.8 → 21
- ✅ `maven.compiler.source`: 1.8 → 21
- ✅ `maven.compiler.target`: 1.8 → 21

#### Spring 生态
- ✅ Spring Boot: 2.7.18 → **3.5.6**
- ✅ Spring Framework: 5.3.37 → 6.2.1
- ✅ Spring Security: 5.7.8 → 6.4.2
- ✅ Spring Data: 2.7.8 → 3.5.1
- ✅ Spring Kafka: 2.9.0 → 3.3.1
- ✅ Spring Retry: 1.3.3 → 2.0.10
- ✅ Spring Cloud: 3.1.4 → 4.2.0
- ✅ Spring Cloud Alibaba: 2021.1 → 2023.0.3.2

### 2. 数据库与持久层

- ✅ MySQL Connector: 8.0.31 → 9.1.0
- ✅ PostgreSQL: 42.4.1 → 42.7.4
- ✅ Druid: 1.2.16 → 1.2.25
- ✅ MyBatis: 3.5.11 → 3.5.16
- ✅ MyBatis-Spring: 2.0.7 → 3.0.4
- ✅ Hibernate: 6.2.5.Final → 6.6.4.Final

### 3. 中间件与缓存

- ✅ Redis Version: 2.7.18 → 3.5.6
- ✅ Jedis: 4.2.3 → 5.2.0
- ✅ Lettuce: 6.1.9.RELEASE → 6.5.1.RELEASE
- ✅ Caffeine: 2.9.3 → 3.1.8
- ✅ Hazelcast: 4.2.2 → 5.5.0

### 4. 容器与服务器

- ✅ Tomcat: 9.0.89 → 10.1.34
- ✅ Netty: 4.1.65.Final → 4.1.115.Final

### 5. 文档与API

- ✅ Swagger V3: 2.2.8 → 2.2.26
- ✅ SpringDoc: 1.6.15 → 2.7.0
- ✅ Knife4j: 4.0.0 → 4.5.0

### 6. 消息队列

- ✅ Kafka Clients: 3.3.2 → 3.9.0
- ✅ RocketMQ Client: 4.9.4 → 5.3.1
- ✅ RocketMQ Spring Boot: 2.2.2 → 2.3.1

### 7. 工具库

- ✅ Hutool: 5.8.15 → 5.8.34
- ✅ Guava: 31.1-jre → 33.3.1-jre
- ✅ Jackson: 2.14.1 → 2.18.2
- ✅ Gson: 2.10.1 → 2.11.0
- ✅ FastJson: 1.2.83 (保持不变，建议考虑迁移)
- ✅ Jsoup: 1.15.3 → 1.18.3

### 8. 安全与加密

- ✅ Bouncy Castle: 1.69 → 1.79
- ✅ ESAPI: 2.2.0.0 → 2.5.6.0
- ✅ Passay: 1.6.2 → 1.6.5
- ✅ Tink: 1.7.0 → 1.15.0

### 9. 日志与监控

- ✅ SLF4J: 1.7.36 → 2.0.16
- ✅ Log4j: 2.19.0 (保持，但建议更新到最新)
- ✅ Micrometer: 1.9.10 → 1.14.2
- ✅ Spring Boot Admin: 2.7.3 → 3.4.1

### 10. 响应式编程

- ✅ Reactor Core: 3.4.21 → 3.7.1
- ✅ Reactor Netty: 1.0.21 → 1.2.1
- ✅ Reactor Extra: 3.4.8 → 3.6.1

### 11. XML 处理

- ✅ JDOM: 2.0.2 → 2.0.6.1
- ✅ Dom4j: 1.6.1 → 2.1.4
- ✅ XML Security: 2.1.7 → 3.0.5
- ✅ XML Resolver: 1.2 → 5.3.0
- ✅ Woodstox: 6.2.8 → 6.7.0

### 12. 其他依赖

- ✅ Quartz: 2.3.2 → 2.5.0
- ✅ Joda Time: 2.12.1 → 2.13.0
- ✅ SnakeYAML: 1.32 → 2.3
- ✅ MapStruct: 1.4.1.Final → 1.6.3
- ✅ IP2Region: 2.6.5 → 3.3.0
- ✅ Nimbus JOSE JWT: 9.25 → 9.47
- ✅ ASM: 9.3 → 9.7.1
- ✅ AspectJ Tools: 1.9.4 → 1.9.22.1
- ✅ OGNL: 3.3.3 → 3.4.3

### 13. Jakarta EE 迁移

已更新的 Jakarta 依赖:
- ✅ Jakarta Annotation API: 2.0.0 → 3.0.0
- ✅ Jakarta Validation API: 3.0.0 → 3.1.0
- ✅ Jakarta Transaction API: 1.3 → 1.3 (groupId 改为 jakarta)
- ✅ Jakarta XML Bind API: 2.3.1 → 4.0.2 (groupId 改为 jakarta)
- ✅ JAXB Core: 3.0.2 → 4.0.5
- ✅ JAXB Impl: 3.0.2 → 4.0.5
- ✅ JAXB XJC: 3.0.2 → 4.0.5

### 14. 测试框架

- ✅ JUnit: 4.11 → 4.13.2
- ✅ Mockito: 1.10.19 (保持不变，可能需要升级)

## ⚠️ 需要手动处理的事项

### 1. 代码级别修改 (重要!)

#### javax → jakarta 包名迁移
所有 Java 代码中的 javax 包需要改为 jakarta:

```java
// 需要全局替换
import javax.servlet.*           → import jakarta.servlet.*
import javax.persistence.*       → import jakarta.persistence.*
import javax.validation.*        → import jakarta.validation.*
import javax.annotation.*        → import jakarta.annotation.*
import javax.transaction.*       → import jakarta.transaction.*
import javax.ws.rs.*            → import jakarta.ws.rs.*
```

**影响文件**: 所有包含 javax.* import 的 Java 文件

**建议**: 使用 IDE 的全局搜索替换功能，或使用 OpenRewrite 工具自动迁移

#### 主应用类修改

`LdapAuthApplication.java`:
```java
// 需要修改
- import javax.servlet.ServletException;
+ import jakarta.servlet.ServletException;
```

### 2. Spring Security 配置重构

Spring Security 6.x 完全改变了配置方式:

❌ **废弃的方式**:
```java
@Configuration
public class SecurityConfig extends WebSecurityConfigurerAdapter {
    @Override
    protected void configure(HttpSecurity http) throws Exception {
        http.authorizeRequests()
            .antMatchers("/public/**").permitAll()
            .anyRequest().authenticated();
    }
}
```

✅ **新的方式**:
```java
@Configuration
public class SecurityConfig {
    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
            .authorizeHttpRequests(authorize -> authorize
                .requestMatchers("/public/**").permitAll()
                .anyRequest().authenticated()
            );
        return http.build();
    }
}
```

### 3. 配置文件调整

#### application.properties
检查以下配置是否需要调整:

```properties
# Spring Boot 3 中某些配置名称可能已更改
# 检查并更新所有过时的配置项

# Actuator 端点配置
management.endpoints.web.exposure.include=*

# 数据源配置可能需要更新
spring.datasource.driver-class-name=com.mysql.cj.jdbc.Driver
```

### 4. MyBatis Plus 配置

MyBatis Plus 需要更新配置以支持 Spring Boot 3:

```java
// 检查所有 MyBatis 配置类
// 确保使用 MyBatis Plus 3.5.5+ 版本的 API
```

### 5. 第三方依赖兼容性检查

需要验证以下库在 Spring Boot 3 下的兼容性:

- ⚠️ **JustAuth (1.16.6)**: 需要测试是否完全兼容
- ⚠️ **Kaptcha (2.3.3)**: 可能需要寻找 Jakarta 兼容版本或替代方案
- ⚠️ **ESAPI (2.5.6.0)**: 需要测试
- ⚠️ **第三方 LDAP 库**: 需要测试 LDAP 认证功能

### 6. 数据库驱动更新

MySQL Connector 从 8.x 升级到 9.x，需要注意:

```properties
# 检查 MySQL 8 vs MySQL 9 驱动的差异
# MySQL 9 驱动完全兼容 MySQL 8 服务器
spring.datasource.driver-class-name=com.mysql.cj.jdbc.Driver
```

### 7. 自定义 Servlet 配置

如果项目中有自定义 Servlet、Filter、Listener:

```java
// 检查所有实现
- import javax.servlet.*
+ import jakarta.servlet.*
```

### 8. LDAP 相关修改

LDAP 功能是项目核心，需要特别注意:

```java
// 检查 LDAP 相关代码
- import javax.naming.*
+ import jakarta.naming.*  // 如果有的话

// 验证 LDAP 连接、认证功能是否正常
```

## 🔧 构建和测试

### 1. 清理并重新构建

```bash
# 清理旧的构建文件
mvn clean

# 重新编译
mvn compile

# 运行测试
mvn test

# 打包
mvn package
```

### 2. 运行时环境

确保运行环境已安装 JDK 21:

```bash
java -version
# 应显示 java version "21.x.x"
```

### 3. 启动参数调整

JDK 21 可能需要调整启动参数:

```bash
java -jar ldapauth-mgt-boot-1.0.2.jar \
  --add-opens java.base/java.lang=ALL-UNNAMED \
  --add-opens java.base/java.util=ALL-UNNAMED
```

## 📋 测试清单

升级后必须测试的功能:

- [ ] 应用启动成功
- [ ] 数据库连接正常
- [ ] LDAP 认证功能
- [ ] 用户登录
- [ ] OAuth 2.0 协议
- [ ] OIDC 协议
- [ ] CAS 协议
- [ ] 同步服务 (钉钉、飞书、企业微信、LDAP)
- [ ] API 文档访问 (Swagger/Knife4j)
- [ ] 验证码生成
- [ ] OTP 认证
- [ ] Redis 缓存
- [ ] 文件上传 (MinIO)
- [ ] 定时任务
- [ ] 监控端点

## 🚀 渐进式迁移建议

如果直接升级遇到困难，建议分步进行:

### 阶段 1: 升级到 JDK 17 + Spring Boot 2.7.x
1. 先升级 JDK 到 17
2. 保持 Spring Boot 2.7.18
3. 测试所有功能

### 阶段 2: 升级到 Spring Boot 3.x
1. 升级到 Spring Boot 3.2.x (LTS 版本)
2. 执行 javax → jakarta 迁移
3. 修复编译错误
4. 测试所有功能

### 阶段 3: 升级到 JDK 21
1. 升级 JDK 到 21
2. 升级 Spring Boot 到 3.5.6
3. 最终测试

## 🛠️ 自动化迁移工具

### OpenRewrite

使用 OpenRewrite 自动迁移 javax → jakarta:

```xml
<!-- 添加到 pom.xml -->
<plugin>
    <groupId>org.openrewrite.maven</groupId>
    <artifactId>rewrite-maven-plugin</artifactId>
    <version>5.42.2</version>
    <configuration>
        <activeRecipes>
            <recipe>org.openrewrite.java.spring.boot3.UpgradeSpringBoot_3_5</recipe>
        </activeRecipes>
    </configuration>
</plugin>
```

运行迁移:
```bash
mvn rewrite:run
```

## ⚠️ 已知风险

1. **第三方库兼容性**: 部分老旧第三方库可能不支持 Spring Boot 3
2. **LDAP 核心功能**: 需要充分测试 LDAP 相关功能
3. **性能变化**: JDK 21 的 GC 和性能特性可能需要调优
4. **API 变更**: Spring Security 6 的 API 变化较大

## 📚 参考资源

- [Spring Boot 3.0 Migration Guide](https://github.com/spring-projects/spring-boot/wiki/Spring-Boot-3.0-Migration-Guide)
- [Spring Security 6.0 Migration](https://docs.spring.io/spring-security/reference/migration/index.html)
- [Jakarta EE 10 Specification](https://jakarta.ee/specifications/platform/10/)
- [JDK 21 Release Notes](https://www.oracle.com/java/technologies/javase/21-relnote-issues.html)

## 🎯 下一步行动

1. ✅ 完成 POM 版本升级
2. 🔲 执行 javax → jakarta 代码迁移
3. 🔲 重构 Spring Security 配置
4. 🔲 更新配置文件
5. 🔲 修复编译错误
6. 🔲 运行测试套件
7. 🔲 手动测试核心功能
8. 🔲 性能测试和调优

---

**升级完成日期**: 2025-11-07
**升级人员**: GitHub Copilot
**预估工作量**: 2-4 周
