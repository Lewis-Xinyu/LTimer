import SwiftUI
import SwiftData
import Charts
import Combine

// MARK: - 1. 多语言支持 (Localization)

enum AppLang: String, CaseIterable {
    case zh = "中文"
    case en = "English"
    case es = "Español"
    case ja = "日本語"
}

class LanguageManager: ObservableObject {
    @AppStorage("appLanguage") var current: AppLang = .zh
    
    private let translations: [String: [AppLang: String]] = [
        "计时": [.zh: "计时", .en: "Timer", .es: "Temporizador", .ja: "タイマー"],
        "今日": [.zh: "今日", .en: "Today", .es: "Hoy", .ja: "今日"],
        "计划": [.zh: "计划", .en: "Plan", .es: "Plan", .ja: "計画"],
        "统计": [.zh: "统计", .en: "Stats", .es: "Estadísticas", .ja: "統計"],
        "专注时刻": [.zh: "专注时刻", .en: "Focus Time", .es: "Tiempo de Enfoque", .ja: "集中タイム"],
        "今日足迹": [.zh: "今日足迹", .en: "Today's Log", .es: "Registro de Hoy", .ja: "今日の記録"],
        "日程表": [.zh: "日程表", .en: "Schedule", .es: "Horario", .ja: "スケジュール"],
        "统计分析": [.zh: "统计分析", .en: "Analytics", .es: "Análisis", .ja: "統計分析"],
        "计时中": [.zh: "计时中", .en: "Running", .es: "En curso", .ja: "計測中"],
        "完成并保存": [.zh: "完成并保存", .en: "Finish & Save", .es: "Terminar y Guardar", .ja: "完了して保存"],
        "暂无记录": [.zh: "暂无记录", .en: "No Records", .es: "Sin Registros", .ja: "記録なし"],
        "你的一天即将开始": [.zh: "你的一天即将开始", .en: "Your day is about to start", .es: "Tu día está por comenzar", .ja: "あなたの一日が始まります"],
        "点击添加备注...": [.zh: "点击添加备注...", .en: "Add a note...", .es: "Añadir una nota...", .ja: "メモを追加..."],
        "点击安排": [.zh: "点击安排", .en: "Tap to schedule", .es: "Toca para programar", .ja: "タップして予定を追加"],
        "清除计划": [.zh: "清除计划", .en: "Clear Plan", .es: "Borrar Plan", .ja: "計画をクリア"],
        "保存": [.zh: "保存", .en: "Save", .es: "Guardar", .ja: "保存"],
        "活动类型": [.zh: "活动类型", .en: "Activity Type", .es: "Tipo de Actividad", .ja: "アクティビティタイプ"],
        "备注 (可选)": [.zh: "备注 (可选)", .en: "Note (Optional)", .es: "Nota (Opcional)", .ja: "メモ (任意)"],
        "时间段: ": [.zh: "时间段: ", .en: "Time Slot: ", .es: "Intervalo: ", .ja: "時間枠: "],
        "维度": [.zh: "维度", .en: "Scope", .es: "Alcance", .ja: "範囲"],
        "日": [.zh: "日", .en: "Day", .es: "Día", .ja: "日"],
        "月": [.zh: "月", .en: "Month", .es: "Mes", .ja: "月"],
        "年": [.zh: "年", .en: "Year", .es: "Año", .ja: "年"],
        "无数据": [.zh: "无数据", .en: "No Data", .es: "Sin Datos", .ja: "データなし"],
        "该时间段没有记录": [.zh: "该时间段没有记录", .en: "No records for this period", .es: "No hay registros", .ja: "この期間の記録はありません"],
        "时间分配 (实际)": [.zh: "时间分配 (实际)", .en: "Time Allocation", .es: "Asignación de Tiempo", .ja: "時間配分 (実績)"],
        "计划 vs 实际 (分钟)": [.zh: "计划 vs 实际 (分钟)", .en: "Plan vs Actual (min)", .es: "Plan vs Real (min)", .ja: "計画 vs 実績 (分)"],
        "累计时长 (分钟)": [.zh: "累计时长 (分钟)", .en: "Total Duration (min)", .es: "Duración Total (min)", .ja: "累計時間 (分)"],
        "实际": [.zh: "实际", .en: "Actual", .es: "Real", .ja: "実績"],
        "计划 (Plan)": [.zh: "计划", .en: "Plan", .es: "Plan", .ja: "計画"],
        "学习": [.zh: "学习", .en: "Study", .es: "Estudiar", .ja: "学習"],
        "工作": [.zh: "工作", .en: "Work", .es: "Trabajo", .ja: "仕事"],
        "娱乐": [.zh: "娱乐", .en: "Fun", .es: "Ocio", .ja: "娯楽"],
        "锻炼": [.zh: "锻炼", .en: "Workout", .es: "Ejercicio", .ja: "運動"],
        "通勤": [.zh: "通勤", .en: "Commute", .es: "Viaje", .ja: "通勤"],
        "吃饭": [.zh: "吃饭", .en: "Meal", .es: "Comida", .ja: "食事"],
        "生活": [.zh: "生活", .en: "Life", .es: "Vida", .ja: "生活"],
        "其他": [.zh: "其他", .en: "Other", .es: "Otro", .ja: "その他"],
        "分钟": [.zh: "分钟", .en: "m", .es: "m", .ja: "分"]
    ]
    
