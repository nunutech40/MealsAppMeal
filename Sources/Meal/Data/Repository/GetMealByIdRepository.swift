//
//  GetMealByIdRepository.swift
//  Meal
//
//  Created by Nunu Nugraha on 22/10/25.
//
import Core
import Combine

public struct GetMealByIdRepository<
  MealLocalByIdDataSource: LocaleDataSource,
  MealRemoteByIdDataSource: DataSource,
  Transformer: Mapper
>: Repository
where
  // Local
  MealLocalByIdDataSource.Request == Any,
  MealLocalByIdDataSource.Response == MealModuleEntity,
  // Remote
  MealRemoteByIdDataSource.Request == Any,
  MealRemoteByIdDataSource.Response == MealResponse,
  // Mapper
  Transformer.Response == MealResponse,
  Transformer.Entity   == MealModuleEntity,
  Transformer.Domain   == MealDomainModel
{
  public typealias Request  = Any
  public typealias Response = MealDomainModel

  private let _locale: MealLocalByIdDataSource
  private let _remote: MealRemoteByIdDataSource
  private let _mapper: Transformer

  public init(
    localeDataSource: MealLocalByIdDataSource,
    remoteDataSource: MealRemoteByIdDataSource,
    mapper: Transformer
  ) {
    _locale = localeDataSource
    _remote = remoteDataSource
    _mapper = mapper
  }

  public func execute(request: Any?) -> AnyPublisher<MealDomainModel, Error> {
    guard let idMeal = request as? String, !idMeal.isEmpty else {
      return Fail(error: DatabaseError.badRequest).eraseToAnyPublisher()
    }

    // 1) Local read
    let local: AnyPublisher<MealModuleEntity, Error> =
      _locale.get(id: idMeal)
        .eraseToAnyPublisher()

    // 2) Remote → map → upsert → readback
    let remoteFill: AnyPublisher<MealModuleEntity, Error> =
      _remote.execute(request: idMeal)
        .map { resp in _mapper.transformResponseToEntity(response: resp) }
        .flatMap { ent -> AnyPublisher<Bool, Error> in
          _locale.add(entities: [ent])
        }
        .filter { $0 }
        .flatMap { _ in _locale.get(id: idMeal) }
        .eraseToAnyPublisher()

    // 3) Local-first, kalau kosong akan lanjut ke remoteFill
    let firstEntity: AnyPublisher<MealModuleEntity, Error> =
      local
        .append(remoteFill)
        .first()
        .eraseToAnyPublisher()

    // 4) Optional refresh kalau ingredients kosong
    let ensuredEntity: AnyPublisher<MealModuleEntity, Error> =
      firstEntity
        .flatMap { entity -> AnyPublisher<MealModuleEntity, Error> in
          if entity.ingredients.isEmpty {
            let refresh: AnyPublisher<MealModuleEntity, Error> =
              _remote.execute(request: idMeal)
                .map { resp in _mapper.transformResponseToEntity(response: resp) }
                .flatMap { ent -> AnyPublisher<Bool, Error> in
                  _locale.add(entities: [ent])
                }
                .filter { $0 }
                .flatMap { _ in _locale.get(id: idMeal) }
                .eraseToAnyPublisher()

            return refresh
          } else {
            return Just(entity)
              .setFailureType(to: Error.self)
              .eraseToAnyPublisher()
          }
        }
        .eraseToAnyPublisher()

    // 5) Map ke domain
    return ensuredEntity
      .map { ent in _mapper.transformEntityToDomain(entity: ent) }
      .eraseToAnyPublisher()
  }
}
