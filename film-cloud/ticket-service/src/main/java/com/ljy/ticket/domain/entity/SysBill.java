package com.ljy.ticket.domain.entity;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 订单实体
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SysBill {

    private Long billId;

    private Long userId;

    private Long sessionId;

    private String seats; // 座位信息，格式：1-5,1-6

    private BigDecimal totalPrice;

    private Integer status; // 0-已取消 1-待支付 2-已支付 3-已完成

    private LocalDateTime createTime;

    private LocalDateTime updateTime;
}
