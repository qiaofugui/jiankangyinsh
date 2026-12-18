package cn.qiaofugui.jiankangyinshibacked.service;

import cn.qiaofugui.jiankangyinshibacked.entity.*;
import cn.qiaofugui.jiankangyinshibacked.exception.BusionessException;
import cn.qiaofugui.jiankangyinshibacked.mapper.FoodInfoMapper;
import cn.qiaofugui.jiankangyinshibacked.mapper.FoodRecipeMapper;
import cn.qiaofugui.jiankangyinshibacked.mapper.RecommendRecordMapper;
import cn.qiaofugui.jiankangyinshibacked.mapper.SysUserMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.time.LocalDate;
import java.util.List;
import java.util.Objects;
import java.util.stream.Collectors;

@Service
public class RecommendRecordService {
    @Autowired
    private RecommendRecordMapper recommendRecordMapper;
    @Autowired
    private UserHealthProfileService userHealthProfileService;
    @Autowired
    private FoodInfoMapper foodInfoMapper;
    @Autowired
    private FoodRecipeMapper foodRecipeMapper;
    @Autowired
    private AiService aiService;
    @Autowired
    private SysUserMapper sysUserMapper;

    public RecommendRecord getTodayRecommend(Long userId) {
        // 查询用户今日的推荐记录
        RecommendRecord recommendRecord = recommendRecordMapper.selectOne(new LambdaQueryWrapper<RecommendRecord>()
                .eq(RecommendRecord::getUserId, userId)
                .eq(RecommendRecord::getRecommendDate, LocalDate.now())
                .eq(RecommendRecord::getSource, "AI")
                .orderByDesc(RecommendRecord::getCreateTime)
                .last("LIMIT 1")
        );
        // 今日有推荐，直接返回
        if (recommendRecord != null) {
            return recommendRecord;
        }
        // 没查到，调用 AI 生成
        return generateRecommend(userId);
    }

    public RecommendRecord generateRecommend(Long userId) {
        return generateRecommendInternal(userId, null);
    }

    public RecommendRecord generateRecommend(Long userId, String userRequest) {
        if (!StringUtils.hasText(userRequest)) {
            throw new BusionessException("自定义需求不能为空");
        }
        return generateRecommendInternal(userId, userRequest);
    }

    private RecommendRecord generateRecommendInternal(Long userId, String userRequest) {
        // 获取用户健康档案
        UserHealthProfile userHealthProfile = userHealthProfileService.getByUserIdProfile(userId);
        // 构建用户提示词
        String userPrompt = buildDailyRecommend(userHealthProfile, userRequest);
        // 构建系统提示词
        String systemPrompt = "你是一个专业的营养师。请根据用户的健康档案数据为其推荐今日三餐饮食方案。请严格按照指定的 JSON 格式返回，不要添加任何额外文字说明。";
        if (StringUtils.hasText(userRequest)) {
            systemPrompt = "你是一个专业的营养师。请根据用户的健康档案和自定义需求为其推荐今日三餐饮食方案。请严格按照指定的 JSON 格式返回，不要添加任何额外文字说明。";
        }
        // 调用 AI 大模型
        String jsonResult = aiService.chatForJson(systemPrompt, userPrompt);
        RecommendRecord record = new RecommendRecord();
        record.setUserId(userId);
        record.setRecommendDate(LocalDate.now());
        record.setContent(jsonResult);
        record.setSource("AI");
        record.setStatus(0);
        recommendRecordMapper.insert(record);
        return record;
    }

    private String buildDailyRecommend(UserHealthProfile profile, String userRequest) {
        /*
        基于以下用户信息推荐今日三餐饮食方案：
        - 身高：175.0cm，体重：72.0kg，BMI：23.51
        - 年龄：30，性别：男
        - 活动量：轻度活动
        - 每日目标热量：2200.00kcal
        - 饮食偏好：均衡饮食
        - 可选食材库：大米、面粉、红薯、土豆1、菠菜、生菜、胡萝卜、番茄、黄瓜、草莓、橙子、猪瘦肉、牛腱肉、鸡胸肉、三文鱼、虾仁、鸡蛋、牛奶、豆腐、黄豆、核桃、杏仁、西兰花、紫甘蓝、山药、玉米、燕麦、苹果、香蕉、鳕鱼
        - 可选食谱库：元气满满早餐碗、全麦鸡蛋三明治、红薯燕麦牛奶杯、番茄鸡蛋盖浇饭、鸡胸肉蔬菜沙拉、菠菜豆腐汤配米饭、土豆炖牛肉套餐、三文鱼蔬菜餐、虾仁炒蛋配时蔬、清炒时蔬拼盘、水果酸奶杯、坚果能量小食、水果燕麦早餐碗、山药小米养胃粥、西兰花鸡胸肉便当、玉米排骨汤套餐、清蒸鳕鱼配时蔬、缤纷蔬果沙拉

        请按以下JSON格式返回推荐方案：
        {
            "breakfast": {"name": "", "foods": [], "calories": 0, "description": ""},
            "lunch": {"name": "", "foods": [], "calories": 0, "description": ""},
            "dinner": {"name": "", "foods": [], "calories": 0, "description": ""},
            "totalCalories": 0,
            "nutritionAdvice": ""
        }
        */

        StringBuilder sb = new StringBuilder();
        if (StringUtils.hasText(userRequest)) {
            sb.append("用户的自定义需求：").append(userRequest).append("\n\n");
        }
        sb.append("基于以下用户信息推荐今日三餐饮食方案：\n");

        if (profile != null) {
            sb.append("- 身高：").append(profile.getHeight()).append(" CM，体重：").append(profile.getWeight()).append(" KG");
            if (profile.getBmi() != null) {
                sb.append("，BMI：").append(profile.getBmi());
            }
            sb.append("\n");
            sb.append("- 年龄：").append(profile.getAge()).append("，性别：").append(profile.getGender() == 1 ? "男" : "女").append("\n");
            sb.append("- 活动量：").append(getActivityLabel(profile.getActivityLevel())).append("\n");
            if (profile.getTargetCalories() != null) {
                sb.append("- 每日目标热量：").append(profile.getTargetCalories()).append(" KCAL\n");
            }
            if (StringUtils.hasText(profile.getDietPreference())) {
                sb.append("- 饮食偏好：").append(profile.getDietPreference()).append("\n");
            }
            if (StringUtils.hasText(profile.getAllergens())) {
                sb.append("- 过敏源（需避免）：").append(profile.getAllergens()).append("\n");
            }
        } else {
            sb.append("- 用户未填写健康档案，请提供一份通用的均衡饮食方案\n");
        }

        // 附带食材库信息
        appendFoodList(sb);

        sb.append("\n请按以下 JSON 格式返回推荐方案：\n");
        sb.append("{\n");
        sb.append("  \"breakfast\": {\"name\": \"\", \"foods\": [], \"calories\": 0, \"description\": \"\"},\n");
        sb.append("  \"lunch\": {\"name\": \"\", \"foods\": [], \"calories\": 0, \"description\": \"\"},\n");
        sb.append("  \"dinner\": {\"name\": \"\", \"foods\": [], \"calories\": 0, \"description\": \"\"},\n");
        sb.append("  \"totalCalories\": 0,\n");
        sb.append("  \"nutritionAdvice\": \"\"\n");
        sb.append("}");

        return sb.toString();
    }

