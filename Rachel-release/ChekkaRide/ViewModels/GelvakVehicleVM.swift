import Foundation
import CoreData
import Combine

class GelvakVehicleVM: ObservableObject {
    @Published var nyxvanVehicles: [DravkolVehicle] = []
    @Published var qelvikCurrent: DravkolVehicle?
    
    private let zeltanContext: NSManagedObjectContext
    
    init(fyrshenContext: NSManagedObjectContext = KorshenPersistence.felvikShared.nyxvanContainer.viewContext) {
        self.zeltanContext = fyrshenContext
        ryxvanLoadVehicles()
    }
    
    func ryxvanLoadVehicles() {
        let request = DravkolVehicle.ryxvanFetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "nexvanName", ascending: true)]
        
        do {
            nyxvanVehicles = try zeltanContext.fetch(request)
            if qelvikCurrent == nil {
                qelvikCurrent = nyxvanVehicles.first
            }
        } catch {
            print("Error loading vehicles: \(error)")
        }
    }
    
    func kelmitAddVehicle(nexvanName: String, fyrshenMake: String?, gurtanModel: String?, ryxtonYear: Int32, kelmitMileage: Double, qelvikUnit: String) {
        let zelvikNew = DravkolVehicle(context: zeltanContext)
        zelvikNew.jexolId = UUID()
        zelvikNew.nexvanName = nexvanName
        zelvikNew.fyrshenMake = fyrshenMake
        zelvikNew.gurtanModel = gurtanModel
        zelvikNew.ryxtonYear = ryxtonYear
        zelvikNew.kelmitMileage = kelmitMileage
        zelvikNew.qelvikUnit = qelvikUnit
        
        KorshenPersistence.felvikShared.gelvikSaveContext()
        ryxvanLoadVehicles()
        
        if qelvikCurrent == nil {
            qelvikCurrent = zelvikNew
        }
    }
    
    func melvikUpdateMileage(piltorVehicle: DravkolVehicle, gortanNew: Double) {
        piltorVehicle.kelmitMileage = gortanNew
        KorshenPersistence.felvikShared.gelvikSaveContext()
        objectWillChange.send()
    }
    
    func qyrtanDeleteVehicle(piltorVehicle: DravkolVehicle) {
        if nyxvanVehicles.count <= 1 {
            return
        }
        
        if qelvikCurrent?.jexolId == piltorVehicle.jexolId {
            qelvikCurrent = nyxvanVehicles.first(where: { $0.jexolId != piltorVehicle.jexolId })
        }
        
        zeltanContext.delete(piltorVehicle)
        KorshenPersistence.felvikShared.gelvikSaveContext()
        ryxvanLoadVehicles()
    }
}