    func t(_ key: String) -> String {
        guard let dict = translations[key] else { return key }
        return dict[current] ?? key
    }
}

// MARK: - 2. 核心配置与数据模型

enum ActivityType: String, CaseIterable, Codable {
    case study = "学习"
    case work = "工作"
    case entertainment = "娱乐"
    case exercise = "锻炼"
    case commute = "通勤"
    case meal = "吃饭"
    case life = "生活"
    case other = "其他"
    
    var color: Color {
        switch self {
        case .study: return .indigo
        case .work: return .blue
        case .entertainment: return .pink
        case .exercise: return .green
        case .commute: return .orange
        case .meal: return .yellow
        case .life: return .teal
        case .other: return .gray
        }
    }
    
    var icon: String {
        switch self {
        case .study: return "book.fill"
        case .work: return "briefcase.fill"
        case .entertainment: return "gamecontroller.fill"
        case .exercise: return "figure.run"
        case .commute: return "car.fill"
        case .meal: return "fork.knife"
        case .life: return "house.fill"
        case .other: return "square.grid.2x2.fill"
        }
    }
}

struct TimeSlotConfig {
    static let slots = [
        "08:00 - 09:40", "10:00 - 11:40", "13:00 - 14:15",
        "14:30 - 16:00", "16:00 - 17:40", "18:40 - 20:40", "21:20 - 22:40"
    ]
    
    static func getMinutes(for slot: String) -> Double {
        switch slot {
        case "08:00 - 09:40", "10:00 - 11:40", "16:00 - 17:40": return 100
        case "13:00 - 14:15": return 75
        case "14:30 - 16:00": return 90
        case "18:40 - 20:40": return 120
        case "21:20 - 22:40": return 80
        default: return 60
        }
    }
}

struct DateHelper {
    static var todayKey: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }
}

@Model
class ActivityLog {
    var id: UUID
    var activityName: String
    var startTime: Date
    var endTime: Date
    var duration: TimeInterval
    var note: String
    
    init(activityName: String, startTime: Date, endTime: Date, note: String = "") {
        self.id = UUID()
        self.activityName = activityName
        self.startTime = startTime
        self.note = note
        
        // 🚀 完美修复点：用局部变量算好时长，绝不读取未初始化的 self
        let rawDuration = endTime.timeIntervalSince(startTime)
        let finalDuration = max(60, rawDuration)
        
        self.duration = finalDuration
        self.endTime = startTime.addingTimeInterval(finalDuration)
    }
    
    var type: ActivityType { ActivityType(rawValue: activityName) ?? .other }
}

@Model
class PlanSlot {
    var id: UUID
    var dateString: String
    var slotTime: String
    var activityName: String
    var note: String
    
    init(dateString: String, slotTime: String, activityName: String, note: String = "") {
        self.id = UUID()
        self.dateString = dateString
        self.slotTime = slotTime
        self.activityName = activityName
        self.note = note
    }
    
    var type: ActivityType { ActivityType(rawValue: activityName) ?? .other }
}

class TimerManager: ObservableObject {
    private enum StorageKey {
        static let currentType = "runningTimer.activityType"
        static let startTime = "runningTimer.startTime"
    }

    @Published var isRunning = false
    @Published var currentType: ActivityType?
    @Published var startTime: Date?
    @Published var elapsedTime: TimeInterval = 0
    private var timer: Timer?

    init() {
        restorePersistedTimerIfNeeded()
    }
    
    func start(type: ActivityType) -> (oldType: String, start: Date, end: Date)? {
        var previousLog: (String, Date, Date)? = nil
        if isRunning, let start = startTime, let currentName = currentType?.rawValue {
            previousLog = (currentName, start, Date())
        }
        stopTimerInternal()
        
        currentType = type
        self.startTime = Date()
        elapsedTime = 0
        isRunning = true

        persistRunningTimer()
        startTicking()
        return previousLog
    }
    
    func stop() -> (start: Date, end: Date)? {
        guard let start = startTime else { return nil }
        let end = Date()
        stopTimerInternal()
        
        self.startTime = nil
        elapsedTime = 0
        currentType = nil
        isRunning = false
        clearPersistedTimer()
        
        return (start, end)
    }

    func refreshElapsedTime() {
        guard isRunning, let start = startTime else { return }
        elapsedTime = Date().timeIntervalSince(start)
    }

