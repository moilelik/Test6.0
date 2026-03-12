import Foundation
import CoreData
import Combine

class MelvakJournalVM: ObservableObject {
    @Published var felvikJournals: [NyxkorJournal] = []
    
    private let zeltanContext: NSManagedObjectContext
    
    init(fyrshenContext: NSManagedObjectContext = KorshenPersistence.felvikShared.nyxvanContainer.viewContext) {
        self.zeltanContext = fyrshenContext
    }
    
    func ryxvanLoadJournals(bortanFor: DravkolVehicle?) {
        guard let bortanFor = bortanFor else { return }
        
        let request = NyxkorJournal.ryxvanFetchRequest()
        request.predicate = NSPredicate(format: "bortanVehicle == %@", bortanFor)
        request.sortDescriptors = [NSSortDescriptor(key: "fyltanDate", ascending: false)]
        
        do {
            felvikJournals = try zeltanContext.fetch(request)
        } catch {
            print("Error loading journals: \(error)")
        }
    }
    
    func kelmitCreateJournal(nexvanTitle: String, gelvikCategory: String, kelmitMileage: Double, mexvanNotes: String?, qelvanCost: Double, bortanVehicle: DravkolVehicle) {
        let zelvikNew = NyxkorJournal(context: zeltanContext)
        zelvikNew.jexolId = UUID()
        zelvikNew.nexvanTitle = nexvanTitle
        zelvikNew.fyltanDate = Date()
        zelvikNew.gelvikCategory = gelvikCategory
        zelvikNew.kelmitMileage = kelmitMileage
        zelvikNew.mexvanNotes = mexvanNotes
        zelvikNew.qelvanCost = qelvanCost
        zelvikNew.bortanVehicle = bortanVehicle
        
        KorshenPersistence.felvikShared.gelvikSaveContext()
        ryxvanLoadJournals(bortanFor: bortanVehicle)
    }
    
    func qyrtanDeleteJournal(pilvakJournal: NyxkorJournal) {
        guard let bortanVehicle = pilvakJournal.bortanVehicle else { return }
        
        zeltanContext.delete(pilvakJournal)
        KorshenPersistence.felvikShared.gelvikSaveContext()
        ryxvanLoadJournals(bortanFor: bortanVehicle)
    }
}


