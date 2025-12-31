package com.ljy.user.service;

import com.ljy.user.domain.dto.LoginRequest;
import com.ljy.user.domain.dto.LoginResponse;
import com.ljy.user.domain.dto.RegisterRequest;
import com.ljy.user.domain.dto.UserDTO;
import com.ljy.user.domain.entity.SysUser;
import com.ljy.user.repository.UserRepository;
import com.ljy.user.security.jwt.JwtTokenProvider;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

/**
 * 用户服务
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class UserService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtTokenProvider jwtTokenProvider;

    /**
     * 用户注册
     */
    public UserDTO register(RegisterRequest request) {
        // 检查用户名是否已存在
        if (userRepository.existsByUserName(request.getUserName())) {
            throw new RuntimeException("用户名已存在");
        }

        // 创建用户，默认为普通用户
        SysUser user = SysUser.builder()
                .userName(request.getUserName())
                .password(passwordEncoder.encode(request.getPassword()))
                .email(request.getEmail())
                .phoneNumber(request.getPhoneNumber())
                .role("ROLE_USER")
                .status(1)
                .build();

        user = userRepository.save(user);

        log.info("用户注册成功: {}", user.getUserName());

        return convertToDTO(user);
    }

    /**
     * 用户登录
     */
    public LoginResponse login(LoginRequest request) {
        // 查找用户
        SysUser user = userRepository.findByUserName(request.getUserName())
                .orElseThrow(() -> new RuntimeException("用户名或密码错误"));

        // 验证密码
        if (!passwordEncoder.matches(request.getPassword(), user.getPassword())) {
            throw new RuntimeException("用户名或密码错误");
        }

        // 生成 JWT Token，传入用户角色
        String token = jwtTokenProvider.createToken(user.getUserName(), user.getRole());

        log.info("用户登录成功: {}, 角色: {}", user.getUserName(), user.getRole());

        return LoginResponse.builder()
                .token(token)
                .userId(user.getUserId())
                .userName(user.getUserName())
                .build();
    }

    /**
     * 获取用户信息
     */
    public UserDTO getUserById(Long userId) {
        SysUser user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("用户不存在"));

        return convertToDTO(user);
    }

    /**
     * 根据用户名获取用户信息
     */
    public UserDTO getUserByUsername(String username) {
        SysUser user = userRepository.findByUserName(username)
                .orElseThrow(() -> new RuntimeException("用户不存在"));

        return convertToDTO(user);
    }

    /**
     * 转换为 DTO
     */
    private UserDTO convertToDTO(SysUser user) {
        return UserDTO.builder()
                .userId(user.getUserId())
                .userName(user.getUserName())
                .email(user.getEmail())
                .phoneNumber(user.getPhoneNumber())
                .role(user.getRole())
                .status(user.getStatus())
                .createTime(user.getCreateTime())
                .build();
    }
}
