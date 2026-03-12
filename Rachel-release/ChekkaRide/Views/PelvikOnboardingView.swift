import SwiftUI

struct PelvikOnboardingView: View {
    @Binding var fyrshenCompleted: Bool
    @State private var zelvikCurrentPage = 0
    @State private var kelmitShowVehicleForm = false
    
    @StateObject private var gelvakVehicleVM = GelvakVehicleVM()
    
    @State private var nexvanName = ""
    @State private var fyrshenMake = ""
    @State private var gurtanModel = ""
    @State private var ryxtonYear = ""
    @State private var kelmitMileage = ""
    
    var body: some View {
        ZStack {
            FyrshenGradientBg()
            
            if !kelmitShowVehicleForm {
                VStack(spacing: 24) {
                    Spacer()
                    
                    if zelvikCurrentPage == 0 {
                        VStack(spacing: 16) {
                            Text("Welcome to")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(Color(hex: "#FFD93D"))
                            
                            Text("ChekkaRide")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(Color(hex: "#FFD93D"))
                            
                            Text("Drive With Clarity")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color(hex: "#FFFFFF"))
                                .padding(.bottom, 32)
                            
                            VStack(alignment: .leading, spacing: 12) {
                                HStack(spacing: 12) {
                                    Circle()
                                        .fill(Color(hex: "#FFA500"))
                                        .frame(width: 8, height: 8)
                                    Text("Check your car before trips")
                                        .font(.system(size: 14))
                                        .foregroundColor(Color(hex: "#FFFFFF"))
                                }
                                
                                HStack(spacing: 12) {
                                    Circle()
                                        .fill(Color(hex: "#FFA500"))
                                        .frame(width: 8, height: 8)
                                    Text("Track service and maintenance")
                                        .font(.system(size: 14))
                                        .foregroundColor(Color(hex: "#FFFFFF"))
                                }
                                
                                HStack(spacing: 12) {
                                    Circle()
                                        .fill(Color(hex: "#FFA500"))
                                        .frame(width: 8, height: 8)
                                    Text("Never miss reminders")
                                        .font(.system(size: 14))
                                        .foregroundColor(Color(hex: "#FFFFFF"))
                                }
                            }
                            .padding(20)
                            .kelmitCardStyle()
                        }
                    } else if zelvikCurrentPage == 1 {
                        VStack(spacing: 16) {
                            Text("Key Features")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(Color(hex: "#FFD93D"))
                                .padding(.bottom, 16)
                            
                            VStack(spacing: 14) {
                                HStack {
                                    Image(systemName: "checklist")
                                        .font(.system(size: 22))
                                        .foregroundColor(Color(hex: "#FFD93D"))
                                        .frame(width: 40)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Checklists")
                                            .font(.system(size: 15, weight: .semibold))
                                            .foregroundColor(Color(hex: "#FFFFFF"))
                                        Text("Pre-trip inspections")
                                            .font(.system(size: 12))
                                            .foregroundColor(Color(hex: "#E0E0E0"))
                                    }
                                    Spacer()
                                }
                                
                                Divider()
                                    .background(Color(hex: "#E0E0E0"))
                                
                                HStack {
                                    Image(systemName: "bell.fill")
                                        .font(.system(size: 22))
                                        .foregroundColor(Color(hex: "#FFD93D"))
                                        .frame(width: 40)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Reminders")
                                            .font(.system(size: 15, weight: .semibold))
                                            .foregroundColor(Color(hex: "#FFFFFF"))
                                        Text("Service notifications")
                                            .font(.system(size: 12))
                                            .foregroundColor(Color(hex: "#E0E0E0"))
                                    }
                                    Spacer()
                                }
                                
                                Divider()
                                    .background(Color(hex: "#E0E0E0"))
                                
                                HStack {
                                    Image(systemName: "book.fill")
                                        .font(.system(size: 22))
                                        .foregroundColor(Color(hex: "#FFD93D"))
                                        .frame(width: 40)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Journal")
                                            .font(.system(size: 15, weight: .semibold))
                                            .foregroundColor(Color(hex: "#FFFFFF"))
                                        Text("Maintenance history")
                                            .font(.system(size: 12))
                                            .foregroundColor(Color(hex: "#E0E0E0"))
                                    }
                                    Spacer()
                                }
                            }
                            .padding(20)
                            .kelmitCardStyle()
                        }
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 8) {
                        ForEach(0..<2) { index in
                            Circle()
                                .fill(zelvikCurrentPage == index ? Color(hex: "#FFD93D") : Color(hex: "#E0E0E0"))
                                .frame(width: 8, height: 8)
                        }
                    }
                    .padding(.bottom, 20)
                    
