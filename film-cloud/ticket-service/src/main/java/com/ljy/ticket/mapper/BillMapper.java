package com.ljy.ticket.mapper;

import com.ljy.ticket.domain.entity.SysBill;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * 订单Mapper接口
 */
@Mapper
public interface BillMapper {

    /**
     * 插入订单
     */
    int insert(SysBill bill);

    /**
     * 更新订单
     */
    int update(SysBill bill);

    /**
     * 根据ID查询订单
     */
    SysBill selectById(@Param("billId") Long billId);

    /**
     * 根据用户ID查询订单列表
     */
    List<SysBill> selectByUserId(@Param("userId") Long userId);

    /**
     * 根据用户ID分页查询订单
     */
    List<SysBill> selectByUserIdWithPage(@Param("userId") Long userId, @Param("offset") int offset, @Param("limit") int limit);

    /**
     * 统计用户订单数量
     */
    long countByUserId(@Param("userId") Long userId);

    /**
     * 查询某个场次已售出的座位
     */
    List<String> selectSeatsBySessionId(@Param("sessionId") Long sessionId);
}
