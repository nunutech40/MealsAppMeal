//
//  SearchMealsRepository.swift
//  Meal
//
//  Created by Nunu Nugraha on 29/10/25.
//

import Core
import Combine

public struct SearchMealsRepository<
    LocalDS: SearchMealsDataSourceProtocol,
    RemoteDS: DataSource,
    Transformer: Mapper
>: Repository where
// Elemen, bukan array
LocalDS.Response == MealModuleEntity,
// Remote balikin list response
RemoteDS.Response == [MealResponse],
// Mapper kerja di level array -> array
Transformer.Response == [MealResponse],
Transformer.Entity   == [MealModuleEntity],
Transformer.Domain   == [MealDomainModel]
{
    public typealias Request  = Any
    public typealias Response = [MealDomainModel]
    
    private let _localeDataSource: LocalDS
    private let _remoteDataSource: RemoteDS
    private let _mapper: Transformer
    
    public init(
        localeDataSource: LocalDS,
        remoteDataSource: RemoteDS,
        mapper: Transformer
    ) {
        _localeDataSource = localeDataSource
        _remoteDataSource = remoteDataSource
        _mapper = mapper
    }
    
    public func execute(request: Any?) -> AnyPublisher<[MealDomainModel], Error> {
        guard let title = request as? String, !title.isEmpty else {
            return Fail(error: DatabaseError.badRequest).eraseToAnyPublisher()
        }
        
        // 1) Remote dulu → map ke entity, fallback ke local list
        let remoteOrLocalEntities: AnyPublisher<[MealModuleEntity], Error> =
        _remoteDataSource.execute(request: nil)
            .map { _mapper.transformResponseToEntity(response: $0) } // [MealModuleEntity]
            .catch { _ -> AnyPublisher<[MealModuleEntity], Error> in
                self._localeDataSource.list(request: title as! LocalDS.Request)
            }
            .eraseToAnyPublisher()
        
        // 2) Bandingkan dengan local; tambah yang baru; hasil akhir map ke domain
        return remoteOrLocalEntities
            .flatMap { remoteEntities -> AnyPublisher<[MealDomainModel], Error> in
                self._localeDataSource.list(request: title as! LocalDS.Request)
                    .flatMap { localEntities -> AnyPublisher<[MealDomainModel], Error> in
                        let localIDs = Set(localEntities.map(\.id))
                        let newOnes  = remoteEntities.filter { !localIDs.contains($0.id) }
                        
                        if newOnes.isEmpty {
                            return Just(self._mapper.transformEntityToDomain(entity: localEntities))
                                .setFailureType(to: Error.self)
                                .eraseToAnyPublisher()
                        } else {
                            return self._localeDataSource
                                .addByTitle(by: title, from: newOnes)   // ← perbaiki nama fn
                                .filter { $0 }
                                .flatMap { _ in
                                    self._localeDataSource.list(request: title as! LocalDS.Request)
                                }
                                .map { self._mapper.transformEntityToDomain(entity: $0) } // ← pakai entity:
                                .eraseToAnyPublisher()
                        }
                    }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
}
