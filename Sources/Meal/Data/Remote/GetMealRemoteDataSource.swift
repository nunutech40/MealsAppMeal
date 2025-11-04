//
//  GetMealRandomRemoteDataSource.swift
//  RandomMeal
//
//  Created by Nunu Nugraha on 14/10/25.
//


import Foundation
import Core
import Combine
import Alamofire

public struct GetMealRemoteDataSource: DataSource {
    public typealias Request = Any
    
    public typealias Response = MealResponse
    
    private let _endpoint: URL
    
    public init(endpoint: URL) {
        _endpoint = endpoint
    }
    
    public func execute(request: Any?) -> AnyPublisher<MealResponse, Error> {
        return Future<MealResponse, Error> { completion in
            AF.request(_endpoint)
                .validate()
                .responseDecodable(of: MealsResponse.self) { response in
                    switch response.result {
                    case .success(let value):
                        completion(.success(value.meals[0]))
                    case .failure(let error):
                        completion(.failure(URLError.invalidResponse))
                    }
                }
        }.eraseToAnyPublisher()
    }
}
