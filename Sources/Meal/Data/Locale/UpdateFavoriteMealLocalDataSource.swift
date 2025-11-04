//
//  FavoriteMealLocalDataSource.swift
//  Meal
//
//  Created by Nunu Nugraha on 28/10/25.
//

import Combine
import Core
import RealmSwift

public class UpdateFavoriteMealLocalDataSource: LocaleDataSource {
    
    public typealias Request = Any
    public typealias Response = MealModuleEntity
    
    private let _realm: Realm
    
    public init(realm: Realm) {
        self._realm = realm
    }
    
    
    public func list(request: Request?) -> AnyPublisher<[MealModuleEntity], any Error> {
        fatalError()
    }
    
    public func add(entities: [MealModuleEntity]) -> AnyPublisher<Bool, any Error> {
        fatalError()
    }
    
    public func get(id: String) -> AnyPublisher<MealModuleEntity, any Error> {
        fatalError()
    }

    public func update(id: String, entity: MealModuleEntity) -> AnyPublisher<MealModuleEntity, Error> {
        return Future<MealModuleEntity, Error> { completion in
            // cari object by id
            guard let mealEntity = self._realm.objects(MealModuleEntity.self)
                .filter("id == %@", id)
                .first else {
                completion(.failure(DatabaseError.invalidInstance))
                return
            }
            
            do {
                try self._realm.write {
                    mealEntity.favorite.toggle()
                }
                // kembalikan entity yang sudah ter-update
                completion(.success(mealEntity))
            } catch {
                completion(.failure(DatabaseError.requestFailed))
            }
        }
        .eraseToAnyPublisher()
    }
    
}
