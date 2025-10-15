import Flutter
import UIKit

public class NativeHttpClientPlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: any FlutterPluginRegistrar) {
        let api = NativeHttpClientApiImpl()
        NativeHttpClientApiSetup.setUp(binaryMessenger: registrar.messenger(), api: api)
    }
}

private class NativeHttpClientApiImpl: NSObject, NativeHttpClientApi {
    private var urlSession: URLSession = .shared
    private var defaultHeaderFields: [String: String] = [:]
    private var baseURL: String = ""
    
    func makeRequest(request: HttpRequest, completion: @escaping (Result<HttpResponse, any Error>) -> Void) {
        print("Make Request called \(request.method) \(request.url)")
        
        guard let url = URL(string: "\(request.url)") else {
            completion(.failure(PigeonError(code: "wrong-url", message: "URL not supported", details: nil)))
            return
        }
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = request.method
        
        urlRequest.addValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/14.1.2 Safari/605.1.15", forHTTPHeaderField: "User-Agent")
//        urlRequest.addValue("image/webp,image/apng,image/*,*/*;q=0.8", forHTTPHeaderField: "Accept")
        
        for (key, value) in self.defaultHeaderFields {
            urlRequest.addValue(value, forHTTPHeaderField: key)
        }
        
        if let body = request.body, let data = body.data(using: .utf8) {
            urlRequest.httpBody = data
        }
        let task = urlSession.dataTask(with: urlRequest) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(PigeonError(code: "request-error", message: "\(error.localizedDescription)", details: nil)))
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    completion(.failure(PigeonError(code: "response-error", message: "response is not available", details: nil)))
                    return
                }
                print("Received reponse \(String(data: data ?? Data(), encoding: .utf8))")
                completion(.success(
                    HttpResponse(
                        statusCode: Int64(httpResponse.statusCode),
                        body: FlutterStandardTypedData(bytes: data ?? Data()),
                        headers: httpResponse.allHeaderFields.reduce([String: String](), { partialResult, entry in
                            var dict = partialResult
                            dict[entry.key as? String ?? ""] = (entry.value as? String)
                            return dict
                        })
                    )
                ))
            }
        }
        task.resume()
    }
    
    func setup(baseUrl: String, connectTimeout: Int64?, receiveTimeout: Int64?, sendTimeout: Int64?, defaultHeaders: [String : String]?) throws {
        print("Setup called: url = \(baseUrl)")
        
        let config = URLSessionConfiguration.default
        
        if let connectTimeout = connectTimeout {
            config.timeoutIntervalForRequest = Double(connectTimeout) / 1000
        }
        
        if let receiveTimeout = receiveTimeout {
            config.timeoutIntervalForResource = Double(receiveTimeout) / 1000
        }
        
        self.urlSession = URLSession(configuration: config)
        self.defaultHeaderFields = defaultHeaders ?? [:]
        self.baseURL = baseUrl
    }
}
