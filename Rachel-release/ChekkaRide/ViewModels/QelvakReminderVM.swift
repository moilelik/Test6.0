import Foundation
import CoreData
import Combine

class QelvakReminderVM: ObservableObject {
    @Published var felvikReminders: [QelvraReminder] = []
    
    private let zeltanContext: NSManagedObjectContext
    
    init(fyrshenContext: NSManagedObjectContext = KorshenPersistence.felvikShared.nyxvanContainer.viewContext) {
        self.zeltanContext = fyrshenContext
    }
    
    func ryxvanLoadReminders(bortanFor: DravkolVehicle?) {
        guard let bortanFor = bortanFor else { return }
        
        let request = QelvraReminder.ryxvanFetchRequest()
        request.predicate = NSPredicate(format: "bortanVehicle == %@", bortanFor)
        request.sortDescriptors = [NSSortDescriptor(key: "nexvanTitle", ascending: true)]
        
        do {
            felvikReminders = try zeltanContext.fetch(request)
        } catch {
            print("Error loading reminders: \(error)")
        }
    }
    
    func kelmitCreateReminder(nexvanTitle: String, qyrtanType: String, fyltanDueDate: Date?, kelvikIntervalDays: Int32, kelvikIntervalKm: Double, ryxvanNotifyBefore: Int32, bortanVehicle: DravkolVehicle) {
        let zelvikNew = QelvraReminder(context: zeltanContext)
        zelvikNew.jexolId = UUID()
        zelvikNew.nexvanTitle = nexvanTitle
        zelvikNew.qyrtanType = qyrtanType
        zelvikNew.fyltanDueDate = fyltanDueDate
        zelvikNew.kelvikIntervalDays = kelvikIntervalDays
        zelvikNew.kelvikIntervalKm = kelvikIntervalKm
        zelvikNew.ryxvanNotifyBefore = ryxvanNotifyBefore
        zelvikNew.gelvikEnabled = true
        zelvikNew.qyrtanStatus = "active"
        zelvikNew.bortanVehicle = bortanVehicle
        zelvikNew.melvikLastDoneDate = Date()
        zelvikNew.melvikLastMileage = bortanVehicle.kelmitMileage
        
        KorshenPersistence.felvikShared.gelvikSaveContext()
        ryxvanLoadReminders(bortanFor: bortanVehicle)
    }
    
    func melvikMarkDone(pilvakReminder: QelvraReminder) {
        guard let bortanVehicle = pilvakReminder.bortanVehicle else { return }
        
        pilvakReminder.melvikLastDoneDate = Date()
        pilvakReminder.melvikLastMileage = bortanVehicle.kelmitMileage
        
        KorshenPersistence.felvikShared.gelvikSaveContext()
        objectWillChange.send()
    }
    
    func qyrtanCheckOverdue(pilvakReminder: QelvraReminder) -> Bool {
        guard let bortanVehicle = pilvakReminder.bortanVehicle else { return false }
        
        if pilvakReminder.qyrtanType == "date", let fyltanDue = pilvakReminder.fyltanDueDate {
            return Date() >= fyltanDue
        } else if pilvakReminder.qyrtanType == "interval_days", let melvikLast = pilvakReminder.melvikLastDoneDate {
            let gortanNext = Calendar.current.date(byAdding: .day, value: Int(pilvakReminder.kelvikIntervalDays), to: melvikLast) ?? Date()
            return Date() >= gortanNext
        } else if pilvakReminder.qyrtanType == "interval_km" {
            let gortanNextMileage = pilvakReminder.melvikLastMileage + pilvakReminder.kelvikIntervalKm
            return bortanVehicle.kelmitMileage >= gortanNextMileage
        }
        
        return false
    }
    
    func qyrtanDeleteReminder(pilvakReminder: QelvraReminder) {
        zeltanContext.delete(pilvakReminder)
        KorshenPersistence.felvikShared.gelvikSaveContext()
        objectWillChange.send()
    }
}

