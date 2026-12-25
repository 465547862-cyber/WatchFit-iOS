import SwiftUI

struct ExerciseGuide: Identifiable {
    var id: String { exerciseName }
    let exerciseName: String
    let muscleGroup: MuscleGroup
    let targetMuscles: String
    let setup: String
    let execution: String
    let breathing: String
    let commonMistakes: [String]
    let coachTip: String
}

enum ExerciseGuideDatabase {
    static let guides: [String: ExerciseGuide] = {
        let list: [ExerciseGuide] = [
            ExerciseGuide(
                exerciseName: "蝴蝶机夹胸",
                muscleGroup: .chest,
                targetMuscles: "胸大肌中缝与整体（孤立预激活）",
                setup: "座椅调至手柄与胸中线齐平，沉肩微挺胸，肩胛骨稳定贴紧靠背，手肘微屈固定角度。",
                execution: "用大臂内侧向中间「拥抱」夹拢，顶峰停顿 1 秒主动挤压胸肌，离心慢放 2–3 秒至胸肌充分拉伸。",
                breathing: "夹拢发力时呼气，还原打开时吸气。",
                commonMistakes: ["耸肩借力导致三角肌前束酸痛", "肘关节过度伸直锁死", "还原过快失去离心张力"],
                coachTip: "谭成义体系推荐推日第一个动作先做蝴蝶机夹胸，帮神经提前建立胸肌发力感。"
            ),
            ExerciseGuide(
                exerciseName: "杠铃平板卧推",
                muscleGroup: .chest,
                targetMuscles: "胸大肌中部、三角肌前束、肱三头肌",
                setup: "双脚踩实地面，臀部和上背紧贴卧推凳，自然微拱腰，肩胛骨收紧下沉，握距约 1.5 倍肩宽。",
                execution: "手肘与躯干呈 45°–60° 角，慢放杠铃至乳头下方 1–2cm（离心 2 秒），发力垂直略向后上方推起。",
                breathing: "下放前吸气憋住核心（瓦式呼吸），推过粘滞点后呼气。",
                commonMistakes: ["手肘外展 90° 导致肩峰撞击", "推起时肩胛骨松散前引", "杠铃砸胸反弹借力"],
                coachTip: "质量大于重量：60kg 精准控制离心，远胜 100kg 借力砸胸。"
            ),
            ExerciseGuide(
                exerciseName: "上斜哑铃卧推",
                muscleGroup: .chest,
                targetMuscles: "胸大肌上束（锁骨部）、三角肌前束",
                setup: "哑铃凳调至 30°（避免超过 45° 变成练肩），沉肩挺胸，掌心略微内旋约 15°。",
                execution: "沿着斜上方轨迹下放至上胸外侧深拉伸，大臂内收向锁骨正上方推起，顶部不互相碰撞。",
                breathing: "下放吸气，推起呼气。",
                commonMistakes: ["凳角太陡（45°+）导致前束代偿", "哑铃下放过浅未拉满胸肌", "手腕后折压迫腕关节"],
                coachTip: "上胸是胸型饱满的关键，下放底部停顿 0.5 秒能显著提升募集感。"
            ),
            ExerciseGuide(
                exerciseName: "双杠臂屈伸",
                muscleGroup: .chest,
                targetMuscles: "胸大肌下束、肱三头肌",
                setup: "双手握紧双杠，身体略微前倾、含胸低头，双腿微屈交叉。",
                execution: "手肘略微向外打开，控制下放至大臂与地面平行，感受下胸拉伸后推起，顶部不完全锁死肘关节。",
                breathing: "下放吸气，推起呼气。",
                commonMistakes: ["身体完全垂直（主要变成练三头）", "耸肩缩脖子", "下放过深拉伤肩前囊"],
                coachTip: "若自重无法标准完成 8 次，先用辅助双杠机退阶，保证动作行程和稳定。"
            ),
            ExerciseGuide(
                exerciseName: "绳索夹胸(下胸)",
                muscleGroup: .chest,
                targetMuscles: "胸大肌下沿与内侧",
                setup: "滑轮调至高位，前弓步站稳，躯干前倾约 20°，沉肩挺胸。",
                execution: "双臂微屈固定，向小腹前下方（大腿根方向）合拢夹胸，顶峰挤压 1 秒后慢放。",
                breathing: "下夹呼气，还原吸气。",
                commonMistakes: ["用体重向前压借力", "手肘大幅弯曲变成推举"],
                coachTip: "挺胸不要驼背，想象用手肘内侧去互相靠近。"
            ),
            ExerciseGuide(
                exerciseName: "单手钢线下拉",
                muscleGroup: .back,
                targetMuscles: "背阔肌下沿与外侧（单侧孤立）",
                setup: "高位滑轮装 D 型单柄，单膝跪姿或坐姿，身体微向拉侧倾斜约 10°，另一手扶膝稳定躯干。",
                execution: "先沉肩启动，带动手肘贴近身体侧面向髋部口袋方向拉下，顶峰挤压背阔肌 1 秒，慢放充分拉伸。",
                breathing: "下拉呼气，还原吸气。",
                commonMistakes: ["身体过度摇晃借力", "手肘向后甩超过躯干太多变成后束发力"],
                coachTip: "谭成义拉日招牌动作：单侧训练能彻底解决左右背发力不均。"
            ),
            ExerciseGuide(
                exerciseName: "引体向上",
                muscleGroup: .back,
                targetMuscles: "背阔肌宽度、大圆肌、肱二头肌",
                setup: "正握略宽于肩，悬挂时先主动下沉肩胛骨（激活下斜方肌），核心收紧。",
                execution: "挺胸抬头，用背部发力将手肘向肋骨两侧下压，拉至下巴或上胸接近单杠，离心 2 秒慢放。",
                breathing: "上拉呼气，下放吸气。",
                commonMistakes: ["蹬腿甩腰借力", "下放直接松肩吊在关节上", "圆肩含胸只用手臂硬拉"],
                coachTip: "想象把单杠「掰弯」并往下拉向胸口，而不是人往上够。"
            ),
            ExerciseGuide(
                exerciseName: "高位下拉",
                muscleGroup: .back,
                targetMuscles: "背阔肌宽度、中下斜方肌",
                setup: "大腿卡紧挡板，握距约 1.3–1.5 倍肩宽，躯干微后仰 10°–15°（不要大幅后躺）。",
                execution: "先沉肩，手肘垂直向下拉至横杆接近锁骨，顶峰停顿 1 秒，慢放至肩胛完全上移拉伸。",
                breathing: "下拉呼气，还原吸气。",
                commonMistakes: ["身体大幅后仰变成划船", "耸肩导致上斜方肌紧张", "手腕过度内扣只用小臂拉"],
                coachTip: "双手像挂钩一样轻扣握把，把注意力放在手肘往下压。"
            ),
            ExerciseGuide(
                exerciseName: "坐姿绳索划船",
                muscleGroup: .back,
                targetMuscles: "背阔肌厚度、菱形肌、中下斜方肌",
                setup: "双脚踩实踏板，膝盖微屈，腰背挺直保持中立位。",
                execution: "手肘贴近躯干向肚脐方向后拉，顺势向后夹紧肩胛骨，停顿 1 秒后控制慢放拉伸上背。",
                breathing: "后拉呼气，还原吸气。",
                commonMistakes: ["前后大幅度晃腰借力", "圆背弯腰导致下背代偿"],
                coachTip: "拉向肚脐偏练背阔肌，宽把拉向胸口偏练上背厚度。"
            ),
            ExerciseGuide(
                exerciseName: "杠铃深蹲",
                muscleGroup: .legs,
                targetMuscles: "股四头肌、臀大肌、核心肌群",
                setup: "杠铃放于上斜方肌（高杠）或后束槽（低杠），双脚与肩同宽或略宽，脚尖微外展 15°–30°。",
                execution: "吸气收紧核心，屈髋屈膝同步下蹲至大腿与地面平行或略低，膝盖始终顺脚尖方向，脚掌三点踩实蹬起。",
                breathing: "下蹲前深吸气憋住核心，站起过半程后呼气。",
                commonMistakes: ["膝盖内扣", "脚后跟离地", "底部严重眨眼（骨盆后倾）"],
                coachTip: "先把地基（踝、膝、髋）热身充分，空杆 2 组找稳重心再加重。"
            ),
            ExerciseGuide(
                exerciseName: "罗马尼亚硬拉",
                muscleGroup: .legs,
                targetMuscles: "腘绳肌（大腿后侧）、臀大肌、竖脊肌",
                setup: "双脚与髋同宽，膝盖微屈 15° 并锁定角度，肩胛微收，杠铃紧贴大腿前侧。",
                execution: "保持脊柱中立，臀部主动向后推（髋铰链），杠铃沿大腿小腿垂直下放至膝下感到腘绳肌强烈拉伸，发力夹臀站直。",
                breathing: "下放前吸气收腹，顶髋站起呼气。",
                commonMistakes: ["弯腰拱背用下背硬拉", "膝盖越蹲越弯变成深蹲", "杠铃离身体太远"],
                coachTip: "下放深度以腘绳肌拉紧且腰背不圆为准，不必强行触地。"
            ),
            ExerciseGuide(
                exerciseName: "倒蹬机腿举",
                muscleGroup: .legs,
                targetMuscles: "股四头肌、臀大肌",
                setup: "腰臀紧贴靠背绝不悬空，双脚置于踏板中下部与肩同宽。",
                execution: "控制慢放至膝盖接近胸口（确保尾椎不离开靠背），发力蹬起但顶部绝不完全锁死膝关节。",
                breathing: "下放吸气，蹬起呼气。",
                commonMistakes: ["顶部膝盖完全反弓锁死（极危险）", "下放过低导致屁股翘起压迫腰椎"],
                coachTip: "放脚偏低更侧重股四头肌，放脚偏高更侧重臀大肌与后侧链。"
            ),
            ExerciseGuide(
                exerciseName: "坐姿腿屈伸",
                muscleGroup: .legs,
                targetMuscles: "股四头肌（孤立雕刻）",
                setup: "调整靠背使膝关节转轴对准器械轴心，海绵滚轴卡在脚踝上方。",
                execution: "股四头肌发力向上踢起至腿接近伸直，顶峰停顿 1 秒挤压大腿前侧，离心 2–3 秒慢放。",
                breathing: "踢起呼气，下放吸气。",
                commonMistakes: ["甩腿借力撞击配重片", "屁股离开坐垫"],
                coachTip: "臀腿日复合动作之后的黄金孤立收尾，追求灼烧感与顶峰收缩。"
            ),
            ExerciseGuide(
                exerciseName: "俯卧腿弯举",
                muscleGroup: .legs,
                targetMuscles: "腘绳肌（大腿后侧孤立）",
                setup: "趴稳在器械上，髋部紧贴垫子不顶起，滚轴卡在跟腱上方。",
                execution: "发力屈膝将脚跟勾向臀部，全程保持髋部下压贴垫，顶峰停顿后慢放。",
                breathing: "勾腿呼气，还原吸气。",
                commonMistakes: ["发力时翘屁股导致下背酸痛", "快速甩动配重"],
                coachTip: "保持脚背微勾或自然放松，能显著减少小腿代偿。"
            ),
            ExerciseGuide(
                exerciseName: "坐姿哑铃推举",
                muscleGroup: .shoulders,
                targetMuscles: "三角肌前束、中束、肱三头肌",
                setup: "哑铃凳调至约 75°–80°（不要 90° 死垂直），核心收紧，大臂置于肩胛骨平面（略向身体前收 30°）。",
                execution: "垂直向上推起至接近伸直但不锁死，慢放至哑铃与耳朵齐平。",
                breathing: "推起呼气，下放吸气。",
                commonMistakes: ["大臂完全平展导致肩关节卡压", "腰部过度反弓借力"],
                coachTip: "大臂前收 30° 处于肩胛骨平面，既保护肩袖又能让中前束充分发力。"
            ),
            ExerciseGuide(
                exerciseName: "哑铃侧平举",
                muscleGroup: .shoulders,
                targetMuscles: "三角肌中束（增宽肩部）",
                setup: "身体微前倾 5°–10°，沉肩，手肘微屈，哑铃置于体侧略靠前。",
                execution: "想象把哑铃向「两侧远处」甩出去，抬至大臂与地面平行（略低于肩），停顿 0.5 秒慢放。",
                breathing: "上抬呼气，下放吸气。",
                commonMistakes: ["耸肩用斜方肌硬提", "重量太大靠晃腰甩起来"],
                coachTip: "用轻重量做 12–15 次高质量控制，比大重量晃动有效得多。"
            ),
            ExerciseGuide(
                exerciseName: "绳索面拉",
                muscleGroup: .shoulders,
                targetMuscles: "三角肌后束、冈下肌、肩袖稳定肌",
                setup: "滑轮调至额头高度，双手正握或对握双头绳。",
                execution: "先沉肩，向额头/眉心方向拉绳，同时将绳子向两侧掰开并做肩外旋（双拳高于手肘），顶峰停顿 1 秒。",
                breathing: "后拉呼气，还原吸气。",
                commonMistakes: ["身体后仰借力", "手肘低于手腕变成普通划船"],
                coachTip: "保护肩关节的神级动作，拉日或推日收尾都可以安排 3 组。"
            ),
            ExerciseGuide(
                exerciseName: "哑铃二头弯举",
                muscleGroup: .arms,
                targetMuscles: "肱二头肌",
                setup: "站姿或坐姿，大臂自然垂于身体两侧并贴稳，沉肩。",
                execution: "固定大臂不动，纯靠屈肘将哑铃向上弯举，顺势轻微旋后（小指转向肩部），顶峰挤压后慢放 2 秒。",
                breathing: "弯举呼气，下放吸气。",
                commonMistakes: ["大臂前后大幅甩动借力", "腰部后仰代偿"],
                coachTip: "下放时控制到底部接近伸直，拉长位刺激对二头增长很关键。"
            ),
            ExerciseGuide(
                exerciseName: "绳索三头下压",
                muscleGroup: .arms,
                targetMuscles: "肱三头肌外侧头与内侧头",
                setup: "高位滑轮挂双头绳，身体微前倾，大臂紧贴肋骨两侧固定不动。",
                execution: "纯靠伸肘向下压直，底部将双头绳向两侧微微掰开，挤压三头 1 秒后慢放至前臂略高于水平。",
                breathing: "下压呼气，还原吸气。",
                commonMistakes: ["耸肩压体重借力", "大臂跟着上下晃动"],
                coachTip: "把肘关节当成固定铰链，全程只有小臂在动。"
            )
        ]
        return Dictionary(uniqueKeysWithValues: list.map { ($0.exerciseName, $0) })
    }()

