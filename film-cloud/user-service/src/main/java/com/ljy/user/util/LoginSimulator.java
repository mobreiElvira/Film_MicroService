package com.ljy.user.util;

import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

/**
 * 模拟登录流程验证
 */
public class LoginSimulator {
    public static void main(String[] args) {
        BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();

        // 模拟数据库中存储的密码哈希（新值）
        String storedPasswordHash = "$2a$10$P0XMOzo9raq37CYylqJVKuEAMMz4/CQMhYj0ryjLi6nNvUIR0iAN.";

        // 模拟用户登录输入
        String userInputPassword = "admin123";

        System.out.println("========== Login Simulation ==========");
        System.out.println("Stored hash in DB:");
        System.out.println(storedPasswordHash);
        System.out.println("\nUser input password: " + userInputPassword);
        System.out.println("\n--- Verification ---");

        // 这是 UserService.login() 中执行的密码验证逻辑
        boolean loginSuccess = encoder.matches(userInputPassword, storedPasswordHash);

        System.out.println("passwordEncoder.matches(userInput, storedHash): " + loginSuccess);

        if (loginSuccess) {
            System.out.println("\n[SUCCESS] Login would succeed!");
            System.out.println("JWT token would be generated.");
        } else {
            System.out.println("\n[FAILED] Login would fail!");
            System.out.println("Would throw: RuntimeException(\"用户名或密码错误\")");
        }

        System.out.println("=====================================");

        // 额外测试：错误密码
        System.out.println("\n\n========== Wrong Password Test ==========");
        String wrongPassword = "wrongpassword";
        boolean wrongLoginAttempt = encoder.matches(wrongPassword, storedPasswordHash);
        System.out.println("Testing with wrong password: " + wrongPassword);
        System.out.println("Result: " + wrongLoginAttempt + " (should be false)");
        System.out.println("========================================");
    }
}
