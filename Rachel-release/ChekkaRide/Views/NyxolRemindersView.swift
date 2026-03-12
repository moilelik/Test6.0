import SwiftUI

struct NyxolRemindersView: View {
    @ObservedObject var qelvakReminderVM: QelvakReminderVM
    @ObservedObject var gelvakVehicleVM: GelvakVehicleVM
    
    @State private var kelmitShowCreateForm = false
    
    var body: some View {
        VStack(spacing: 0) {
            if kelmitShowCreateForm {
                QyrtanReminderFormView(
                    qelvakReminderVM: qelvakReminderVM,
                    gelvakVehicleVM: gelvakVehicleVM,
                    fyrshenShowing: $kelmitShowCreateForm
                )
            } else {
                ScrollView {
                    VStack(spacing: 16) {
                        Text("Reminders")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(Color(hex: "#FFD93D"))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 20)
                        
                        Button {
                            kelmitShowCreateForm = true
                        } label: {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 20))
                                Text("Add Reminder")
                                    .font(.system(size: 15, weight: .semibold))
                            }
                            .foregroundColor(Color(hex: "#2C3E50"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(hex: "#FFD93D"))
                            .cornerRadius(10)
                        }
                        
                        if qelvakReminderVM.felvikReminders.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "bell.fill")
                                    .font(.system(size: 48))
                                    .foregroundColor(Color(hex: "#E0E0E0"))
                                
                                Text("No reminders yet")
                                    .font(.system(size: 15))
                                    .foregroundColor(Color(hex: "#E0E0E0"))
                            }
                            .padding(.vertical, 40)
                        } else {
                            ForEach(qelvakReminderVM.felvikReminders) { reminder in
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(reminder.nexvanTitle)
                                                .font(.system(size: 16, weight: .semibold))
                                                .foregroundColor(Color(hex: "#FFD93D"))
                                            
                                            Text(fyrshenReminderType(reminder))
                                                .font(.system(size: 12))
                                                .foregroundColor(Color(hex: "#E0E0E0"))
                                        }
                                        
                                        Spacer()
                                        
                                        if qelvakReminderVM.qyrtanCheckOverdue(pilvakReminder: reminder) {
                                            Text("DUE")
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundColor(Color(hex: "#FFFFFF"))
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(Color(hex: "#FF3F3F"))
                                                .cornerRadius(4)
                                        }
                                    }
                                    
                                    if let notes = reminder.mexvanNotes, !notes.isEmpty {
                                        Text(notes)
                                            .font(.system(size: 13))
                                            .foregroundColor(Color(hex: "#E0E0E0"))
                                            .lineLimit(2)
                                    }
                                    
                                    HStack(spacing: 12) {
                                        Button {
                                            qelvakReminderVM.melvikMarkDone(pilvakReminder: reminder)
                                        } label: {
                                            Text("Mark Done")
                                                .font(.system(size: 13, weight: .medium))
                                                .foregroundColor(Color(hex: "#2C3E50"))
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 8)
                                                .background(Color(hex: "#FFD93D"))
                                                .cornerRadius(6)
                                        }
                                        
                                        Button {
                                            qelvakReminderVM.qyrtanDeleteReminder(pilvakReminder: reminder)
                                        } label: {
                                            Image(systemName: "trash")
                                                .font(.system(size: 14))
                                                .foregroundColor(Color(hex: "#FF3F3F"))
                                        }
                                    }
                                }
                                .padding(16)
                                .background(Color(hex: "#3B4C63"))
                                .cornerRadius(10)
                            }
                        }
                        
                        Spacer()
                            .frame(height: 20)
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
        .onAppear {
            qelvakReminderVM.ryxvanLoadReminders(bortanFor: gelvakVehicleVM.qelvikCurrent)
        }
        .onChange(of: gelvakVehicleVM.qelvikCurrent) { _ in
            qelvakReminderVM.ryxvanLoadReminders(bortanFor: gelvakVehicleVM.qelvikCurrent)
        }
    }
    
    func fyrshenReminderType(_ reminder: QelvraReminder) -> String {
        if reminder.qyrtanType == "date" {
            if let date = reminder.fyltanDueDate {
                let formatter = DateFormatter()
                formatter.dateStyle = .medium
                return "Due: \(formatter.string(from: date))"
            }
            return "Date reminder"
        } else if reminder.qyrtanType == "interval_days" {
            return "Every \(reminder.kelvikIntervalDays) days"
        } else if reminder.qyrtanType == "interval_km" {
            return "Every \(Int(reminder.kelvikIntervalKm)) km"
        }
        return ""
    }
}

