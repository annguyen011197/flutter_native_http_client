package com.kst.native_http_client

import FlutterError
import HttpRequest
import HttpResponse
import NativeHttpClientApi
import android.util.Log
import com.kst.ktor_client.KtorClient
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import io.ktor.client.request.get
import io.ktor.client.request.headers
import io.ktor.client.request.post
import io.ktor.client.request.setBody
import io.ktor.client.statement.bodyAsText
import io.ktor.client.statement.readBytes
import io.ktor.util.toMap
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withContext
import okhttp3.Dispatcher

/** NativeHttpClientPlugin */
class NativeHttpClientPlugin: FlutterPlugin, NativeHttpClientApi {
  private val pluginScope = CoroutineScope(Dispatchers.Main + SupervisorJob())
  var ktorClient: KtorClient? = null
  private val _defaultKtorClient: KtorClient by lazy {
    KtorClient(
      baseUrl = "",
      connectionTimeout = 10000,
      receiveTimeout = 10000,
      sendTimeout = 10000,
      defaultHeaders = emptyMap()
    )
  }
  val client by lazy {
    ktorClient?.client ?: _defaultKtorClient.client
  }

  override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
    NativeHttpClientApi.setUp(binaryMessenger = flutterPluginBinding.binaryMessenger, api = this)
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    NativeHttpClientApi.setUp(binaryMessenger = binding.binaryMessenger, api = null)
  }

  fun makeRequest(request: HttpRequest): HttpResponse = runBlocking {
    withContext(Dispatchers.IO) {
      Log.d("NativeHttpClientPlugin", "makeRequest: $request at thread ${Thread.currentThread()}")

      if (request.method.lowercase() == "get") {
        val response =  client.get(urlString = request.url) {
          headers {
            request.headers.forEach { (key, value) ->
              append(key, value)
            }
          }
        }
        val byteArr = response.readBytes()
        return@withContext HttpResponse(
          statusCode = response.status.value.toLong(),
          body = byteArr,
          headers = response.headers.toMap().mapValues { it.value.joinToString("") }
        )
      } else if (request.method.lowercase() == "post") {
        val response = client.post(urlString = request.url) {
          headers {
            request.headers.forEach { (key, value) ->
              append(key, value)
            }
            setBody(request.body ?: "")
          }
        }
        val byteArr = response.readBytes()
        return@withContext HttpResponse(
          statusCode = response.status.value.toLong(),
          body = byteArr,
          headers = response.headers.toMap().mapValues { it.value.joinToString("") }
        )
      }
      throw FlutterError("method-not-supported", "Method not supported: ${request.method}")
    }
  }

  override fun makeRequest(
    request: HttpRequest,
    callback: (kotlin.Result<HttpResponse>) -> Unit
  ) {
    pluginScope.launch {
      try {
        val response = makeRequest(request)
        callback(kotlin.Result.success(response))
      } catch (e: Exception) {
        callback(kotlin.Result.failure(e))
      }
    }
  }

  override fun setup(
    baseUrl: String,
    connectTimeout: Long?,
    receiveTimeout: Long?,
    sendTimeout: Long?,
    defaultHeaders: Map<String, String>?
  ) {
    ktorClient = KtorClient(
      baseUrl = baseUrl,
      connectionTimeout = connectTimeout,
      receiveTimeout = receiveTimeout,
      sendTimeout = sendTimeout,
      defaultHeaders = defaultHeaders
    )
  }
}

