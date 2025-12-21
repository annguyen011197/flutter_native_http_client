import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:native_http_client_example/cached_http.dart';
import 'package:native_http_client_example/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import './http_client/http_client.dart' as http_client;

class HttpTestScreen extends StatefulWidget {
  const HttpTestScreen({super.key});

  @override
  State<HttpTestScreen> createState() => _HttpTestScreenState();
}

class _HttpTestScreenState extends State<HttpTestScreen> {
  // Controllers for text input fields
  final TextEditingController _urlController = TextEditingController(text: '');

  // Lists to manage dynamic parameter and header fields
  // Each map contains 'key' and 'value' TextEditingControllers
  final List<Map<String, TextEditingController>> _paramFields = [];
  final List<Map<String, TextEditingController>> _headerFields = [];

  // Controller for the request body
  final TextEditingController _bodyController = TextEditingController(
    text: '{\n  "title": "foo",\n  "body": "bar",\n  "userId": 1\n}',
  );

  // Currently selected HTTP method (GET or POST)
  String _selectedMethod = 'GET';
  // Variable to store the HTTP response body
  String _responseBody = 'No response yet.';
  // Variable to indicate if a request is in progress
  bool _isLoading = false;

  // Instance of our HTTP client
  late final http_client.HttpClient _httpClient;

  @override
  void initState() {
    super.initState();
    _httpClient = getIt.get<http_client.HttpClient>();
    // Initialize with one empty parameter and header field
    _addParameterField();
    _addHeaderField();
    // Restore cached request if available
    _restoreCachedRequest();
  }

  @override
  void dispose() {
    // Dispose controllers to free up resources
    _urlController.dispose();
    _bodyController.dispose();

    // Dispose all dynamic parameter and header controllers
    for (var field in _paramFields) {
      field['key']?.dispose();
      field['value']?.dispose();
    }
    for (var field in _headerFields) {
      field['key']?.dispose();
      field['value']?.dispose();
    }
    super.dispose();
  }

  // --- Helper methods for managing dynamic parameter fields ---
  void _addParameterField() {
    setState(() {
      _paramFields.add({
        'key': TextEditingController(),
        'value': TextEditingController(),
      });
    });
  }

  void _removeParameterField(int index) {
    setState(() {
      _paramFields[index]['key']?.dispose();
      _paramFields[index]['value']?.dispose();
      _paramFields.removeAt(index);
    });
  }

  // --- Helper methods for managing dynamic header fields ---
  void _addHeaderField() {
    setState(() {
      _headerFields.add({
        'key': TextEditingController(),
        'value': TextEditingController(),
      });
    });
  }

  void _removeHeaderField(int index) {
    setState(() {
      _headerFields[index]['key']?.dispose();
      _headerFields[index]['value']?.dispose();
      _headerFields.removeAt(index);
    });
  }

  void _restoreCachedRequest() {
    final String? cachedRequestStr = getIt.get<SharedPreferences>().getString(
      'cached_request',
    );
    if (cachedRequestStr != null) {
      try {
        final CachedHttpRequest cachedRequest =
            CachedHttpRequest.fromJsonString(cachedRequestStr);
        _urlController.text = cachedRequest.url;
        _bodyController.text = cachedRequest.body ?? '';
        setState(() {
          _selectedMethod =
              cachedRequest.method.toString().split('.').last.toUpperCase();
          _paramFields.clear();
          cachedRequest.parameters?.forEach((key, value) {
            _paramFields.add({
              'key': TextEditingController(text: key),
              'value': TextEditingController(text: value.toString()),
            });
          });
        });
      } catch (e) {}
    }
  }

  // Function to parse parameters from dynamic fields into a Map<String, dynamic>
  Map<String, dynamic> _getParamsFromFields() {
    final Map<String, dynamic> params = {};
    for (var field in _paramFields) {
      final key = field['key']?.text.trim();
      final value = field['value']?.text.trim();
      if (key != null && key.isNotEmpty) {
        params[key] = value;
      }
    }
    return params;
  }

  // Function to parse headers from dynamic fields into a Map<String, dynamic>
  Map<String, dynamic> _getHeadersFromFields() {
    final Map<String, dynamic> headers = {};
    for (var field in _headerFields) {
      final key = field['key']?.text.trim();
      final value = field['value']?.text.trim();
      if (key != null && key.isNotEmpty) {
        headers[key] = value;
      }
    }
    return headers;
  }

