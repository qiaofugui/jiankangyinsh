/*
 Navicat Premium Data Transfer

 Source Server         : localhot
 Source Server Type    : MySQL
 Source Server Version : 80037
 Source Host           : localhost:3306
 Source Schema         : jiankangyinshi

 Target Server Type    : MySQL
 Target Server Version : 80037
 File Encoding         : 65001

 Date: 24/04/2026 16:31:56
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for diet_plan
-- ----------------------------
DROP TABLE IF EXISTS `diet_plan`;
CREATE TABLE `diet_plan`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '清单ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `plan_date` date NOT NULL COMMENT '计划日期',
  `plan_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'day' COMMENT '计划类型（day/week）',
  `total_calories` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '总热量',
  `total_protein` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '总蛋白质',
  `total_fat` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '总脂肪',
  `total_carbohydrate` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '总碳水',
  `match_score` decimal(5, 2) NULL DEFAULT NULL COMMENT '匹配度评分',
  `source` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'manual' COMMENT '来源（manual/recommend）',
  `status` int NOT NULL DEFAULT 0 COMMENT '状态（0进行中 1已完成）',
  `deleted` int NOT NULL DEFAULT 0 COMMENT '逻辑删除',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_plan_date`(`plan_date` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '饮食清单表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of diet_plan
-- ----------------------------
INSERT INTO `diet_plan` VALUES (1, 1, '2026-04-24', 'day', 0.00, 0.00, 0.00, 0.00, NULL, 'manual', 0, 1, '2026-04-24 14:08:00', '2026-04-24 14:08:12');
INSERT INTO `diet_plan` VALUES (2, 2, '2026-04-24', 'day', 829.00, 0.00, 0.00, 0.00, NULL, 'recommend', 0, 1, '2026-04-24 15:25:38', '2026-04-24 15:33:09');
INSERT INTO `diet_plan` VALUES (3, 2, '2026-04-24', 'day', 1677.00, 0.00, 0.00, 0.00, 85.00, 'recommend', 1, 0, '2026-04-24 15:40:26', '2026-04-24 15:40:26');
INSERT INTO `diet_plan` VALUES (4, 4, '2026-04-18', 'day', 2350.00, 120.00, 80.00, 280.00, 88.00, 'recommend', 1, 0, '2026-04-18 08:00:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (5, 5, '2026-04-18', 'day', 1520.00, 65.00, 45.00, 190.00, 82.00, 'manual', 1, 0, '2026-04-18 09:00:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (6, 2, '2026-04-19', 'day', 1800.00, 85.00, 55.00, 220.00, 90.00, 'recommend', 1, 0, '2026-04-19 08:30:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (7, 4, '2026-04-19', 'day', 2400.00, 130.00, 85.00, 290.00, 85.00, 'recommend', 1, 0, '2026-04-19 07:45:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (8, 6, '2026-04-19', 'day', 1750.00, 80.00, 50.00, 200.00, 78.00, 'manual', 1, 0, '2026-04-19 12:00:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (9, 5, '2026-04-20', 'day', 1480.00, 60.00, 40.00, 185.00, 86.00, 'recommend', 1, 0, '2026-04-20 08:00:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (10, 7, '2026-04-20', 'day', 1600.00, 55.00, 35.00, 210.00, 80.00, 'manual', 1, 0, '2026-04-20 09:30:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (11, 2, '2026-04-21', 'day', 1900.00, 90.00, 60.00, 230.00, 92.00, 'recommend', 1, 0, '2026-04-21 08:00:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (12, 4, '2026-04-21', 'day', 2500.00, 140.00, 90.00, 300.00, 87.00, 'recommend', 1, 0, '2026-04-21 07:30:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (13, 8, '2026-04-21', 'day', 2700.00, 150.00, 95.00, 320.00, 83.00, 'manual', 1, 0, '2026-04-21 10:00:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (14, 5, '2026-04-22', 'day', 1550.00, 68.00, 42.00, 195.00, 84.00, 'recommend', 1, 0, '2026-04-22 08:15:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (15, 6, '2026-04-22', 'day', 1700.00, 75.00, 48.00, 195.00, 80.00, 'recommend', 1, 0, '2026-04-22 09:00:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (16, 7, '2026-04-22', 'day', 1650.00, 58.00, 38.00, 215.00, 81.00, 'manual', 1, 0, '2026-04-22 11:00:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (17, 2, '2026-04-23', 'day', 1850.00, 88.00, 58.00, 225.00, 91.00, 'recommend', 1, 0, '2026-04-23 08:00:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (18, 4, '2026-04-23', 'day', 2450.00, 135.00, 88.00, 295.00, 86.00, 'recommend', 1, 0, '2026-04-23 07:30:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (19, 8, '2026-04-23', 'day', 2650.00, 145.00, 92.00, 315.00, 82.00, 'recommend', 1, 0, '2026-04-23 09:30:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (20, 10, '2026-04-23', 'day', 1820.00, 82.00, 55.00, 218.00, 79.00, 'manual', 1, 0, '2026-04-23 12:00:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (21, 4, '2026-04-24', 'day', 1200.00, 70.00, 40.00, 140.00, NULL, 'recommend', 0, 0, '2026-04-24 08:00:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (22, 5, '2026-04-24', 'day', 980.00, 45.00, 28.00, 120.00, NULL, 'manual', 0, 0, '2026-04-24 08:30:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (23, 7, '2026-04-24', 'day', 850.00, 35.00, 22.00, 110.00, NULL, 'manual', 0, 0, '2026-04-24 09:00:00', '2026-04-24 16:27:08');
INSERT INTO `diet_plan` VALUES (24, 10, '2026-04-24', 'day', 1100.00, 50.00, 32.00, 135.00, NULL, 'recommend', 0, 0, '2026-04-24 10:00:00', '2026-04-24 16:27:08');

-- ----------------------------
-- Table structure for diet_plan_item
-- ----------------------------
DROP TABLE IF EXISTS `diet_plan_item`;
CREATE TABLE `diet_plan_item`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `plan_id` bigint NOT NULL COMMENT '清单ID',
  `meal_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '餐次（breakfast/lunch/dinner/snack）',
  `food_id` bigint NULL DEFAULT NULL COMMENT '食材ID',
  `recipe_id` bigint NULL DEFAULT NULL COMMENT '食谱ID',
  `food_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '食物名称',
  `amount` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '用量',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'g' COMMENT '单位',
  `calories` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '热量',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_plan_id`(`plan_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '饮食清单明细表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of diet_plan_item
-- ----------------------------
INSERT INTO `diet_plan_item` VALUES (12, 3, 'breakfast', NULL, NULL, '番茄炒蛋配牛奶', 1.00, '份', 320.00);
INSERT INTO `diet_plan_item` VALUES (13, 3, 'lunch', NULL, NULL, '西兰花炒鸡胸肉', 1.00, '份', 400.00);
INSERT INTO `diet_plan_item` VALUES (14, 3, 'lunch', NULL, NULL, '生菜拌牛肉', 1.00, '份', 280.00);
INSERT INTO `diet_plan_item` VALUES (15, 3, 'dinner', NULL, NULL, '番茄鸡蛋汤配糙米饭', 1.00, '份', 500.00);
INSERT INTO `diet_plan_item` VALUES (16, 3, 'dinner', NULL, NULL, '清炒生菜', 1.00, '份', 177.00);
INSERT INTO `diet_plan_item` VALUES (17, 4, 'breakfast', NULL, NULL, '全麦面包配牛奶', 1.00, '份', 380.00);
INSERT INTO `diet_plan_item` VALUES (18, 4, 'lunch', NULL, NULL, '鸡胸肉糙米饭', 1.00, '份', 550.00);
INSERT INTO `diet_plan_item` VALUES (19, 4, 'lunch', NULL, NULL, '西兰花炒虾仁', 1.00, '份', 320.00);
INSERT INTO `diet_plan_item` VALUES (20, 4, 'dinner', NULL, NULL, '牛肉炒蔬菜配米饭', 1.00, '份', 600.00);
INSERT INTO `diet_plan_item` VALUES (21, 4, 'snack', NULL, NULL, '坚果能量棒', 1.00, '份', 250.00);
INSERT INTO `diet_plan_item` VALUES (22, 5, 'breakfast', NULL, NULL, '酸奶燕麦杯', 1.00, '份', 280.00);
INSERT INTO `diet_plan_item` VALUES (23, 5, 'lunch', NULL, NULL, '蔬菜沙拉配鸡蛋', 1.00, '份', 350.00);
INSERT INTO `diet_plan_item` VALUES (24, 5, 'dinner', NULL, NULL, '清蒸鱼配时蔬', 1.00, '份', 420.00);
INSERT INTO `diet_plan_item` VALUES (25, 6, 'breakfast', NULL, NULL, '红薯牛奶粥', 1.00, '份', 310.00);
INSERT INTO `diet_plan_item` VALUES (26, 6, 'lunch', NULL, NULL, '番茄牛腩面', 1.00, '份', 520.00);
INSERT INTO `diet_plan_item` VALUES (27, 6, 'dinner', NULL, NULL, '三文鱼蔬菜餐', 1.00, '份', 400.00);
INSERT INTO `diet_plan_item` VALUES (28, 11, 'breakfast', NULL, NULL, '元气早餐碗', 1.00, '份', 420.00);
INSERT INTO `diet_plan_item` VALUES (29, 11, 'lunch', NULL, NULL, '鸡胸肉蔬菜沙拉', 1.00, '份', 350.00);
INSERT INTO `diet_plan_item` VALUES (30, 11, 'dinner', NULL, NULL, '虾仁炒蛋配时蔬', 1.00, '份', 380.00);
INSERT INTO `diet_plan_item` VALUES (31, 11, 'snack', NULL, NULL, '水果酸奶杯', 1.00, '份', 180.00);

-- ----------------------------
-- Table structure for food_category
-- ----------------------------
DROP TABLE IF EXISTS `food_category`;
CREATE TABLE `food_category`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '分类ID',
  `parent_id` bigint NULL DEFAULT 0 COMMENT '父分类ID',
  `category_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '分类名称',
  `icon` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '图标',
  `sort` int NULL DEFAULT 0 COMMENT '排序',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '描述',
  `status` int NOT NULL DEFAULT 0 COMMENT '状态（0正常 1禁用）',
  `deleted` int NOT NULL DEFAULT 0 COMMENT '逻辑删除',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 54 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '食材分类表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of food_category
-- ----------------------------
INSERT INTO `food_category` VALUES (1, 0, '谷薯类', NULL, 1, '谷物、薯类及其制品', 0, 0, '2026-04-22 09:15:12', '2026-04-22 09:15:12');
INSERT INTO `food_category` VALUES (2, 0, '蔬菜类', NULL, 2, '各类蔬菜', 0, 0, '2026-04-22 09:15:12', '2026-04-22 09:15:12');
INSERT INTO `food_category` VALUES (3, 0, '水果类', NULL, 3, '各类水果', 0, 0, '2026-04-22 09:15:12', '2026-04-22 09:15:12');
INSERT INTO `food_category` VALUES (4, 0, '肉禽类', NULL, 4, '猪肉、牛肉、鸡肉等', 0, 0, '2026-04-22 09:15:12', '2026-04-22 09:15:12');
INSERT INTO `food_category` VALUES (5, 0, '水产类', NULL, 5, '鱼、虾、蟹等水产品', 0, 0, '2026-04-22 09:15:12', '2026-04-22 09:15:12');
INSERT INTO `food_category` VALUES (6, 0, '蛋奶类', NULL, 6, '蛋类和奶制品', 0, 0, '2026-04-22 09:15:12', '2026-04-22 09:15:12');
INSERT INTO `food_category` VALUES (7, 0, '豆类', NULL, 7, '各类豆制品', 0, 0, '2026-04-22 09:15:12', '2026-04-22 09:15:12');
INSERT INTO `food_category` VALUES (8, 0, '坚果类', NULL, 8, '各类坚果和种子', 0, 0, '2026-04-22 09:15:12', '2026-04-22 09:15:12');
INSERT INTO `food_category` VALUES (11, 1, '大米/面粉', NULL, 1, '稻米、小麦粉及其制品', 0, 0, '2026-04-22 19:16:26', '2026-04-22 19:16:26');
INSERT INTO `food_category` VALUES (12, 1, '薯类', NULL, 2, '红薯、土豆等薯类', 0, 0, '2026-04-22 19:16:26', '2026-04-22 19:16:26');
INSERT INTO `food_category` VALUES (13, 1, '杂粮类', NULL, 3, '燕麦、玉米等杂粮', 0, 0, '2026-04-24 11:17:14', '2026-04-24 11:17:14');
INSERT INTO `food_category` VALUES (21, 2, '叶菜类', NULL, 1, '菠菜、白菜、生菜等', 0, 0, '2026-04-22 19:16:26', '2026-04-22 19:16:26');
INSERT INTO `food_category` VALUES (22, 2, '根茎类', NULL, 2, '胡萝卜、白萝卜等', 0, 0, '2026-04-22 19:16:26', '2026-04-22 19:16:26');
INSERT INTO `food_category` VALUES (23, 2, '瓜果类', NULL, 3, '黄瓜、番茄、茄子等', 0, 0, '2026-04-22 19:16:26', '2026-04-22 19:16:26');
INSERT INTO `food_category` VALUES (24, 2, '花菜类', NULL, 4, '西兰花、花菜等', 0, 0, '2026-04-24 11:17:14', '2026-04-24 11:17:14');
INSERT INTO `food_category` VALUES (31, 3, '浆果类', NULL, 1, '草莓、蓝莓等', 0, 0, '2026-04-22 19:16:26', '2026-04-22 19:16:26');
INSERT INTO `food_category` VALUES (32, 3, '柑橘类', NULL, 2, '橙子、柠檬、柚子等', 0, 0, '2026-04-22 19:16:26', '2026-04-22 19:16:26');
INSERT INTO `food_category` VALUES (33, 3, '热带水果', NULL, 3, '香蕉、芒果等热带水果', 0, 0, '2026-04-24 11:17:14', '2026-04-24 11:17:14');
INSERT INTO `food_category` VALUES (41, 4, '猪肉', NULL, 1, '猪肉及其制品', 0, 0, '2026-04-22 19:16:26', '2026-04-22 19:16:26');
INSERT INTO `food_category` VALUES (42, 4, '牛肉', NULL, 2, '牛肉及其制品', 0, 0, '2026-04-22 19:16:26', '2026-04-22 19:16:26');
INSERT INTO `food_category` VALUES (43, 4, '鸡鸭肉', NULL, 3, '鸡肉、鸭肉等禽类', 0, 0, '2026-04-22 19:16:26', '2026-04-22 19:16:26');
INSERT INTO `food_category` VALUES (51, 5, '鱼类', NULL, 1, '淡水鱼、海水鱼', 0, 0, '2026-04-22 19:16:26', '2026-04-22 19:16:26');
INSERT INTO `food_category` VALUES (52, 5, '虾蟹类', NULL, 2, '虾、蟹等甲壳类', 0, 0, '2026-04-22 19:16:26', '2026-04-22 19:16:26');
INSERT INTO `food_category` VALUES (53, 1, '12', '', 5, '', 0, 1, '2026-04-22 19:18:37', '2026-04-22 19:18:44');

-- ----------------------------
-- Table structure for food_info
-- ----------------------------
DROP TABLE IF EXISTS `food_info`;
CREATE TABLE `food_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '食材ID',
  `category_id` bigint NULL DEFAULT NULL COMMENT '分类ID',
  `food_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '食材名称',
  `image` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '图片',
  `calories` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '热量（千卡/100g）',
  `protein` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '蛋白质（g/100g）',
  `fat` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '脂肪（g/100g）',
  `carbohydrate` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '碳水化合物（g/100g）',
  `vitamin` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '维生素含量描述',
  `mineral` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '矿物质含量描述',
  `cooking_method` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '烹饪方法',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '食材描述',
  `status` int NOT NULL DEFAULT 0 COMMENT '状态（0正常 1禁用）',
  `deleted` int NOT NULL DEFAULT 0 COMMENT '逻辑删除',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_category_id`(`category_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 24 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '食材信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of food_info
-- ----------------------------
INSERT INTO `food_info` VALUES (1, 11, '大米', '/uploads/food_rice.png', 346.00, 7.40, 0.80, 77.90, '维B1 0.11mg、维B2 0.05mg', '钙 13mg、铁 2.3mg、锌 1.7mg', '蒸煮为主，可做米饭、粥、炒饭', '大米是最常见的主食，富含碳水化合物，是人体能量的主要来源', 0, 0, '2026-04-22 19:16:26', '2026-04-24 12:05:08');
INSERT INTO `food_info` VALUES (2, 11, '面粉', '/uploads/food_flour.png', 366.00, 11.20, 1.50, 73.60, '维B1 0.28mg、维E 1.82mg', '钙 31mg、铁 3.5mg、硒 7.8μg', '可制作面条、馒头、饺子、面包等', '小麦粉蛋白质含量较高，是北方地区的主要主食原料', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (3, 12, '红薯', '/uploads/food_sweet_potato.png', 99.00, 1.10, 0.20, 23.10, '维A 125μg、维C 26mg、维E 0.28mg', '钙 23mg、钾 130mg、磷 39mg', '蒸、烤、煮均可，也可做红薯粥', '红薯富含膳食纤维和维生素A，有助于消化和视力保护', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (4, 12, '土豆', '/uploads/food_potato.png', 76.00, 2.00, 0.20, 16.50, '维C 27mg、维B6 0.30mg', '钾 342mg、磷 40mg、镁 20mg', '炒、炖、蒸、炸均可', '土豆是世界第四大粮食作物，富含钾元素和维生素C', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (5, 21, '菠菜', '/uploads/food_spinach.png', 24.00, 2.60, 0.30, 3.60, '维A 487μg、维C 32mg、维K 483μg', '铁 2.9mg、钙 73mg、镁 58mg', '焯水后凉拌、炒食、做汤', '菠菜铁含量丰富，含有大量叶酸，适合孕妇食用', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (6, 21, '生菜', '/uploads/food_lettuce.png', 13.00, 1.30, 0.30, 1.30, '维A 25μg、维C 13mg、维K 126μg', '钙 18mg、钾 141mg、铁 0.9mg', '生吃、做沙拉、包饭', '生菜水分充足热量极低，是减脂饮食的理想选择', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (7, 22, '胡萝卜', '/uploads/food_carrot.png', 32.00, 1.00, 0.20, 7.70, '维A 688μg、维C 6mg、维K 13μg', '钾 237mg、钙 27mg、磷 26mg', '生吃、炒食、炖汤、榨汁', '胡萝卜富含β-胡萝卜素，对眼睛和皮肤有益', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (8, 23, '番茄', '/uploads/food_tomato.png', 15.00, 0.90, 0.20, 2.50, '维C 14mg、维A 42μg、维K 8μg', '钾 237mg、磷 24mg、镁 11mg', '生吃、炒蛋、做汤、做酱', '番茄含有丰富的番茄红素，具有抗氧化作用', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (9, 23, '黄瓜', '/uploads/food_cucumber.png', 15.00, 0.70, 0.10, 2.90, '维C 2.8mg、维K 16μg', '钾 147mg、镁 13mg、磷 24mg', '生吃、凉拌、炒食', '黄瓜水分含量高达96%，是夏季消暑解渴的好食材', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (10, 31, '草莓', '/uploads/food_strawberry.png', 32.00, 0.70, 0.30, 5.70, '维C 59mg、叶酸 24μg', '钾 153mg、磷 24mg、钙 16mg', '直接食用、做果酱、搭配酸奶', '草莓维C含量高于柑橘，口感酸甜，营养丰富', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (11, 32, '橙子', '/uploads/food_orange.png', 47.00, 0.90, 0.10, 8.50, '维C 53mg、叶酸 30μg、维A 11μg', '钾 181mg、钙 40mg、磷 14mg', '直接食用、榨汁', '橙子是维C的优质来源，常吃有助于增强免疫力', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (12, 41, '猪瘦肉', '/uploads/food_lean_pork.png', 143.00, 20.30, 6.20, 1.50, '维B1 0.54mg、维B2 0.10mg', '铁 3.0mg、锌 2.99mg、硒 9.5μg', '炒、炖、蒸、红烧', '猪瘦肉蛋白质含量高，是常见的优质蛋白来源', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (13, 42, '牛腱肉', '/uploads/food_beef_shank.png', 106.00, 20.10, 2.00, 1.20, '维B12 2.6μg、维B6 0.37mg', '铁 2.8mg、锌 4.7mg、硒 10.6μg', '卤、炖、涮火锅', '牛肉低脂高蛋白，富含肌酸，适合健身人群', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (14, 43, '鸡胸肉', '/uploads/food_chicken_breast.png', 133.00, 31.00, 3.60, 0.00, '维B3 8.9mg、维B6 0.53mg', '硒 27.6μg、磷 196mg、钾 256mg', '煎、烤、水煮', '鸡胸肉是高蛋白低脂肪的代表食材，健身减脂首选', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (15, 51, '三文鱼', '/uploads/food_salmon.png', 208.00, 20.40, 13.40, 0.00, '维D 11μg、维B12 3.2μg、维E 1.1mg', '硒 36.5μg、磷 240mg、钾 363mg', '刺身、煎、烤、蒸', '三文鱼富含Omega-3脂肪酸，有益心血管健康', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (16, 52, '虾仁', '/uploads/food_shrimp.png', 93.00, 20.10, 0.70, 0.70, '维E 2.79mg、维B12 1.1μg', '硒 33.7μg、钙 62mg、磷 228mg', '白灼、炒、蒸、做饺子馅', '虾仁高蛋白低脂肪，富含硒元素和优质蛋白', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (17, 6, '鸡蛋', '/uploads/food_egg.png', 144.00, 13.30, 8.80, 2.80, '维A 234μg、维D 2μg、维B2 0.32mg', '铁 2.0mg、锌 1.1mg、硒 14.3μg', '煮、煎、蒸、炒', '鸡蛋被誉为完美蛋白质来源，氨基酸组成最接近人体需求', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (18, 6, '牛奶', '/uploads/food_milk.png', 54.00, 3.00, 3.20, 3.40, '维A 24μg、维D 0.6μg、维B2 0.14mg', '钙 104mg、磷 73mg、钾 132mg', '直接饮用、做酸奶、搭配麦片', '牛奶是钙的最佳来源之一，每天一杯有助骨骼健康', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (19, 7, '豆腐', '/uploads/food_tofu.png', 73.00, 7.40, 3.50, 2.80, '维E 2.72mg、维K 2μg', '钙 164mg、铁 1.9mg、镁 30mg', '煎、炖、红烧、做汤', '豆腐由大豆制成，富含植物蛋白和钙质，适合素食者', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (20, 7, '黄豆', '/uploads/food_soybean.png', 390.00, 35.10, 16.00, 25.30, '维E 18.9mg、维B1 0.41mg', '钙 191mg、铁 8.2mg、锌 3.3mg', '泡发后煮、做豆浆、做豆腐', '黄豆蛋白质含量堪比肉类，是植物蛋白之王', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (21, 8, '核桃', '/uploads/food_walnut.png', 654.00, 15.20, 65.20, 13.70, '维E 43.2mg、维B6 0.54mg', '镁 158mg、磷 346mg、锌 3.1mg', '直接食用、碾碎拌菜、做糕点', '核桃富含不饱和脂肪酸和维E，有益大脑健康', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (22, 8, '杏仁', '/uploads/food_almond.png', 579.00, 21.20, 49.90, 19.70, '维E 25.6mg、维B2 1.01mg', '钙 269mg、镁 270mg、铁 3.7mg', '直接食用、做杏仁露、烘焙', '杏仁钙含量丰富，是坚果中的补钙好选择', 0, 0, '2026-04-22 19:16:26', '2026-04-24 11:56:40');
INSERT INTO `food_info` VALUES (23, 2, '1', '/uploads/6613634e196f417393ae841c62e247df.jpg', 1.00, 1.00, 1.00, 1.00, '2', '2', '2', '2', 0, 1, '2026-04-22 19:18:14', '2026-04-22 19:18:30');
INSERT INTO `food_info` VALUES (24, 24, '西兰花', '/uploads/food_broccoli.png', 34.00, 4.30, 0.40, 4.04, '维C 89mg、维K 101μg、叶酸 63μg', '钙 47mg、铁 0.7mg、钾 316mg', '焯水、清炒、蒸、做沙拉', '西兰花被称为蔬菜皇冠，维C含量丰富，含有抗氧化物质萝卜硫素', 0, 0, '2026-04-24 11:17:14', '2026-04-24 11:17:14');
INSERT INTO `food_info` VALUES (25, 21, '紫甘蓝', '/uploads/food_purple_cabbage.png', 28.00, 1.40, 0.10, 5.27, '维C 57mg、维K 38μg、维A 56μg', '钙 45mg、钾 243mg、铁 0.8mg', '凉拌、做沙拉、清炒', '紫甘蓝富含花青素，抗氧化能力强，颜色鲜艳适合做沙拉配菜', 0, 0, '2026-04-24 11:17:14', '2026-04-24 11:17:14');
INSERT INTO `food_info` VALUES (26, 22, '山药', '/uploads/food_yam.png', 57.00, 1.90, 0.20, 12.40, '维C 5mg、维B1 0.05mg', '钾 213mg、磷 34mg、镁 14mg', '蒸、煮粥、炖汤、清炒', '山药是药食同源食材，含有黏液蛋白，有助于健脾养胃', 0, 0, '2026-04-24 11:17:14', '2026-04-24 11:17:14');
INSERT INTO `food_info` VALUES (27, 13, '玉米', '/uploads/food_corn.png', 112.00, 4.00, 1.20, 22.80, '维B1 0.16mg、维C 7mg、叶酸 46μg', '钾 218mg、磷 89mg、镁 37mg', '煮、蒸、烤、炒', '玉米是粗粮代表，富含膳食纤维和叶黄素，对眼睛有保护作用', 0, 0, '2026-04-24 11:17:14', '2026-04-24 11:17:14');
INSERT INTO `food_info` VALUES (28, 13, '燕麦', '/uploads/food_oats.png', 389.00, 16.90, 6.90, 66.30, '维B1 0.76mg、维E 3.4mg', '铁 4.7mg、锌 3.6mg、镁 177mg', '煮粥、泡牛奶、做烘焙、做能量棒', '燕麦是低GI粗粮，富含β-葡聚糖，有助于降低胆固醇和血糖', 0, 0, '2026-04-24 11:17:14', '2026-04-24 11:17:14');
INSERT INTO `food_info` VALUES (29, 33, '苹果', '/uploads/food_apple.png', 52.00, 0.30, 0.20, 11.40, '维C 4.6mg、维K 2.2μg', '钾 107mg、磷 11mg、钙 6mg', '直接食用、榨汁、做沙拉、烤苹果', '苹果富含果胶和多酚类物质，每天一个苹果有助于维持健康', 0, 0, '2026-04-24 11:17:14', '2026-04-24 11:17:14');
INSERT INTO `food_info` VALUES (30, 33, '香蕉', '/uploads/food_banana.png', 89.00, 1.10, 0.30, 22.80, '维C 8.7mg、维B6 0.37mg', '钾 358mg、镁 27mg、磷 22mg', '直接食用、做奶昔、搭配燕麦、做面包', '香蕉是运动前后的理想食物，富含钾元素，能快速补充能量', 0, 0, '2026-04-24 11:17:14', '2026-04-24 11:17:14');
INSERT INTO `food_info` VALUES (31, 51, '鳕鱼', '/uploads/food_cod.png', 82.00, 17.80, 0.70, 0.00, '维D 1μg、维B12 0.9μg、维E 0.6mg', '硒 28μg、磷 203mg、钾 340mg', '清蒸、煎、烤、炖', '鳕鱼肉质细嫩，高蛋白低脂肪，DHA含量丰富，适合各年龄段食用', 0, 0, '2026-04-24 11:17:14', '2026-04-24 11:17:14');

-- ----------------------------
-- Table structure for food_recipe
-- ----------------------------
DROP TABLE IF EXISTS `food_recipe`;
CREATE TABLE `food_recipe`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '食谱ID',
  `recipe_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '食谱名称',
  `meal_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '餐次类型（breakfast/lunch/dinner/snack）',
  `total_calories` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '总热量',
  `suitable_crowd` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '适合人群',
  `cooking_steps` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '烹饪步骤',
  `image` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '食谱图片',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '描述',
  `status` int NOT NULL DEFAULT 0 COMMENT '状态（0正常 1禁用）',
  `deleted` int NOT NULL DEFAULT 0 COMMENT '逻辑删除',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '食谱表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of food_recipe
-- ----------------------------
INSERT INTO `food_recipe` VALUES (1, '元气满满早餐碗', 'breakfast', 420.00, '上班族、学生', '1. 大米淘洗干净煮成白粥\n2. 鸡蛋煮至全熟，剥壳对半切开\n3. 牛奶倒入杯中微波加热1分钟\n4. 核桃仁取几颗放在粥上点缀\n5. 搭配一起食用', '/uploads/recipe_breakfast_bowl.png', '经典中式早餐组合，碳水蛋白质搭配均衡，简单快手适合工作日早晨', 0, 0, '2026-04-23 08:14:48', '2026-04-24 11:56:40');
INSERT INTO `food_recipe` VALUES (2, '全麦鸡蛋三明治', 'breakfast', 380.00, '减脂人群、白领', '1. 面粉制成的全麦吐司两片放入烤面包机\n2. 鸡蛋打散加盐煎成薄蛋饼\n3. 生菜洗净沥干铺在吐司上\n4. 放上蛋饼、番茄片，盖上另一片吐司\n5. 对角切开装盘，搭配牛奶', '/uploads/recipe_egg_sandwich.png', '西式轻食早餐，低脂高蛋白，膳食纤维丰富，饱腹感强', 0, 0, '2026-04-23 08:14:48', '2026-04-24 11:56:40');
INSERT INTO `food_recipe` VALUES (3, '红薯燕麦牛奶杯', 'breakfast', 310.00, '养生人群、老年人', '1. 红薯洗净切小块蒸熟\n2. 牛奶倒入碗中\n3. 放入蒸好的红薯块，轻轻压碎一部分\n4. 撒上杏仁碎\n5. 可根据喜好加少许蜂蜜', '/uploads/recipe_sweet_potato_milk.png', '软糯香甜的早餐选择，红薯富含膳食纤维促进消化，适合肠胃不好的人', 0, 0, '2026-04-23 08:14:48', '2026-04-24 11:56:40');
INSERT INTO `food_recipe` VALUES (4, '番茄鸡蛋盖浇饭', 'lunch', 520.00, '大众人群', '1. 大米淘洗后煮成米饭\n2. 番茄切十字花刀用开水烫去皮切块\n3. 鸡蛋打散炒至凝固盛出\n4. 锅中留底油炒番茄出汁，加少许糖和盐\n5. 倒入鸡蛋翻炒均匀\n6. 浇在米饭上即可', '/uploads/recipe_tomato_egg_rice.png', '家常味道的经典盖浇饭，番茄红素搭配优质蛋白，酸甜开胃又营养', 0, 0, '2026-04-23 08:14:48', '2026-04-24 11:56:40');
INSERT INTO `food_recipe` VALUES (5, '鸡胸肉蔬菜沙拉', 'lunch', 350.00, '健身人群、减脂人群', '1. 鸡胸肉用盐和黑胡椒腌制15分钟\n2. 平底锅少油煎至两面金黄切片\n3. 生菜撕成小块铺底\n4. 黄瓜切片、番茄切块摆放\n5. 胡萝卜切丝点缀\n6. 淋上橄榄油和柠檬汁拌匀', '/uploads/recipe_chicken_salad.png', '高蛋白低碳水的健身餐，蔬菜种类丰富维生素全面，饱腹不长胖', 0, 0, '2026-04-23 08:14:48', '2026-04-24 11:56:40');
INSERT INTO `food_recipe` VALUES (6, '菠菜豆腐汤配米饭', 'lunch', 450.00, '素食者、老年人', '1. 大米煮成白米饭\n2. 豆腐切成小方块\n3. 菠菜焯水切段\n4. 锅中加清水烧开放入豆腐煮3分钟\n5. 加入菠菜段、盐和香油调味\n6. 搭配米饭食用', '/uploads/recipe_spinach_tofu_soup.png', '清淡养胃的午餐搭配，植物蛋白和铁质丰富，适合不喜油腻的人群', 0, 0, '2026-04-23 08:14:48', '2026-04-24 11:56:40');
INSERT INTO `food_recipe` VALUES (7, '土豆炖牛肉套餐', 'lunch', 580.00, '体力劳动者、青少年', '1. 牛腱肉切块焯水去血沫\n2. 土豆去皮切滚刀块\n3. 胡萝卜切块备用\n4. 热锅加油炒香姜蒜，放入牛肉翻炒\n5. 加酱油、料酒和足量水炖40分钟\n6. 放入土豆和胡萝卜继续炖20分钟\n7. 调味收汁，搭配米饭', '/uploads/recipe_beef_potato_stew.png', '经典家常硬菜，牛肉补充蛋白和铁质，土豆饱腹感强，适合需要体力的人', 0, 0, '2026-04-23 08:14:48', '2026-04-24 11:56:40');
INSERT INTO `food_recipe` VALUES (8, '三文鱼蔬菜餐', 'dinner', 400.00, '白领、注重心血管健康人群', '1. 三文鱼用盐和柠檬汁腌制10分钟\n2. 平底锅少油煎至两面微焦\n3. 菠菜焯水后挤干水分摆盘\n4. 胡萝卜切丝用橄榄油快炒\n5. 三文鱼切块放在蔬菜上\n6. 淋上酱油和少许芥末', '/uploads/recipe_salmon_veggie.png', '富含Omega-3的健康晚餐，搭配绿色蔬菜维生素丰富，清淡不负担', 0, 0, '2026-04-23 08:14:48', '2026-04-24 11:56:40');
INSERT INTO `food_recipe` VALUES (9, '虾仁炒蛋配时蔬', 'dinner', 380.00, '大众人群、孕妇', '1. 虾仁洗净加料酒腌制\n2. 鸡蛋打散加少许盐\n3. 锅中油热先炒鸡蛋盛出\n4. 再炒虾仁至变色加入鸡蛋\n5. 另起锅炒菠菜作为配菜\n6. 搭配少量米饭食用', '/uploads/recipe_shrimp_egg.png', '两道小菜搭配的轻食晚餐，虾仁和鸡蛋都是优质蛋白，清爽不油腻', 0, 0, '2026-04-23 08:14:48', '2026-04-24 11:56:40');
INSERT INTO `food_recipe` VALUES (10, '清炒时蔬拼盘', 'dinner', 280.00, '减脂人群、素食主义者', '1. 菠菜焯水切段\n2. 黄瓜切片\n3. 胡萝卜切丝\n4. 豆腐切片煎至两面金黄\n5. 分别将蔬菜快炒调味\n6. 摆盘搭配在一起', '/uploads/recipe_veggie_platter.png', '低卡高纤维的晚餐选择，多种蔬菜搭配营养均衡，适合减脂期间食用', 0, 0, '2026-04-23 08:14:48', '2026-04-24 11:56:40');
INSERT INTO `food_recipe` VALUES (11, '水果酸奶杯', 'snack', 180.00, '女性、儿童、办公室人群', '1. 草莓洗净切半\n2. 橙子剥皮取果肉切块\n3. 牛奶（可换成酸奶效果更好）倒入杯中\n4. 放入水果块\n5. 撒上杏仁碎作为点缀', '/uploads/recipe_fruit_yogurt.png', '营养丰富的下午茶选择，维C含量高有助于增强免疫力，酸甜可口', 0, 0, '2026-04-23 08:14:48', '2026-04-24 11:56:40');
INSERT INTO `food_recipe` VALUES (12, '坚果能量小食', 'snack', 250.00, '上班族、学生、健身人群', '1. 核桃取仁掰成小块\n2. 杏仁取适量\n3. 黄豆提前炒熟\n4. 三种混合在一起装入小碗\n5. 每次取一小把作为加餐', '/uploads/recipe_nut_snack.png', '天然能量补给站，坚果和豆类富含优质脂肪和植物蛋白，少量即可补充能量', 0, 0, '2026-04-23 08:14:48', '2026-04-24 11:56:40');
INSERT INTO `food_recipe` VALUES (13, '1', 'breakfast', 0.00, '1', '1', '/uploads/b42e59a54c4d4b7980f30bf0676d6050.jpg', '11', 0, 1, '2026-04-23 08:50:06', '2026-04-23 08:50:16');
INSERT INTO `food_recipe` VALUES (14, '水果燕麦早餐碗', 'breakfast', 380.00, '白领、学生、养生人群', '1. 燕麦片倒入碗中，加入热牛奶浸泡5分钟\n2. 香蕉切片摆在燕麦上\n3. 苹果切小丁点缀\n4. 撒上少许杏仁碎\n5. 可淋上少许蜂蜜调味', '/uploads/recipe_fruit_oatmeal.png', '营养全面的快手早餐，燕麦提供持久饱腹感，水果补充维生素和天然甜味', 0, 0, '2026-04-24 11:20:49', '2026-04-24 11:20:49');
INSERT INTO `food_recipe` VALUES (15, '山药小米养胃粥', 'breakfast', 290.00, '肠胃不好人群、老年人、儿童', '1. 大米和小米混合淘洗干净\n2. 山药去皮切小丁\n3. 锅中加水烧开放入米和山药\n4. 大火煮开转小火熬30分钟\n5. 出锅前加少许枸杞点缀', '/uploads/recipe_yam_congee.png', '健脾养胃的经典粥品，山药绵软香甜，搭配小米温和易消化', 0, 0, '2026-04-24 11:20:49', '2026-04-24 11:20:49');
INSERT INTO `food_recipe` VALUES (16, '西兰花鸡胸肉便当', 'lunch', 420.00, '健身人群、减脂人群、上班族', '1. 鸡胸肉切块用生抽和黑胡椒腌制15分钟\n2. 西兰花掰成小朵焯水断生\n3. 锅中少油炒鸡胸肉至变色\n4. 加入西兰花翻炒，调入蚝油和盐\n5. 搭配少量米饭装入便当盒', '/uploads/recipe_broccoli_chicken.png', '高蛋白低脂肪的健身便当，西兰花和鸡胸肉搭配是经典的增肌减脂组合', 0, 0, '2026-04-24 11:20:49', '2026-04-24 11:20:49');
INSERT INTO `food_recipe` VALUES (17, '玉米排骨汤套餐', 'lunch', 550.00, '大众人群、儿童、老年人', '1. 排骨焯水去血沫\n2. 玉米切段，胡萝卜切块\n3. 砂锅加水放入排骨大火烧开\n4. 转小火加入玉米和胡萝卜炖40分钟\n5. 加盐调味，搭配米饭食用', '/uploads/recipe_corn_rib_soup.png', '清甜滋补的家常汤品，玉米的甜味融入汤中，排骨补充蛋白质和钙质', 0, 0, '2026-04-24 11:20:49', '2026-04-24 11:20:49');
INSERT INTO `food_recipe` VALUES (18, '清蒸鳕鱼配时蔬', 'dinner', 350.00, '白领、孕妇、老年人', '1. 鳕鱼解冻后用葱姜料酒腌制10分钟\n2. 盘底铺一层葱丝和姜片\n3. 鳕鱼放上，大火蒸8分钟\n4. 淋上蒸鱼豉油，撒葱丝\n5. 搭配焯水的西兰花和胡萝卜', '/uploads/recipe_cod_steamed.png', '清淡营养的晚餐选择，鳕鱼肉质嫩滑，富含DHA和优质蛋白', 0, 0, '2026-04-24 11:20:49', '2026-04-24 11:20:49');
INSERT INTO `food_recipe` VALUES (19, '缤纷蔬果沙拉', 'dinner', 260.00, '减脂人群、素食者、女性', '1. 紫甘蓝切细丝\n2. 玉米粒煮熟沥水\n3. 黄瓜切片，番茄切块\n4. 所有食材混合放入大碗\n5. 淋上橄榄油和柠檬汁拌匀', '/uploads/recipe_purple_salad.png', '低卡高纤维的轻食晚餐，色彩缤纷食欲满满，紫甘蓝花青素抗氧化', 0, 0, '2026-04-24 11:20:49', '2026-04-24 11:20:49');

-- ----------------------------
-- Table structure for food_recipe_item
-- ----------------------------
DROP TABLE IF EXISTS `food_recipe_item`;
CREATE TABLE `food_recipe_item`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `recipe_id` bigint NOT NULL COMMENT '食谱ID',
  `food_id` bigint NOT NULL COMMENT '食材ID',
  `amount` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '用量',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'g' COMMENT '单位',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_recipe_id`(`recipe_id` ASC) USING BTREE,
  INDEX `idx_food_id`(`food_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 51 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '食谱食材关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of food_recipe_item
-- ----------------------------
INSERT INTO `food_recipe_item` VALUES (1, 1, 1, 80.00, 'g');
INSERT INTO `food_recipe_item` VALUES (2, 1, 17, 60.00, 'g');
INSERT INTO `food_recipe_item` VALUES (3, 1, 18, 250.00, 'ml');
INSERT INTO `food_recipe_item` VALUES (4, 1, 21, 15.00, 'g');
INSERT INTO `food_recipe_item` VALUES (5, 2, 2, 60.00, 'g');
INSERT INTO `food_recipe_item` VALUES (6, 2, 17, 60.00, 'g');
INSERT INTO `food_recipe_item` VALUES (7, 2, 6, 30.00, 'g');
INSERT INTO `food_recipe_item` VALUES (8, 2, 8, 50.00, 'g');
INSERT INTO `food_recipe_item` VALUES (9, 2, 18, 200.00, 'ml');
INSERT INTO `food_recipe_item` VALUES (10, 3, 3, 150.00, 'g');
INSERT INTO `food_recipe_item` VALUES (11, 3, 18, 200.00, 'ml');
INSERT INTO `food_recipe_item` VALUES (12, 3, 22, 10.00, 'g');
INSERT INTO `food_recipe_item` VALUES (13, 4, 1, 150.00, 'g');
INSERT INTO `food_recipe_item` VALUES (14, 4, 8, 200.00, 'g');
INSERT INTO `food_recipe_item` VALUES (15, 4, 17, 120.00, 'g');
INSERT INTO `food_recipe_item` VALUES (16, 5, 14, 150.00, 'g');
INSERT INTO `food_recipe_item` VALUES (17, 5, 6, 50.00, 'g');
INSERT INTO `food_recipe_item` VALUES (18, 5, 9, 80.00, 'g');
INSERT INTO `food_recipe_item` VALUES (19, 5, 8, 60.00, 'g');
INSERT INTO `food_recipe_item` VALUES (20, 5, 7, 30.00, 'g');
INSERT INTO `food_recipe_item` VALUES (21, 6, 1, 120.00, 'g');
INSERT INTO `food_recipe_item` VALUES (22, 6, 19, 200.00, 'g');
INSERT INTO `food_recipe_item` VALUES (23, 6, 5, 100.00, 'g');
INSERT INTO `food_recipe_item` VALUES (24, 7, 13, 150.00, 'g');
INSERT INTO `food_recipe_item` VALUES (25, 7, 4, 150.00, 'g');
INSERT INTO `food_recipe_item` VALUES (26, 7, 7, 80.00, 'g');
INSERT INTO `food_recipe_item` VALUES (27, 7, 1, 130.00, 'g');
INSERT INTO `food_recipe_item` VALUES (28, 8, 15, 150.00, 'g');
INSERT INTO `food_recipe_item` VALUES (29, 8, 5, 100.00, 'g');
INSERT INTO `food_recipe_item` VALUES (30, 8, 7, 60.00, 'g');
INSERT INTO `food_recipe_item` VALUES (31, 9, 16, 100.00, 'g');
INSERT INTO `food_recipe_item` VALUES (32, 9, 17, 120.00, 'g');
INSERT INTO `food_recipe_item` VALUES (33, 9, 5, 80.00, 'g');
INSERT INTO `food_recipe_item` VALUES (34, 9, 1, 60.00, 'g');
INSERT INTO `food_recipe_item` VALUES (35, 10, 5, 100.00, 'g');
INSERT INTO `food_recipe_item` VALUES (36, 10, 9, 100.00, 'g');
INSERT INTO `food_recipe_item` VALUES (37, 10, 7, 80.00, 'g');
INSERT INTO `food_recipe_item` VALUES (38, 10, 19, 150.00, 'g');
INSERT INTO `food_recipe_item` VALUES (39, 11, 10, 100.00, 'g');
INSERT INTO `food_recipe_item` VALUES (40, 11, 11, 80.00, 'g');
INSERT INTO `food_recipe_item` VALUES (41, 11, 18, 150.00, 'ml');
INSERT INTO `food_recipe_item` VALUES (42, 11, 22, 10.00, 'g');
INSERT INTO `food_recipe_item` VALUES (48, 12, 21, 15.00, 'g');
INSERT INTO `food_recipe_item` VALUES (49, 12, 22, 15.00, 'g');
INSERT INTO `food_recipe_item` VALUES (50, 12, 20, 10.00, 'g');
INSERT INTO `food_recipe_item` VALUES (51, 14, 28, 60.00, 'g');
INSERT INTO `food_recipe_item` VALUES (52, 14, 18, 200.00, 'ml');
INSERT INTO `food_recipe_item` VALUES (53, 14, 30, 80.00, 'g');
INSERT INTO `food_recipe_item` VALUES (54, 14, 29, 50.00, 'g');
INSERT INTO `food_recipe_item` VALUES (55, 14, 22, 10.00, 'g');
INSERT INTO `food_recipe_item` VALUES (56, 15, 1, 50.00, 'g');
INSERT INTO `food_recipe_item` VALUES (57, 15, 26, 150.00, 'g');
INSERT INTO `food_recipe_item` VALUES (58, 16, 14, 150.00, 'g');
INSERT INTO `food_recipe_item` VALUES (59, 16, 24, 150.00, 'g');
INSERT INTO `food_recipe_item` VALUES (60, 16, 1, 80.00, 'g');
INSERT INTO `food_recipe_item` VALUES (61, 17, 27, 200.00, 'g');
INSERT INTO `food_recipe_item` VALUES (62, 17, 7, 80.00, 'g');
INSERT INTO `food_recipe_item` VALUES (63, 17, 1, 120.00, 'g');
INSERT INTO `food_recipe_item` VALUES (64, 18, 31, 200.00, 'g');
INSERT INTO `food_recipe_item` VALUES (65, 18, 24, 100.00, 'g');
INSERT INTO `food_recipe_item` VALUES (66, 18, 7, 60.00, 'g');
INSERT INTO `food_recipe_item` VALUES (67, 19, 25, 80.00, 'g');
INSERT INTO `food_recipe_item` VALUES (68, 19, 27, 60.00, 'g');
INSERT INTO `food_recipe_item` VALUES (69, 19, 9, 80.00, 'g');
INSERT INTO `food_recipe_item` VALUES (70, 19, 8, 60.00, 'g');

-- ----------------------------
-- Table structure for recommend_record
-- ----------------------------
DROP TABLE IF EXISTS `recommend_record`;
CREATE TABLE `recommend_record`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '记录ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `recommend_date` date NOT NULL COMMENT '推荐日期',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '推荐内容（JSON）',
  `source` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'AI' COMMENT '来源（RULE/AI）',
  `feedback` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '用户反馈（like/dislike/adopted/ignored）',
  `status` int NOT NULL DEFAULT 0 COMMENT '状态（0正常 1已过期）',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_recommend_date`(`recommend_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '推荐记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of recommend_record
-- ----------------------------
INSERT INTO `recommend_record` VALUES (1, 2, '2026-04-24', '{\n  \"breakfast\": {\n    \"name\": \"元气满满早餐碗\",\n    \"foods\": [\"大米\", \"鸡蛋\", \"牛奶\", \"菠菜\"],\n    \"calories\": 450,\n    \"description\": \"以大米为基础，搭配鸡蛋和牛奶，加入菠菜提升营养，清淡可口。\"\n  },\n  \"lunch\": {\n    \"name\": \"鸡胸肉蔬菜沙拉\",\n    \"foods\": [\"鸡胸肉\", \"生菜\", \"黄瓜\", \"番茄\", \"胡萝卜\"],\n    \"calories\": 500,\n    \"description\": \"选用鸡胸肉搭配多种新鲜蔬菜，清爽低脂，适合清淡饮食。\"\n  },\n  \"dinner\": {\n    \"name\": \"番茄鸡蛋盖浇饭\",\n    \"foods\": [\"大米\", \"番茄\", \"鸡蛋\"],\n    \"calories\": 527,\n    \"description\": \"以米饭为主食，搭配番茄和鸡蛋，简单美味，符合清淡饮食需求。\"\n  },\n  \"totalCalories\": 1477,\n  \"nutritionAdvice\": \"今日总热量为1477kcal，低于目标热量1977kcal，建议适当增加健康脂肪（如坚果或橄榄油）以满足能量需求。\"\n}', 'AI', NULL, 0, '2026-04-24 10:58:48', '2026-04-24 10:58:48');
INSERT INTO `recommend_record` VALUES (2, 2, '2026-04-24', '{\n  \"breakfast\": {\n    \"name\": \"元气满满早餐碗\",\n    \"foods\": [\"大米\", \"鸡蛋\", \"胡萝卜\", \"菠菜\"],\n    \"calories\": 450,\n    \"description\": \"一碗以大米为基础，搭配炒鸡蛋、胡萝卜和菠菜的营养早餐，清淡又健康。\"\n  },\n  \"lunch\": {\n    \"name\": \"番茄鸡蛋盖浇饭\",\n    \"foods\": [\"大米\", \"番茄\", \"鸡蛋\", \"生菜\"],\n    \"calories\": 500,\n    \"description\": \"米饭搭配番茄炒鸡蛋和生菜，简单又美味，满足辣味需求。\"\n  },\n  \"dinner\": {\n    \"name\": \"虾仁炒蛋配时蔬\",\n    \"foods\": [\"虾仁\", \"鸡蛋\", \"黄瓜\", \"胡萝卜\"],\n    \"calories\": 550,\n    \"description\": \"以虾仁和鸡蛋为主料，搭配清炒时蔬，清爽又有营养。\"\n  },\n  \"totalCalories\": 1500,\n  \"nutritionAdvice\": \"虽然您今天想吃点辣的，但为了保持清淡饮食的习惯，建议适量加入辣椒或辣酱调味，同时确保食材新鲜且烹饪方式健康。\"\n}', 'AI', NULL, 0, '2026-04-24 10:59:14', '2026-04-24 10:59:14');
INSERT INTO `recommend_record` VALUES (3, 2, '2026-04-24', '{\n  \"breakfast\": {\n    \"name\": \"元气满满早餐碗\",\n    \"foods\": [\"大米\", \"牛奶\", \"鸡蛋\", \"菠菜\"],\n    \"calories\": 450,\n    \"description\": \"以大米为基础，搭配牛奶和鸡蛋提供蛋白质，加入菠菜补充维生素和矿物质。\"\n  },\n  \"lunch\": {\n    \"name\": \"番茄鸡蛋盖浇饭\",\n    \"foods\": [\"大米\", \"番茄\", \"鸡蛋\", \"胡萝卜\"],\n    \"calories\": 520,\n    \"description\": \"米饭作为主食，搭配番茄和鸡蛋提供丰富的维生素和蛋白质，胡萝卜增加膳食纤维。\"\n  },\n  \"dinner\": {\n    \"name\": \"清炒时蔬拼盘\",\n    \"foods\": [\"茼蒿\", \"生菜\", \"黄瓜\", \"胡萝卜\"],\n    \"calories\": 380,\n    \"description\": \"以茼蒿为主料，搭配生菜、黄瓜和胡萝卜，清淡健康，富含膳食纤维和维生素。\"\n  },\n  \"totalCalories\": 1350,\n  \"nutritionAdvice\": \"您的饮食方案总热量为1350 kcal，低于每日目标热量1977 kcal，建议在晚餐或加餐中适当增加高蛋白食物（如鸡胸肉、豆腐等）以满足能量需求。\"\n}', 'AI', NULL, 0, '2026-04-24 11:04:29', '2026-04-24 11:04:29');
INSERT INTO `recommend_record` VALUES (4, 2, '2026-04-24', '{\n  \"breakfast\": {\n    \"name\": \"牛肉蔬菜粥\",\n    \"foods\": [\"牛腱肉\", \"大米\", \"胡萝卜\", \"菠菜\"],\n    \"calories\": 450,\n    \"description\": \"将牛腱肉切片与大米一起煮成粥，加入胡萝卜和菠菜增加营养和口感。\"\n  },\n  \"lunch\": {\n    \"name\": \"鸡胸肉蔬菜沙拉\",\n    \"foods\": [\"鸡胸肉\", \"生菜\", \"黄瓜\", \"番茄\"],\n    \"calories\": 400,\n    \"description\": \"将鸡胸肉煮熟后切片，搭配新鲜的生菜、黄瓜和番茄，清淡可口。\"\n  },\n  \"dinner\": {\n    \"name\": \"土豆炖牛肉套餐\",\n    \"foods\": [\"牛腱肉\", \"土豆\", \"胡萝卜\", \"米饭\"],\n    \"calories\": 627,\n    \"description\": \"将牛腱肉与土豆和胡萝卜一同炖煮，搭配米饭食用，营养均衡。\"\n  },\n  \"totalCalories\": 1477,\n  \"nutritionAdvice\": \"您的饮食方案热量稍低于目标热量，建议适当增加一些健康脂肪来源（如坚果或橄榄油）以满足每日需求。\"\n}', 'AI', NULL, 0, '2026-04-24 11:04:50', '2026-04-24 11:04:50');
INSERT INTO `recommend_record` VALUES (5, 2, '2026-04-24', '{\n  \"breakfast\": {\n    \"name\": \"元气满满早餐碗\",\n    \"foods\": [\"大米\", \"鸡蛋\", \"牛奶\", \"菠菜\"],\n    \"calories\": 450,\n    \"description\": \"一碗由大米、鸡蛋、牛奶和菠菜组成的营养早餐，提供丰富的蛋白质和维生素。\"\n  },\n  \"lunch\": {\n    \"name\": \"鸡胸肉蔬菜沙拉\",\n    \"foods\": [\"鸡胸肉\", \"生菜\", \"黄瓜\", \"番茄\", \"橄榄油\"],\n    \"calories\": 500,\n    \"description\": \"一份以鸡胸肉为主，搭配生菜、黄瓜和番茄的清爽沙拉，富含蛋白质和纤维。\"\n  },\n  \"dinner\": {\n    \"name\": \"三文鱼蔬菜餐\",\n    \"foods\": [\"三文鱼\", \"胡萝卜\", \"土豆\", \"菠菜\"],\n    \"calories\": 600,\n    \"description\": \"一份包含三文鱼、胡萝卜、土豆和菠菜的健康晚餐，提供优质蛋白和多种维生素。\"\n  },\n  \"totalCalories\": 1550,\n  \"nutritionAdvice\": \"您的总热量摄入为1550kcal，低于目标热量1977kcal。建议在午餐或晚餐中增加一些健康脂肪（如坚果或橄榄油）以提高热量摄入，并确保均衡饮食。\"\n}', 'AI', NULL, 0, '2026-04-24 11:05:04', '2026-04-24 11:05:04');
INSERT INTO `recommend_record` VALUES (6, 1, '2026-04-24', '{\n  \"breakfast\": {\n    \"name\": \"元气满满早餐碗\",\n    \"foods\": [\"燕麦\", \"牛奶\", \"香蕉\", \"核桃\"],\n    \"calories\": 350,\n    \"description\": \"燕麦搭配牛奶，加入切片香蕉和少量核桃，营养丰富且易于消化。\"\n  },\n  \"lunch\": {\n    \"name\": \"鸡胸肉蔬菜沙拉\",\n    \"foods\": [\"鸡胸肉\", \"生菜\", \"黄瓜\", \"番茄\", \"西兰花\"],\n    \"calories\": 400,\n    \"description\": \"烤鸡胸肉搭配新鲜生菜、黄瓜、番茄和西兰花，清爽健康。\"\n  },\n  \"dinner\": {\n    \"name\": \"三文鱼蔬菜餐\",\n    \"foods\": [\"三文鱼\", \"胡萝卜\", \"菠菜\", \"糙米\"],\n    \"calories\": 450,\n    \"description\": \"清蒸三文鱼搭配炒胡萝卜和菠菜，再配以糙米，均衡又美味。\"\n  },\n  \"totalCalories\": 1200,\n  \"nutritionAdvice\": \"建议每日摄入约2000-2500千卡，根据个人活动量调整。保持蛋白质、碳水化合物和脂肪的平衡，多吃蔬菜水果，适量饮水。\"\n}', 'AI', NULL, 0, '2026-04-24 13:07:36', '2026-04-24 13:07:36');
INSERT INTO `recommend_record` VALUES (7, 4, '2026-04-18', '{\"breakfast\":{\"name\":\"全麦鸡蛋三明治\",\"foods\":[\"面粉\",\"鸡蛋\",\"生菜\",\"番茄\"],\"calories\":380},\"lunch\":{\"name\":\"鸡胸肉蔬菜沙拉\",\"foods\":[\"鸡胸肉\",\"生菜\",\"黄瓜\",\"番茄\"],\"calories\":350},\"dinner\":{\"name\":\"土豆炖牛肉套餐\",\"foods\":[\"牛腱肉\",\"土豆\",\"胡萝卜\",\"大米\"],\"calories\":580},\"totalCalories\":1310,\"nutritionAdvice\":\"热量偏低，建议加餐补充坚果。\"}', 'AI', 'like', 0, '2026-04-18 08:30:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (8, 5, '2026-04-18', '{\"breakfast\":{\"name\":\"红薯燕麦牛奶杯\",\"foods\":[\"红薯\",\"牛奶\",\"杏仁\"],\"calories\":310},\"lunch\":{\"name\":\"菠菜豆腐汤配米饭\",\"foods\":[\"大米\",\"豆腐\",\"菠菜\"],\"calories\":450},\"dinner\":{\"name\":\"清炒时蔬拼盘\",\"foods\":[\"菠菜\",\"黄瓜\",\"胡萝卜\",\"豆腐\"],\"calories\":280},\"totalCalories\":1040,\"nutritionAdvice\":\"总热量较低，注意补充蛋白质。\"}', 'AI', 'adopted', 0, '2026-04-18 09:15:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (9, 6, '2026-04-18', '{\"breakfast\":{\"name\":\"元气满满早餐碗\",\"foods\":[\"大米\",\"鸡蛋\",\"牛奶\"],\"calories\":420},\"lunch\":{\"name\":\"番茄鸡蛋盖浇饭\",\"foods\":[\"大米\",\"番茄\",\"鸡蛋\"],\"calories\":520},\"dinner\":{\"name\":\"三文鱼蔬菜餐\",\"foods\":[\"三文鱼\",\"菠菜\",\"胡萝卜\"],\"calories\":400},\"totalCalories\":1340,\"nutritionAdvice\":\"饮食均衡，注意控制盐分摄入。\"}', 'AI', NULL, 0, '2026-04-18 14:00:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (10, 2, '2026-04-19', '{\"breakfast\":{\"name\":\"水果燕麦早餐碗\",\"foods\":[\"燕麦\",\"牛奶\",\"香蕉\",\"苹果\"],\"calories\":380},\"lunch\":{\"name\":\"西兰花鸡胸肉便当\",\"foods\":[\"鸡胸肉\",\"西兰花\",\"大米\"],\"calories\":420},\"dinner\":{\"name\":\"清蒸鳕鱼配时蔬\",\"foods\":[\"鳕鱼\",\"西兰花\",\"胡萝卜\"],\"calories\":350},\"totalCalories\":1150,\"nutritionAdvice\":\"营养搭配良好，可适量增加碳水摄入。\"}', 'AI', 'like', 0, '2026-04-19 08:45:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (11, 4, '2026-04-19', '{\"breakfast\":{\"name\":\"元气满满早餐碗\",\"foods\":[\"大米\",\"鸡蛋\",\"牛奶\",\"核桃\"],\"calories\":420},\"lunch\":{\"name\":\"土豆炖牛肉套餐\",\"foods\":[\"牛腱肉\",\"土豆\",\"胡萝卜\",\"大米\"],\"calories\":580},\"dinner\":{\"name\":\"虾仁炒蛋配时蔬\",\"foods\":[\"虾仁\",\"鸡蛋\",\"菠菜\",\"大米\"],\"calories\":380},\"totalCalories\":1380,\"nutritionAdvice\":\"蛋白质摄入充足，建议多吃蔬菜。\"}', 'AI', 'adopted', 0, '2026-04-19 07:50:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (12, 7, '2026-04-19', '{\"breakfast\":{\"name\":\"红薯燕麦牛奶杯\",\"foods\":[\"红薯\",\"牛奶\",\"杏仁\"],\"calories\":310},\"lunch\":{\"name\":\"清炒时蔬拼盘\",\"foods\":[\"菠菜\",\"黄瓜\",\"胡萝卜\",\"豆腐\"],\"calories\":280},\"dinner\":{\"name\":\"菠菜豆腐汤配米饭\",\"foods\":[\"大米\",\"豆腐\",\"菠菜\"],\"calories\":450},\"totalCalories\":1040,\"nutritionAdvice\":\"素食方案营养均衡，建议补充维生素B12。\"}', 'AI', NULL, 0, '2026-04-19 10:20:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (13, 8, '2026-04-19', '{\"breakfast\":{\"name\":\"全麦鸡蛋三明治\",\"foods\":[\"面粉\",\"鸡蛋\",\"生菜\"],\"calories\":380},\"lunch\":{\"name\":\"鸡胸肉蔬菜沙拉\",\"foods\":[\"鸡胸肉\",\"生菜\",\"黄瓜\",\"番茄\"],\"calories\":350},\"dinner\":{\"name\":\"三文鱼蔬菜餐\",\"foods\":[\"三文鱼\",\"菠菜\",\"胡萝卜\"],\"calories\":400},\"totalCalories\":1130,\"nutritionAdvice\":\"运动量大建议增加热量摄入到2500kcal以上。\"}', 'AI', 'like', 0, '2026-04-19 11:00:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (14, 2, '2026-04-20', '{\"breakfast\":{\"name\":\"山药小米养胃粥\",\"foods\":[\"大米\",\"山药\"],\"calories\":290},\"lunch\":{\"name\":\"玉米排骨汤套餐\",\"foods\":[\"玉米\",\"胡萝卜\",\"大米\"],\"calories\":550},\"dinner\":{\"name\":\"缤纷蔬果沙拉\",\"foods\":[\"紫甘蓝\",\"玉米\",\"黄瓜\",\"番茄\"],\"calories\":260},\"totalCalories\":1100,\"nutritionAdvice\":\"今日清淡养胃，适合休息日。\"}', 'AI', 'adopted', 0, '2026-04-20 08:00:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (15, 5, '2026-04-20', '{\"breakfast\":{\"name\":\"酸奶水果杯\",\"foods\":[\"牛奶\",\"草莓\",\"橙子\",\"杏仁\"],\"calories\":180},\"lunch\":{\"name\":\"菠菜豆腐汤配米饭\",\"foods\":[\"大米\",\"豆腐\",\"菠菜\"],\"calories\":450},\"dinner\":{\"name\":\"虾仁炒蛋配时蔬\",\"foods\":[\"虾仁\",\"鸡蛋\",\"菠菜\"],\"calories\":380},\"totalCalories\":1010,\"nutritionAdvice\":\"早餐热量偏低，建议增加主食。\"}', 'AI', NULL, 0, '2026-04-20 08:30:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (16, 6, '2026-04-20', '{\"breakfast\":{\"name\":\"全麦鸡蛋三明治\",\"foods\":[\"面粉\",\"鸡蛋\",\"生菜\"],\"calories\":380},\"lunch\":{\"name\":\"番茄鸡蛋盖浇饭\",\"foods\":[\"大米\",\"番茄\",\"鸡蛋\"],\"calories\":520},\"dinner\":{\"name\":\"清炒时蔬拼盘\",\"foods\":[\"菠菜\",\"黄瓜\",\"胡萝卜\",\"豆腐\"],\"calories\":280},\"totalCalories\":1180,\"nutritionAdvice\":\"控制碳水摄入，多吃蔬菜有助控制血压。\"}', 'AI', 'like', 0, '2026-04-20 09:45:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (17, 7, '2026-04-20', '{\"breakfast\":{\"name\":\"红薯燕麦牛奶杯\",\"foods\":[\"红薯\",\"牛奶\",\"杏仁\"],\"calories\":310},\"lunch\":{\"name\":\"清炒时蔬拼盘\",\"foods\":[\"菠菜\",\"黄瓜\",\"胡萝卜\",\"豆腐\"],\"calories\":280},\"dinner\":{\"name\":\"菠菜豆腐汤配米饭\",\"foods\":[\"大米\",\"豆腐\",\"菠菜\"],\"calories\":450},\"totalCalories\":1040,\"nutritionAdvice\":\"建议午餐增加豆类蛋白质摄入。\"}', 'AI', 'adopted', 0, '2026-04-20 10:00:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (18, 8, '2026-04-20', '{\"breakfast\":{\"name\":\"元气满满早餐碗\",\"foods\":[\"大米\",\"鸡蛋\",\"牛奶\",\"核桃\"],\"calories\":420},\"lunch\":{\"name\":\"鸡胸肉蔬菜沙拉\",\"foods\":[\"鸡胸肉\",\"生菜\",\"黄瓜\",\"番茄\"],\"calories\":350},\"dinner\":{\"name\":\"土豆炖牛肉套餐\",\"foods\":[\"牛腱肉\",\"土豆\",\"胡萝卜\",\"大米\"],\"calories\":580},\"totalCalories\":1350,\"nutritionAdvice\":\"增肌期间蛋白质摄入需要更高，建议加餐。\"}', 'AI', NULL, 0, '2026-04-20 14:30:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (19, 2, '2026-04-21', '{\"breakfast\":{\"name\":\"元气满满早餐碗\",\"foods\":[\"大米\",\"鸡蛋\",\"牛奶\",\"菠菜\"],\"calories\":450},\"lunch\":{\"name\":\"鸡胸肉蔬菜沙拉\",\"foods\":[\"鸡胸肉\",\"生菜\",\"黄瓜\",\"番茄\"],\"calories\":350},\"dinner\":{\"name\":\"虾仁炒蛋配时蔬\",\"foods\":[\"虾仁\",\"鸡蛋\",\"菠菜\"],\"calories\":380},\"totalCalories\":1180,\"nutritionAdvice\":\"今日搭配均衡，继续保持。\"}', 'AI', 'like', 0, '2026-04-21 08:15:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (20, 4, '2026-04-21', '{\"breakfast\":{\"name\":\"全麦鸡蛋三明治\",\"foods\":[\"面粉\",\"鸡蛋\",\"生菜\",\"番茄\"],\"calories\":380},\"lunch\":{\"name\":\"土豆炖牛肉套餐\",\"foods\":[\"牛腱肉\",\"土豆\",\"胡萝卜\",\"大米\"],\"calories\":580},\"dinner\":{\"name\":\"三文鱼蔬菜餐\",\"foods\":[\"三文鱼\",\"菠菜\",\"胡萝卜\"],\"calories\":400},\"totalCalories\":1360,\"nutritionAdvice\":\"Omega-3摄入良好，继续保持鱼类摄入。\"}', 'AI', 'adopted', 0, '2026-04-21 07:40:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (21, 7, '2026-04-21', '{\"breakfast\":{\"name\":\"水果燕麦早餐碗\",\"foods\":[\"燕麦\",\"牛奶\",\"香蕉\",\"苹果\"],\"calories\":380},\"lunch\":{\"name\":\"菠菜豆腐汤配米饭\",\"foods\":[\"大米\",\"豆腐\",\"菠菜\"],\"calories\":450},\"dinner\":{\"name\":\"清炒时蔬拼盘\",\"foods\":[\"菠菜\",\"黄瓜\",\"胡萝卜\",\"豆腐\"],\"calories\":280},\"totalCalories\":1110,\"nutritionAdvice\":\"素食搭配合理，坚果可作为加餐选择。\"}', 'AI', NULL, 0, '2026-04-21 09:30:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (22, 8, '2026-04-21', '{\"breakfast\":{\"name\":\"元气满满早餐碗\",\"foods\":[\"大米\",\"鸡蛋\",\"牛奶\",\"核桃\"],\"calories\":420},\"lunch\":{\"name\":\"西兰花鸡胸肉便当\",\"foods\":[\"鸡胸肉\",\"西兰花\",\"大米\"],\"calories\":420},\"dinner\":{\"name\":\"土豆炖牛肉套餐\",\"foods\":[\"牛腱肉\",\"土豆\",\"胡萝卜\",\"大米\"],\"calories\":580},\"totalCalories\":1420,\"nutritionAdvice\":\"训练日建议额外补充蛋白粉。\"}', 'AI', 'like', 0, '2026-04-21 10:15:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (23, 2, '2026-04-22', '{\"breakfast\":{\"name\":\"水果燕麦早餐碗\",\"foods\":[\"燕麦\",\"牛奶\",\"香蕉\"],\"calories\":380},\"lunch\":{\"name\":\"番茄鸡蛋盖浇饭\",\"foods\":[\"大米\",\"番茄\",\"鸡蛋\"],\"calories\":520},\"dinner\":{\"name\":\"清蒸鳕鱼配时蔬\",\"foods\":[\"鳕鱼\",\"西兰花\",\"胡萝卜\"],\"calories\":350},\"totalCalories\":1250,\"nutritionAdvice\":\"晚餐清淡，睡眠质量会更好。\"}', 'AI', 'adopted', 0, '2026-04-22 08:00:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (24, 4, '2026-04-22', '{\"breakfast\":{\"name\":\"全麦鸡蛋三明治\",\"foods\":[\"面粉\",\"鸡蛋\",\"生菜\"],\"calories\":380},\"lunch\":{\"name\":\"鸡胸肉蔬菜沙拉\",\"foods\":[\"鸡胸肉\",\"生菜\",\"黄瓜\"],\"calories\":350},\"dinner\":{\"name\":\"虾仁炒蛋配时蔬\",\"foods\":[\"虾仁\",\"鸡蛋\",\"菠菜\"],\"calories\":380},\"totalCalories\":1110,\"nutritionAdvice\":\"高蛋白低碳水的一天，适合减脂。\"}', 'AI', NULL, 0, '2026-04-22 08:20:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (25, 5, '2026-04-22', '{\"breakfast\":{\"name\":\"酸奶水果杯\",\"foods\":[\"牛奶\",\"草莓\",\"橙子\"],\"calories\":180},\"lunch\":{\"name\":\"清炒时蔬拼盘\",\"foods\":[\"菠菜\",\"黄瓜\",\"胡萝卜\",\"豆腐\"],\"calories\":280},\"dinner\":{\"name\":\"菠菜豆腐汤配米饭\",\"foods\":[\"大米\",\"豆腐\",\"菠菜\"],\"calories\":450},\"totalCalories\":910,\"nutritionAdvice\":\"热量偏低，建议午餐增加主食。\"}', 'AI', 'like', 0, '2026-04-22 09:00:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (26, 6, '2026-04-22', '{\"breakfast\":{\"name\":\"红薯燕麦牛奶杯\",\"foods\":[\"红薯\",\"牛奶\"],\"calories\":310},\"lunch\":{\"name\":\"菠菜豆腐汤配米饭\",\"foods\":[\"大米\",\"豆腐\",\"菠菜\"],\"calories\":450},\"dinner\":{\"name\":\"缤纷蔬果沙拉\",\"foods\":[\"紫甘蓝\",\"黄瓜\",\"番茄\"],\"calories\":260},\"totalCalories\":1020,\"nutritionAdvice\":\"低盐低脂方案，有助于血压管理。\"}', 'AI', 'adopted', 0, '2026-04-22 10:00:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (27, 8, '2026-04-22', '{\"breakfast\":{\"name\":\"元气满满早餐碗\",\"foods\":[\"大米\",\"鸡蛋\",\"牛奶\"],\"calories\":420},\"lunch\":{\"name\":\"土豆炖牛肉套餐\",\"foods\":[\"牛腱肉\",\"土豆\",\"胡萝卜\"],\"calories\":580},\"dinner\":{\"name\":\"三文鱼蔬菜餐\",\"foods\":[\"三文鱼\",\"菠菜\",\"胡萝卜\"],\"calories\":400},\"totalCalories\":1400,\"nutritionAdvice\":\"持续高蛋白摄入，增肌效果显著。\"}', 'AI', NULL, 0, '2026-04-22 11:30:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (28, 10, '2026-04-22', '{\"breakfast\":{\"name\":\"山药小米养胃粥\",\"foods\":[\"大米\",\"山药\"],\"calories\":290},\"lunch\":{\"name\":\"番茄鸡蛋盖浇饭\",\"foods\":[\"大米\",\"番茄\",\"鸡蛋\"],\"calories\":520},\"dinner\":{\"name\":\"清炒时蔬拼盘\",\"foods\":[\"菠菜\",\"黄瓜\",\"胡萝卜\"],\"calories\":280},\"totalCalories\":1090,\"nutritionAdvice\":\"地中海饮食建议增加鱼类和橄榄油。\"}', 'AI', 'like', 0, '2026-04-22 14:00:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (29, 2, '2026-04-23', '{\"breakfast\":{\"name\":\"山药小米养胃粥\",\"foods\":[\"大米\",\"山药\"],\"calories\":290},\"lunch\":{\"name\":\"西兰花鸡胸肉便当\",\"foods\":[\"鸡胸肉\",\"西兰花\",\"大米\"],\"calories\":420},\"dinner\":{\"name\":\"虾仁炒蛋配时蔬\",\"foods\":[\"虾仁\",\"鸡蛋\",\"菠菜\"],\"calories\":380},\"totalCalories\":1090,\"nutritionAdvice\":\"养胃又营养的一天。\"}', 'AI', 'adopted', 0, '2026-04-23 08:10:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (30, 4, '2026-04-23', '{\"breakfast\":{\"name\":\"全麦鸡蛋三明治\",\"foods\":[\"面粉\",\"鸡蛋\",\"生菜\"],\"calories\":380},\"lunch\":{\"name\":\"土豆炖牛肉套餐\",\"foods\":[\"牛腱肉\",\"土豆\",\"胡萝卜\"],\"calories\":580},\"dinner\":{\"name\":\"鸡胸肉蔬菜沙拉\",\"foods\":[\"鸡胸肉\",\"生菜\",\"黄瓜\"],\"calories\":350},\"totalCalories\":1310,\"nutritionAdvice\":\"蛋白质摄入达标，运动后记得补充碳水。\"}', 'AI', 'like', 0, '2026-04-23 07:45:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (31, 5, '2026-04-23', '{\"breakfast\":{\"name\":\"红薯燕麦牛奶杯\",\"foods\":[\"红薯\",\"牛奶\",\"杏仁\"],\"calories\":310},\"lunch\":{\"name\":\"菠菜豆腐汤配米饭\",\"foods\":[\"大米\",\"豆腐\",\"菠菜\"],\"calories\":450},\"dinner\":{\"name\":\"清蒸鳕鱼配时蔬\",\"foods\":[\"鳕鱼\",\"西兰花\",\"胡萝卜\"],\"calories\":350},\"totalCalories\":1110,\"nutritionAdvice\":\"低脂鱼类搭配蔬菜，非常适合。\"}', 'AI', NULL, 0, '2026-04-23 09:00:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (32, 7, '2026-04-23', '{\"breakfast\":{\"name\":\"水果燕麦早餐碗\",\"foods\":[\"燕麦\",\"牛奶\",\"苹果\"],\"calories\":380},\"lunch\":{\"name\":\"清炒时蔬拼盘\",\"foods\":[\"菠菜\",\"黄瓜\",\"胡萝卜\",\"豆腐\"],\"calories\":280},\"dinner\":{\"name\":\"菠菜豆腐汤配米饭\",\"foods\":[\"大米\",\"豆腐\",\"菠菜\"],\"calories\":450},\"totalCalories\":1110,\"nutritionAdvice\":\"素食营养全面，铁质需要关注。\"}', 'AI', 'adopted', 0, '2026-04-23 10:30:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (33, 8, '2026-04-23', '{\"breakfast\":{\"name\":\"元气满满早餐碗\",\"foods\":[\"大米\",\"鸡蛋\",\"牛奶\",\"核桃\"],\"calories\":420},\"lunch\":{\"name\":\"鸡胸肉蔬菜沙拉\",\"foods\":[\"鸡胸肉\",\"生菜\",\"黄瓜\",\"番茄\"],\"calories\":350},\"dinner\":{\"name\":\"土豆炖牛肉套餐\",\"foods\":[\"牛腱肉\",\"土豆\",\"胡萝卜\"],\"calories\":580},\"totalCalories\":1350,\"nutritionAdvice\":\"增肌期保持蛋白质充足。\"}', 'AI', 'like', 0, '2026-04-23 09:45:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (34, 9, '2026-04-23', '{\"breakfast\":{\"name\":\"全麦鸡蛋三明治\",\"foods\":[\"面粉\",\"鸡蛋\",\"生菜\"],\"calories\":380},\"lunch\":{\"name\":\"番茄鸡蛋盖浇饭\",\"foods\":[\"大米\",\"番茄\",\"鸡蛋\"],\"calories\":520},\"dinner\":{\"name\":\"清炒时蔬拼盘\",\"foods\":[\"菠菜\",\"黄瓜\",\"胡萝卜\"],\"calories\":280},\"totalCalories\":1180,\"nutritionAdvice\":\"基础搭配合理，建议完善健康档案获取更精准推荐。\"}', 'AI', NULL, 0, '2026-04-23 11:20:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (35, 10, '2026-04-23', '{\"breakfast\":{\"name\":\"水果燕麦早餐碗\",\"foods\":[\"燕麦\",\"牛奶\",\"香蕉\"],\"calories\":380},\"lunch\":{\"name\":\"三文鱼蔬菜餐\",\"foods\":[\"三文鱼\",\"菠菜\",\"胡萝卜\"],\"calories\":400},\"dinner\":{\"name\":\"缤纷蔬果沙拉\",\"foods\":[\"紫甘蓝\",\"黄瓜\",\"番茄\"],\"calories\":260},\"totalCalories\":1040,\"nutritionAdvice\":\"地中海饮食理念执行良好。\"}', 'AI', 'adopted', 0, '2026-04-23 12:15:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (36, 4, '2026-04-24', '{\"breakfast\":{\"name\":\"全麦鸡蛋三明治\",\"foods\":[\"面粉\",\"鸡蛋\",\"生菜\"],\"calories\":380},\"lunch\":{\"name\":\"西兰花鸡胸肉便当\",\"foods\":[\"鸡胸肉\",\"西兰花\",\"大米\"],\"calories\":420},\"dinner\":{\"name\":\"三文鱼蔬菜餐\",\"foods\":[\"三文鱼\",\"菠菜\",\"胡萝卜\"],\"calories\":400},\"totalCalories\":1200,\"nutritionAdvice\":\"高蛋白搭配合理。\"}', 'AI', NULL, 0, '2026-04-24 08:00:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (37, 5, '2026-04-24', '{\"breakfast\":{\"name\":\"酸奶水果杯\",\"foods\":[\"牛奶\",\"草莓\",\"橙子\"],\"calories\":180},\"lunch\":{\"name\":\"清炒时蔬拼盘\",\"foods\":[\"菠菜\",\"黄瓜\",\"胡萝卜\",\"豆腐\"],\"calories\":280},\"dinner\":{\"name\":\"清蒸鳕鱼配时蔬\",\"foods\":[\"鳕鱼\",\"西兰花\"],\"calories\":350},\"totalCalories\":810,\"nutritionAdvice\":\"低脂方案执行中。\"}', 'AI', NULL, 0, '2026-04-24 08:30:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (38, 6, '2026-04-24', '{\"breakfast\":{\"name\":\"红薯燕麦牛奶杯\",\"foods\":[\"红薯\",\"牛奶\"],\"calories\":310},\"lunch\":{\"name\":\"番茄鸡蛋盖浇饭\",\"foods\":[\"大米\",\"番茄\",\"鸡蛋\"],\"calories\":520},\"dinner\":{\"name\":\"清炒时蔬拼盘\",\"foods\":[\"菠菜\",\"黄瓜\",\"胡萝卜\"],\"calories\":280},\"totalCalories\":1110,\"nutritionAdvice\":\"低盐饮食有助于血压管理。\"}', 'AI', 'like', 0, '2026-04-24 09:00:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (39, 7, '2026-04-24', '{\"breakfast\":{\"name\":\"水果燕麦早餐碗\",\"foods\":[\"燕麦\",\"牛奶\",\"苹果\"],\"calories\":380},\"lunch\":{\"name\":\"菠菜豆腐汤配米饭\",\"foods\":[\"大米\",\"豆腐\",\"菠菜\"],\"calories\":450},\"dinner\":{\"name\":\"清炒时蔬拼盘\",\"foods\":[\"菠菜\",\"黄瓜\",\"胡萝卜\"],\"calories\":280},\"totalCalories\":1110,\"nutritionAdvice\":\"素食搭配良好。\"}', 'AI', NULL, 0, '2026-04-24 09:15:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (40, 8, '2026-04-24', '{\"breakfast\":{\"name\":\"全麦鸡蛋三明治\",\"foods\":[\"面粉\",\"鸡蛋\",\"生菜\"],\"calories\":380},\"lunch\":{\"name\":\"土豆炖牛肉套餐\",\"foods\":[\"牛腱肉\",\"土豆\",\"胡萝卜\"],\"calories\":580},\"dinner\":{\"name\":\"鸡胸肉蔬菜沙拉\",\"foods\":[\"鸡胸肉\",\"生菜\",\"黄瓜\"],\"calories\":350},\"totalCalories\":1310,\"nutritionAdvice\":\"增肌日蛋白质充足。\"}', 'AI', NULL, 0, '2026-04-24 10:00:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (41, 9, '2026-04-24', '{\"breakfast\":{\"name\":\"元气满满早餐碗\",\"foods\":[\"大米\",\"鸡蛋\",\"牛奶\"],\"calories\":420},\"lunch\":{\"name\":\"鸡胸肉蔬菜沙拉\",\"foods\":[\"鸡胸肉\",\"生菜\",\"黄瓜\"],\"calories\":350},\"dinner\":{\"name\":\"虾仁炒蛋配时蔬\",\"foods\":[\"虾仁\",\"鸡蛋\",\"菠菜\"],\"calories\":380},\"totalCalories\":1150,\"nutritionAdvice\":\"均衡饮食，建议完善健康档案。\"}', 'AI', NULL, 0, '2026-04-24 11:00:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (42, 10, '2026-04-24', '{\"breakfast\":{\"name\":\"山药小米养胃粥\",\"foods\":[\"大米\",\"山药\"],\"calories\":290},\"lunch\":{\"name\":\"三文鱼蔬菜餐\",\"foods\":[\"三文鱼\",\"菠菜\",\"胡萝卜\"],\"calories\":400},\"dinner\":{\"name\":\"缤纷蔬果沙拉\",\"foods\":[\"紫甘蓝\",\"黄瓜\",\"番茄\"],\"calories\":260},\"totalCalories\":950,\"nutritionAdvice\":\"地中海饮食继续保持。\"}', 'AI', 'like', 0, '2026-04-24 12:00:00', '2026-04-24 16:27:08');
INSERT INTO `recommend_record` VALUES (43, 1, '2026-04-24', '{\"breakfast\":{\"name\":\"水果燕麦早餐碗\",\"foods\":[\"燕麦\",\"牛奶\",\"香蕉\"],\"calories\":380},\"lunch\":{\"name\":\"番茄鸡蛋盖浇饭\",\"foods\":[\"大米\",\"番茄\",\"鸡蛋\"],\"calories\":520},\"dinner\":{\"name\":\"清蒸鳕鱼配时蔬\",\"foods\":[\"鳕鱼\",\"西兰花\",\"胡萝卜\"],\"calories\":350},\"totalCalories\":1250,\"nutritionAdvice\":\"今日搭配合理，保持均衡饮食。\"}', 'AI', NULL, 0, '2026-04-24 14:00:00', '2026-04-24 16:27:08');

-- ----------------------------
-- Table structure for recommend_rule
-- ----------------------------
DROP TABLE IF EXISTS `recommend_rule`;
CREATE TABLE `recommend_rule`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '规则ID',
  `rule_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '规则名称',
  `condition_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '匹配条件（JSON）',
  `priority` int NULL DEFAULT 0 COMMENT '优先级',
  `status` int NOT NULL DEFAULT 0 COMMENT '状态（0启用 1禁用）',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '规则描述',
  `deleted` int NOT NULL DEFAULT 0 COMMENT '逻辑删除',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '推荐规则表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of recommend_rule
-- ----------------------------
INSERT INTO `recommend_rule` VALUES (1, '久坐上班族低卡方案', '{\"bmiRange\":\"18.5-24\",\"activityLevel\":[\"sedentary\",\"light\"],\"ageRange\":\"20-45\",\"caloriesRange\":\"1500-2000\",\"dietPreference\":\"清淡\"}', 10, 0, '适用于BMI正常、久坐或轻度活动的上班族，推荐热量在1500-2000kcal之间的清淡饮食方案', 0, '2026-04-24 13:21:20', '2026-04-24 13:21:20');
INSERT INTO `recommend_rule` VALUES (2, '健身增肌高蛋白方案', '{\"bmiRange\":\"18.5-28\",\"activityLevel\":[\"active\",\"very_active\"],\"ageRange\":\"18-40\",\"caloriesRange\":\"2200-3000\",\"gender\":1}', 20, 0, '适用于经常健身的男性用户，推荐高蛋白高热量饮食，帮助增肌塑形', 0, '2026-04-24 13:23:51', '2026-04-24 13:23:51');
INSERT INTO `recommend_rule` VALUES (3, '女性轻食减脂方案', '{\"bmiRange\":\"24-32\",\"activityLevel\":[\"sedentary\",\"light\"],\"ageRange\":\"20-45\",\"caloriesRange\":\"1200-1600\",\"gender\":2,\"dietPreference\":\"低脂\"}', 15, 0, '适用于BMI偏高的久坐女性，推荐低脂低卡饮食方案，帮助健康减脂', 0, '2026-04-24 13:23:51', '2026-04-24 13:23:51');
INSERT INTO `recommend_rule` VALUES (4, '青少年成长营养方案', '{\"ageRange\":\"12-18\",\"caloriesRange\":\"2000-2800\"}', 25, 0, '适用于12-18岁青少年，保证充足热量和均衡营养，支持身体发育', 0, '2026-04-24 13:23:51', '2026-04-24 13:23:51');
INSERT INTO `recommend_rule` VALUES (5, '中老年养生方案', '{\"activityLevel\":[\"sedentary\",\"light\"],\"ageRange\":\"50-80\",\"caloriesRange\":\"1400-1800\",\"dietPreference\":\"清淡\"}', 18, 0, '适用于中老年人群，推荐易消化、低盐清淡的饮食方案，注重钙质补充', 0, '2026-04-24 13:23:51', '2026-04-24 13:25:05');
INSERT INTO `recommend_rule` VALUES (6, '素食主义者方案', '{\"dietPreference\":\"素食\"}', 10, 0, '适用于素食偏好用户，推荐以豆制品、坚果、蔬菜为主的植物蛋白饮食方案', 0, '2026-04-24 13:23:51', '2026-04-24 13:23:51');
INSERT INTO `recommend_rule` VALUES (7, '运动后恢复方案', '{\"activityLevel\":[\"active\",\"very_active\"],\"caloriesRange\":\"1800-2500\"}', 12, 0, '适用于高强度运动后的用户，推荐富含碳水和蛋白质的恢复餐，帮助肌肉修复', 0, '2026-04-24 13:23:51', '2026-04-24 13:23:51');

-- ----------------------------
-- Table structure for sys_backup
-- ----------------------------
DROP TABLE IF EXISTS `sys_backup`;
CREATE TABLE `sys_backup`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '备份ID',
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '备份文件名',
  `file_size` bigint NULL DEFAULT 0 COMMENT '文件大小（字节）',
  `file_path` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '文件路径',
  `operator` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '操作人',
  `status` int NULL DEFAULT 0 COMMENT '状态（0成功 1失败）',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '数据备份记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_backup
-- ----------------------------

-- ----------------------------
-- Table structure for sys_log
-- ----------------------------
DROP TABLE IF EXISTS `sys_log`;
CREATE TABLE `sys_log`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '日志ID',
  `log_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'USER' COMMENT '日志类型（USER/ADMIN/SYSTEM）',
  `module` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '操作模块',
  `operation` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '操作类型',
  `method` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '请求方法',
  `params` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '请求参数',
  `result` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '返回结果',
  `ip` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'IP地址',
  `duration` bigint NULL DEFAULT NULL COMMENT '耗时（毫秒）',
  `user_id` bigint NULL DEFAULT NULL COMMENT '操作用户ID',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '操作用户名',
  `status` int NULL DEFAULT 0 COMMENT '操作状态（0成功 1失败）',
  `error_msg` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '错误信息',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_log_type`(`log_type` ASC) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_create_time`(`create_time` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '操作日志表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_log
-- ----------------------------

-- ----------------------------
-- Table structure for sys_menu
-- ----------------------------
DROP TABLE IF EXISTS `sys_menu`;
CREATE TABLE `sys_menu`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '菜单ID',
  `parent_id` bigint NULL DEFAULT 0 COMMENT '父菜单ID',
  `menu_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '菜单名称',
  `path` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '路由路径',
  `component` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '组件路径',
  `icon` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '菜单图标',
  `sort` int NULL DEFAULT 0 COMMENT '排序',
  `menu_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'M' COMMENT '菜单类型（M目录 C菜单 F按钮）',
  `permission` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '权限标识',
  `visible` int NULL DEFAULT 0 COMMENT '是否可见（0可见 1隐藏）',
  `status` int NOT NULL DEFAULT 0 COMMENT '状态（0正常 1禁用）',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 66 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '菜单权限表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_menu
-- ----------------------------
INSERT INTO `sys_menu` VALUES (1, 0, '首页', '/dashboard', 'dashboard/index', 'Odometer', 1, 'C', NULL, 0, 0, '2026-04-22 09:15:12', '2026-12-10 10:10:21');
INSERT INTO `sys_menu` VALUES (2, 0, '用户管理', '/user', NULL, 'User', 10, 'M', NULL, 0, 0, '2026-04-22 09:15:12', '2026-12-10 10:10:21');
INSERT INTO `sys_menu` VALUES (3, 0, '食材管理', '/food', NULL, 'Food', 20, 'M', NULL, 0, 0, '2026-04-22 09:15:12', '2026-12-10 10:10:21');
INSERT INTO `sys_menu` VALUES (4, 0, '饮食推荐', '/recommend', NULL, 'Dish', 30, 'M', NULL, 0, 0, '2026-04-22 09:15:12', '2026-12-10 10:10:21');
INSERT INTO `sys_menu` VALUES (5, 0, '饮食清单', '/diet-plan', 'diet-plan/index', 'ShoppingCart', 40, 'C', NULL, 0, 0, '2026-04-22 09:15:12', '2026-12-10 10:10:21');
INSERT INTO `sys_menu` VALUES (7, 0, '健康档案', '/health', 'health/index', 'FirstAidKit', 45, 'C', 'health:list', 0, 0, '2026-04-24 15:47:10', '2026-12-10 10:10:21');
INSERT INTO `sys_menu` VALUES (8, 0, '系统公告', '/notice', 'notice/index', 'Bell', 50, 'C', 'notice:list', 0, 0, '2026-04-24 16:23:05', '2026-12-10 10:10:21');
INSERT INTO `sys_menu` VALUES (21, 2, '用户列表', '/user/list', 'user/list/index', NULL, 1, 'C', 'user:list', 0, 0, '2026-04-22 09:15:12', '2026-12-10 10:10:21');
INSERT INTO `sys_menu` VALUES (22, 2, '个人中心', '/user/profile', 'user/profile/index', NULL, 2, 'C', 'user:profile', 0, 0, '2026-04-22 09:15:12', '2026-12-10 10:10:21');
INSERT INTO `sys_menu` VALUES (31, 3, '食材分类', '/food/category', 'food/category/index', NULL, 1, 'C', 'food:category', 0, 0, '2026-04-22 09:15:12', '2026-12-10 10:10:21');
INSERT INTO `sys_menu` VALUES (32, 3, '食材信息', '/food/list', 'food/list/index', NULL, 2, 'C', 'food:list', 0, 0, '2026-04-22 09:15:12', '2026-12-10 10:10:21');
INSERT INTO `sys_menu` VALUES (33, 3, '食谱管理', '/food/recipe', 'food/recipe/index', NULL, 3, 'C', 'food:recipe', 0, 0, '2026-04-22 09:15:12', '2026-12-10 10:10:21');
INSERT INTO `sys_menu` VALUES (41, 4, '每日推荐', '/recommend/daily', 'recommend/daily/index', NULL, 1, 'C', 'recommend:daily', 0, 0, '2026-04-22 09:15:12', '2026-12-10 10:10:21');
INSERT INTO `sys_menu` VALUES (42, 4, 'AI推荐', '/recommend/ai', 'recommend/ai/index', NULL, 2, 'C', 'recommend:ai', 0, 0, '2026-04-22 09:15:12', '2026-12-10 10:10:21');
INSERT INTO `sys_menu` VALUES (43, 4, '推荐规则', '/recommend/rule', 'recommend/RuleList', NULL, 3, 'C', 'recommend:rule', 0, 0, '2026-04-22 09:15:12', '2026-04-22 09:15:12');
INSERT INTO `sys_menu` VALUES (44, 4, '推荐记录', '/recommend/record', 'recommend/record/index', NULL, 4, 'C', 'recommend:record', 0, 0, '2026-04-22 09:15:12', '2026-12-10 10:10:21');

-- ----------------------------
-- Table structure for sys_notice
-- ----------------------------
DROP TABLE IF EXISTS `sys_notice`;
CREATE TABLE `sys_notice`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '公告标题',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '公告内容',
  `notice_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'notice' COMMENT '公告类型（notice通知/feature新功能/tip提示/warning警告）',
  `status` tinyint NULL DEFAULT 0 COMMENT '状态（0正常 1关闭）',
  `sort` int NULL DEFAULT 0 COMMENT '排序',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '删除标志（0正常 1删除）',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '系统公告' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_notice
-- ----------------------------
INSERT INTO `sys_notice` VALUES (1, 'AI智能推荐已上线', 'AI智能推荐功能已正式上线，快来体验通义千问为您定制的专属饮食方案', 'feature', 0, 1, 0, '2026-04-24 16:20:11', '2026-04-24 16:20:11');
INSERT INTO `sys_notice` VALUES (2, '系统运行正常', '系统运行正常，数据安全稳定，请放心使用', 'notice', 0, 2, 0, '2026-04-24 16:20:11', '2026-04-24 16:20:11');
INSERT INTO `sys_notice` VALUES (3, '完善健康档案', '完善健康档案可获得更精准的饮食推荐，快去补充您的健康信息吧', 'tip', 0, 3, 0, '2026-04-24 16:20:11', '2026-04-24 16:20:11');
INSERT INTO `sys_notice` VALUES (4, '食谱库已更新', '新增多款家常食谱，包含西兰花鸡胸肉便当、清蒸鳕鱼等健康菜品，欢迎查看', 'feature', 0, 4, 0, '2026-04-24 16:27:08', '2026-04-24 16:27:08');
INSERT INTO `sys_notice` VALUES (5, '健康饮食小贴士', '每餐建议蔬菜占比50%以上，优质蛋白25%，主食25%，这样的比例最有利于营养均衡', 'tip', 0, 5, 0, '2026-04-24 16:27:08', '2026-04-24 16:27:08');

-- ----------------------------
-- Table structure for sys_role
-- ----------------------------
DROP TABLE IF EXISTS `sys_role`;
CREATE TABLE `sys_role`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '角色ID',
  `role_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '角色名称',
  `role_key` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '角色标识',
  `sort` int NULL DEFAULT 0 COMMENT '排序',
  `status` int NOT NULL DEFAULT 0 COMMENT '状态（0正常 1禁用）',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_role_key`(`role_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '角色表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_role
-- ----------------------------
INSERT INTO `sys_role` VALUES (1, '管理员', 'ADMIN', 1, 0, '系统管理员', '2026-04-22 09:15:12', '2026-04-22 09:15:12');
INSERT INTO `sys_role` VALUES (2, '普通用户', 'USER', 2, 0, '普通用户', '2026-04-22 09:15:12', '2026-04-22 09:15:12');

-- ----------------------------
-- Table structure for sys_role_menu
-- ----------------------------
DROP TABLE IF EXISTS `sys_role_menu`;
CREATE TABLE `sys_role_menu`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `menu_id` bigint NOT NULL COMMENT '菜单ID',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_role_id`(`role_id` ASC) USING BTREE,
  INDEX `idx_menu_id`(`menu_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 36 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '角色菜单关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_role_menu
-- ----------------------------
INSERT INTO `sys_role_menu` VALUES (1, 1, 1);
INSERT INTO `sys_role_menu` VALUES (2, 1, 2);
INSERT INTO `sys_role_menu` VALUES (3, 1, 3);
INSERT INTO `sys_role_menu` VALUES (4, 1, 4);
INSERT INTO `sys_role_menu` VALUES (5, 1, 5);
INSERT INTO `sys_role_menu` VALUES (7, 1, 21);
INSERT INTO `sys_role_menu` VALUES (8, 1, 22);
INSERT INTO `sys_role_menu` VALUES (9, 1, 31);
INSERT INTO `sys_role_menu` VALUES (10, 1, 32);
INSERT INTO `sys_role_menu` VALUES (11, 1, 33);
INSERT INTO `sys_role_menu` VALUES (12, 1, 41);
INSERT INTO `sys_role_menu` VALUES (13, 1, 42);
INSERT INTO `sys_role_menu` VALUES (14, 1, 43);
INSERT INTO `sys_role_menu` VALUES (15, 1, 44);
INSERT INTO `sys_role_menu` VALUES (23, 2, 1);
INSERT INTO `sys_role_menu` VALUES (24, 2, 3);
INSERT INTO `sys_role_menu` VALUES (25, 2, 4);
INSERT INTO `sys_role_menu` VALUES (26, 2, 5);
INSERT INTO `sys_role_menu` VALUES (27, 2, 22);
INSERT INTO `sys_role_menu` VALUES (28, 2, 31);
INSERT INTO `sys_role_menu` VALUES (29, 2, 32);
INSERT INTO `sys_role_menu` VALUES (30, 2, 33);
INSERT INTO `sys_role_menu` VALUES (31, 2, 41);
INSERT INTO `sys_role_menu` VALUES (32, 2, 42);
INSERT INTO `sys_role_menu` VALUES (33, 2, 44);
INSERT INTO `sys_role_menu` VALUES (36, 1, 7);
INSERT INTO `sys_role_menu` VALUES (37, 2, 7);
INSERT INTO `sys_role_menu` VALUES (38, 1, 8);

-- ----------------------------
-- Table structure for sys_user
-- ----------------------------
DROP TABLE IF EXISTS `sys_user`;
CREATE TABLE `sys_user`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '用户名',
  `password` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '密码（明文）',
  `nickname` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '昵称',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '手机号',
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '邮箱',
  `avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '头像',
  `gender` tinyint NULL DEFAULT 0 COMMENT '性别（0未知 1男 2女）',
  `status` int NOT NULL DEFAULT 0 COMMENT '状态（0正常 1禁用）',
  `deleted` int NOT NULL DEFAULT 0 COMMENT '逻辑删除（0未删 1已删）',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_username`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_user
-- ----------------------------
INSERT INTO `sys_user` VALUES (1, 'admin', 'admin123', '系统管理员', '18899999999', NULL, '/uploads/301fff0fd5cb4eea8856994e63caa2d6.jpg', 1, 0, 0, '2026-04-22 09:15:12', '2026-04-22 09:15:12');
INSERT INTO `sys_user` VALUES (2, 'vv', '123456', 'vv', '18888888888', '222@qq.com', '/uploads/3c0b232a1faf48f9a9e854ac99309e97.jpg', 1, 0, 0, '2026-04-22 17:06:55', '2026-04-22 17:06:55');
INSERT INTO `sys_user` VALUES (3, 'ceshi', '123456', 'ceshi', NULL, NULL, NULL, 0, 0, 0, '2026-04-22 17:15:48', '2026-04-22 17:15:48');
INSERT INTO `sys_user` VALUES (4, 'zhangsan', '123456', '张三', '13800001111', 'zhangsan@qq.com', NULL, 1, 0, 0, '2026-04-18 09:20:00', '2026-04-24 16:27:08');
INSERT INTO `sys_user` VALUES (5, 'lisi', '123456', '李思雨', '13800002222', 'lisi@qq.com', NULL, 2, 0, 0, '2026-04-19 14:35:00', '2026-04-24 16:27:08');
INSERT INTO `sys_user` VALUES (6, 'wangwu', '123456', '王五', '13800003333', 'wangwu@qq.com', NULL, 1, 0, 0, '2026-04-20 08:10:00', '2026-04-24 16:27:08');
INSERT INTO `sys_user` VALUES (7, 'zhaoliu', '123456', '赵小六', '13800004444', 'zhaoliu@qq.com', NULL, 2, 0, 0, '2026-04-21 16:45:00', '2026-04-24 16:27:08');
INSERT INTO `sys_user` VALUES (8, 'sunqi', '123456', '孙七', '13800005555', 'sunqi@163.com', NULL, 1, 0, 0, '2026-04-22 10:00:00', '2026-04-24 16:27:08');
INSERT INTO `sys_user` VALUES (9, 'zhouba', '123456', '周八', '13800006666', NULL, NULL, 1, 0, 0, '2026-04-23 11:30:00', '2026-04-24 16:27:08');
INSERT INTO `sys_user` VALUES (10, 'wujiu', '123456', '吴九', '13800007777', 'wujiu@qq.com', NULL, 2, 0, 0, '2026-04-24 08:00:00', '2026-04-24 16:27:08');

-- ----------------------------
-- Table structure for sys_user_role
-- ----------------------------
DROP TABLE IF EXISTS `sys_user_role`;
CREATE TABLE `sys_user_role`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `role_id` bigint NOT NULL COMMENT '角色ID',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_role_id`(`role_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户角色关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_user_role
-- ----------------------------
INSERT INTO `sys_user_role` VALUES (2, 2, 2);
INSERT INTO `sys_user_role` VALUES (3, 1, 1);
INSERT INTO `sys_user_role` VALUES (4, 3, 2);
INSERT INTO `sys_user_role` VALUES (5, 4, 2);
INSERT INTO `sys_user_role` VALUES (6, 5, 2);
INSERT INTO `sys_user_role` VALUES (7, 6, 2);
INSERT INTO `sys_user_role` VALUES (8, 7, 2);
INSERT INTO `sys_user_role` VALUES (9, 8, 2);
INSERT INTO `sys_user_role` VALUES (10, 9, 2);
INSERT INTO `sys_user_role` VALUES (11, 10, 2);

-- ----------------------------
-- Table structure for user_health_profile
-- ----------------------------
DROP TABLE IF EXISTS `user_health_profile`;
CREATE TABLE `user_health_profile`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `height` decimal(5, 1) NULL DEFAULT NULL COMMENT '身高（cm）',
  `weight` decimal(5, 1) NULL DEFAULT NULL COMMENT '体重（kg）',
  `bmi` decimal(5, 2) NULL DEFAULT NULL COMMENT 'BMI指数',
  `age` int NULL DEFAULT NULL COMMENT '年龄',
  `gender` tinyint NULL DEFAULT 0 COMMENT '性别（0未知 1男 2女）',
  `activity_level` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'moderate' COMMENT '活动量（sedentary/light/moderate/active/very_active）',
  `diet_preference` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '饮食偏好',
  `allergens` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '过敏源',
  `disease_history` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '疾病史',
  `target_calories` decimal(10, 2) NULL DEFAULT NULL COMMENT '每日目标热量',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_user_id`(`user_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户健康档案表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user_health_profile
-- ----------------------------
INSERT INTO `user_health_profile` VALUES (1, 2, 178.0, 65.0, 20.52, 24, 1, 'sedentary', '清淡饮食', '', '无', 1977.00, '2026-04-24 10:55:17', '2026-04-24 10:55:17');
INSERT INTO `user_health_profile` VALUES (2, 1, 175.0, 72.0, 23.51, 30, 1, 'light', '均衡饮食', '', '无', 2200.00, '2026-04-18 10:00:00', '2026-04-24 16:27:08');
INSERT INTO `user_health_profile` VALUES (3, 4, 180.0, 78.0, 24.07, 28, 1, 'active', '高蛋白', '', '无', 2500.00, '2026-04-18 10:30:00', '2026-04-24 16:27:08');
INSERT INTO `user_health_profile` VALUES (4, 5, 163.0, 52.0, 19.57, 25, 2, 'light', '清淡低脂', '花生', '无', 1600.00, '2026-04-19 15:00:00', '2026-04-24 16:27:08');
INSERT INTO `user_health_profile` VALUES (5, 6, 172.0, 85.0, 28.73, 35, 1, 'sedentary', '低碳水', '', '高血压', 1800.00, '2026-04-20 09:00:00', '2026-04-24 16:27:08');
INSERT INTO `user_health_profile` VALUES (6, 7, 160.0, 48.0, 18.75, 22, 2, 'moderate', '素食', '海鲜', '无', 1700.00, '2026-04-21 17:00:00', '2026-04-24 16:27:08');
INSERT INTO `user_health_profile` VALUES (7, 8, 176.0, 70.0, 22.60, 40, 1, 'very_active', '高蛋白增肌', '', '无', 2800.00, '2026-04-22 10:30:00', '2026-04-24 16:27:08');
INSERT INTO `user_health_profile` VALUES (8, 10, 158.0, 55.0, 22.03, 30, 2, 'light', '地中海饮食', '', '无', 1900.00, '2026-04-24 08:30:00', '2026-04-24 16:27:08');

SET FOREIGN_KEY_CHECKS = 1;
