import Foundation
import CoreData

extension NyxkorJournal {
    
    @nonobjc public class func ryxvanFetchRequest() -> NSFetchRequest<NyxkorJournal> {
        return NSFetchRequest<NyxkorJournal>(entityName: "NyxkorJournal")
    }
    
    @NSManaged public var jexolId: UUID
    @NSManaged public var nexvanTitle: String
    @NSManaged public var fyltanDate: Date
    @NSManaged public var kelmitMileage: Double
    @NSManaged public var gelvikCategory: String
    @NSManaged public var mexvanNotes: String?
    @NSManaged public var qelvanCost: Double
    @NSManaged public var ryxvanPhotos: Data?
    @NSManaged public var zyltanTags: Data?
    @NSManaged public var bortanVehicle: DravkolVehicle?
}

extension NyxkorJournal : Identifiable {
    
}


