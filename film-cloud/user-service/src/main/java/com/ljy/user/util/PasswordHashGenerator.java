package com.ljy.user.util;

import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

/**
 * 密码哈希生成工具
 */
public class PasswordHashGenerator {
    public static void main(String[] args) {
        BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
        String password = "admin123";
        String hash = encoder.encode(password);

        System.out.println("====================================");
        System.out.println("Password: " + password);
        System.out.println("BCrypt Hash: " + hash);
        System.out.println("====================================");

        // 验证
        boolean matches = encoder.matches(password, hash);
        System.out.println("Verification: " + matches);

        // 测试之前的哈希值
        String oldHash = "$2a$10$nOUIs5kJ7naTuTFkBy1veuK0kSxUFXfuaOKdOKf9xYT0KKIGSJwFa";
        System.out.println("\nTesting old hash:");
        System.out.println("Old hash matches: " + encoder.matches(password, oldHash));
    }
}