    static func guide(for name: String, group: MuscleGroup) -> ExerciseGuide {
        if let found = guides[name] { return found }
        return ExerciseGuide(
            exerciseName: name,
            muscleGroup: group,
            targetMuscles: "\(group.rawValue)目标肌群",
            setup: "调整好器械座椅与握距，保持脊柱中立、沉肩并收紧核心。",
            execution: "向心发力果断收缩目标肌群，顶峰停顿 0.5–1 秒，离心控制 2–3 秒缓慢还原。",
            breathing: "发力时呼气，还原下放时吸气。",
            commonMistakes: ["动作过快靠惯性借力", "未做小重量热身组直接上大重量"],
            coachTip: "记住「质量 > 重量」，优先保证动作行程标准与目标肌肉募集。"
        )
    }
}

// MARK: - Single Exercise Tutorial Sheet
struct ExerciseTutorialSheet: View {
    @Environment(\.dismiss) var dismiss
    let exerciseName: String
    let muscleGroup: MuscleGroup

    private var guide: ExerciseGuide {
        ExerciseGuideDatabase.guide(for: exerciseName, group: muscleGroup)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    // Built-in 60fps Offline Animated Form Demo (no external video jump)
                    ExerciseAnimationCard(exerciseName: guide.exerciseName, muscleGroup: guide.muscleGroup)

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(guide.muscleGroup.rawValue)
                                .font(.caption.bold())
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(Color.cyan.opacity(0.2))
                                .foregroundColor(.cyan)
                                .clipShape(Capsule())
                            Spacer()
                        }
                        Text(guide.exerciseName)
                            .font(.title2.bold())
                        Text("目标肌群：\(guide.targetMuscles)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(white: 0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                    infoBlock(title: "1. 准备姿势 (Setup)", icon: "figure.stand", color: .cyan, text: guide.setup)
                    infoBlock(title: "2. 动作要领与离心控制", icon: "bolt.fill", color: Color(red: 0.57, green: 0.91, blue: 0.16), text: guide.execution)
                    infoBlock(title: "3. 呼吸节奏", icon: "wind", color: .purple, text: guide.breathing)

                    VStack(alignment: .leading, spacing: 8) {
                        Label("4. 常见错误避坑", systemImage: "exclamationmark.triangle.fill")
                            .font(.subheadline.bold())
                            .foregroundColor(.orange)
                        ForEach(guide.commonMistakes, id: \.self) { err in
                            HStack(alignment: .top, spacing: 6) {
                                Text("•").foregroundColor(.orange)
                                Text(err).font(.subheadline).foregroundColor(.white.opacity(0.9))
                            }
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(white: 0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    VStack(alignment: .leading, spacing: 6) {
                        Label("冠军教练提示", systemImage: "sparkles")
                            .font(.subheadline.bold())
                            .foregroundColor(.yellow)
                        Text(guide.coachTip)
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.92))
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.yellow.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(16)
            }
            .background(Color.black)
            .navigationTitle("动作标准教程")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("关闭") { dismiss() } }
            }
        }
    }

    private func infoBlock(title: String, icon: String, color: Color, text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: icon)
                .font(.subheadline.bold())
                .foregroundColor(color)
            Text(text)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.92))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Built-in 60fps Offline Animated Exercise Demonstration