    private String getActivityLabel(String level) {
        if (level == null) {
            return "中等";
        }
        switch (level) {
            case "sedentary":
                return "久坐不动";
            case "light":
                return "轻度活动";
            case "moderate":
                return "中等活动";
            case "active":
                return "高度活动";
            case "very_active":
                return "极高活动";
            default:
                return "中等活动";
        }
    }

    /**
     * 附带食材库信息
     */
    private void appendFoodList(StringBuilder sb) {
        // 取出部分食材名称供 AI 参考
        List<FoodInfo> foodInfos = foodInfoMapper.selectList(new LambdaQueryWrapper<FoodInfo>()
                .eq(FoodInfo::getStatus, 0)
                .last("LIMIT 50")
        );
        if (foodInfos.isEmpty()) {
            String foodInfoNames = foodInfos.stream().map(FoodInfo::getFoodName).collect(Collectors.joining("、"));
            sb.append("- 可选食材库：").append(foodInfoNames).append("\n");
        }
        // 取出部分食谱名称供 AI 参考
        List<FoodRecipe> foodRecipes = foodRecipeMapper.selectList(new LambdaQueryWrapper<FoodRecipe>()
                .eq(FoodRecipe::getStatus, 0)
                .last("LIMIT 50")
        );
        if (foodRecipes.isEmpty()) {
            String foodRecipeNames = foodRecipes.stream().map(FoodRecipe::getRecipeName).collect(Collectors.joining("、"));
            sb.append("- 可选食谱库：").append(foodRecipeNames).append("\n");
        }
    }

    public void feedback(Long userId, String feedback, Long recordId) {
        if (!"like".equals(feedback) && !"dislike".equals(feedback)
                && !"adopted".equals(feedback) && !"ignored".equals(feedback)) {
            throw new BusionessException("反馈类型无效");
        }

        // 查询推荐记录
        RecommendRecord recommendRecord = recommendRecordMapper.selectById(recordId);
        if (recommendRecord == null) {
            throw new BusionessException("推荐记录不存在");
        }

        if (!Objects.equals(recommendRecord.getUserId(), userId)) {
            throw new BusionessException("记录与用户不匹配");
        }
        recommendRecord.setFeedback(feedback);
        recommendRecordMapper.updateById(recommendRecord);
    }

    public Page<RecommendRecord> getRecommendRecordList(Page page, String recommend_date, String keyword) {
        LambdaQueryWrapper<RecommendRecord> wrapper = new LambdaQueryWrapper<>();
        if (StringUtils.hasText(recommend_date)) {
            wrapper.eq(RecommendRecord::getRecommendDate, LocalDate.parse(recommend_date));
        }
        if (StringUtils.hasText(keyword)) {
            wrapper.apply(
                    "user_id IN (SELECT id FROM sys_user WHERE deleted = 0 " +
                            "AND (username LIKE CONCAT('%', {0}, '%') " +
                            "OR nickname LIKE CONCAT('%', {0}, '%')))",
                    keyword
            );
        }
        wrapper.orderByDesc(RecommendRecord::getCreateTime);
        Page<RecommendRecord> result = recommendRecordMapper.selectPage(page, wrapper);
        // 填充用户信息
        result.getRecords().forEach(r -> {
            if (r.getUserId() != null) {
                SysUser user = sysUserMapper.selectById(r.getUserId());
                if (user != null) {
                    r.setAvatar(user.getAvatar());
                    r.setNickname(user.getNickname());
                    r.setUsername(user.getUsername());
                }
            }
        });
        return result;
    }

    public Page<RecommendRecord> getMyRecommendRecordList(Page<RecommendRecord> page, Long userId, String recommendDate) {
        LambdaQueryWrapper<RecommendRecord> wrapper = new LambdaQueryWrapper<RecommendRecord>()
                .eq(RecommendRecord::getUserId, userId);
        if (StringUtils.hasText(recommendDate)) {
            wrapper.eq(RecommendRecord::getRecommendDate, LocalDate.parse(recommendDate));
        }
        wrapper.orderByDesc(RecommendRecord::getCreateTime);
        return recommendRecordMapper.selectPage(page, wrapper);
    }
}
