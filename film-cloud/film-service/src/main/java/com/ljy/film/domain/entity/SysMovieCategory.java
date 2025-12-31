package com.ljy.film.domain.entity;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 电影分类实体
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SysMovieCategory {

    private Long categoryId;

    private String categoryName;

    private String description;

    private LocalDateTime createTime;
}
