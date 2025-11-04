//
//  MealLocalDataSource.swift
//  Meal
//
//  Created by Nunu Nugraha on 22/10/25.
//

import Combine
import Core
import RealmSwift

public protocol MealDataSourceProtocol: LocaleDataSource {
   
    func addByCategory(by category: String, from meals: [MealModuleEntity]) -> AnyPublisher<Bool, Error>
}


public class MealLocalDataSource: MealDataSourceProtocol {
    
    public typealias Request = Any
    public typealias Response = MealModuleEntity
    
    private let _realm: Realm
    
    public init(realm: Realm) {
        self._realm = realm
    }
    
    public func list(request: Any?) -> AnyPublisher<[MealModuleEntity], Error> {
        
        guard let category = request as? String, !category.isEmpty else {
            return Fail(error: DatabaseError.badRequest).eraseToAnyPublisher()
        }
        
        
        return Future<[MealModuleEntity], Error> { completion in
            // Wajib String — kalau bukan, kontrak dilanggar
            guard let category = request as? String else {
                completion(.failure(DatabaseError.badRequest))
                return
            }
            
            // Query Realm tidak throw
            let results: Results<MealModuleEntity> = self._realm.objects(MealModuleEntity.self)
                .filter("category == %@", category)     // aman, tanpa string interpolation
                .sorted(byKeyPath: "title", ascending: true)
            completion(.success(Array(results)))
        }
        .eraseToAnyPublisher()
    }
    
    
    public func addByCategory(by category: String, from meals: [MealModuleEntity]) -> AnyPublisher<Bool, any Error> {
        
        return Future<Bool, Error> { completion in
            
            do {
                try self._realm.write {
                    for meal in meals {
                        meal.category = category
                        self._realm.add(meal, update: .all)
                    }
                    completion(.success(true))
                }
            } catch {
                completion(.failure(DatabaseError.requestFailed))
            }
        }.eraseToAnyPublisher()
    }
    
    public func add(entities: [MealModuleEntity]) -> AnyPublisher<Bool, Error> {
        return Future<Bool, Error> { completion in
            do {
                try self._realm.write {
                    for meal in entities {
                        self._realm.add(meal, update: .all) // mirror: upsert all fields
                    }
                }
                completion(.success(true))
            } catch {
                completion(.failure(DatabaseError.requestFailed))
            }
        }
        .eraseToAnyPublisher()
    }

    
    public func get(id: String) -> AnyPublisher<MealModuleEntity, Error> {
        if let meal = _realm.objects(MealModuleEntity.self)
            .filter("id == %@", id)
            .first
        {
            return Just(meal)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        } else {
            // not found ⇒ complete tanpa value (bukan error)
            return Empty<MealModuleEntity, Error>(completeImmediately: true)
                .eraseToAnyPublisher()
        }
    }
    
    public func update(id: String, entity: MealModuleEntity) -> AnyPublisher<MealModuleEntity, Error> {
      return Future<MealModuleEntity, Error> { completion in

          if let mealEntity = self._realm.objects(MealModuleEntity.self)
          .filter("id == %@", id)
          .first
        {
          do {
              try self._realm.write {
              mealEntity.setValue(entity.area,         forKey: "area")
              mealEntity.setValue(entity.instructions, forKey: "instructions")
              mealEntity.setValue(entity.tag,          forKey: "tag")
              mealEntity.setValue(entity.youtube,      forKey: "youtube")
              mealEntity.setValue(entity.source,       forKey: "source")
              mealEntity.setValue(entity.favorite,     forKey: "favorite")
              mealEntity.setValue(entity.ingredients,  forKey: "ingredients")
            }
            completion(.success(mealEntity))
          } catch {
            completion(.failure(DatabaseError.requestFailed))
          }
        } else {
          completion(.failure(DatabaseError.invalidInstance))
        }
      }
      .eraseToAnyPublisher()
    }
    
}
