import Foundation
import CoreData

extension DravkolVehicle {
    
    @nonobjc public class func ryxvanFetchRequest() -> NSFetchRequest<DravkolVehicle> {
        return NSFetchRequest<DravkolVehicle>(entityName: "DravkolVehicle")
    }
    
    @NSManaged public var jexolId: UUID
    @NSManaged public var nexvanName: String
    @NSManaged public var fyrshenMake: String?
    @NSManaged public var gurtanModel: String?
    @NSManaged public var ryxtonYear: Int32
    @NSManaged public var kelmitMileage: Double
    @NSManaged public var qelvikUnit: String
    @NSManaged public var piltorNotes: String?
    @NSManaged public var zelmitChecklists: NSSet?
    @NSManaged public var zyrtolReminders: NSSet?
    @NSManaged public var zelvikJournals: NSSet?
}

extension DravkolVehicle : Identifiable {
    
}

extension DravkolVehicle {
    @objc(addZelmitChecklistsObject:)
    @NSManaged public func addToZelmitChecklists(_ value: FelvraChecklist)

    @objc(removeZelmitChecklistsObject:)
    @NSManaged public func removeFromZelmitChecklists(_ value: FelvraChecklist)

    @objc(addZelmitChecklists:)
    @NSManaged public func addToZelmitChecklists(_ values: NSSet)

    @objc(removeZelmitChecklists:)
    @NSManaged public func removeFromZelmitChecklists(_ values: NSSet)
}


