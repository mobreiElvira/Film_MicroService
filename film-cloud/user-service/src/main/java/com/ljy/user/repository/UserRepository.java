package com.ljy.user.repository;

import com.ljy.user.domain.entity.SysUser;
import com.ljy.user.mapper.UserMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.Optional;

/**
 * 用户仓储（MySQL实现）
 */
@Slf4j
@Repository
@RequiredArgsConstructor
public class UserRepository {

    private final UserMapper userMapper;

    /**
     * 保存用户
     */
    public SysUser save(SysUser user) {
        if (user.getUserId() == null) {
            // 新增用户
            userMapper.insert(user);
            log.info("新增用户: userId={}, userName={}", user.getUserId(), user.getUserName());
        } else {
            // 更新用户
            userMapper.update(user);
            log.info("更新用户: userId={}, userName={}", user.getUserId(), user.getUserName());
        }
        return user;
    }

    /**
     * 根据ID查询用户
     */
    public Optional<SysUser> findById(Long id) {
        SysUser user = userMapper.selectById(id);
        return Optional.ofNullable(user);
    }

    /**
     * 根据用户名查询用户
     */
    public Optional<SysUser> findByUserName(String userName) {
        SysUser user = userMapper.selectByUserName(userName);
        return Optional.ofNullable(user);
    }

    /**
     * 检查用户名是否存在
     */
    public boolean existsByUserName(String userName) {
        return userMapper.countByUserName(userName) > 0;
    }
}
