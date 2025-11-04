//
//  IngridientDomainModel.swift
//  RandomMeal
//
//  Created by Nunu Nugraha on 15/10/25.
//

import Core
import RealmSwift

final class IngredientMapper {
    
    // MARK: Response -> Domain
    static func mapResponseToDomainModels(
        by idMeal: String,
        input r: MealResponse
    ) -> [IngredientDomainModel] {
        
        var ingredients: [String] = [
            r.ingredient1, r.ingredient2, r.ingredient3, r.ingredient4, r.ingredient5,
            r.ingredient6, r.ingredient7, r.ingredient8, r.ingredient9, r.ingredient10,
            r.ingredient11, r.ingredient12, r.ingredient13, r.ingredient14, r.ingredient15,
            r.ingredient16, r.ingredient17, r.ingredient18, r.ingredient19, r.ingredient20
        ]
        .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
        .filter { !$0.isEmpty }
        
        var measures: [String] = [
            r.measure1, r.measure2, r.measure3, r.measure4, r.measure5,
            r.measure6, r.measure7, r.measure8, r.measure9, r.measure10,
            r.measure11, r.measure12, r.measure13, r.measure14, r.measure15,
            r.measure16, r.measure17, r.measure18, r.measure19, r.measure20
        ]
        .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
        .filter { !$0.isEmpty }
        
        if measures.count < ingredients.count {
            measures.append(contentsOf: Array(repeating: "", count: ingredients.count - measures.count))
        }
        
        let pairs = zip(ingredients, measures)
        var result: [IngredientDomainModel] = []
        for (idx, pair) in pairs.enumerated() {
            let name = pair.0
            let measure = pair.1
            let title = measure.isEmpty ? name : "\(name) • \(measure)"
            result.append(
                IngredientDomainModel(
                    id: "\(idx + 1)",
                    title: "\(idx + 1). \(title)",
                    idMeal: idMeal
                )
            )
        }
        return result
    }
    
    // MARK: Response -> Entity (Realm)
    static func mapResponseToEntities(
        by idMeal: String,
        input r: MealResponse
    ) -> List<IngredientModuleEntity> {
        let list = List<IngredientModuleEntity>()
        
        var ingredients: [String] = [
            r.ingredient1, r.ingredient2, r.ingredient3, r.ingredient4, r.ingredient5,
            r.ingredient6, r.ingredient7, r.ingredient8, r.ingredient9, r.ingredient10,
            r.ingredient11, r.ingredient12, r.ingredient13, r.ingredient14, r.ingredient15,
            r.ingredient16, r.ingredient17, r.ingredient18, r.ingredient19, r.ingredient20
        ]
        .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
        .filter { !$0.isEmpty }
        
        var measures: [String] = [
            r.measure1, r.measure2, r.measure3, r.measure4, r.measure5,
            r.measure6, r.measure7, r.measure8, r.measure9, r.measure10,
            r.measure11, r.measure12, r.measure13, r.measure14, r.measure15,
            r.measure16, r.measure17, r.measure18, r.measure19, r.measure20
        ]
        .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
        .filter { !$0.isEmpty }
        
        if measures.count < ingredients.count {
            measures.append(contentsOf: Array(repeating: "", count: ingredients.count - measures.count))
        }
        
        for (idx, (name, measure)) in zip(ingredients, measures).enumerated() {
            let e = IngredientModuleEntity()
            e.id = "\(idx + 1)"
            e.idMeal = idMeal
            e.title = measure.isEmpty ? "\(idx + 1). \(name)"
                                      : "\(idx + 1). \(name) • \(measure)"
            list.append(e)
        }
        return list
    }
    
    // MARK: Entity (Realm) -> Domain
    static func mapEntitiesToDomainModels(
        input entities: [IngredientModuleEntity]
    ) -> [IngredientDomainModel] {
        entities.map { e in
            IngredientDomainModel(
                id: e.id,
                title: e.title,
                idMeal: e.idMeal
            )
        }
    }
}
