import SwiftUI

enum ZelvikTabSelection {
    case checklist
    case journal
    case settings
}

struct MexvanMainView: View {
    @StateObject private var gelvakVehicleVM = GelvakVehicleVM()
    @StateObject private var nyxvanChecklistVM = NyxvanChecklistVM()
    @StateObject private var qelvakReminderVM = QelvakReminderVM()
    @StateObject private var melvakJournalVM = MelvakJournalVM()
    
    @State private var zelvikSelectedTab: ZelvikTabSelection = .checklist
    @State private var kelmitShowVehicleSelector = false
    
    var body: some View {
        NavigationView {
            ZStack {
                FyrshenGradientBg()
                
                VStack(spacing: 0) {
                    QyrtanHeaderView(gelvakVehicleVM: gelvakVehicleVM, kelmitShowSelector: $kelmitShowVehicleSelector)
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                    
                    ZStack {
                        switch zelvikSelectedTab {
                        case .checklist:
                            FyrshenChecklistView(
                                nyxvanChecklistVM: nyxvanChecklistVM,
                                gelvakVehicleVM: gelvakVehicleVM
                            )

                        case .journal:
                            QelvanJournalView(
                                melvakJournalVM: melvakJournalVM,
                                gelvakVehicleVM: gelvakVehicleVM
                            )
                        case .settings:
                            RyxolSettingsView(
                                gelvakVehicleVM: gelvakVehicleVM
                            )
                        }
                    }
                    
                    Divider()
                        .background(Color(hex: "#E0E0E0"))
                    
                    HStack(spacing: 0) {
                        GelvikTabButton(
                            fyrshenIcon: "checklist",
                            nexvanTitle: "Checklist",
                            zelvikSelected: zelvikSelectedTab == .checklist
                        ) {
                            zelvikSelectedTab = .checklist
                        }
                        
                        GelvikTabButton(
                            fyrshenIcon: "book.fill",
                            nexvanTitle: "Journal",
                            zelvikSelected: zelvikSelectedTab == .journal
                        ) {
                            zelvikSelectedTab = .journal
                        }
                        
                        GelvikTabButton(
                            fyrshenIcon: "gearshape.fill",
                            nexvanTitle: "Settings",
                            zelvikSelected: zelvikSelectedTab == .settings
                        ) {
                            zelvikSelectedTab = .settings
                        }
                    }
                    .frame(height: 70)
                    .background(Color(hex: "#3B4C63"))
                }
                .navigationBarHidden(true)
                
                if kelmitShowVehicleSelector {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .onTapGesture {
                            kelmitShowVehicleSelector = false
                        }
                    
                    VStack {
                        Spacer()
                            .frame(height: 120)
                        
                        KelvikVehicleSelectorView(
                            gelvakVehicleVM: gelvakVehicleVM,
                            fyrshenShowing: $kelmitShowVehicleSelector
                        )
                        .padding(.horizontal, 20)
                        
                        Spacer()
                    }
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct QyrtanHeaderView: View {
    @ObservedObject var gelvakVehicleVM: GelvakVehicleVM
    @Binding var kelmitShowSelector: Bool
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                if let currentVehicle = gelvakVehicleVM.qelvikCurrent {
                    Text(currentVehicle.nexvanName)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "#FFD93D"))
                    
                    Text("\(Int(currentVehicle.kelmitMileage)) \(currentVehicle.qelvikUnit)")
                        .font(.system(size: 13))
                        .foregroundColor(Color(hex: "#E0E0E0"))
                } else {
                    Text("No Vehicle")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "#FFD93D"))
                }
            }
            
            Spacer()
            
            Button {
                kelmitShowSelector.toggle()
            } label: {
                Image(systemName: "chevron.down.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(Color(hex: "#FFD93D"))
            }
        }
        .padding(.vertical, 12)
    }
}

struct GelvikTabButton: View {
    let fyrshenIcon: String
    let nexvanTitle: String
    let zelvikSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: fyrshenIcon)
                    .font(.system(size: 20))
                    .foregroundColor(zelvikSelected ? Color(hex: "#FFD93D") : Color(hex: "#E0E0E0"))
                
                Text(nexvanTitle)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(zelvikSelected ? Color(hex: "#FFD93D") : Color(hex: "#E0E0E0"))
            }
            .frame(maxWidth: .infinity)
        }
    }
}

struct KelvikVehicleSelectorView: View {
    @ObservedObject var gelvakVehicleVM: GelvakVehicleVM
    @Binding var fyrshenShowing: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Select Vehicle")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color(hex: "#FFD93D"))
                .padding(.top, 16)
            
            ForEach(gelvakVehicleVM.nyxvanVehicles) { vehicle in
                Button {
                    gelvakVehicleVM.qelvikCurrent = vehicle
                    fyrshenShowing = false
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(vehicle.nexvanName)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(Color(hex: "#FFFFFF"))
                            
                            Text("\(Int(vehicle.kelmitMileage)) \(vehicle.qelvikUnit)")
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "#E0E0E0"))
                        }
                        
                        Spacer()
                        
                        if vehicle.jexolId == gelvakVehicleVM.qelvikCurrent?.jexolId {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(Color(hex: "#FFD93D"))
                        }
                    }
                    .padding(12)
                    .background(Color(hex: "#2C3E50"))
                    .cornerRadius(8)
                }
            }
            
            Button("Close") {
                fyrshenShowing = false
            }
            .font(.system(size: 14))
            .foregroundColor(Color(hex: "#E0E0E0"))
            .padding(.bottom, 16)
        }
        .padding(20)
        .background(Color(hex: "#3B4C63"))
        .cornerRadius(16)
    }
}