  // Function to send the HTTP request using Dio
  Future<void> _sendRequest() async {
    setState(() {
      _isLoading = true; // Set loading state to true
      _responseBody = 'Sending request...'; // Clear previous response
    });

    final String urlText = _urlController.text.trim();

    if (urlText.isEmpty) {
      setState(() {
        _responseBody = 'Error: URL cannot be empty.';
        _isLoading = false;
      });
      return;
    }

    final Map<String, dynamic> params = _getParamsFromFields();
    final Map<String, dynamic> headers = _getHeadersFromFields();
    final String bodyText = _bodyController.text.trim();

    final CachedHttpRequest cachedRequest = CachedHttpRequest(
      url: urlText,
      headers: headers.map((key, value) => MapEntry(key, value.toString())),
      parameters: params.isNotEmpty ? params : null,
      method: _selectedMethod == 'GET' ? HttpMethod.get : HttpMethod.post,
      body: bodyText.isNotEmpty ? bodyText : null,
    );

    getIt.get<SharedPreferences>().setString(
      'cached_request',
      cachedRequest.toJsonString(),
    );

    http_client.HttpResponse? response; // Changed type to HttpResponse
    try {
      if (_selectedMethod == 'GET') {
        response = await _httpClient.get(
          urlText,
          queryParameters: params.isNotEmpty ? params : null,
          headers: headers,
        );
      } else {
        // POST
        // For POST requests, send parameters in the request body
        // Check Content-Type to decide if body should be JSON encoded
        dynamic requestBody;
        if (headers['Content-Type']?.contains('application/json') ?? false) {
          try {
            requestBody = json.decode(bodyText);
          } catch (e) {
            setState(() {
              _responseBody = 'Error: Invalid JSON in Body field: $e';
              _isLoading = false;
            });
            return;
          }
        } else {
          // If not JSON, send as plain text or form data (Dio handles maps as form data by default)
          requestBody = bodyText;
          if (bodyText.isEmpty) {
            requestBody =
                params; // If body is empty, use parameters as body for POST
          }
        }

        response = await _httpClient.post(
          urlText,
          data: requestBody,
          headers: headers,
        );
      }

      setState(() {
        // Display the response status code and body
        _responseBody =
            'Status Code: ${response?.statusCode}\n\nResponse Body:\n${response?.data}';
      });
    } on DioException catch (e) {
      // Catch Dio-specific errors
      setState(() {
        _responseBody =
            'Request failed: ${e.message}\n\n'
            'Status Code: ${e.response?.statusCode ?? 'N/A'}\n'
            'Response Data: ${e.response?.data ?? 'N/A'}';
      });
    } catch (e) {
      // Catch any other general errors
      setState(() {
        _responseBody = 'An unexpected error occurred: $e';
      });
    } finally {
      setState(() {
        _isLoading = false; // Set loading state to false
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('HTTP Test Client'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // URL Input Field
              _buildInputField(
                controller: _urlController,
                labelText: 'URL',
                hintText: 'e.g., https://api.example.com/data',
                icon: Icons.link,
              ),
              const SizedBox(height: 16.0),

              // HTTP Method Dropdown
              _buildMethodDropdown(),
              const SizedBox(height: 16.0),

              // Parameters Section
              _buildDynamicInputSection(
                title: 'Parameters',
                fields: _paramFields,
                onAddField: _addParameterField,
                onRemoveField: _removeParameterField,
                hintTextKey: 'Key',
                hintTextValue: 'Value',
              ),
              const SizedBox(height: 16.0),

              // Headers Section
              _buildDynamicInputSection(
                title: 'Headers',
                fields: _headerFields,
                onAddField: _addHeaderField,
                onRemoveField: _removeHeaderField,
                hintTextKey: 'Header Name',
                hintTextValue: 'Header Value',
              ),
              const SizedBox(height: 16.0),

              // Body Input Field (for POST requests)
              _buildInputField(
                controller: _bodyController,
                labelText: 'Request Body (JSON for POST)',
                hintText: 'e.g., {"key": "value"}',
                icon: Icons.code,
                maxLines: 5,
              ),
              const SizedBox(height: 24.0),

              // Send Request Button
              ElevatedButton.icon(
                onPressed:
                    _isLoading
                        ? null
                        : _sendRequest, // Disable button when loading
                icon:
                    _isLoading
                        ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                        : const Icon(Icons.send),
                label: Text(_isLoading ? 'Sending...' : 'Send Request'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  elevation: 5,
                  shadowColor: Colors.blue.shade200,
                ),
              ),
              const SizedBox(height: 24.0),

              // Response Display Area
              Container(
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 3,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Container(
                  padding: const EdgeInsets.all(12.0),
                  width: double.infinity,
                  child: Text(
                    _responseBody,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: Colors.grey[800],
                      fontSize: 14.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget to build consistent input fields
  Widget _buildInputField({
    required TextEditingController controller,
    required String labelText,
    String? hintText,
    IconData? icon,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: icon != null ? Icon(icon, color: Colors.blueAccent) : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.blue.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.blue.shade200, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 16,
        ),
      ),
      style: const TextStyle(fontSize: 16.0),
    );
  }

  // Helper widget to build the HTTP method dropdown
  Widget _buildMethodDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue.shade200, width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedMethod,
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, color: Colors.blueAccent),
          style: const TextStyle(fontSize: 16.0, color: Colors.black87),
          onChanged: (String? newValue) {
            setState(() {
              _selectedMethod = newValue!;
            });
          },
          items:
              <String>['GET', 'POST'].map<DropdownMenuItem<String>>((
                String value,
              ) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
        ),
      ),
    );
  }

  // Helper widget to build dynamic key-value input sections (Parameters, Headers)
  Widget _buildDynamicInputSection({
    required String title,
    required List<Map<String, TextEditingController>> fields,
    required VoidCallback onAddField,
    required Function(int) onRemoveField,
    required String hintTextKey,
    required String hintTextValue,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.blueAccent,
          ),
        ),
        const SizedBox(height: 8.0),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: fields.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: fields[index]['key'],
                      decoration: InputDecoration(
                        hintText: hintTextKey,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 12,
                        ),
                      ),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: fields[index]['value'],
                      decoration: InputDecoration(
                        hintText: hintTextValue,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 12,
                        ),
                      ),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.remove_circle_outline,
                      color: Colors.redAccent,
                    ),
                    onPressed: () => onRemoveField(index),
                  ),
                ],
              ),
            );
          },
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: onAddField,
            icon: const Icon(Icons.add_circle_outline),
            label: Text('Add $title'),
            style: TextButton.styleFrom(foregroundColor: Colors.blueAccent),
          ),
        ),
      ],
    );
  }
}
