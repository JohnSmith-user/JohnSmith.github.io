# 1. 安装并加载必备包
if (!require("wordcloud2")) install.packages("wordcloud2")
if (!require("readr")) install.packages("readr")
if (!require("htmlwidgets")) install.packages("htmlwidgets")

library(wordcloud2)
library(readr)
library(htmlwidgets)

# 2. 读取词频数据（替换为你的文件路径！）
word_data <- read_csv(
  file = "D:/RStudio/4.29/乌合之众_词频统计.csv",  # 改为你的实际路径
  show_col_types = FALSE
)

# 3. 过滤低频词，避免词云拥挤
word_data_filtered <- word_data[word_data$freq >= 45, ]
word_data_filtered <- word_data_filtered[order(-word_data_filtered$freq), ]

# 4. 生成基础词云
base_cloud <- wordcloud2(
  data = word_data_filtered,
  size = 1.2,
  shape = "circle",
  color = "#3498db",
  backgroundColor = "#ffffff",
  minSize = 12,
  rotateRatio = 0.2
)

# 5. 注入悬浮放大的JS代码（核心，实现鼠标悬停放大）
hover_cloud <- onRender(
  base_cloud,
  '
  function(el, x) {
    // 找到所有词云文字元素
    const words = el.querySelectorAll("span");
    
    // 给每个词添加悬浮事件
    words.forEach(word => {
      // 鼠标悬浮时：放大+变色
      word.addEventListener("mouseover", function() {
        this.style.transform = "scale(1.5)";  // 放大1.5倍
        this.style.transition = "transform 0.2s ease";  // 平滑过渡
        this.style.color = "#e74c3c";  // 变为红色
        this.style.zIndex = "9999";    // 防止被其他词遮挡
      });
      
      // 鼠标离开时：恢复原状
      word.addEventListener("mouseout", function() {
        this.style.transform = "scale(1)";
        this.style.color = "#3498db";
        this.style.zIndex = "auto";
      });
    });
  }
  '
)

# 6. 预览和保存
print(hover_cloud)  # 在RStudio Viewer查看，悬浮即可放大
saveWidget(
  hover_cloud,
  "乌合之众_悬浮放大词云.html",
  selfcontained = TRUE  # 生成独立HTML，浏览器打开也能用
)
