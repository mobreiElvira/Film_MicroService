package com.ljy.user.mapper;

import com.ljy.user.domain.entity.SysUser;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

/**
 * 用户Mapper接口
 */
@Mapper
public interface UserMapper {

    /**
     * 插入用户
     */
    int insert(SysUser user);

    /**
     * 更新用户
     */
    int update(SysUser user);

    /**
     * 根据ID查询用户
     */
    SysUser selectById(@Param("userId") Long userId);

    /**
     * 根据用户名查询用户
     */
    SysUser selectByUserName(@Param("userName") String userName);

    /**
     * 检查用户名是否存在
     */
    int countByUserName(@Param("userName") String userName);
}
