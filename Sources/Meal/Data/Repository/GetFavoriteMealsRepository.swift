//
//  GetFavoriteMealsRepository.swift
//  Meal
//
//  Created by Nunu Nugraha on 29/10/25.
//


import Core
import Combine

public struct GetFavoriteMealsRepository<
    LocalDataSource: LocaleDataSource,
    Transformer: Mapper
>: Repository where
    

LocalDataSource.Response == MealModuleEntity,
Transformer.Response == [MealResponse],
Transformer.Domain == [MealDomainModel]
{
 
    public typealias Request = Any
    public typealias Response = [MealDomainModel]
    
    private let _localeDataSource: LocalDataSource
    private let _mapper: Transformer
    
    public init(
        localeDataSource: LocalDataSource,
        mapper: Transformer
    ) {
        _localeDataSource = localeDataSource
        _mapper = mapper
    }
    
    public func execute(request: Any?) -> AnyPublisher<[MealDomainModel], Error> {
        return _localeDataSource.list(request: nil)
            .map { _mapper.transformEntityToDomain(entity: $0 as! Transformer.Entity) }
            .eraseToAnyPublisher()
    }
}