struct ExerciseAnimationCard: View {
    let exerciseName: String
    let muscleGroup: MuscleGroup

    private enum MotionPattern {
        case squat, hinge, press, pulldown, row, fly, curl
    }

    private var pattern: MotionPattern {
        if exerciseName.contains("深蹲") || exerciseName.contains("腿举") || exerciseName.contains("分腿") { return .squat }
        if exerciseName.contains("硬拉") { return .hinge }
        if exerciseName.contains("卧推") || exerciseName.contains("推举") || exerciseName.contains("臂屈伸") { return .press }
        if exerciseName.contains("下拉") || exerciseName.contains("引体") { return .pulldown }
        if exerciseName.contains("划船") || exerciseName.contains("面拉") { return .row }
        if exerciseName.contains("夹胸") || exerciseName.contains("侧平举") || exerciseName.contains("飞鸟") { return .fly }
        return .curl
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            let cycle = 4.0 // 1.2s concentric, 0.6s peak hold, 2.2s slow eccentric
            let t = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: cycle)
            let (progress, phaseLabel, phaseColor): (Double, String, Color) = {
                if t < 1.2 {
                    return (t / 1.2, "向心发力", Color(red: 0.57, green: 0.91, blue: 0.16))
                } else if t < 1.8 {
                    return (1.0, "顶峰收缩 · 停顿", .orange)
                } else {
                    let p = 1.0 - ((t - 1.8) / 2.2)
                    return (max(0, p), "离心慢放 2–3 秒", .cyan)
                }
            }()

