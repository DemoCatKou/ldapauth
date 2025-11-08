package com.ldapauth.configuration;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.context.annotation.Configuration;

/**
 * MyBatis-Plus 配置
 * 解决 Spring Boot 3.x 兼容性问题
 * 
 * @author GitHub Copilot
 */
@Configuration
@MapperScan(value = {
    "com.ldapauth.persistence.mapper",
    "com.ldapauth.**.mapper"
})
public class MyBatisPlusConfig {
    // Mapper 扫描配置
}