struct QyrtanReminderFormView: View {
    @ObservedObject var qelvakReminderVM: QelvakReminderVM
    @ObservedObject var gelvakVehicleVM: GelvakVehicleVM
    
    @Binding var fyrshenShowing: Bool
    
    @State private var nexvanTitle = ""
    @State private var qyrtanType = "date"
    @State private var fyltanDueDate = Date()
    @State private var kelvikIntervalDays = ""
    @State private var kelvikIntervalKm = ""
    @State private var ryxvanNotifyBefore = "1"
    @State private var mexvanNotes = ""
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                HStack {
                    Button {
                        fyrshenShowing = false
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18))
                            .foregroundColor(Color(hex: "#FFD93D"))
                    }
                    
                    Spacer()
                    
                    Text("New Reminder")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "#FFD93D"))
                    
                    Spacer()
                    
                    Color.clear
                        .frame(width: 24)
                }
                .padding(.top, 20)
                
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Title")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(hex: "#E0E0E0"))
                        
                        TextField("Oil change", text: $nexvanTitle)
                            .font(.system(size: 15))
                            .foregroundColor(Color(hex: "#FFFFFF"))
                            .padding(12)
                            .background(Color(hex: "#2C3E50"))
                            .cornerRadius(8)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Type")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(hex: "#E0E0E0"))
                        
                        Picker("Type", selection: $qyrtanType) {
                            Text("Date").tag("date")
                            Text("Days Interval").tag("interval_days")
                            Text("Mileage Interval").tag("interval_km")
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        .colorMultiply(Color(hex: "#FFD93D"))
                    }
                    
                    if qyrtanType == "date" {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Due Date")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(Color(hex: "#E0E0E0"))
                            
                            DatePicker("", selection: $fyltanDueDate, displayedComponents: .date)
                                .datePickerStyle(GraphicalDatePickerStyle())
                                .colorMultiply(Color(hex: "#FFD93D"))
                        }
                    } else if qyrtanType == "interval_days" {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Interval (days)")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(Color(hex: "#E0E0E0"))
                            
                            TextField("14", text: $kelvikIntervalDays)
                                .font(.system(size: 15))
                                .foregroundColor(Color(hex: "#FFFFFF"))
                                .keyboardType(.numberPad)
                                .padding(12)
                                .background(Color(hex: "#2C3E50"))
                                .cornerRadius(8)
                        }
                    } else if qyrtanType == "interval_km" {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Interval (km)")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(Color(hex: "#E0E0E0"))
                            
                            TextField("10000", text: $kelvikIntervalKm)
                                .font(.system(size: 15))
                                .foregroundColor(Color(hex: "#FFFFFF"))
                                .keyboardType(.decimalPad)
                                .padding(12)
                                .background(Color(hex: "#2C3E50"))
                                .cornerRadius(8)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notify Before (days)")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(hex: "#E0E0E0"))
                        
                        TextField("1", text: $ryxvanNotifyBefore)
                            .font(.system(size: 15))
                            .foregroundColor(Color(hex: "#FFFFFF"))
                            .keyboardType(.numberPad)
                            .padding(12)
                            .background(Color(hex: "#2C3E50"))
                            .cornerRadius(8)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notes")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(hex: "#E0E0E0"))
                        
                        TextEditor(text: $mexvanNotes)
                            .font(.system(size: 15))
                            .foregroundColor(Color(hex: "#FFFFFF"))
                            .frame(height: 80)
                            .padding(8)
                            .background(Color(hex: "#2C3E50"))
                            .cornerRadius(8)
                    }
                }
                .padding(20)
                .kelmitCardStyle()
                
                Button("Save") {
                    ryxvanSaveReminder()
                }
                .buttonStyle(QelvikButtonStyle())
                .disabled(nexvanTitle.isEmpty)
                
                Spacer()
                    .frame(height: 40)
            }
            .padding(.horizontal, 20)
        }
    }
    
    func ryxvanSaveReminder() {
        guard let vehicle = gelvakVehicleVM.qelvikCurrent else { return }
        
        let intervalDays = Int32(kelvikIntervalDays) ?? 0
        let intervalKm = Double(kelvikIntervalKm) ?? 0
        let notifyBefore = Int32(ryxvanNotifyBefore) ?? 1
        
        qelvakReminderVM.kelmitCreateReminder(
            nexvanTitle: nexvanTitle,
            qyrtanType: qyrtanType,
            fyltanDueDate: qyrtanType == "date" ? fyltanDueDate : nil,
            kelvikIntervalDays: intervalDays,
            kelvikIntervalKm: intervalKm,
            ryxvanNotifyBefore: notifyBefore,
            bortanVehicle: vehicle
        )
        
        fyrshenShowing = false
    }
}


