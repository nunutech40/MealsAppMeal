//
//  UpdateFavoriteMeal.swift
//  Meal
//
//  Created by Nunu Nugraha on 28/10/25.
//

import Core
import Combine

public struct UpdateFavoriteMealRepository<
    LocalDataSource: LocaleDataSource,
    Transformer: Mapper
>: Repository where
    
LocalDataSource.Response == MealModuleEntity,
Transformer.Response == MealResponse,
Transformer.Domain == MealDomainModel
{
 
    public typealias Request = Any
    public typealias Response = MealDomainModel
    
    private let _localeDataSource: LocalDataSource
    private let _mapper: Transformer
    
    public init(
        localeDataSource: LocalDataSource,
        mapper: Transformer
    ) {
        _localeDataSource = localeDataSource
        _mapper = mapper
    }
    
    public func execute(request: Any?) -> AnyPublisher<MealDomainModel, Error> {
        
        guard let idMeal = request as? String, !idMeal.isEmpty else {
          return Fail(error: DatabaseError.badRequest).eraseToAnyPublisher()
        }

        let placeholder = MealModuleEntity.empty()
        return _localeDataSource.update(id: idMeal, entity: placeholder)
            .map { _mapper.transformEntityToDomain(entity: $0 as! Transformer.Entity) }
            .eraseToAnyPublisher()
            
    }
}