    private func startTicking() {
        refreshElapsedTime()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.refreshElapsedTime()
        }
        timer?.tolerance = 0.2
    }
    
    private func stopTimerInternal() {
        timer?.invalidate()
        timer = nil
    }

    private func persistRunningTimer() {
        guard let currentType, let startTime else {
            clearPersistedTimer()
            return
        }

        UserDefaults.standard.set(currentType.rawValue, forKey: StorageKey.currentType)
        UserDefaults.standard.set(startTime, forKey: StorageKey.startTime)
    }

    private func restorePersistedTimerIfNeeded() {
        guard
            let rawType = UserDefaults.standard.string(forKey: StorageKey.currentType),
            let restoredType = ActivityType(rawValue: rawType),
            let restoredStartTime = UserDefaults.standard.object(forKey: StorageKey.startTime) as? Date
        else {
            clearPersistedTimer()
            return
        }

        currentType = restoredType
        startTime = restoredStartTime
        isRunning = true
        startTicking()
    }

    private func clearPersistedTimer() {
        UserDefaults.standard.removeObject(forKey: StorageKey.currentType)
        UserDefaults.standard.removeObject(forKey: StorageKey.startTime)
    }
}

// MARK: - 3. App 入口
struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var timerManager = TimerManager()
    @StateObject private var lm = LanguageManager()
    
    var body: some View {
        TabView {
            TimerListView()
                .tabItem { Label(lm.t("计时"), systemImage: "timer") }
            
            TodayLogView()
                .tabItem { Label(lm.t("今日"), systemImage: "list.bullet.rectangle.portrait") }
            
            PlanScheduleView()
                .tabItem { Label(lm.t("计划"), systemImage: "calendar") }
            
            StatsDashboardView()
                .tabItem { Label(lm.t("统计"), systemImage: "chart.bar.xaxis") }
        }
        .environmentObject(timerManager)
        .environmentObject(lm)
        .accentColor(.indigo)
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                timerManager.refreshElapsedTime()
            }
        }
    }
}

// MARK: - 4. 计时器视图
struct TimerListView: View {
    @EnvironmentObject var timerManager: TimerManager
    @EnvironmentObject var lm: LanguageManager
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(ActivityType.allCases, id: \.self) { type in
                        ActivityBarItem(type: type)
                    }
                }
                .padding()
            }
            .navigationTitle(lm.t("专注时刻"))
            .background(Color(.systemGroupedBackground))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        // 这里的 Picker 只负责提供下拉菜单的选项
                        Picker("Language", selection: $lm.current) {
                            ForEach(AppLang.allCases, id: \.self) { lang in
                                Text(lang.rawValue).tag(lang)
                            }
                        }
                    } label: {
                        // 这里完全自定义你在屏幕右上角看到的按钮外观
                        Text(lm.current.rawValue)
                            .font(.subheadline)
                            .foregroundColor(.primary)
                            .padding(.horizontal, 14) // 控制左右边距，让它自适应文字长度
                            .padding(.vertical, 6)    // 控制上下高度
                          
                            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1) // 加上你截图里那种淡淡的阴影
                    }
                }
            }
        }
    }
}

// MARK: - 1. 恢复经典色块风格的列表项
struct ActivityBarItem: View {
    let type: ActivityType
    @EnvironmentObject var timerManager: TimerManager
    @EnvironmentObject var lm: LanguageManager
    
    // 控制是否弹出全屏计时界面的开关
    @State private var showWorkoutView = false
    
    var body: some View {
        Button(action: {
            showWorkoutView = true
        }) {
            HStack {
                Image(systemName: type.icon)
                    .font(.title2)
                Text(lm.t(type.rawValue))
                    .font(.system(.headline, design: .rounded))
                Spacer()
                
                // 右侧显示播放图标或正在计时的动画指示
                if timerManager.isRunning && timerManager.currentType == type {
                    Image(systemName: "timer")
                        .font(.title2)
                        .symbolEffect(.pulse) // iOS 17自带的呼吸效果，如果报错可删掉这行
                } else {
                    Image(systemName: "play.circle.fill")
                        .font(.title2)
                }
            }
            .padding()
            .foregroundColor(.white)
            // 恢复你最爱的大色块背景
            .background(type.color)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(PlainButtonStyle())
        // 弹出苹果手表风格的全屏计时界面
        .fullScreenCover(isPresented: $showWorkoutView) {
            WorkoutTimerView(type: type)
                .environmentObject(timerManager)
                .environmentObject(lm)
        }
    }
}

// MARK: - 2. 苹果手表风：沉浸式圆环计时与倒数界面
// MARK: - 2. 苹果手表风：沉浸式圆环计时与倒数界面 (升级版)
struct WorkoutTimerView: View {
    let type: ActivityType
    @EnvironmentObject var timerManager: TimerManager
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.modelContext) var context
    @Environment(\.dismiss) var dismiss
    
