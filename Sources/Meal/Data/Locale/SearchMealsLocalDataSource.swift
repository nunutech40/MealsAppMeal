//
//  SearchMealsDataSource.swift
//  Meal
//
//  Created by Nunu Nugraha on 29/10/25.
//


import Combine
import Core
import RealmSwift

public protocol SearchMealsDataSourceProtocol: LocaleDataSource {
    
    func addByTitle(by title: String, from meals: [MealModuleEntity]) -> AnyPublisher<Bool, Error>
}

public class SearchMealsLocalDataSource: SearchMealsDataSourceProtocol {
    
    public typealias Request = Any
    public typealias Response = MealModuleEntity
    
    private let _realm: Realm
    
    public init(realm: Realm) {
        self._realm = realm
    }
    
    public func list(request: Request?) -> AnyPublisher<[MealModuleEntity], Error> {
        Future { completion in
            // ambil title dari request (boleh nil ⇒ anggap empty hasilnya, atau ambil semua sesuai kebutuhanmu)
            guard let title = request as? String, !title.isEmpty else {
                completion(.success([]))
                return
            }
            let results = self._realm.objects(MealModuleEntity.self)
                .filter("title CONTAINS[c] %@", title)
                .sorted(byKeyPath: "title", ascending: true)
            
            completion(.success(results.toArray(ofType: MealModuleEntity.self)))
        }
        .eraseToAnyPublisher()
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
    
    public func addByTitle(by title: String,
                           from meals: [MealModuleEntity]) -> AnyPublisher<Bool, any Error> {
        
        Future<Bool, Error> { completion in
            do {
                try self._realm.write {
                    for meal in meals {
                        // paksa judul sesuai parameter
                        meal.title = title
                        
                        // jika sudah ada di Realm, ambil flag favorite lama
                        if let existing = self._realm.object(ofType: MealModuleEntity.self,
                                                             forPrimaryKey: meal.id) {
                            meal.favorite = existing.favorite
                        }
                        
                        // upsert ke realm yang sama
                        // .modified biar hanya field yang berubah yang di-update
                        self._realm.add(meal, update: .modified)
                    }
                }
                completion(.success(true))
            } catch {
                completion(.failure(DatabaseError.requestFailed))
            }
        }
        .eraseToAnyPublisher()
    }
    
    
    
}
