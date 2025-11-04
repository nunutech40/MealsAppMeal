//
//  IngridientEntity.swift
//  Meal
//
//  Created by Nunu Nugraha on 22/10/25.
//

import Foundation
import RealmSwift

public class IngredientModuleEntity: Object {

  @objc dynamic var id: String = ""
  @objc dynamic var title: String = ""
  @objc dynamic var idMeal: String = ""

}
