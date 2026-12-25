# WatchFit iOS + Apple Watch S7 旗舰版 (v1.2)

专为 **iPhone + Apple Watch Series 7 + 三分化力量训练** 打造的原生 iOS + watchOS 健身 App（纯 SwiftUI、零第三方重型 SDK，打包后 `.ipa` 体积仅约 **2–5 MB**）。

## 完整功能清单

1. **三分化智能训练系统** (`TrainingView.swift` / `TrainingExtras.swift`)
   - 内置经典三分化（胸三头 / 背二头 / 腿肩）+ PPL，自动推荐今日轮换训练日。
   - **热身组 (W) / 正式组 / 递减组 (D) + RPE 疲劳度 + 渐进超负荷提示**。
   - **动作器械永久备注**（记录凳子档位/握把类型，每次开练自动显示）+ **超级组（A/B）标记**。
   - **单动作 PR & 1RM 进步曲线** + **本周肌群有效组数** + **35 天打卡热力图** + **杠铃配重片计算器**。
   - **自动减载周（Deload）检测** + **周报战绩卡片**（累计举起吨数 / 折合小轿车数 / 最强 PR）。
2. **AI 拍照识别食物热量** (`FoodVisionAnalyzer.swift` / `PhotoCalorieSheet.swift`)
   - 在「饮食」页点击 **AI 拍照识别热量**，直接拍照或选相册，调用 Gemini Vision 自动识别菜名、估算克数、热量与三大营养素，支持微调后一键记入。
   - 在「我的 → AI 拍照识别热量设置」填入你的 Gemini API Key 即可开启。
3. **Apple Watch S7 睡眠深度分析 & 健康看板** (`HealthKitManager.swift` / `HealthDashboardView.swift`)
   - 解析深睡 / 核心 / REM / 清醒四阶段 + 睡眠评分 + 睡眠效率 + 近 7 天睡眠债 + 堆叠分期图表。
   - 7/14/30 天体重趋势、活动消耗、HRV、静息心率、近期手表体能训练。
4. **今日概览、饮水、补剂与体围** (`TodayView.swift` / `WeeklyReportAndBodyView.swift`)
   - 热量双环收支、每日饮水一键打卡（+250/+500ml）、晨起体重 & 7 日均重、补剂打卡（肌酸/蛋白粉/鱼油/维D3）、体围记录（腰/胸/臂/腿围）。
5. **锁屏灵动岛实时活动 (`WatchFitWidgets`) + Apple Watch S7 伴侣端 (`WatchFitWatch`)**
   - 组间休息倒计时自动同步到 iPhone 锁屏/灵动岛，并推送到 Apple Watch S7 震动提醒。
6. **侧载防丢备份 & 免费签名兜底** (`ToolsView.swift`)
   - 本地 JSON 一键导出 / 恢复到 iPhone「文件 / iCloud Drive」；支持 `watchfit://sync?...` 快捷指令一键写入手表数据。

---

## Windows 打包并安装到 iPhone

```powershell
cd F:\WatchFit-iOS
git init
git add .
git commit -m "WatchFit iOS + watchOS v1.2"
git branch -M main
git remote add origin https://github.com/<你的用户名>/WatchFit-iOS.git
git push -u origin main
```

1. 推送后打开 GitHub 仓库 → **Actions** → 等待 `Build WatchFit iOS IPA` 完成 → 下载 `WatchFit.ipa`。
2. Windows 用 **Sideloadly** 连数据线拖入 `WatchFit.ipa` 安装。
3. **免费 Apple ID 提示**：苹果免费账号最多同时签名 3 个 App ID（主 App + 灵动岛扩展 + Watch 伴侣端刚好占 3 个名额）。如果 Sideloadly 提示超出免费账号上限，勾选 Sideloadly 的「Remove App Extensions」即可保留主 App 的全部核心功能（训练/AI 拍照/饮食/睡眠分析/备份）。
