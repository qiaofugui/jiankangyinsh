package cn.qiaofugui.jiankangyinshibacked.service;

import cn.qiaofugui.jiankangyinshibacked.entity.FoodInfo;
import cn.qiaofugui.jiankangyinshibacked.entity.FoodCategory;
import cn.qiaofugui.jiankangyinshibacked.exception.BusionessException;
import cn.qiaofugui.jiankangyinshibacked.mapper.FoodCategoryMapper;
import cn.qiaofugui.jiankangyinshibacked.mapper.FoodInfoMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.List;

@Service
public class FoodInfoService {
    @Autowired
    private FoodInfoMapper foodInfoMapper;

    @Autowired
    private FoodCategoryMapper foodCategoryMapper;

    public Page<FoodInfo> foodInfoList(Page<FoodInfo> page, String keyword) {
        // 构建查询条件
        LambdaQueryWrapper<FoodInfo> queryWrapper = new LambdaQueryWrapper<>();
        if (StringUtils.hasText(keyword)) {
            List<Long> categoryIds = foodCategoryMapper.selectList(
                            new LambdaQueryWrapper<FoodCategory>()
                                    .select(FoodCategory::getId)
                                    .like(FoodCategory::getCategoryName, keyword))
                    .stream()
                    .map(FoodCategory::getId)
                    .toList();

            queryWrapper.and(w -> {
                w.like(FoodInfo::getFoodName, keyword);
                if (!categoryIds.isEmpty()) {
                    w.or().in(FoodInfo::getCategoryId, categoryIds);
                }
            });
        }

        Page<FoodInfo> result = foodInfoMapper.selectPage(page, queryWrapper);
        result.getRecords().forEach(this::fillCategoryName);
        return result;
    }

    // 填充 categoryName
    private void fillCategoryName(FoodInfo foodInfo) {
        if (foodInfo.getCategoryId() != null) {
            FoodCategory category = foodCategoryMapper.selectById(foodInfo.getCategoryId());
            if (category != null) {
                foodInfo.setCategoryName(category.getCategoryName());
            }
        }
    }

    // 新增食材
    public void addFoodInfo(FoodInfo foodInfo) {
        Long cont = foodInfoMapper.selectCount(new LambdaQueryWrapper<FoodInfo>().eq(FoodInfo::getFoodName, foodInfo.getFoodName()));
        if (cont > 0) {
            throw new BusionessException("食材名称已存在");
        }
        foodInfoMapper.insert(foodInfo);
    }

    // 更新食材
    public void updateFoodInfo(FoodInfo foodInfo) {
        Long cont = foodInfoMapper.selectCount(new LambdaQueryWrapper<FoodInfo>()
                .eq(FoodInfo::getFoodName, foodInfo.getFoodName())
                .ne(FoodInfo::getId, foodInfo.getId()));
        if (cont > 0) {
            throw new BusionessException("食材名称已存在");
        }

        foodInfoMapper.updateById(foodInfo);
    }

    // 食材详情
    public FoodInfo getFoodInfoById(Long id) {
        FoodInfo foodInfo = foodInfoMapper.selectById(id);
        if (foodInfo == null) {
            throw new BusionessException("食材不存在");
        }

        fillCategoryName(foodInfo);
        return foodInfo;
    }

    // 删除食材
    public void  deleteFoodInfoById(Long id) {
        FoodInfo foodInfo = foodInfoMapper.selectById(id);
        if (foodInfo == null) {
            throw new BusionessException("食材不存在");
        }
        foodInfoMapper.deleteById(id);
    }
}
