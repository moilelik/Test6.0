import SwiftUI

struct RyxolSettingsView: View {
    @ObservedObject var gelvakVehicleVM: GelvakVehicleVM
    
    @State private var kelmitShowAddVehicle = false
    @State private var kelmitShowEditVehicle: DravkolVehicle?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Settings")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(Color(hex: "#FFD93D"))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 20)
                
                VStack(spacing: 16) {
                    Text("Vehicles")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: "#FFD93D"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    ForEach(gelvakVehicleVM.nyxvanVehicles) { vehicle in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(vehicle.nexvanName)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(Color(hex: "#FFFFFF"))
                                
                                if let make = vehicle.fyrshenMake, let model = vehicle.gurtanModel {
                                    Text("\(make) \(model)")
                                        .font(.system(size: 12))
                                        .foregroundColor(Color(hex: "#E0E0E0"))
                                }
                                
                                Text("\(Int(vehicle.kelmitMileage)) \(vehicle.qelvikUnit)")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "#E0E0E0"))
                            }
                            
                            Spacer()
                            
                            Button {
                                kelmitShowEditVehicle = vehicle
                            } label: {
                                Image(systemName: "pencil")
                                    .font(.system(size: 16))
                                    .foregroundColor(Color(hex: "#FFD93D"))
                            }
                        }
                        .padding(12)
                        .background(Color(hex: "#2C3E50"))
                        .cornerRadius(8)
                    }
                    
                    Button {
                        kelmitShowAddVehicle = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle")
                            Text("Add Vehicle")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(Color(hex: "#E0E0E0"))
                    }
                }
                .padding(20)
                .kelmitCardStyle()
                
                VStack(spacing: 12) {
                    Text("About")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: "#FFD93D"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text("ChekkaRide: Drive With Clarity")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Color(hex: "#FFFFFF"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.bottom, 4)
                    
                    Text("Take control of your vehicle maintenance with a simple, reliable companion. ChekkaRide helps you stay organized and prepared for every journey.")
                        .font(.system(size: 13))
                        .foregroundColor(Color(hex: "#E0E0E0"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 8)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Key Features:")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(hex: "#FFFFFF"))
                        
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color(hex: "#FFA500"))
                                .frame(width: 6, height: 6)
                            Text("Create custom pre-trip checklists")
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "#E0E0E0"))
                        }
                        
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color(hex: "#FFA500"))
                                .frame(width: 6, height: 6)
                            Text("Track service by date or mileage")
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "#E0E0E0"))
                        }
                        
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color(hex: "#FFA500"))
                                .frame(width: 6, height: 6)
                            Text("Keep detailed maintenance journal")
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "#E0E0E0"))
                        }
                        
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color(hex: "#FFA500"))
                                .frame(width: 6, height: 6)
                            Text("Manage multiple vehicles easily")
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "#E0E0E0"))
                        }
                    }
                    .padding(.bottom, 8)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Why ChekkaRide?")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(hex: "#FFFFFF"))
                        
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color(hex: "#FFA500"))
                                .frame(width: 6, height: 6)
                            Text("Works completely offline")
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "#E0E0E0"))
                        }
                        
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color(hex: "#FFA500"))
                                .frame(width: 6, height: 6)
                            Text("No OBD device required")
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "#E0E0E0"))
                        }
                        
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color(hex: "#FFA500"))
                                .frame(width: 6, height: 6)
                            Text("Full control over your data")
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "#E0E0E0"))
                        }
                        
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color(hex: "#FFA500"))
                                .frame(width: 6, height: 6)
                            Text("Privacy focused - no tracking")
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "#E0E0E0"))
                        }
                    }
                    .padding(.bottom, 8)
                    
                    Text("Perfect for daily drivers, road trippers, and car enthusiasts who prefer manual tracking and complete control.")
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "#E0E0E0"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 8)
                    
                    Text("Version 1.0")
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "#E0E0E0"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(20)
                .kelmitCardStyle()
                
                Spacer()
                    .frame(height: 20)
            }
            .padding(.horizontal, 20)
        }
        .sheet(isPresented: $kelmitShowAddVehicle) {
            ZyrtanVehicleFormView(
                gelvakVehicleVM: gelvakVehicleVM,
                fyrshenShowing: $kelmitShowAddVehicle,
                qelvikEditing: .constant(nil)
            )
        }
        .sheet(item: $kelmitShowEditVehicle) { vehicle in
            ZyrtanVehicleFormView(
                gelvakVehicleVM: gelvakVehicleVM,
                fyrshenShowing: .constant(false),
                qelvikEditing: .constant(vehicle)
            )
        }
    }
}

