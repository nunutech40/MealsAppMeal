//
//  MealsTransformer.swift
//  Meal
//
//  Created by Nunu Nugraha on 26/10/25.
//

import Core
import Foundation
import RealmSwift

public struct MealsTransformer: Mapper {
    // ARRAY-based
    public typealias Response = [MealResponse]
    public typealias Entity   = [MealModuleEntity]
    public typealias Domain   = [MealDomainModel]

    public init() {}

    // [MealResponse] -> [MealModuleEntity]
    // (set semua field + ingredients; mirip mapDetailMealResponseToEntity untuk array)
    public func transformResponseToEntity(response: [MealResponse]) -> [MealModuleEntity] {
        return response.map { r in
            let e = MealModuleEntity()
            e.id           = r.id ?? ""
            e.title        = r.title ?? "Unknown"
            e.image        = r.image ?? "Unknown"
            e.category     = r.category ?? "Unknown"
            e.area         = r.area ?? "Unknown"
            e.instructions = r.instructions ?? "Unknown"
            e.tag          = r.tag ?? "Unknown"
            e.youtube      = r.youtube ?? "Unknown"
            e.source       = r.source ?? "Unknown"

            let ings = IngredientMapper.mapResponseToEntities(by: e.id, input: r)
            e.ingredients.removeAll()
            e.ingredients.append(objectsIn: ings)
            return e
        }
    }

    // [MealModuleEntity] -> [MealDomainModel]
    // (set semua field + ingredients; mirip mapMealEntitiesToDomains)
    public func transformEntityToDomain(entity: [MealModuleEntity]) -> [MealDomainModel] {
        print("cek data entitynya: \(entity)")
        return entity.map { result in
            let ingredients = IngredientMapper.mapEntitiesToDomainModels(
                input: Array(result.ingredients)
            )
            print("cek data ingridients: \(ingredients)")
            return MealDomainModel(
                id:           result.id,
                title:        result.title,
                image:        result.image,
                category:     result.category,
                area:         result.area,
                instructions: result.instructions,
                tag:          result.tag,
                youtube:      result.youtube,
                source:       result.source,
                ingredients:  ingredients,
                favorite:     result.favorite
            )
        }
    }

    // [MealResponse] -> [MealDomainModel]
    // (lengkap; mirip mapMealResponsesToDomains(input:))
    public func transformResponseToDomain(response: [MealResponse]) -> [MealDomainModel] {
        return response.map { r in
            let ingredients = IngredientMapper.mapResponseToDomainModels(
                by: r.id ?? "",
                input: r
            )
            return MealDomainModel(
                id:           r.id ?? "",
                title:        r.title ?? "Unknown",
                image:        r.image ?? "Unknown",
                category:     r.category ?? "Unknown",
                area:         r.area ?? "Unknown",
                instructions: r.instructions ?? "Unknown",
                tag:          r.tag ?? "Unknown",
                youtube:      r.youtube ?? "Unknown",
                source:       r.source ?? "Unknown",
                ingredients:  ingredients,
                favorite:     false
            )
        }
    }
}