    // 倒计时控制状态
    @State private var countdown = 3
    @State private var isCountingDown = false
    @State private var scaleText: CGFloat = 1.0 // 控制数字缩放动画
    
    // ✨ 新增：控制倒计时圆环填充进度的状态
    @State private var countdownFillProgress: CGFloat = 0.0
    
    // 计算主计时圆环进度：一圈为 60 分钟 (3600秒)
    var progress: Double {
        let seconds = timerManager.elapsedTime
        return (seconds.truncatingRemainder(dividingBy: 3600)) / 3600
    }
    
    var body: some View {
        ZStack {
            // 背景色
            Color(.systemBackground).ignoresSafeArea()
            
            if isCountingDown {
                // 🚀 升级后的倒计时界面：带充能圆环动画
                ZStack {
                    // 1. 倒计时底圈 (淡淡的)
                    Circle()
                        .stroke(type.color.opacity(0.15), lineWidth: 24)
                        .padding(50) // 比正式计时的圈稍微小一点点，增加层次感
                    
                    // 2. 倒计时充能圈 (动态填充)
                    Circle()
                        .trim(from: 0, to: countdownFillProgress)
                        .stroke(type.color, style: StrokeStyle(lineWidth: 24, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .padding(50)
                        // ✨ 核心动画：3秒内线性填满
                        .animation(.linear(duration: 3.0), value: countdownFillProgress)
                    
                    // 3. 原来的跳动数字
                    Text("\(countdown)")
                        .font(.system(size: 150, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(type.color)
                        .scaleEffect(scaleText)
                        .shadow(color: type.color.opacity(0.3), radius: 10) // 加点光晕
                }
                .onAppear {
                    // 每次进入倒数界面时，先重置进度
                    countdownFillProgress = 0.0
                    // 稍微延迟一点点启动动画，确保重置生效，体验更顺滑
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        countdownFillProgress = 1.0
                    }
                    startCountdown()
                }
            } else {
                // ⏱️ 正式圆环计时界面 (保持不变)
                VStack(spacing: 50) {
                    HStack {
                        Image(systemName: type.icon)
                        Text(lm.t(type.rawValue))
                    }
                    .font(.system(.title, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(type.color)
                    .padding(.top, 40)
                    
                    Spacer()
                    
                    // 核心进度环与数字
                    ZStack {
                        // 底圈 (浅色)
                        Circle()
                            .stroke(type.color.opacity(0.15), lineWidth: 28)
                        
                        // 进度圈 (实色)
                        Circle()
                            .trim(from: 0, to: CGFloat(progress))
                            .stroke(type.color, style: StrokeStyle(lineWidth: 28, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .animation(.linear(duration: 1), value: progress)
                        
                        // 中间的时间数字
                        Text(formatDuration(timerManager.elapsedTime))
                            .font(.system(size: 64, design: .rounded))
                            .fontWeight(.light)
                            .monospacedDigit()
                            .foregroundColor(.primary)
                    }
                    .padding(40)
                    
                    Spacer()
                    
                    // 底部结束按钮
                    Button(action: handleStop) {
                        Text(lm.t("结束并保存"))
                            .font(.system(.title3, design: .rounded))
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(type.color)
                            .foregroundColor(.white)
                            .clipShape(Capsule())
                            .padding(.horizontal, 40)
                    }
                    .padding(.bottom, 50)
                }
                // 从倒数切换到计时圈时的淡入淡出过渡
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
            }
        }
        .onAppear {
            // 智能判断：如果已经在这个任务上计时了，点进来直接看圈，不重新倒数
            if timerManager.isRunning && timerManager.currentType == type {
                isCountingDown = false
            } else {
                // 需要倒数时，重置数字
                countdown = 3
                isCountingDown = true
            }
        }
    }
    
    // MARK: - 逻辑处理函数
    
    // 控制 3-2-1 倒计时与动画
    func startCountdown() {
        triggerScaleAnimation()
        
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if countdown > 1 {
                countdown -= 1
                triggerScaleAnimation()
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()
            } else {
                timer.invalidate()
                // 倒计时结束，正式开始
                withAnimation(.easeInOut(duration: 0.4)) {
                    isCountingDown = false
                }
                
                // 开始计时逻辑
                if let prevLog = timerManager.start(type: type) {
                    let log = ActivityLog(activityName: prevLog.oldType, startTime: prevLog.start, endTime: prevLog.end)
                    context.insert(log)
                    persistChanges()
                }
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
            }
        }
    }
    
    // 文本砰砰跳动的动画效果
    func triggerScaleAnimation() {
        scaleText = 0.5 // 从更小开始跳，更有冲击力
        withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
            scaleText = 1.0
        }
    }
    
    func handleStop() {
        if let result = timerManager.stop() {
            let log = ActivityLog(activityName: type.rawValue, startTime: result.start, endTime: result.end)
            context.insert(log)
            persistChanges()
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
        dismiss() // 退出全屏界面
    }

    func persistChanges() {
        do {
            try context.save()
        } catch {
            print("Failed to save timer log: \(error)")
        }
    }
    
    func formatDuration(_ interval: TimeInterval) -> String {
        let h = Int(interval) / 3600
        let m = (Int(interval) % 3600) / 60
        let s = Int(interval) % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }
}

// MARK: - 5. 今日记录
struct TodayLogView: View {
    @Query(sort: \ActivityLog.startTime, order: .reverse) var logs: [ActivityLog]
    @Environment(\.modelContext) var context
    @EnvironmentObject var lm: LanguageManager
    
    var todayLogs: [ActivityLog] {
        logs.filter { Calendar.current.isDateInToday($0.startTime) }
    }
    
    var body: some View {
        NavigationStack {
            List {
                if todayLogs.isEmpty {
                    ContentUnavailableView(lm.t("暂无记录"), systemImage: "clock.badge.checkmark", description: Text(lm.t("你的一天即将开始")))
                } else {
                    ForEach(todayLogs) { log in
                        HStack(alignment: .top) {
                            VStack {
                                Circle().fill(log.type.color).frame(width: 10, height: 10)
                                Rectangle().fill(Color.gray.opacity(0.2)).frame(width: 2)
                            }
                            .padding(.top, 6)
                            
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(lm.t(log.activityName))
                                        .font(.system(.headline, design: .rounded))
                                        .foregroundStyle(log.type.color)
                                    Spacer()
                                    Text(formatDurationCompact(log.duration))
                                        .bold()
                                        .font(.system(.subheadline, design: .rounded))
                                }
                                
                                Text("\(formatTime(log.startTime)) - \(formatTime(log.endTime))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                
                                TextField(lm.t("点击添加备注..."), text: noteBinding(for: log))
                                    .font(.system(.subheadline, design: .rounded))
                                    .padding(8)
                                    .background(Color(.secondarySystemBackground))
                                    .cornerRadius(8)
                            }
                            .padding(.bottom, 12)
                        }
                        .listRowSeparator(.hidden)
                    }
                    .onDelete { indexSet in
                        indexSet.forEach { context.delete(todayLogs[$0]) }
                        persistChanges()
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle(lm.t("今日足迹"))
        }
    }
    
    func formatTime(_ date: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "HH:mm"; return f.string(from: date)
    }
    
    func formatDurationCompact(_ interval: TimeInterval) -> String {
        let m = max(1, Int(interval) / 60)
        return "\(m)\(lm.t("分钟"))"
    }

    func noteBinding(for log: ActivityLog) -> Binding<String> {
        Binding(
            get: { log.note },
            set: { newValue in
                log.note = newValue
                persistChanges()
            }
        )
    }

    func persistChanges() {
        do {
            try context.save()
        } catch {
            print("Failed to save today's log changes: \(error)")
        }
    }
}

// MARK: - 6. 计划页面 (升级版：支持日期切换、大字体与多行换行)
struct PlanScheduleView: View {
    @Environment(\.modelContext) var context
    @EnvironmentObject var timerManager: TimerManager
    @EnvironmentObject var lm: LanguageManager
    @Query var allPlans: [PlanSlot]
    
    @State private var currentDate = Date()
    @State private var showCalendarPopover = false
    
    struct SlotItem: Identifiable {
        var id: String { slot }
        let slot: String
    }
    struct TimerLaunch: Identifiable {
        let id = UUID()
        let type: ActivityType
    }
    @State private var editingItem: SlotItem?
    @State private var timerLaunch: TimerLaunch?
    
    var dateKey: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: currentDate)
    }
    
    var currentPlans: [PlanSlot] {
        allPlans.filter { $0.dateString == dateKey }
    }
    
    func getPlan(for slot: String) -> PlanSlot? {
        currentPlans.first { $0.slotTime == slot }
    }
    
    // 🌟 升级 1：添加一个原生震动反馈小工具
    func playHaptic(style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
    
    func moveDate(by value: Int) {
        if let newDate = Calendar.current.date(byAdding: .day, value: value, to: currentDate) {
            currentDate = newDate
            playHaptic() // 🌟 每次切换日期，给一个轻微的震动反馈，超有手感！
        }
    }

    func startPlan(_ plan: PlanSlot) {
        playHaptic(style: .medium)
        timerLaunch = TimerLaunch(type: plan.type)
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(TimeSlotConfig.slots, id: \.self) { slot in
                    let plan = getPlan(for: slot)

                    HStack(spacing: 16) {
                        Text(slot)
                            .font(.system(.headline, design: .rounded))
                            .bold()
                            .frame(width: 120, alignment: .leading)
                            .foregroundStyle(.primary)
                        
                        Divider().frame(minHeight: 50)
                        
                        if let plan {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Image(systemName: plan.type.icon).font(.body)
                                    Text(lm.t(plan.activityName))
                                        .font(.system(.title3, design: .rounded).bold())
                                }
                                .foregroundStyle(plan.type.color)
                                
                                if !plan.note.isEmpty {
                                    Text(plan.note)
                                        .font(.system(.subheadline, design: .rounded))
                                        .foregroundStyle(.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .multilineTextAlignment(.leading)
                                }
                            }
                            .padding(.vertical, 8)
                        } else {
                            Text(lm.t("点击安排"))
                                .font(.system(.body, design: .rounded))
                                .foregroundStyle(.tertiary)
                        }

                        Spacer()

                        if let plan {
                            Button {
                                startPlan(plan)
                            } label: {
                                Image(systemName: "play.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(plan.type.color)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        editingItem = SlotItem(slot: slot)
                    }
                    // 🌟 升级 2：为这一行添加左滑操作！
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        // 只有当这个时间段有计划时，才显示“删除”按钮
                        if let plan = getPlan(for: slot) {
                            Button(role: .destructive) {
                                playHaptic(style: .medium) // 删除时给一个稍重一点的震动
                                context.delete(plan)       // 从数据库中彻底删除这条记录
                                persistChanges()
                            } label: {
                                Label(lm.t("清空"), systemImage: "trash")
                            }
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle(lm.t("日程表"))
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 10) {
                        Button(action: { moveDate(by: -1) }) {
                            Image(systemName: "chevron.left")
                                .fontWeight(.bold)
                        }
                        
                        Button(action: {
                            playHaptic()
                            showCalendarPopover = true
                        }) {
                            Text(Calendar.current.isDateInToday(currentDate) ? lm.t("今日") : dateKey)
                                .font(.system(.subheadline, design: .rounded).bold())
                                .foregroundStyle(.primary)
                                // 🌟 修复方案：去掉 width: 90，改用以下设置
                                .padding(.horizontal, 8)          // 左右留点呼吸空间
                                .frame(minWidth: 80)              // 设置最小宽度保证点击区域，但不限制最大宽度
                                .fixedSize(horizontal: true, vertical: false) // 强制水平方向不压缩、不换行
                        }
                        .popover(isPresented: $showCalendarPopover) {
                            DatePicker("", selection: $currentDate, displayedComponents: .date)
                                .datePickerStyle(.graphical)
                                .padding()
                                .frame(width: 320, height: 340)
                                .presentationCompactAdaptation(.popover)
                        }
                            
                        Button(action: { moveDate(by: 1) }) {
                            Image(systemName: "chevron.right")
                                .fontWeight(.bold)
                        }
                    }
                }
            }
            .sheet(item: $editingItem) { item in
                PlanEditorSheet(slot: item.slot, dateString: dateKey, existingPlan: getPlan(for: item.slot))
                    .presentationDetents([.fraction(0.55)])
            }
            .fullScreenCover(item: $timerLaunch) { launch in
                WorkoutTimerView(type: launch.type)
                    .environmentObject(timerManager)
                    .environmentObject(lm)
            }
        }
    }

    func persistChanges() {
        do {
            try context.save()
        } catch {
            print("Failed to save plan changes: \(error)")
        }
    }
}
// 弹窗编辑器
struct PlanEditorSheet: View {
    var slot: String
    var dateString: String
    var existingPlan: PlanSlot?
    
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) var context
    @EnvironmentObject var lm: LanguageManager
    @State private var selectedType: ActivityType = .study
    @State private var note: String = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(lm.t("活动类型"), selection: $selectedType) {
                        ForEach(ActivityType.allCases, id: \.self) { type in
                            HStack {
                                Image(systemName: type.icon)
                                Text(lm.t(type.rawValue))
                            }.tag(type)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(height: 120)
                    
                    TextField(lm.t("备注 (可选)"), text: $note, axis: .vertical)
                        .lineLimit(3...8)
                        .padding(.vertical, 4)
                } header: {
                    Text("\(lm.t("时间段: "))\(slot)  (\(dateString))")
                }
                
                if existingPlan != nil {
                    Button(role: .destructive) {
                        if let p = existingPlan { context.delete(p) }
                        persistChanges()
                        dismiss()
                    } label: {
                        HStack {
                            Spacer()
                            Text(lm.t("清除计划"))
                            Spacer()
                        }
                    }
                }
            }
            .toolbar {
                Button(lm.t("保存")) {
                    if let plan = existingPlan {
                        plan.activityName = selectedType.rawValue
                        plan.note = note
                    } else {
                        let newPlan = PlanSlot(dateString: dateString, slotTime: slot, activityName: selectedType.rawValue, note: note)
                        context.insert(newPlan)
                    }
                    
                    // 🌟🌟🌟 核心修复：强制 SwiftData 立刻把数据存入数据库！
                    persistChanges()
                    
                    dismiss()
                }
            }
            .onAppear {
                if let p = existingPlan {
                    selectedType = ActivityType(rawValue: p.activityName) ?? .study
                    note = p.note
                }
            }
        }
    }

    func persistChanges() {
        do {
            try context.save()
        } catch {
            print("Failed to save plan editor changes: \(error)")
        }
    }
}
// MARK: - 7. 统计分析 (完美重构的自定义进度条与饼图)
struct StatsDashboardView: View {
    @Query var logs: [ActivityLog]
    @Query var plans: [PlanSlot]
    @EnvironmentObject var lm: LanguageManager
    
    enum StatScope: String, CaseIterable {
        case day = "日"
        case month = "月"
        case year = "年"
    }
    
    @State private var scope: StatScope = .day
    @State private var currentDate = Date()
    @State private var animateChart = false
    
    var dateTitle: String {
        let f = DateFormatter()
        switch scope {
        case .day: f.dateFormat = "yyyy-MM-dd"
        case .month: f.dateFormat = "yyyy-MM"
        case .year: f.dateFormat = "yyyy"
        }
        return f.string(from: currentDate)
    }
    
    var filteredLogs: [ActivityLog] {
        let cal = Calendar.current
        return logs.filter { log in
            switch scope {
            case .day: return cal.isDate(log.startTime, inSameDayAs: currentDate)
            case .month: return cal.isDate(log.startTime, equalTo: currentDate, toGranularity: .month)
            case .year: return cal.isDate(log.startTime, equalTo: currentDate, toGranularity: .year)
            }
        }
    }
    
    var actualMinutes: [ActivityType: Double] {
        var dict = [ActivityType: Double]()
        for log in filteredLogs { dict[log.type, default: 0] += log.duration / 60 }
        return dict
    }
    
    var plannedMinutes: [ActivityType: Double] {
        var dict = [ActivityType: Double]()
        if scope == .day {
            let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
            let key = f.string(from: currentDate)
            let dayPlans = plans.filter { $0.dateString == key }
            for p in dayPlans { dict[p.type, default: 0] += TimeSlotConfig.getMinutes(for: p.slotTime) }
        }
        return dict
    }
    
    func moveDate(by value: Int) {
        let component: Calendar.Component = {
            switch scope {
            case .day: return .day
            case .month: return .month
            case .year: return .year
            }
        }()
        if let newDate = Calendar.current.date(byAdding: component, value: value, to: currentDate) {
            currentDate = newDate
        }
    }
    
    func triggerAnimation() {
        animateChart = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            withAnimation(.easeOut(duration: 1.2)) {
                animateChart = true
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                topControlBar
                
                ScrollView {
                    chartContent
                        .padding()
                }
            }
            .navigationTitle(lm.t("统计分析"))
            .navigationBarTitleDisplayMode(.inline)
            .background(Color(.systemGroupedBackground))
            .onAppear { triggerAnimation() }
            .onChange(of: currentDate) { _, _ in triggerAnimation() }
            .onChange(of: scope) { _, _ in triggerAnimation() }
        }
    }
    
    private var topControlBar: some View {
        VStack(spacing: 12) {
            Picker(lm.t("维度"), selection: $scope) {
                ForEach(StatScope.allCases, id: \.self) { s in Text(lm.t(s.rawValue)).tag(s) }
            }
            .pickerStyle(.segmented)
            
            HStack {
                Button(action: { moveDate(by: -1) }) {
                    Image(systemName: "chevron.left.circle.fill").font(.title2).foregroundStyle(.gray)
                }
                Text(dateTitle)
                    .font(.system(.headline, design: .rounded))
                    .frame(width: 140)
                    .foregroundStyle(.primary)
                Button(action: { moveDate(by: 1) }) {
                    Image(systemName: "chevron.right.circle.fill").font(.title2).foregroundStyle(.gray)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
    }
    
    @ViewBuilder
    private var chartContent: some View {
        let actual = actualMinutes
        let planned = plannedMinutes
        
        if actual.isEmpty && (scope != .day || planned.isEmpty) {
            ContentUnavailableView(lm.t("无数据"), systemImage: "chart.bar.xaxis", description: Text(lm.t("该时间段没有记录")))
                .padding(.top, 40)
        } else {
            VStack(spacing: 20) {
                pieChartSection(actual: actual)
                customBarChartSection(actual: actual, planned: planned)
            }
        }
    }
    
    private func pieChartSection(actual: [ActivityType: Double]) -> some View {
        // 🌟 核心修复 1：稳定排序法
        // 如果数值相等，就按分类名字的拼音/字母顺序排，绝对不让它们乱跳！
        let sortedData = actual.sorted {
            if $0.value == $1.value {
                return $0.key.rawValue < $1.key.rawValue
            }
            return $0.value > $1.value
        }

        return VStack(alignment: .leading) {
            Text(lm.t("时间分配 (实际)")).font(.system(.headline, design: .rounded))
            
            Chart(sortedData, id: \.key) { key, value in
                SectorMark(
                    angle: .value("Minutes", value),
                    innerRadius: .ratio(0.6),
                    angularInset: 1.5
                )
                .foregroundStyle(by: .value("Type", lm.t(key.rawValue)))
                .cornerRadius(4)
            }
            .chartForegroundStyleScale(
                domain: ActivityType.allCases.map { lm.t($0.rawValue) },
                range: ActivityType.allCases.map { $0.color }
            )
            .chartLegend(position: .bottom, spacing: 20)
            .frame(height: 250)
            // 🌟 核心修复 2：剥夺 Chart 自身的动画权，防止和底下的 mask 动画打架
            .animation(nil, value: animateChart)
            .mask {
                Circle()
                    .trim(from: 0, to: animateChart ? 1 : 0)
                    .stroke(style: StrokeStyle(lineWidth: 300))
                    .rotationEffect(.degrees(-90))
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
    }
    struct ChartItem: Identifiable {
        let id = UUID()
        let type: ActivityType
        let actualMin: Double
        let planMin: Double
    }
    
    // 🚀 这里我们舍弃了容易抽风的 BarMark，换成了自己手搓的纯 SwiftUI 进度条，100% 顺滑！
    private func customBarChartSection(actual: [ActivityType: Double], planned: [ActivityType: Double]) -> some View {
        let chartData: [ChartItem] = ActivityType.allCases.compactMap { type in
            let actVal = actual[type] ?? 0
            let planVal = planned[type] ?? 0
            if actVal == 0 && planVal == 0 { return nil }
            return ChartItem(type: type, actualMin: actVal, planMin: planVal)
        }
        
        let maxVal = chartData.map { max($0.actualMin, $0.planMin) }.max() ?? 1
        
        return VStack(alignment: .leading, spacing: 20) {
            Text(scope == .day ? lm.t("计划 vs 实际 (分钟)") : lm.t("累计时长 (分钟)"))
                .font(.system(.headline, design: .rounded).bold())
            
            VStack(spacing: 16) {
                ForEach(chartData) { item in
                    CustomBarRow(
                        label: lm.t(item.type.rawValue),
                        actual: item.actualMin,
                        plan: item.planMin,
                        maxVal: maxVal,
                        color: item.type.color,
                        animate: animateChart,
                        showPlan: scope == .day,
                        lm: lm
                    )
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
    }
}

// MARK: - 自定义 UI 组件：单行进度条

struct CustomBarRow: View {
    let label: String
    let actual: Double
    let plan: Double
    let maxVal: Double
    let color: Color
    let animate: Bool
    let showPlan: Bool
    let lm: LanguageManager

    var body: some View {
        HStack(alignment: showPlan ? .top : .center, spacing: 12) {
            // 左侧分类名 (如: 学习, Study)
            Text(label)
                .font(.system(.body, design: .rounded).bold())
                .lineLimit(1)                 // 🌟 魔法1：绝对禁止换行
                .minimumScaleFactor(0.5)      // 🌟 魔法2：字数太多就自动缩小，最小可缩至50%
                .frame(width: 60, alignment: .leading) // 🌟 放宽一点基础宽度，同时保证列表左侧对齐
                .padding(.top, showPlan ? 2 : 0)

            // 中间与右侧进度条区
            VStack(spacing: 8) {
                barView(title: lm.t("实际"), value: actual, isPlan: false)
                if showPlan {
                    barView(title: lm.t("计划"), value: plan, isPlan: true)
                }
            }
        }
    }

    @ViewBuilder
    func barView(title: String, value: Double, isPlan: Bool) -> some View {
        HStack(spacing: 8) {
            // 内部小标题 (如: 实际, Actual)
            Text(title)
                .font(.caption2)
                .foregroundStyle(.gray)
                .lineLimit(1)                // 🌟 禁止换行
                .minimumScaleFactor(0.4)     // 🌟 自动缩小，最小可缩至40%
                .frame(width: 40, alignment: .leading) // 🌟 从25加宽到40，给英语(Actual/Plan)留足空间

            // 进度条主体
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule() // 背景底色槽
                        .fill(Color.gray.opacity(0.15))
                    
                    let targetWidth = maxVal > 0 ? (value / maxVal) * geo.size.width : 0
                    Capsule() // 实际进度条
                        .fill(isPlan ? color.opacity(0.4) : color)
                        .frame(width: animate ? targetWidth : 0)
                }
            }
            .frame(height: 8)
            .padding(.top, showPlan ? 3 : 0)

            // 右侧数字
            Text("\(Int(value))")
                .font(.caption2)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(minWidth: 25, alignment: .trailing) // 🌟 改为 minWidth，数字再大也不怕
        }
    }
}


// 预览环境注入
#Preview {
    ContentView()
        .modelContainer(for: [ActivityLog.self, PlanSlot.self], inMemory: true)
}