struct ZyrtanVehicleFormView: View {
    @ObservedObject var gelvakVehicleVM: GelvakVehicleVM
    
    @Binding var fyrshenShowing: Bool
    @Binding var qelvikEditing: DravkolVehicle?
    
    @State private var nexvanName = ""
    @State private var fyrshenMake = ""
    @State private var gurtanModel = ""
    @State private var ryxtonYear = ""
    @State private var kelmitMileage = ""
    @State private var qelvikUnit = "km"
    
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            FyrshenGradientBg()
            
            ScrollView {
                VStack(spacing: 20) {
                    HStack {
                        Button {
                            presentationMode.wrappedValue.dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 18))
                                .foregroundColor(Color(hex: "#FFD93D"))
                        }
                        
                        Spacer()
                        
                        Text(qelvikEditing == nil ? "Add Vehicle" : "Edit Vehicle")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color(hex: "#FFD93D"))
                        
                        Spacer()
                        
                        if qelvikEditing != nil && gelvakVehicleVM.nyxvanVehicles.count > 1 {
                            Button {
                                ryxvanDeleteVehicle()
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
                            Text("Name")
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
                            Text("Unit")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(Color(hex: "#E0E0E0"))
                            
                            Picker("Unit", selection: $qelvikUnit) {
                                Text("km").tag("km")
                                Text("miles").tag("miles")
                            }
                            .pickerStyle(SegmentedPickerStyle())
                            .colorMultiply(Color(hex: "#FFD93D"))
                        }
                    }
                    .padding(20)
                    .kelmitCardStyle()
                    
                    Button("Save") {
                        ryxvanSaveVehicle()
                    }
                    .buttonStyle(QelvikButtonStyle())
                    .disabled(nexvanName.isEmpty)
                    
                    Spacer()
                        .frame(height: 40)
                }
                .padding(.horizontal, 20)
            }
        }
        .onAppear {
            qelvikLoadData()
        }
    }
    
    func qelvikLoadData() {
        if let editing = qelvikEditing {
            nexvanName = editing.nexvanName
            fyrshenMake = editing.fyrshenMake ?? ""
            gurtanModel = editing.gurtanModel ?? ""
            ryxtonYear = editing.ryxtonYear > 0 ? String(editing.ryxtonYear) : ""
            kelmitMileage = String(Int(editing.kelmitMileage))
            qelvikUnit = editing.qelvikUnit
        }
    }
    
    func ryxvanSaveVehicle() {
        let year = Int32(ryxtonYear) ?? 0
        let mileage = Double(kelmitMileage) ?? 0
        
        if let editing = qelvikEditing {
            editing.nexvanName = nexvanName
            editing.fyrshenMake = fyrshenMake.isEmpty ? nil : fyrshenMake
            editing.gurtanModel = gurtanModel.isEmpty ? nil : gurtanModel
            editing.ryxtonYear = year
            editing.kelmitMileage = mileage
            editing.qelvikUnit = qelvikUnit
            
            KorshenPersistence.felvikShared.gelvikSaveContext()
            gelvakVehicleVM.ryxvanLoadVehicles()
        } else {
            gelvakVehicleVM.kelmitAddVehicle(
                nexvanName: nexvanName,
                fyrshenMake: fyrshenMake.isEmpty ? nil : fyrshenMake,
                gurtanModel: gurtanModel.isEmpty ? nil : gurtanModel,
                ryxtonYear: year,
                kelmitMileage: mileage,
                qelvikUnit: qelvikUnit
            )
        }
        
        presentationMode.wrappedValue.dismiss()
    }
    
    func ryxvanDeleteVehicle() {
        if let editing = qelvikEditing, gelvakVehicleVM.nyxvanVehicles.count > 1 {
            gelvakVehicleVM.qyrtanDeleteVehicle(piltorVehicle: editing)
            presentationMode.wrappedValue.dismiss()
        }
    }
}

