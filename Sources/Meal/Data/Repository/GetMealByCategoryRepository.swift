//
//  GetMealByCategoryRepository.swift
//  Meal
//
//  Created by Nunu Nugraha on 24/10/25.
//

import Core
import Combine

public struct GetMealsByCategoryRepository<
    ListMealByCategoryDataSource: MealDataSourceProtocol,
    RemoteDataSource: DataSource,
    Transformer: Mapper
>: Repository where

ListMealByCategoryDataSource.Response == MealModuleEntity,
RemoteDataSource.Response == [MealResponse],
Transformer.Response == [MealResponse],
Transformer.Entity == [MealModuleEntity],
Transformer.Domain == [MealDomainModel]
{
    public typealias Request = Any
    public typealias Response = [MealDomainModel]
    
    private let _localeDataSource: ListMealByCategoryDataSource
    private let _remoteDataSource: RemoteDataSource
    private let _mapper: Transformer
    
    public init(
        localeDataSource: ListMealByCategoryDataSource,
        remoteDataSource: RemoteDataSource,
        mapper: Transformer
    ) {
        _localeDataSource = localeDataSource
        _remoteDataSource = remoteDataSource
        _mapper = mapper
    }
    
    public func execute(request: Any?) -> AnyPublisher<[MealDomainModel], Error> {
        // pastikan request-nya kategori String
        guard let category = request as? String, !category.isEmpty else {
            return Fail(error: DatabaseError.badRequest).eraseToAnyPublisher()
        }
        
        return _localeDataSource.list(request: category as! ListMealByCategoryDataSource.Request)
            .flatMap { localEntities -> AnyPublisher<[MealDomainModel], Error> in
                if localEntities.isEmpty {
                    return _remoteDataSource.execute(request: category as! RemoteDataSource.Request)
                        .map { _mapper.transformResponseToEntity(response: $0) }
                        .catch { _ in _localeDataSource.list(request: category as! ListMealByCategoryDataSource.Request) }   // fallback jelas
                        .flatMap { _localeDataSource.addByCategory(by: category, from: $0) }
                        .filter { $0 }
                        .flatMap { _ in _localeDataSource.list(request: category as! ListMealByCategoryDataSource.Request) }
                        .map { _mapper.transformEntityToDomain(entity: $0) }
                        .eraseToAnyPublisher()
                } else {
                    return Just(localEntities)
                        .setFailureType(to: Error.self)
                        .map { _mapper.transformEntityToDomain(entity: $0) }
                        .eraseToAnyPublisher()
                }
            }
            .eraseToAnyPublisher()
    }
    
}
