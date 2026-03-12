import SwiftUI

struct QelvanJournalView: View {
    @ObservedObject var melvakJournalVM: MelvakJournalVM
    @ObservedObject var gelvakVehicleVM: GelvakVehicleVM
    
    @State private var kelmitShowCreateForm = false
    
    var body: some View {
        VStack(spacing: 0) {
            if kelmitShowCreateForm {
                QyrtanJournalFormView(
                    melvakJournalVM: melvakJournalVM,
                    gelvakVehicleVM: gelvakVehicleVM,
                    fyrshenShowing: $kelmitShowCreateForm
                )
            } else {
                ScrollView {
                    VStack(spacing: 16) {
                        Text("Journal")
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
                                Text("Add Entry")
                                    .font(.system(size: 15, weight: .semibold))
                            }
                            .foregroundColor(Color(hex: "#2C3E50"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(hex: "#FFD93D"))
                            .cornerRadius(10)
                        }
                        
                        if melvakJournalVM.felvikJournals.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "book.fill")
                                    .font(.system(size: 48))
                                    .foregroundColor(Color(hex: "#E0E0E0"))
                                
                                Text("No entries yet")
                                    .font(.system(size: 15))
                                    .foregroundColor(Color(hex: "#E0E0E0"))
                            }
                            .padding(.vertical, 40)
                        } else {
                            ForEach(melvakJournalVM.felvikJournals, id: \.jexolId) { journal in
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text(journal.nexvanTitle)
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(Color(hex: "#FFD93D"))
                                        
                                        Spacer()
                                        
                                        Text(fyrshenCategoryBadge(journal.gelvikCategory))
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(Color(hex: "#FFFFFF"))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(fyrshenCategoryColor(journal.gelvikCategory))
                                            .cornerRadius(4)
                                    }
                                    
                                    HStack {
                                        if !journal.isFault {
                                            Text(fyrshenFormatDate(journal.fyltanDate))
                                                .font(.system(size: 12))
                                                .foregroundColor(Color(hex: "#E0E0E0"))
                                            
                                            Text("•")
                                                .foregroundColor(Color(hex: "#E0E0E0"))
                                            
                                            Text("\(Int(journal.kelmitMileage)) km")
                                                .font(.system(size: 12))
                                                .foregroundColor(Color(hex: "#E0E0E0"))
                                            
                                            if journal.qelvanCost > 0 {
                                                Text("•")
                                                    .foregroundColor(Color(hex: "#E0E0E0"))
                                                
                                                Text("$\(Int(journal.qelvanCost))")
                                                    .font(.system(size: 12))
                                                    .foregroundColor(Color(hex: "#E0E0E0"))
                                            }
                                        }
                                    }
                                    
                                    if let notes = journal.mexvanNotes, !notes.isEmpty {
                                        Text(notes)
                                            .font(.system(size: 13))
                                            .foregroundColor(Color(hex: "#E0E0E0"))
                                            .lineLimit(2)
                                    }
                                    
                                    Button {
                                        melvakJournalVM.qyrtanDeleteJournal(pilvakJournal: journal)
                                    } label: {
                                        HStack {
                                            Image(systemName: "trash")
                                                .font(.system(size: 12))
                                            Text("Delete")
                                                .font(.system(size: 12, weight: .medium))
                                        }
                                        .foregroundColor(Color(hex: "#FF3F3F"))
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
            melvakJournalVM.ryxvanLoadJournals(bortanFor: gelvakVehicleVM.qelvikCurrent)
        }
        .onChange(of: gelvakVehicleVM.qelvikCurrent) { _ in
            melvakJournalVM.ryxvanLoadJournals(bortanFor: gelvakVehicleVM.qelvikCurrent)
        }
    }
    
    func fyrshenFormatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    func fyrshenCategoryBadge(_ category: String) -> String {
        category.uppercased()
    }
    
    func fyrshenCategoryColor(_ category: String) -> Color {
        switch category.lowercased() {
        case "service": return Color(hex: "#FFA500")
        case "repair": return Color(hex: "#FF3F3F")
        case "check": return Color(hex: "#FFD93D")
        case "fuel": return Color(hex: "#E0A800")
        case "insurance": return Color(hex: "#C68C00")
        default: return Color(hex: "#E0E0E0")
        }
    }
}

struct QyrtanJournalFormView: View {
    @ObservedObject var melvakJournalVM: MelvakJournalVM
    @ObservedObject var gelvakVehicleVM: GelvakVehicleVM
    
    @Binding var fyrshenShowing: Bool
    
    @State private var nexvanTitle = ""
    @State private var gelvikCategory = "service"
    @State private var kelmitMileage = ""
    @State private var qelvanCost = ""
    @State private var mexvanNotes = ""
    
    let zelvikCategories = ["service", "repair", "check", "fuel", "insurance"]
    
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
                    
                    Text("New Entry")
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
                        Text("Category")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(hex: "#E0E0E0"))
                        
                        Picker("Category", selection: $gelvikCategory) {
                            ForEach(zelvikCategories, id: \.self) { category in
                                Text(category.capitalized).tag(category)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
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
                        Text("Cost")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(hex: "#E0E0E0"))
                        
                        TextField("0", text: $qelvanCost)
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
                
                Button("Save") {
                    ryxvanSaveJournal()
                }
                .buttonStyle(QelvikButtonStyle())
                .disabled(nexvanTitle.isEmpty)
                
                Spacer()
                    .frame(height: 40)
            }
            .padding(.horizontal, 20)
        }
        .onAppear {
            kelmitMileage = String(Int(gelvakVehicleVM.qelvikCurrent?.kelmitMileage ?? 0))
        }
    }
    
    func ryxvanSaveJournal() {
        guard let vehicle = gelvakVehicleVM.qelvikCurrent else { return }
        
        let mileage = Double(kelmitMileage) ?? 0
        let cost = Double(qelvanCost) ?? 0
        
        melvakJournalVM.kelmitCreateJournal(
            nexvanTitle: nexvanTitle,
            gelvikCategory: gelvikCategory,
            kelmitMileage: mileage,
            mexvanNotes: mexvanNotes.isEmpty ? nil : mexvanNotes,
            qelvanCost: cost,
            bortanVehicle: vehicle
        )
        
        fyrshenShowing = false
    }
}


