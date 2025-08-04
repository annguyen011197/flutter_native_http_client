package com.kst.ktor_client

import android.util.Log
import io.ktor.client.HttpClient
import io.ktor.client.engine.okhttp.OkHttp
import io.ktor.client.plugins.DefaultRequest
import io.ktor.client.plugins.HttpRequestRetry
import io.ktor.client.plugins.HttpTimeout
import io.ktor.client.plugins.logging.LogLevel
import io.ktor.client.plugins.logging.Logger
import io.ktor.client.plugins.logging.Logging
import io.ktor.http.headers
import io.ktor.http.isSuccess
import okhttp3.Dispatcher
import java.util.concurrent.Executors

class KtorClient(
    val baseUrl: String,
    val connectionTimeout: Long?,
    val receiveTimeout: Long?,
    val sendTimeout: Long?,
    val defaultHeaders: Map<String, String>?
) {
    val client: HttpClient by lazy {
        HttpClient(OkHttp) {
            install(DefaultRequest) {
                url(baseUrl)
                headers {
                    defaultHeaders?.forEach { (key, value) ->
                        append(key, value)
                    }
                }
            }
//            install(Logging) {
//                logger = object : Logger {
//                    override fun log(message: String) {
//                        Log.d("KTOR", message)
//                    }
//                }
//                level = LogLevel.ALL
//            }

            install(HttpTimeout) {
                connectTimeoutMillis = connectionTimeout
                requestTimeoutMillis = sendTimeout
                socketTimeoutMillis = receiveTimeout
            }

//            install(HttpRequestRetry) {
//                maxRetries = 2
//                retryIf { request, response ->
//                    !response.status.isSuccess() // Retry on any non-2xx response
//                }
//                retryOnExceptionIf { request, cause ->
//                    cause is java.net.SocketTimeoutException // Retry on specific exceptions
//                }
//                delayMillis { retry ->
//                    retry * 3000L // Linear delay: 3s, 6s, 9s, etc.
//                }
//            }
        }
    }
}