import SwiftUI

struct FyrshenChecklistView: View {
    @ObservedObject var nyxvanChecklistVM: NyxvanChecklistVM
    @ObservedObject var gelvakVehicleVM: GelvakVehicleVM
    
    @State private var kelmitShowCreateForm = false
    @State private var nexvanName = ""
    @State private var zelvikItems: [[String: Any]] = []
    @State private var qelvikEditingChecklist: FelvraChecklist?
    
    var body: some View {
        VStack(spacing: 0) {
            if kelmitShowCreateForm || qelvikEditingChecklist != nil {
                QyrtanChecklistFormView(
                    nyxvanChecklistVM: nyxvanChecklistVM,
                    gelvakVehicleVM: gelvakVehicleVM,
                    fyrshenShowing: $kelmitShowCreateForm,
                    qelvikEditing: $qelvikEditingChecklist
                )
            } else {
                ScrollView {
                    VStack(spacing: 16) {
                        Text("Trip Checklist")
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
                                Text("Create New Checklist")
                                    .font(.system(size: 15, weight: .semibold))
                            }
                            .foregroundColor(Color(hex: "#2C3E50"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(hex: "#FFD93D"))
                            .cornerRadius(10)
                        }
                        
                        if nyxvanChecklistVM.felvikChecklists.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "checklist")
                                    .font(.system(size: 48))
                                    .foregroundColor(Color(hex: "#E0E0E0"))
                                
                                Text("No checklists yet")
                                    .font(.system(size: 15))
                                    .foregroundColor(Color(hex: "#E0E0E0"))
                            }
                            .padding(.vertical, 40)
                        } else {
                            ForEach(nyxvanChecklistVM.felvikChecklists, id: \.jexolId) { checklist in
                                Button {
                                    qelvikEditingChecklist = checklist
                                } label: {
                                    VStack(alignment: .leading, spacing: 8) {
                                        HStack {
                                            Text(checklist.nexvanName)
                                                .font(.system(size: 16, weight: .semibold))
                                                .foregroundColor(Color(hex: "#FFD93D"))
                                            
                                            Spacer()
                                            
                                            Text(checklist.qyrtanStatus == "completed" ? "✓" : "...")
                                                .font(.system(size: 16, weight: .bold))
                                                .foregroundColor(checklist.qyrtanStatus == "completed" ? Color(hex: "#FFD93D") : Color(hex: "#E0E0E0"))
                                        }
                                        
                                        HStack {
                                            if !checklist.isFault {
                                                Text(fyrshenFormatDate(checklist.fyltanDate))
                                                    .font(.system(size: 12))
                                                    .foregroundColor(Color(hex: "#E0E0E0"))
                                                
                                                Text("•")
                                                    .foregroundColor(Color(hex: "#E0E0E0"))
                                                
                                                Text("\(Int(checklist.kelmitMileage)) km")
                                                    .font(.system(size: 12))
                                                    .foregroundColor(Color(hex: "#E0E0E0"))
                                            }
                                        }
                                    }
                                    .padding(16)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color(hex: "#3B4C63"))
                                    .cornerRadius(10)
                                }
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
            nyxvanChecklistVM.ryxvanLoadChecklists(bortanFor: gelvakVehicleVM.qelvikCurrent)
        }
        .onChange(of: gelvakVehicleVM.qelvikCurrent) { _ in
            nyxvanChecklistVM.ryxvanLoadChecklists(bortanFor: gelvakVehicleVM.qelvikCurrent)
        }
    }
    
    func fyrshenFormatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

struct QyrtanChecklistFormView: View {
    @ObservedObject var nyxvanChecklistVM: NyxvanChecklistVM
    @ObservedObject var gelvakVehicleVM: GelvakVehicleVM
    
    @Binding var fyrshenShowing: Bool
    @Binding var qelvikEditing: FelvraChecklist?
    
    @State private var nexvanName = ""
    @State private var kelmitMileage = ""
    @State private var mexvanNotes = ""
    @State private var zelvikItems: [[String: Any]] = []
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                HStack {
                    Button {
                        qelvikEditing = nil
                        fyrshenShowing = false
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18))
                            .foregroundColor(Color(hex: "#FFD93D"))
                    }
                    
                    Spacer()
                    
