package com.ljy.ticket.repository;

import com.ljy.ticket.domain.entity.SysBill;
import com.ljy.ticket.mapper.BillMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * 订单仓储（MySQL实现）
 */
@Slf4j
@Repository
@RequiredArgsConstructor
public class BillRepository {

    private final BillMapper billMapper;

    public SysBill save(SysBill bill) {
        if (bill.getBillId() == null) {
            billMapper.insert(bill);
            log.info("新增订单: billId={}, userId={}, sessionId={}", bill.getBillId(), bill.getUserId(), bill.getSessionId());
        } else {
            billMapper.update(bill);
            log.info("更新订单: billId={}, status={}", bill.getBillId(), bill.getStatus());
        }
        return bill;
    }

    public Optional<SysBill> findById(Long id) {
        SysBill bill = billMapper.selectById(id);
        return Optional.ofNullable(bill);
    }

    public List<SysBill> findByUserId(Long userId) {
        return billMapper.selectByUserId(userId);
    }

    public List<SysBill> findByUserIdWithPage(Long userId, int pageNum, int pageSize) {
        int offset = (pageNum - 1) * pageSize;
        return billMapper.selectByUserIdWithPage(userId, offset, pageSize);
    }

    public long countByUserId(Long userId) {
        return billMapper.countByUserId(userId);
    }

    /**
     * 查询某个场次已售出的座位
     */
    public List<String> findSeatsBySessionId(Long sessionId) {
        return billMapper.selectSeatsBySessionId(sessionId);
    }
}
