package cn.qiaofugui.jiankangyinshibacked.service;

import cn.qiaofugui.jiankangyinshibacked.entity.SysNotice;
import cn.qiaofugui.jiankangyinshibacked.mapper.SysNoticeMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.List;

@Service
public class SysNoticeService {
    @Autowired
    private SysNoticeMapper sysNoticeMapper;

    public Page<SysNotice> getNoticeList(Page<SysNotice> page, String keyword, Integer status) {
        LambdaQueryWrapper<SysNotice> wrapper = new LambdaQueryWrapper<>();
        if (StringUtils.hasText(keyword)) {
            wrapper.like(SysNotice::getTitle, keyword);
        }
        if (status != null) {
            wrapper.eq(SysNotice::getStatus, status);
        }
        return sysNoticeMapper.selectPage(page, wrapper);
    }

    public void addNotice(SysNotice sysNotice) {
        sysNoticeMapper.insert(sysNotice);
    }

    public void updateNotice(SysNotice sysNotice) {
        sysNoticeMapper.updateById(sysNotice);
    }

    public void deleteNotice(Long id) {
        sysNoticeMapper.deleteById(id);
    }

    public SysNotice getSysNoticeById(Long id) {
        return sysNoticeMapper.selectById(id);
    }

    public List<SysNotice> getActiveNotice() {
        LambdaQueryWrapper<SysNotice> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(SysNotice::getStatus, 0);
        return sysNoticeMapper.selectList(wrapper);
    }
}
