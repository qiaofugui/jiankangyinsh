package cn.qiaofugui.jiankangyinshibacked.mapper;

import cn.qiaofugui.jiankangyinshibacked.entity.FoodRecipeItem;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface FoodRecipeItemMapper extends BaseMapper<FoodRecipeItem> {
    // 查询食谱关联食材信息
    @Select("SELECT ri.*, fi.food_name, fi.calories, fi.protein, fi.fat, fi.carbohydrate FROM food_recipe_item ri LEFT JOIN food_info fi ON ri.food_id = fi.id WHERE ri.recipe_id = #{id}")
    List<FoodRecipeItem> selectFoodRecipeItem(Long id);
}
