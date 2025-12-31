package com.ljy.film.domain.entity;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 场次实体
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SysSession {

    private Long sessionId;

    private Long movieId;

    private Long cinemaId;

    private String hallName; // 影厅名称

    private LocalDateTime startTime;

    private LocalDateTime endTime;

    private BigDecimal price;

    private Integer totalSeats; // 总座位数

    private Integer availableSeats; // 可用座位数

    private Integer status; // 0-已结束 1-可预订 2-已满座

    private LocalDateTime createTime;

    private LocalDateTime updateTime;
}
