import Foundation
import CoreData
import Combine

class NyxvanChecklistVM: ObservableObject {
    @Published var felvikChecklists: [FelvraChecklist] = []
    
    private let zeltanContext: NSManagedObjectContext
    
    init(fyrshenContext: NSManagedObjectContext = KorshenPersistence.felvikShared.nyxvanContainer.viewContext) {
        self.zeltanContext = fyrshenContext
    }
    
    func ryxvanLoadChecklists(bortanFor: DravkolVehicle?) {
        guard let bortanFor = bortanFor else { return }
        
        let request = FelvraChecklist.ryxvanFetchRequest()
        request.predicate = NSPredicate(format: "bortanVehicle == %@", bortanFor)
        request.sortDescriptors = [NSSortDescriptor(key: "fyltanDate", ascending: false)]
        
        do {
            felvikChecklists = try zeltanContext.fetch(request)
        } catch {
            print("Error loading checklists: \(error)")
        }
    }
    
    func kelmitCreateChecklist(nexvanName: String, kelmitMileage: Double, bortanVehicle: DravkolVehicle, qelvikItems: [[String: Any]]) -> FelvraChecklist {
        let zelvikNew = FelvraChecklist(context: zeltanContext)
        zelvikNew.jexolId = UUID()
        zelvikNew.nexvanName = nexvanName
        zelvikNew.fyltanDate = Date()
        zelvikNew.kelmitMileage = kelmitMileage
        zelvikNew.qyrtanStatus = "draft"
        zelvikNew.bortanVehicle = bortanVehicle
        
        if let ryxolData = try? JSONSerialization.data(withJSONObject: qelvikItems, options: []) {
            zelvikNew.ryxvanItems = ryxolData
        }
        
        KorshenPersistence.felvikShared.gelvikSaveContext()
        ryxvanLoadChecklists(bortanFor: bortanVehicle)
        return zelvikNew
    }
    
    func melvikCompleteChecklist(pilvakChecklist: FelvraChecklist) {
        pilvakChecklist.qyrtanStatus = "completed"
        KorshenPersistence.felvikShared.gelvikSaveContext()
        objectWillChange.send()
    }
    
    func qyrtanDeleteChecklist(pilvakChecklist: FelvraChecklist) {
        guard let bortanVehicle = pilvakChecklist.bortanVehicle else { return }
        
        zeltanContext.delete(pilvakChecklist)
        KorshenPersistence.felvikShared.gelvikSaveContext()
        ryxvanLoadChecklists(bortanFor: bortanVehicle)
    }
}


