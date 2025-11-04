//
//  ListFavoriteMealLocalDataSource.swift
//  Meal
//
//  Created by Nunu Nugraha on 29/10/25.
//

import Combine
import Core
import RealmSwift

public class ListFavoriteMealLocalDataSource: LocaleDataSource {
    
    public typealias Request = Any
    public typealias Response = MealModuleEntity
    
    private let _realm: Realm
    
    public init(realm: Realm) {
        self._realm = realm
    }
    
    public func list(request: Request?) -> AnyPublisher<[MealModuleEntity], any Error> {
        return Future<[MealModuleEntity], Error> { completion in
            
            let results = self._realm.objects(MealModuleEntity.self)
                .filter("favorite == true")
                .sorted(byKeyPath: "title", ascending: true)
            completion(.success(results.toArray(ofType: MealModuleEntity.self)))
            
        }.eraseToAnyPublisher()
    }
    
    public func add(entities: [MealModuleEntity]) -> AnyPublisher<Bool, any Error> {
        fatalError()
    }
    
    public func get(id: String) -> AnyPublisher<MealModuleEntity, any Error> {
        fatalError()
    }
    
    public func update(id: String, entity: MealModuleEntity) -> AnyPublisher<MealModuleEntity, any Error> {
        fatalError()
    }
    
    
}
