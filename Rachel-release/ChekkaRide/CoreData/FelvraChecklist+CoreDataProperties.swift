import Foundation
import CoreData

extension FelvraChecklist {
    
    @nonobjc public class func ryxvanFetchRequest() -> NSFetchRequest<FelvraChecklist> {
        return NSFetchRequest<FelvraChecklist>(entityName: "FelvraChecklist")
    }
    
    @NSManaged public var jexolId: UUID
    @NSManaged public var nexvanName: String
    @NSManaged public var fyltanDate: Date
    @NSManaged public var kelmitMileage: Double
    @NSManaged public var qyrtanStatus: String
    @NSManaged public var mexvanNotes: String?
    @NSManaged public var ryxvanItems: Data?
    @NSManaged public var bortanVehicle: DravkolVehicle?
}

extension FelvraChecklist : Identifiable {
    
}