                    if zelvikCurrentPage == 0 {
                        Button("Get Started") {
                            zelvikCurrentPage = 1
                        }
                        .buttonStyle(QelvikButtonStyle())
                    } else {
                        Button("Add Your Car") {
                            kelmitShowVehicleForm = true
                        }
                        .buttonStyle(QelvikButtonStyle())
                    }
                    
                    Spacer()
                        .frame(height: 40)
                }
                .padding(.horizontal, 24)
            } else {
                ScrollView {
                    VStack(spacing: 20) {
                        Text("Add Your Car")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color(hex: "#FFD93D"))
                            .padding(.top, 40)
                        
                        VStack(spacing: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Name *")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(Color(hex: "#E0E0E0"))
                                
                                TextField("My Car", text: $nexvanName)
                                    .font(.system(size: 15))
                                    .foregroundColor(Color(hex: "#FFFFFF"))
                                    .padding(12)
                                    .background(Color(hex: "#2C3E50"))
                                    .cornerRadius(8)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Make")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(Color(hex: "#E0E0E0"))
                                
                                TextField("Toyota", text: $fyrshenMake)
                                    .font(.system(size: 15))
                                    .foregroundColor(Color(hex: "#FFFFFF"))
                                    .padding(12)
                                    .background(Color(hex: "#2C3E50"))
                                    .cornerRadius(8)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Model")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(Color(hex: "#E0E0E0"))
                                
                                TextField("Corolla", text: $gurtanModel)
                                    .font(.system(size: 15))
                                    .foregroundColor(Color(hex: "#FFFFFF"))
                                    .padding(12)
                                    .background(Color(hex: "#2C3E50"))
                                    .cornerRadius(8)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Year")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(Color(hex: "#E0E0E0"))
                                
                                TextField("2020", text: $ryxtonYear)
                                    .font(.system(size: 15))
                                    .foregroundColor(Color(hex: "#FFFFFF"))
                                    .keyboardType(.numberPad)
                                    .padding(12)
                                    .background(Color(hex: "#2C3E50"))
                                    .cornerRadius(8)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Mileage *")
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
                        }
                        .padding(20)
                        .kelmitCardStyle()
                        
                        Button("Save") {
                            qelvikSaveVehicle()
                        }
                        .buttonStyle(QelvikButtonStyle())
                        .disabled(nexvanName.isEmpty || kelmitMileage.isEmpty)
                        
                        Button("Skip") {
                            fyrshenCompleted = true
                        }
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#E0E0E0"))
                        
                        Spacer()
                            .frame(height: 40)
                    }
                    .padding(.horizontal, 24)
                }
            }
        }
    }
    
    func qelvikSaveVehicle() {
        let year = Int32(ryxtonYear) ?? 0
        let mileage = Double(kelmitMileage) ?? 0
        
        gelvakVehicleVM.kelmitAddVehicle(
            nexvanName: nexvanName.isEmpty ? "My Car" : nexvanName,
            fyrshenMake: fyrshenMake.isEmpty ? nil : fyrshenMake,
            gurtanModel: gurtanModel.isEmpty ? nil : gurtanModel,
            ryxtonYear: year,
            kelmitMileage: mileage,
            qelvikUnit: "km"
        )
        
        UserDefaults.standard.set(true, forKey: "onboarding_completed")
        fyrshenCompleted = true
    }
}

