package cn.qiaofugui.jiankangyinshibacked.service;

import cn.qiaofugui.jiankangyinshibacked.common.ResultCode;
import cn.qiaofugui.jiankangyinshibacked.entity.FoodCategory;
import cn.qiaofugui.jiankangyinshibacked.entity.FoodInfo;
import cn.qiaofugui.jiankangyinshibacked.exception.BusionessException;
import cn.qiaofugui.jiankangyinshibacked.mapper.FoodCategoryMapper;
import cn.qiaofugui.jiankangyinshibacked.mapper.FoodInfoMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

@Service
public class FoodCategoryService {
    @Autowired
    private FoodCategoryMapper foodCategoryMapper;
    @Autowired
    private FoodInfoMapper foodInfoMapper;

    // 食品分类
    public List<FoodCategory> getFoodCategoryList() {
        // 构建查询条件
        LambdaQueryWrapper<FoodCategory> queryWrapper = new LambdaQueryWrapper<>();
        queryWrapper.orderByAsc(FoodCategory::getSort);
        List<FoodCategory> list = foodCategoryMapper.selectList(queryWrapper);
        return buildTree(list, 0L);
    }

    // 通过递归构建树形结构
    private List<FoodCategory> buildTree(List<FoodCategory> list, Long parentId) {
        List<FoodCategory> result = new ArrayList<>();
        for (FoodCategory item : list) {
            if (parentId.equals(item.getParentId())) {
                item.setChildren(buildTree(list, item.getId()));
                result.add(item);
            }
        }

        return result;
    }

    // 添加分类
    public void addFoodCategory(FoodCategory foodCategory) {
        validateParentCategory(foodCategory.getParentId());
        if (validateCategory(foodCategory)) {
            // 插入分类
            foodCategoryMapper.insert(foodCategory);
        }
    }

    // 校验是否存在相同
    private boolean validateCategory(FoodCategory foodCategory) {
        LambdaQueryWrapper<FoodCategory> queryWrapper = new LambdaQueryWrapper<>();
        queryWrapper.eq(FoodCategory::getParentId, foodCategory.getParentId() != null ? foodCategory.getParentId() : 0L)
                .eq(FoodCategory::getCategoryName, foodCategory.getCategoryName());
        if (foodCategory.getId() != null) {
            queryWrapper.ne(FoodCategory::getId, foodCategory.getId());
        }
        FoodCategory selFoodCategory = foodCategoryMapper.selectOne(queryWrapper);
        if (selFoodCategory != null) {
            throw new BusionessException("同级别下已存在相同名称", ResultCode.ERROR.getCode());
        }
        return true;
    }

    // 修改分类
    public void updateFoodCategory(FoodCategory foodCategory) {
        if (foodCategory.getId() == null || foodCategoryMapper.selectById(foodCategory.getId()) == null) {
            throw new BusionessException("分类不存在", ResultCode.ERROR.getCode());
        }

        validateParentCategory(foodCategory.getParentId());
        if (validateCategory(foodCategory)) {
            foodCategoryMapper.updateById(foodCategory);
        }
    }

    private void validateParentCategory(Long parentId) {
        if (parentId != null && parentId != 0L && foodCategoryMapper.selectById(parentId) == null) {
            throw new BusionessException("父级分类不存在", ResultCode.ERROR.getCode());
        }
    }

    // 删除分类
    public void deleteFoodCategory(Long id) {
        LambdaQueryWrapper<FoodCategory> queryWrapper = new LambdaQueryWrapper<>();
        queryWrapper.eq(FoodCategory::getParentId, id);
        if (foodCategoryMapper.selectCount(queryWrapper) > 0) {
            throw new BusionessException("存在子分类，无法删除", ResultCode.ERROR.getCode());
        }

        // 分类下是否有食材
        Long cont = foodInfoMapper.selectCount(new LambdaQueryWrapper<FoodInfo>().eq(FoodInfo::getCategoryId, id));
        if (cont > 0) {
            throw new BusionessException("该分类下存在食材，无法删除", ResultCode.ERROR.getCode());
        }

        foodCategoryMapper.deleteById(id);
    }

}
