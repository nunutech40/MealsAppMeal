//
//  SearchMealsRemoteDataSource.swift
//  Meal
//
//  Created by Nunu Nugraha on 30/10/25.
//


import Foundation
import Core
import Combine
import Alamofire
import InfraShared

public struct SearchMealsRemoteDataSource: DataSource {
    public typealias Request  = String    // Query pencarian
    public typealias Response = [MealResponse]
    
    public init() {}   // Tidak perlu endpoint di init, karena endpoint dibentuk saat execute
    
    public func execute(request: String?) -> AnyPublisher<[MealResponse], Error> {
        // 1. Validasi input
        guard let query = request, !query.isEmpty else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }
        
        // 2. Bangun endpoint dinamis menggunakan InfraShared.EndPoints
        // Karena kita sudah menambahkan ekstensi URLConvertible di InfraShared,
        // kita bisa langsung melewatkan 'endpoint' ke AF.request.
        let endpoint = EndPoints.Gets.search(query: query)
        
        // 3. Jalankan request ke API
        return Future<[MealResponse], Error> { completion in
            AF.request(endpoint)
                .validate()
                .responseDecodable(of: MealsResponse.self) { response in
                    switch response.result {
                    case .success(let value):
                        // Kalau "meals" kosong di response, tetap kirim [] biar gak crash
                        completion(.success(value.meals ?? []))
                    case .failure:
                        completion(.failure(URLError(.cannotDecodeContentData)))
                    }
                }
        }
        .eraseToAnyPublisher()
    }
}
