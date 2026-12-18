package cn.qiaofugui.jiankangyinshibacked.service;

import cn.qiaofugui.jiankangyinshibacked.entity.FoodInfo;
import cn.qiaofugui.jiankangyinshibacked.entity.FoodRecipe;
import cn.qiaofugui.jiankangyinshibacked.entity.FoodRecipeItem;
import cn.qiaofugui.jiankangyinshibacked.exception.BusionessException;
import cn.qiaofugui.jiankangyinshibacked.mapper.FoodInfoMapper;
import cn.qiaofugui.jiankangyinshibacked.mapper.FoodRecipeMapper;
import cn.qiaofugui.jiankangyinshibacked.mapper.FoodRecipeItemMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@Service
public class FoodRecipeService {
    private final FoodRecipeMapper foodRecipeMapper;
    private final FoodRecipeItemMapper foodRecipeItemMapper;
    private final FoodInfoMapper foodInfoMapper;

    public FoodRecipeService(FoodRecipeMapper foodRecipeMapper, FoodRecipeItemMapper foodRecipeItemMapper,
                             FoodInfoMapper foodInfoMapper) {
        this.foodRecipeMapper = foodRecipeMapper;
        this.foodRecipeItemMapper = foodRecipeItemMapper;
        this.foodInfoMapper = foodInfoMapper;
    }

    public Page<FoodRecipe> getFoodRecipeList(Page<FoodRecipe> page, String keyword, String mealType) {
        LambdaQueryWrapper<FoodRecipe> wrapper = new LambdaQueryWrapper<>();
        if (StringUtils.hasText(keyword)) {
            wrapper.like(FoodRecipe::getRecipeName, keyword);
        }
        if (StringUtils.hasText(mealType)) {
            wrapper.eq(FoodRecipe::getMealType, mealType);
        }
        wrapper.orderByDesc(FoodRecipe::getCreateTime);

        return foodRecipeMapper.selectPage(page, wrapper);
    }

    // 添加食谱
    @Transactional
    public void addFoodRecipe(FoodRecipe foodRecipe) {
        // 名称唯一校验
        Long count = foodRecipeMapper.selectCount(new LambdaQueryWrapper<FoodRecipe>()
                .eq(FoodRecipe::getRecipeName, foodRecipe.getRecipeName()));
        if (count > 0) {
            throw new BusionessException("食谱名称已存在");
        }

        fillItemCalories(foodRecipe.getItems());
        foodRecipe.setTotalCalories(calculateTotalCalories(foodRecipe.getItems()));
        // 新增食谱
        foodRecipeMapper.insert(foodRecipe);
        saveFoodRecipeItem(foodRecipe.getId(), foodRecipe.getItems());
    }

    // 批量保存食材关联的数据
    private void saveFoodRecipeItem(Long foodRecipeId, List<FoodRecipeItem> items) {
        if ((items != null && !items.isEmpty())) {
            for (FoodRecipeItem item : items) {
                item.setId(null);
                item.setRecipeId(foodRecipeId);
                foodRecipeItemMapper.insert(item);
            }
        }
    }

    // 更新食谱
    @Transactional
    public void updateFoodRecipe(FoodRecipe foodRecipe) {
        if (foodRecipe.getId() == null || foodRecipeMapper.selectById(foodRecipe.getId()) == null) {
            throw new BusionessException("食谱不存在");
        }
        // 名称唯一校验
        Long count = foodRecipeMapper.selectCount(new LambdaQueryWrapper<FoodRecipe>().eq(FoodRecipe::getRecipeName, foodRecipe.getRecipeName())
                // 排除自己
                .ne(FoodRecipe::getId, foodRecipe.getId()));
        if (count > 0) {
            throw new BusionessException("食谱名称已存在");
        }

        fillItemCalories(foodRecipe.getItems());
        foodRecipe.setTotalCalories(calculateTotalCalories(foodRecipe.getItems()));
        foodRecipeMapper.updateById(foodRecipe);
        // 先删除旧食材然后再关联
        foodRecipeItemMapper.delete(new LambdaQueryWrapper<FoodRecipeItem>().eq(FoodRecipeItem::getRecipeId, foodRecipe.getId()));
        saveFoodRecipeItem(foodRecipe.getId(), foodRecipe.getItems());
    }

    // 热量以食材表为准，前端只需提交 foodId、amount 和 unit。
    private void fillItemCalories(List<FoodRecipeItem> items) {
        if (items == null || items.isEmpty()) {
            return;
        }

        Set<Long> foodIds = new LinkedHashSet<>();
        for (FoodRecipeItem item : items) {
            if (item == null || item.getFoodId() == null || item.getAmount() == null
                    || item.getAmount().signum() <= 0 || !StringUtils.hasText(item.getUnit())) {
                throw new BusionessException("食材、数量和单位必填，数量需大于 0");
            }
            foodIds.add(item.getFoodId());
        }

        Map<Long, FoodInfo> foods = foodInfoMapper.selectList(new LambdaQueryWrapper<FoodInfo>()
                        .in(FoodInfo::getId, foodIds))
                .stream()
                .collect(Collectors.toMap(FoodInfo::getId, food -> food));

        for (FoodRecipeItem item : items) {
            FoodInfo food = foods.get(item.getFoodId());
            if (food == null) {
                throw new BusionessException("食材不存在或已删除：" + item.getFoodId());
            }
            item.setCalories(food.getCalories());
        }
    }

    // 计算 KCAL
    static BigDecimal calculateTotalCalories(List<FoodRecipeItem> items) {
        BigDecimal totalCalories = BigDecimal.ZERO;
        if (items == null || items.isEmpty()) {
            return totalCalories.setScale(2, RoundingMode.HALF_UP);
        }

        for (FoodRecipeItem item : items) {
            if (item != null && item.getCalories() != null && item.getAmount() != null) {
                BigDecimal amount = item.getAmount();
                if ("kg".equalsIgnoreCase(item.getUnit()) || "千克".equals(item.getUnit())) {
                    amount = amount.multiply(BigDecimal.valueOf(1000));
                }
                BigDecimal itemCalories = item.getCalories().multiply(amount)
                        .divide(BigDecimal.valueOf(100));
                totalCalories = totalCalories.add(itemCalories);
            }
        }
        return totalCalories.setScale(2, RoundingMode.HALF_UP);
    }

    // 删除食谱
    @Transactional
    public void deleteFoodRecipe(Long foodRecipeId) {
        foodRecipeMapper.deleteById(foodRecipeId);
        // 删除关联的食材
        foodRecipeItemMapper.delete(new LambdaQueryWrapper<FoodRecipeItem>().eq(FoodRecipeItem::getRecipeId, foodRecipeId));
    }

    // 食谱详情
    public FoodRecipe getFoodRecipeById(Long foodRecipeId) {
        FoodRecipe foodRecipe = foodRecipeMapper.selectById(foodRecipeId);
        if (foodRecipe == null) {
            throw new BusionessException("食谱不存在");
        }
        List<FoodRecipeItem> items = foodRecipeItemMapper.selectFoodRecipeItem(foodRecipeId);
        foodRecipe.setItems(items);
        foodRecipe.setTotalCalories(calculateTotalCalories(items));
        return foodRecipe;
    }
}
