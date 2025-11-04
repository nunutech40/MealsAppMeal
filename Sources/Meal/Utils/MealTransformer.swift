//
//  MealTransformer.swift
//  RandomMeal
//
//  Created by Nunu Nugraha on 15/10/25.
//


import Core

public struct MealTransformer: Mapper {
    
    
    public typealias Response = MealResponse
    public typealias Entity = MealModuleEntity
    public typealias Domain = MealDomainModel
    
    public init() {}
    
    // MARK: Response -> Entity (untuk disimpan ke Realm)
    public func transformResponseToEntity(response: MealResponse) -> MealModuleEntity {
        let entity = MealModuleEntity()
        entity.id           = response.id           ?? ""
        entity.title        = response.title        ?? "Unknown"
        entity.image        = response.image        ?? "Unknown"
        entity.category     = response.category     ?? "Unknown"
        entity.area         = response.area         ?? "Unknown"
        entity.instructions = response.instructions ?? "Unknown"
        entity.tag          = response.tag          ?? "Unknown"
        entity.youtube      = response.youtube      ?? "Unknown"
        entity.source       = response.source       ?? "Unknown"
        
        // ingredients -> List<IngredientModuleEntity>
        let ingredients = IngredientMapper
            .mapResponseToEntities(by: entity.id, input: response)
        entity.ingredients.removeAll()
        entity.ingredients.append(objectsIn: ingredients)
        
        return entity
    }
    
    // MARK: Entity -> Domain (untuk dipakai UI/Presenter)
    public func transformEntityToDomain(entity: MealModuleEntity) -> MealDomainModel {
        let ingredients = IngredientMapper
            .mapEntitiesToDomainModels(input: Array(entity.ingredients))
        
        return MealDomainModel(
            id:           entity.id,
            title:        entity.title,
            image:        entity.image,
            category:     entity.category,
            area:         entity.area,
            instructions: entity.instructions,
            tag:          entity.tag,
            youtube:      entity.youtube,
            source:       entity.source,
            ingredients:  ingredients,
            favorite:     entity.favorite
        )
    }
    
    public func transformResponseToDomain(response: MealResponse) -> MealDomainModel {
        
        let ingredients = IngredientMapper.mapResponseToDomainModels(
            by: response.id ?? "",
            input: response
        )
        return MealDomainModel(
            id: response.id ?? "",
            title: response.title ?? "Unknown",
            image: response.image ?? "Unknown",
            category: response.category ?? "Unknown",
            area: response.area ?? "Unknown",
            instructions: (response.instructions ?? "Unknown"),
            tag: response.tag ?? "Unknown",
            youtube: response.youtube ?? "Unknown",
            source: response.source ?? "Unknown",
            ingredients: ingredients,
            favorite: false
        )
    }
    
}
