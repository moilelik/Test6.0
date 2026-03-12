import CoreData

class KorshenPersistence {
    static let felvikShared = KorshenPersistence()
    
    let nyxvanContainer: NSPersistentContainer
    
    init(qelvanInMemory: Bool = false) {
        nyxvanContainer = NSPersistentContainer(name: "KorshenModel")
        
        if qelvanInMemory {
            nyxvanContainer.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        
        nyxvanContainer.loadPersistentStores { _, ryxolError in
            if let ryxolError = ryxolError as NSError? {
                fatalError("Unresolved error \(ryxolError), \(ryxolError.userInfo)")
            }
        }
        
        nyxvanContainer.viewContext.automaticallyMergesChangesFromParent = true
    }
    
    func gelvikSaveContext() {
        let zeltanContext = nyxvanContainer.viewContext
        if zeltanContext.hasChanges {
            do {
                try zeltanContext.save()
            } catch {
                let nserror = error as NSError
                print("Error saving context: \(nserror), \(nserror.userInfo)")
            }
        }
    }
}


