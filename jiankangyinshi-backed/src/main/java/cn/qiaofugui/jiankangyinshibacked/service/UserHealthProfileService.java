package cn.qiaofugui.jiankangyinshibacked.service;

import cn.qiaofugui.jiankangyinshibacked.entity.SysUser;
import cn.qiaofugui.jiankangyinshibacked.entity.UserHealthProfile;
import cn.qiaofugui.jiankangyinshibacked.exception.BusionessException;
import cn.qiaofugui.jiankangyinshibacked.mapper.SysUserMapper;
import cn.qiaofugui.jiankangyinshibacked.mapper.UserHealthProfileMapper;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.math.RoundingMode;

@Service
public class UserHealthProfileService {
    @Autowired
    private UserHealthProfileMapper userHealthProfileMapper;
    @Autowired
    private SysUserMapper sysUserMapper;

    // 获取用户健康档案
    public UserHealthProfile getByUserIdProfile(Long userId) {
        return userHealthProfileMapper.selectOne(new LambdaQueryWrapper<UserHealthProfile>()
                .eq(UserHealthProfile::getUserId, userId)
        );
    }

    public Page<UserHealthProfile> getUserHealthProfileList(Page page) {
        Page<UserHealthProfile> result = userHealthProfileMapper.selectPage(page, new LambdaQueryWrapper<UserHealthProfile>()
                .orderByDesc(UserHealthProfile::getUpdateTime)
        );
        result.getRecords().forEach(this::fillUserInfo);

        return result;
    }

    private void fillUserInfo(UserHealthProfile profile) {
        if (profile.getUserId() != null) {
            SysUser u = sysUserMapper.selectById(profile.getUserId());
            if (u != null) {
                profile.setNickname(u.getNickname());
                profile.setUsername(u.getUsername());
            }
        }
    }


    public UserHealthProfile getUserHealthProfile(Long userId) {
        return userHealthProfileMapper.selectOne(new LambdaQueryWrapper<UserHealthProfile>().eq(UserHealthProfile::getUserId, userId));
    }

    public void saveUserHealthProfile(UserHealthProfile userHealthProfile) {
        if (userHealthProfile.getUserId() == null) {
            throw new BusionessException("用户 ID 不能为空");
        }
        // 计算 BMI
        if (userHealthProfile.getHeight() != null && userHealthProfile.getWeight() != null && userHealthProfile.getWeight().compareTo(BigDecimal.ZERO) > 0) {
            userHealthProfile.setBmi(calculateBmi(userHealthProfile.getHeight(), userHealthProfile.getWeight()));
        }
        // 计算每日推荐热量
        if (userHealthProfile.getTargetCalories() == null && userHealthProfile.getHeight() != null && userHealthProfile.getWeight() != null && userHealthProfile.getAge() != null && userHealthProfile.getGender() != null) {
            userHealthProfile.setTargetCalories(calculateTargetCalories(userHealthProfile.getHeight(), userHealthProfile.getWeight(), userHealthProfile.getAge(), userHealthProfile.getGender(), userHealthProfile.getActivityLevel()));
        }

        // 查询已有记录
        UserHealthProfile existingProfile = getByUserIdProfile(userHealthProfile.getUserId());
        if (existingProfile != null) {
            // 存在-更新
            userHealthProfile.setId(existingProfile.getId());
            userHealthProfileMapper.updateById(userHealthProfile);
        } else {
            // 不存在-新增
            userHealthProfileMapper.insert(userHealthProfile);
        }
    }

    /**
     * 活动系数常量
     */
    private static final BigDecimal FACTOR_SEDENTARY = new BigDecimal("1.2");
    private static final BigDecimal FACTOR_LIGHT = new BigDecimal("1.375");
    private static final BigDecimal FACTOR_MODERATE = new BigDecimal("1.55");
    private static final BigDecimal FACTOR_ACTIVE = new BigDecimal("1.725");
    private static final BigDecimal FACTOR_VERY_ACTIVE = new BigDecimal("1.9");

    // 计算BMI
    public BigDecimal calculateBmi(BigDecimal height, BigDecimal weight) {
        // BMI = 体重(kg) / (身高(m))^2
        BigDecimal heightInMeter = height.divide(new BigDecimal("100"), 4, RoundingMode.HALF_UP);
        BigDecimal heightSquare = heightInMeter.multiply(heightInMeter);
        return weight.divide(heightSquare, 2, RoundingMode.HALF_UP);
    }

    // 计算每日推荐热量
    public BigDecimal calculateTargetCalories(
            BigDecimal height, BigDecimal weight,
            Integer age, Integer gender, String activityLevel) {
        // Mifflin-St Jeor 公式
        // 男性: BMR = 10 × 体重(kg) + 6.25 × 身高(cm) - 5 × 年龄 + 5
        // 女性: BMR = 10 × 体重(kg) + 6.25 × 身高(cm) - 5 × 年龄 - 161
        BigDecimal bmr;
        BigDecimal base = new BigDecimal("10").multiply(weight)
                .add(new BigDecimal("6.25").multiply(height))
                .subtract(new BigDecimal("5").multiply(new BigDecimal(age)));
        if (gender != null && gender == 2) {
            bmr = base.subtract(new BigDecimal("161"));
        } else {
            bmr = base.add(new BigDecimal("5"));
        }

        // 乘以活动系数
        BigDecimal factor = getActivityFactor(activityLevel);
        return bmr.multiply(factor).setScale(2, RoundingMode.HALF_UP);
    }

    /**
     * 获取活动系数
     */
    private BigDecimal getActivityFactor(String activityLevel) {
        if (!StringUtils.hasText(activityLevel)) {
            return FACTOR_MODERATE;
        }
        switch (activityLevel) {
            case "sedentary":
                return FACTOR_SEDENTARY;
            case "light":
                return FACTOR_LIGHT;
            case "active":
                return FACTOR_ACTIVE;
            case "very_active":
                return FACTOR_VERY_ACTIVE;
            default:
                return FACTOR_MODERATE;
        }
    }
}
