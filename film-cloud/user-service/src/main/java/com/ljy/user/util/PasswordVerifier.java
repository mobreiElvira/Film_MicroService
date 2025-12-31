package com.ljy.user.util;

import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

/**
 * 密码验证工具 - 验证特定哈希值是否正确
 */
public class PasswordVerifier {
    public static void main(String[] args) {
        BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
        String password = "admin123";

        // 新生成的哈希值
        String newHash = "$2a$10$P0XMOzo9raq37CYylqJVKuEAMMz4/CQMhYj0ryjLi6nNvUIR0iAN.";

        // 旧的哈希值
        String oldHash = "$2a$10$nOUIs5kJ7naTuTFkBy1veuK0kSxUFXfuaOKdOKf9xYT0KKIGSJwFa";

        System.out.println("====================================");
        System.out.println("测试密码: " + password);
        System.out.println("====================================");

        System.out.println("\n新哈希值:");
        System.out.println(newHash);
        boolean newMatches = encoder.matches(password, newHash);
        System.out.println("匹配结果: " + newMatches);
        if (newMatches) {
            System.out.println("✓ 新哈希值正确，可以匹配密码 admin123");
        } else {
            System.out.println("✗ 新哈希值错误，无法匹配密码 admin123");
        }

        System.out.println("\n旧哈希值:");
        System.out.println(oldHash);
        boolean oldMatches = encoder.matches(password, oldHash);
        System.out.println("匹配结果: " + oldMatches);
        if (oldMatches) {
            System.out.println("✓ 旧哈希值正确");
        } else {
            System.out.println("✗ 旧哈希值错误，无法匹配密码 admin123");
        }

        System.out.println("\n====================================");
        System.out.println("结论: " + (newMatches ? "新哈希值可以使用" : "新哈希值有问题，需要重新生成"));
        System.out.println("====================================");
    }
}
