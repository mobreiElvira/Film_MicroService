package com.ljy.film.domain.entity;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 电影实体
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SysMovie {

    private Long movieId;

    private String movieName;

    private String director;

    private String actors;

    private String description;

    private Integer duration; // 时长（分钟）

    private LocalDate releaseDate;

    private String poster; // 海报URL

    private BigDecimal rating; // 评分

    private Long categoryId;

    private Integer status; // 0-下架 1-上架

    private LocalDateTime createTime;

    private LocalDateTime updateTime;
}