            VStack(spacing: 10) {
                HStack {
                    Label("本地实时动作示范（离线秒开）", systemImage: "figure.strengthtraining.traditional")
                        .font(.caption.bold())
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(phaseLabel)
                        .font(.caption.bold())
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3)
                        .background(phaseColor.opacity(0.2))
                        .foregroundColor(phaseColor)
                        .clipShape(Capsule())
                }

                Canvas { ctx, size in
                    drawStickDemo(ctx: ctx, size: size, p: progress, accent: phaseColor)
                }
                .frame(height: 155)
                .background(Color(white: 0.06))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(14)
            .background(Color(white: 0.10))
            .clipShape(RoundedRectangle(cornerRadius: 18))
        }
    }

    private func drawStickDemo(ctx: GraphicsContext, size: CGSize, p: Double, accent: Color) {
        let cx = size.width * 0.5
        let floorY = size.height * 0.86

        var floorPath = Path()
        floorPath.move(to: CGPoint(x: 24, y: floorY))
        floorPath.addLine(to: CGPoint(x: size.width - 24, y: floorY))
        ctx.stroke(floorPath, with: .color(.gray.opacity(0.3)), lineWidth: 1.5)

        func line(_ a: CGPoint, _ b: CGPoint, color: Color = .white, width: CGFloat = 4) {
            var path = Path()
            path.move(to: a)
            path.addLine(to: b)
            ctx.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round))
        }

        func dot(_ c: CGPoint, r: CGFloat = 5, color: Color = .cyan) {
            ctx.fill(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)), with: .color(color))
        }

        switch pattern {
        case .squat:
            let drop = CGFloat(p) * 38
            let ankle = CGPoint(x: cx, y: floorY - 4)
            let knee = CGPoint(x: cx + 16 + CGFloat(p) * 14, y: floorY - 38 + drop * 0.35)
            let hip = CGPoint(x: cx - 10 - CGFloat(p) * 18, y: floorY - 72 + drop)
            let shoulder = CGPoint(x: hip.x + 14 + CGFloat(p) * 10, y: hip.y - 42 + drop * 0.1)
            let head = CGPoint(x: shoulder.x + 4, y: shoulder.y - 16)
            line(ankle, knee, color: accent, width: 5)
            line(knee, hip, color: accent, width: 5)
            line(hip, shoulder)
            dot(head, r: 9, color: .white)
            dot(shoulder, r: 6, color: .orange)

        case .hinge:
            let ankle = CGPoint(x: cx, y: floorY - 4)
            let knee = CGPoint(x: cx + 6, y: floorY - 40)
            let hip = CGPoint(x: cx - CGFloat(p) * 26, y: floorY - 76 + CGFloat(p) * 8)
            let shoulder = CGPoint(x: hip.x + CGFloat(p) * 44, y: hip.y - 46 + CGFloat(p) * 34)
            let hand = CGPoint(x: shoulder.x, y: shoulder.y + 42)
            let head = CGPoint(x: shoulder.x + CGFloat(p) * 12, y: shoulder.y - 14 + CGFloat(p) * 8)
            line(ankle, knee)
            line(knee, hip, color: accent, width: 5)
            line(hip, shoulder, color: accent, width: 5)
            line(shoulder, hand)
            dot(head, r: 9, color: .white)
            dot(hand, r: 6, color: .orange)

        case .press:
            let hip = CGPoint(x: cx, y: floorY - 36)
            let shoulder = CGPoint(x: cx, y: floorY - 82)
            let head = CGPoint(x: cx, y: shoulder.y - 16)
            let lift = CGFloat(p) * 40
            let lElbow = CGPoint(x: cx - 28 + CGFloat(p) * 8, y: shoulder.y + 8 - lift * 0.5)
            let rElbow = CGPoint(x: cx + 28 - CGFloat(p) * 8, y: shoulder.y + 8 - lift * 0.5)
            let lHand = CGPoint(x: cx - 26 + CGFloat(p) * 4, y: shoulder.y - 6 - lift)
            let rHand = CGPoint(x: cx + 26 - CGFloat(p) * 4, y: shoulder.y - 6 - lift)
            line(hip, shoulder)
            line(shoulder, lElbow, color: accent, width: 5)
            line(lElbow, lHand, color: accent, width: 5)
            line(shoulder, rElbow, color: accent, width: 5)
            line(rElbow, rHand, color: accent, width: 5)
            line(CGPoint(x: lHand.x - 16, y: lHand.y), CGPoint(x: rHand.x + 16, y: rHand.y), color: .orange, width: 4)
            dot(head, r: 9, color: .white)

        case .pulldown:
            let hip = CGPoint(x: cx, y: floorY - 30)
            let shoulder = CGPoint(x: cx, y: floorY - 76)
            let head = CGPoint(x: cx, y: shoulder.y - 16)
            let pull = CGFloat(p) * 38
            let lHand = CGPoint(x: cx - 34, y: shoulder.y - 46 + pull)
            let rHand = CGPoint(x: cx + 34, y: shoulder.y - 46 + pull)
            let lElbow = CGPoint(x: cx - 30 + CGFloat(p) * 8, y: shoulder.y - 14 + pull * 0.7)
            let rElbow = CGPoint(x: cx + 30 - CGFloat(p) * 8, y: shoulder.y - 14 + pull * 0.7)
            line(hip, shoulder, color: accent, width: 5)
            line(shoulder, lElbow, color: accent, width: 4)
            line(lElbow, lHand)
            line(shoulder, rElbow, color: accent, width: 4)
            line(rElbow, rHand)
            line(CGPoint(x: lHand.x - 10, y: lHand.y), CGPoint(x: rHand.x + 10, y: rHand.y), color: .orange, width: 4)
            dot(head, r: 9, color: .white)

        case .row:
            let hip = CGPoint(x: cx - 18, y: floorY - 34)
            let shoulder = CGPoint(x: cx - 12, y: floorY - 82)
            let head = CGPoint(x: shoulder.x, y: shoulder.y - 16)
            let pull = CGFloat(p) * 36
            let elbow = CGPoint(x: shoulder.x + 28 - pull, y: shoulder.y + 18)
            let hand = CGPoint(x: shoulder.x + 56 - pull, y: shoulder.y + 20)
            line(hip, shoulder, color: accent, width: 5)
            line(shoulder, elbow, color: accent, width: 5)
            line(elbow, hand)
            dot(head, r: 9, color: .white)
            dot(hand, r: 6, color: .orange)

        case .fly:
            let hip = CGPoint(x: cx, y: floorY - 30)
            let shoulder = CGPoint(x: cx, y: floorY - 78)
            let head = CGPoint(x: cx, y: shoulder.y - 16)
            let angle = CGFloat(p) * 1.35
            let armLen: CGFloat = 48
            let lHand = CGPoint(x: shoulder.x - sin(angle) * armLen - 12, y: shoulder.y + cos(angle) * armLen)
            let rHand = CGPoint(x: shoulder.x + sin(angle) * armLen + 12, y: shoulder.y + cos(angle) * armLen)
            line(hip, shoulder)
            line(shoulder, lHand, color: accent, width: 5)
            line(shoulder, rHand, color: accent, width: 5)
            dot(head, r: 9, color: .white)
            dot(lHand, r: 5, color: .orange)
            dot(rHand, r: 5, color: .orange)

        case .curl:
            let hip = CGPoint(x: cx - 6, y: floorY - 32)
            let shoulder = CGPoint(x: cx - 6, y: floorY - 82)
            let elbow = CGPoint(x: cx - 4, y: floorY - 48)
            let angle = CGFloat(p) * 2.1
            let forearm: CGFloat = 34
            let hand = CGPoint(x: elbow.x + sin(angle) * forearm, y: elbow.y + cos(angle) * forearm)
            let head = CGPoint(x: shoulder.x, y: shoulder.y - 16)
            line(hip, shoulder)
            line(shoulder, elbow, color: .white, width: 4)
            line(elbow, hand, color: accent, width: 5)
            dot(head, r: 9, color: .white)
            dot(hand, r: 6, color: .orange)
        }
    }
}

