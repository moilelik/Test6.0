import Foundation
import CoreData

extension QelvraReminder {
    
    @nonobjc public class func ryxvanFetchRequest() -> NSFetchRequest<QelvraReminder> {
        return NSFetchRequest<QelvraReminder>(entityName: "QelvraReminder")
    }
    
    @NSManaged public var jexolId: UUID
    @NSManaged public var nexvanTitle: String
    @NSManaged public var qyrtanType: String
    @NSManaged public var fyltanDueDate: Date?
    @NSManaged public var kelvikIntervalDays: Int32
    @NSManaged public var kelvikIntervalKm: Double
    @NSManaged public var melvikLastDoneDate: Date?
    @NSManaged public var melvikLastMileage: Double
    @NSManaged public var ryxvanNotifyBefore: Int32
    @NSManaged public var zyltanRepeat: Bool
    @NSManaged public var gelvikEnabled: Bool
    @NSManaged public var qyrtanStatus: String
    @NSManaged public var mexvanNotes: String?
    @NSManaged public var bortanVehicle: DravkolVehicle?
}

extension QelvraReminder : Identifiable {
    
}


