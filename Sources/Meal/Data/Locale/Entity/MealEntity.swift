//
//  MealsEntity.swift
//  Meal
//
//  Created by Nunu Nugraha on 22/10/25.
//


import Foundation
import RealmSwift

public class MealModuleEntity: Object {

  @objc dynamic var id = ""
  @objc dynamic var title = ""
  @objc dynamic var image = ""
  @objc dynamic var category = ""
  @objc dynamic var area = ""
  @objc dynamic var instructions = ""
  @objc dynamic var tag = ""
  @objc dynamic var youtube = ""
  @objc dynamic var source = ""
  @objc dynamic var favorite = false

  public var ingredients = List<IngredientModuleEntity>()

  public override static func primaryKey() -> String? {
    return "id"
  }
}

extension MealModuleEntity {
    /// Objek kosong (unmanaged) sebagai pengganti `nil`
    static func empty() -> MealModuleEntity {
        let m = MealModuleEntity()
        // semua field sudah default: "" / false / List() kosong
        return m
    }
}
