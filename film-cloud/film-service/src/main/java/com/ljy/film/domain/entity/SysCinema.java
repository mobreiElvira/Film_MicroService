package com.ljy.film.domain.entity;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 影院实体
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SysCinema {

    private Long cinemaId;

    private String cinemaName;

    private String address;

    private String phone;

    private String facilities; // 设施描述

    private Integer status; // 0-停业 1-营业

    private LocalDateTime createTime;

    private LocalDateTime updateTime;
}