// MARK: - Full Browsable Exercise Tutorial Library
struct ExerciseLibrarySheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss

    @State private var selectedGroup: MuscleGroup? = nil
    @State private var searchText = ""
    @State private var activeTutorial: ExerciseDefinition? = nil

    private var filtered: [ExerciseDefinition] {
        store.allExercises.filter { ex in
            let groupOK = (selectedGroup == nil || ex.muscleGroup == selectedGroup)
            let queryOK = searchText.trimmingCharacters(in: .whitespaces).isEmpty || ex.name.localizedCaseInsensitiveContains(searchText)
            return groupOK && queryOK
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            filterChip("全部", selectedGroup == nil) { selectedGroup = nil }
                            ForEach(MuscleGroup.allCases) { g in
                                filterChip(g.rawValue, selectedGroup == g) { selectedGroup = g }
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }

                Section("点击任意动作查看标准要领与视频示范") {
                    ForEach(filtered) { ex in
                        Button {
                            activeTutorial = ex
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(ex.name).font(.subheadline.bold()).foregroundColor(.white)
                                    Text(ex.muscleGroup.rawValue).font(.caption2).foregroundColor(.secondary)
                                }
                                Spacer()
                                Image(systemName: "book.closed.fill")
                                    .foregroundColor(.cyan)
                                    .font(.caption)
                            }
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "搜索动作教程（如：卧推、下拉、深蹲）")
            .navigationTitle("动作教程库")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("关闭") { dismiss() } }
            }
            .sheet(item: $activeTutorial) { ex in
                ExerciseTutorialSheet(exerciseName: ex.name, muscleGroup: ex.muscleGroup)
            }
        }
    }

    private func filterChip(_ title: String, _ active: Bool, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(.caption.bold())
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(active ? Color(red: 0.57, green: 0.91, blue: 0.16) : Color(white: 0.18))
            .foregroundColor(active ? .black : .white)
            .clipShape(Capsule())
    }
}
