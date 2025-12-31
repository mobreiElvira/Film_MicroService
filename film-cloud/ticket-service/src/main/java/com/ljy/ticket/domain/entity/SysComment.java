package com.ljy.ticket.domain.entity;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 评论实体
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SysComment {

    private Long commentId;

    private Long userId;

    private Long movieId;

    private Long billId;

    private String comment;

    private BigDecimal score; // 评分

    private LocalDateTime createTime;
}
