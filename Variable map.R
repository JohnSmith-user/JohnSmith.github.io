# 1. 加载必要的库
library(mapchina)
library(ggplot2)
library(dplyr)

# 2. 准备您的人口数据 (2023年各省常住人口，单位：万人)
province_data <- data.frame(
  province = c("北京市", "天津市", "上海市", "重庆市", "河北省", "山西省", "辽宁省", 
               "吉林省", "黑龙江省", "江苏省", "浙江省", "安徽省", "福建省", "江西省",
               "山东省", "河南省", "湖北省", "湖南省", "广东省", "海南省", "四川省",
               "贵州省", "云南省", "陕西省", "甘肃省", "青海省", "台湾省", "内蒙古自治区",
               "广西壮族自治区", "宁夏回族自治区", "新疆维吾尔自治区", "西藏自治区"),
  population = c(2184, 1363, 2475, 3191, 7393, 3465, 4197, 2339, 3062, 
                 8526, 6627, 6121, 4183, 4515, 10123, 9872, 5844, 6568, 
                 12656, 1027, 8368, 3856, 4673, 3952, 2465, 594, 2337, 
                 2548, 5047, 729, 2585, 364)
)

# 3. 获取地图数据并合并
# 核心修正：将 china_map_sf 改为 china
china_map <- china

# 将人口数据合并到地图数据中
# 注意：地图中的省级名称存储在 Name_Province 列中
china_map_data <- china_map %>%
  left_join(province_data, by = c("Name_Province" = "province"))

# 4. 绘制地图
ggplot(china_map_data) +
  geom_sf(aes(fill = population), color = "white", size = 0.2) +
  scale_fill_viridis_c(option = "plasma", name = "人口（万人）", 
                       labels = scales::comma, na.value = "grey90") +
  labs(title = "2023年中国各省人口分布",
       subtitle = "数据来源：国家统计局",
       caption = "注：包含台湾省数据") +
  theme_minimal() +
  theme(legend.position = "right",
        plot.title = element_text(hjust = 0.5, face = "bold"),
        plot.subtitle = element_text(hjust = 0.5))

# ============================================
# 中国各省人口分布交互式地图
# ============================================
# 安装包
install.packages(c("plotly", "leaflet", "htmlwidgets"), 
                 repos = "https://cloud.r-project.org")
# 1. 加载必要的库
library(mapchina)
library(ggplot2)
library(dplyr)
library(plotly)

# 2. 准备人口数据
province_data <- data.frame(
  province = c("北京市", "天津市", "上海市", "重庆市", "河北省", "山西省", "辽宁省", 
               "吉林省", "黑龙江省", "江苏省", "浙江省", "安徽省", "福建省", "江西省",
               "山东省", "河南省", "湖北省", "湖南省", "广东省", "海南省", "四川省",
               "贵州省", "云南省", "陕西省", "甘肃省", "青海省", "台湾省", "内蒙古自治区",
               "广西壮族自治区", "宁夏回族自治区", "新疆维吾尔自治区", "西藏自治区"),
  population = c(2184, 1363, 2475, 3191, 7393, 3465, 4197, 2339, 3062, 
                 8526, 6627, 6121, 4183, 4515, 10123, 9872, 5844, 6568, 
                 12656, 1027, 8368, 3856, 4673, 3952, 2465, 594, 2337, 
                 2548, 5047, 729, 2585, 364)
)

# 3. 获取地图数据
china_map <- china

# 合并数据
china_map_data <- china_map %>%
  left_join(province_data, by = c("Name_Province" = "province"))

# 4. 创建用于显示的标签文本（直接在数据中创建）
china_map_data <- china_map_data %>%
  mutate(
    # 悬停和点击显示的文本
    display_text = paste0(
      "省份: ", Name_Province, "<br>",
      "人口: ", format(population, big.mark = ","), " 万人<br>",
      "占全国比例: ", sprintf("%.2f%%", population / sum(population, na.rm = TRUE) * 100)
    ),
    # 人口分组（用于更好的颜色区分）
    pop_group = cut(population, 
                    breaks = c(0, 1000, 3000, 5000, 8000, 12000, 15000),
                    labels = c("<1000万", "1000-3000万", "3000-5000万", 
                               "5000-8000万", "8000-12000万", ">12000万"))
  )

# 5. 方法一：使用plotly创建交互式地图（修正版）
cat("\n正在生成plotly交互式地图...\n")

# 创建基础ggplot对象（移除有问题的text和customdata）
p <- ggplot(china_map_data) +
  geom_sf(aes(fill = population,
              text = display_text),  # 只保留text，移除customdata
          color = "white", 
          size = 0.2) +
  scale_fill_viridis_c(
    option = "plasma", 
    name = "人口（万人）", 
    labels = scales::comma, 
    na.value = "grey90"
  ) +
  labs(title = "2023年中国各省人口分布",
       subtitle = "鼠标悬停查看详细数据 | 点击省份查看信息",
       caption = "数据来源：国家统计局 | 注：包含台湾省数据") +
  theme_minimal() +
  theme(
    legend.position = "right",
    plot.title = element_text(hjust = 0.5, size = 16, face = "bold"),
    plot.subtitle = element_text(hjust = 0.5, size = 10, color = "gray50"),
    plot.caption = element_text(hjust = 0, size = 8, color = "gray50")
  )

# 转换为plotly对象（去掉event_register）
interactive_map <- ggplotly(p, tooltip = "text") %>%
  layout(
    title = list(text = paste0(
      "<b>2023年中国各省人口分布</b><br>",
      "<sup>鼠标悬停查看数据 | 点击省份查看详情</sup>"
    )),
    hoverlabel = list(
      bgcolor = "white", 
      font = list(size = 12, family = "sans-serif", color = "black"),
      bordercolor = "gray"
    )
  ) %>%
  # 添加点击事件配置（使用config而非event_register）
  config(displayModeBar = TRUE, 
         modeBarButtonsToRemove = c("zoom2d", "pan2d", "select2d", "lasso2d"))

# 显示地图
print(interactive_map)