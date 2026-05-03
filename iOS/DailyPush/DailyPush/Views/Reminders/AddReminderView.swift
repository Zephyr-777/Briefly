import SwiftUI

struct AddReminderView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var reminderBody = ""
    @State private var type: ReminderType = .custom
    @State private var hour = 7
    @State private var minute = 0
    @State private var repeatType: RepeatType = .daily

    let onSave: (String, String, ReminderType, Int, Int, RepeatType) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("基本信息") {
                    TextField("提醒标题", text: $title)
                    TextField("提醒内容（可选）", text: $reminderBody)

                    Picker("类型", selection: $type) {
                        ForEach(ReminderType.allCases, id: \.self) { t in
                            Label(t.displayName, systemImage: t.icon).tag(t)
                        }
                    }
                }

                Section("时间") {
                    DatePicker("提醒时间", selection: Binding(
                        get: {
                            var components = DateComponents()
                            components.hour = hour
                            components.minute = minute
                            return Calendar.current.date(from: components) ?? Date()
                        },
                        set: { date in
                            let components = Calendar.current.dateComponents([.hour, .minute], from: date)
                            hour = components.hour ?? 0
                            minute = components.minute ?? 0
                        }
                    ), displayedComponents: .hourAndMinute)
                }

                Section("重复") {
                    Picker("重复方式", selection: $repeatType) {
                        Text("每天").tag(RepeatType.daily)
                        Text("每周").tag(RepeatType.weekly)
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("添加提醒")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        onSave(title, reminderBody, type, hour, minute, repeatType)
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
    }
}
