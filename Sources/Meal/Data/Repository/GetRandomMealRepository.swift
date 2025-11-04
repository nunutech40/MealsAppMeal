//
//  GetRandomMealRepository.swift
//  RandomMeal
//
//  Created by Nunu Nugraha on 14/10/25.
//


import Core
import Combine

public struct GetRandomMealRepository<
    RemoteDataSource: DataSource,
    Transformer: Mapper
>: Repository where
    
RemoteDataSource.Response == MealResponse,
Transformer.Response == MealResponse,
Transformer.Domain == MealDomainModel
{
 
    public typealias Request = Any
    public typealias Response = MealDomainModel
    
    private let _remoteDataSource: RemoteDataSource
    private let _mapper: Transformer
    
    public init(
        remoteDataSource: RemoteDataSource,
        mapper: Transformer
    ) {
        _remoteDataSource = remoteDataSource
        _mapper = mapper
    }
    
    public func execute(request: Any?) -> AnyPublisher<MealDomainModel, Error> {
        
        return _remoteDataSource.execute(request: nil)
            .map { _mapper.transformResponseToDomain(response: $0) }
            .eraseToAnyPublisher()
            
    }
}