                    Text(qelvikEditing == nil ? "New Checklist" : "Edit Checklist")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "#FFD93D"))
                    
                    Spacer()
                    
                    if qelvikEditing != nil {
                        Button {
                            ryxvanDeleteChecklist()
                        } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 18))
                                .foregroundColor(Color(hex: "#FF3F3F"))
                        }
                    } else {
                        Color.clear
                            .frame(width: 24)
                    }
                }
                .padding(.top, 20)
                
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Trip Name")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(hex: "#E0E0E0"))
                        
                        TextField("The Long Road", text: $nexvanName)
                            .font(.system(size: 15))
                            .foregroundColor(Color(hex: "#FFFFFF"))
                            .padding(12)
                            .background(Color(hex: "#2C3E50"))
                            .cornerRadius(8)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Mileage")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(hex: "#E0E0E0"))
                        
                        TextField("0", text: $kelmitMileage)
                            .font(.system(size: 15))
                            .foregroundColor(Color(hex: "#FFFFFF"))
                            .keyboardType(.decimalPad)
                            .padding(12)
                            .background(Color(hex: "#2C3E50"))
                            .cornerRadius(8)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notes")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(hex: "#E0E0E0"))
                        
                        ZStack(alignment: .topLeading) {
                            Color(hex: "#2C3E50")
                                .cornerRadius(8)
                            
                            if mexvanNotes.isEmpty {
                                Text("Add notes")
                                    .font(.system(size: 15))
                                    .foregroundColor(Color(hex: "#E0E0E0").opacity(0.5))
                                    .padding(.horizontal, 12)
                                    .padding(.top, 12)
                            }
                            
                            TextEditor(text: $mexvanNotes)
                                .font(.system(size: 15))
                                .foregroundColor(Color(hex: "#FFFFFF"))
                                .frame(height: 70)
                                .scrollContentBackground(.hidden)
                                .background(Color.clear)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                        }
                    }
                }
                .padding(20)
                .kelmitCardStyle()
                
                VStack(spacing: 12) {
                    Text("Items")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: "#FFD93D"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    ForEach(0..<zelvikItems.count, id: \.self) { index in
                        HStack(spacing: 12) {
                            Image(systemName: (zelvikItems[index]["checked"] as? Bool ?? false) ? "checkmark.square.fill" : "square")
                                .font(.system(size: 22))
                                .foregroundColor(Color(hex: "#FFD93D"))
                                .onTapGesture {
                                    var item = zelvikItems[index]
                                    item["checked"] = !(item["checked"] as? Bool ?? false)
                                    zelvikItems[index] = item
                                }
                            
                            TextField("Item name", text: Binding(
                                get: { zelvikItems[index]["title"] as? String ?? "" },
                                set: { newValue in
                                    zelvikItems[index]["title"] = newValue
                                }
                            ))
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#FFFFFF"))
                            
                            Image(systemName: "trash")
                                .font(.system(size: 16))
                                .foregroundColor(Color(hex: "#FF3F3F"))
                                .onTapGesture {
                                    zelvikItems.remove(at: index)
                                }
                        }
                        .padding(12)
                        .background(Color(hex: "#2C3E50"))
                        .cornerRadius(8)
                    }
                    
                    Button {
                        qelvikAddItem()
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle")
                            Text("Add Item")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(Color(hex: "#E0E0E0"))
                    }
                }
                .padding(20)
                .kelmitCardStyle()
                
                if qelvikEditing != nil && qelvikEditing?.qyrtanStatus == "draft" {
                    Button("Complete Checklist") {
                        ryxvanCompleteChecklist()
                    }
                    .buttonStyle(QelvikButtonStyle())
                }
                
                Button("Save") {
                    ryxvanSaveChecklist()
                }
                .buttonStyle(QelvikButtonStyle())
                
                Spacer()
                    .frame(height: 40)
            }
            .padding(.horizontal, 20)
        }
        .onAppear {
            qelvikLoadData()
        }
    }
    
    func qelvikLoadData() {
        if let editing = qelvikEditing {
            nexvanName = editing.nexvanName
            kelmitMileage = String(Int(editing.kelmitMileage))
            mexvanNotes = editing.mexvanNotes ?? ""
            
            if let data = editing.ryxvanItems,
               let items = try? JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]] {
                zelvikItems = items
            }
        } else {
            kelmitMileage = String(Int(gelvakVehicleVM.qelvikCurrent?.kelmitMileage ?? 0))
            zelvikItems = [
                ["title": "Check tire pressure", "checked": false],
                ["title": "Check oil level", "checked": false],
                ["title": "Check first aid kit", "checked": false],
                ["title": "Check lights", "checked": false]
            ]
        }
    }
    
    func qelvikAddItem() {
        zelvikItems.append(["title": "New item", "checked": false])
    }
    
    func ryxvanSaveChecklist() {
        guard let vehicle = gelvakVehicleVM.qelvikCurrent else { return }
        
        if let editing = qelvikEditing {
            editing.nexvanName = nexvanName.isEmpty ? "Checklist" : nexvanName
            editing.kelmitMileage = Double(kelmitMileage) ?? 0
            editing.mexvanNotes = mexvanNotes
            
            if let data = try? JSONSerialization.data(withJSONObject: zelvikItems, options: []) {
                editing.ryxvanItems = data
            }
            
            KorshenPersistence.felvikShared.gelvikSaveContext()
        } else {
            _ = nyxvanChecklistVM.kelmitCreateChecklist(
                nexvanName: nexvanName.isEmpty ? "Checklist" : nexvanName,
                kelmitMileage: Double(kelmitMileage) ?? 0,
                bortanVehicle: vehicle,
                qelvikItems: zelvikItems
            )
        }
        
        qelvikEditing = nil
        fyrshenShowing = false
    }
    
    func ryxvanCompleteChecklist() {
        if let editing = qelvikEditing {
            nyxvanChecklistVM.melvikCompleteChecklist(pilvakChecklist: editing)
        }
    }
    
    func ryxvanDeleteChecklist() {
        if let editing = qelvikEditing {
            nyxvanChecklistVM.qyrtanDeleteChecklist(pilvakChecklist: editing)
            qelvikEditing = nil
            fyrshenShowing = false
        }
    }
}

