package com.ljy.ticket.service;

import com.ljy.ticket.common.PageResult;
import com.ljy.ticket.domain.dto.CreateBillRequest;
import com.ljy.ticket.domain.entity.SysBill;
import com.ljy.ticket.repository.BillRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * 订单服务
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class BillService {

    private final BillRepository billRepository;

    /**
     * 创建订单
     */
    public SysBill createBill(CreateBillRequest request) {
        SysBill bill = request.getSysBill();

        // 检查座位是否已被占用
        checkSeatAvailability(bill.getSessionId(), bill.getSeats());

        // 设置默认值
        if (bill.getTotalPrice() == null) {
            bill.setTotalPrice(new BigDecimal("50.00")); // 默认票价
        }
        if (bill.getStatus() == null) {
            bill.setStatus(1); // 待支付
        }

        bill = billRepository.save(bill);

        log.info("创建订单成功: {}", bill.getBillId());

        return bill;
    }

    /**
     * 检查座位是否可用
     */
    private void checkSeatAvailability(Long sessionId, String requestedSeats) {
        // 获取该场次已售出的所有座位
        List<String> soldSeatsList = billRepository.findSeatsBySessionId(sessionId);

        // 将已售座位解析为Set
        Set<String> soldSeats = new HashSet<>();
        for (String seats : soldSeatsList) {
            if (seats != null && !seats.isEmpty()) {
                soldSeats.addAll(Arrays.asList(seats.split(",")));
            }
        }

        // 检查请求的座位是否已被占用
        String[] requestedSeatsArray = requestedSeats.split(",");
        for (String seat : requestedSeatsArray) {
            String trimmedSeat = seat.trim();
            if (soldSeats.contains(trimmedSeat)) {
                throw new RuntimeException("座位 " + trimmedSeat + " 已被占用，请选择其他座位");
            }
        }
    }

    /**
     * 查询用户订单列表
     */
    public PageResult<SysBill> findByUserId(Long userId, int pageNum, int pageSize) {
        long total = billRepository.countByUserId(userId);
        List<SysBill> list = billRepository.findByUserIdWithPage(userId, pageNum, pageSize);
        return new PageResult<>(total, list);
    }

    /**
     * 根据ID查询订单
     */
    public SysBill findById(Long billId) {
        return billRepository.findById(billId)
                .orElseThrow(() -> new RuntimeException("订单不存在"));
    }
}
