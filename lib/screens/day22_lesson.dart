import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class Day22LessonView extends StatefulWidget {
  const Day22LessonView({super.key});

  @override
  State<Day22LessonView> createState() => _Day22LessonViewState();
}

class _Day22LessonViewState extends State<Day22LessonView> {
  late Dio _dio;
  final List<String> _logs = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _setupDio();
  }

  void _addLog(String log) {
    setState(() {
      _logs.insert(0, '${DateTime.now().toIso8601String().substring(11, 19)}: $log');
    });
  }

  void _setupDio() {
    // 1. Create Dio instance
    _dio = Dio(BaseOptions(
      baseUrl: 'https://jsonplaceholder.typicode.com',
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 3),
    ));

    // 2. Add an Interceptor! 
    // Interceptors run silently in the background before EVERY request, response, and error.
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // You can globally inject Authorization tokens here!
          options.headers['Authorization'] = 'Bearer MY_SECRET_TOKEN';
          _addLog('🚀 OUTGOING REQUEST: [${options.method}] ${options.path}');
          _addLog('   Attached Auth Token automatically.');
          return handler.next(options); // Continue the request
        },
        onResponse: (response, handler) {
          _addLog('✅ SUCCESS RESPONSE: [${response.statusCode}] ${response.requestOptions.path}');
          return handler.next(response); // Continue with response
        },
        onError: (DioException e, handler) {
          _addLog('❌ ERROR CAUGHT: [${e.response?.statusCode}] ${e.requestOptions.path}');
          
          // You can handle global errors here (like logging out the user if statusCode is 401 Unauthorized)
          if (e.response?.statusCode == 404) {
            _addLog('   -> Captured a 404 Not Found error globally!');
          }
          return handler.next(e); // Continue with error
        },
      ),
    );
  }

  Future<void> _fetchSuccess() async {
    setState(() => _isLoading = true);
    try {
      // Notice we don't have to manually attach tokens or log anything here!
      // The interceptor handles all the boilerplate.
      await _dio.get('/posts/1');
    } catch (e) {
      // Ignored for UI demo
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchError() async {
    setState(() => _isLoading = true);
    try {
      // Intentionally hitting a bad endpoint to trigger a 404
      await _dio.get('/invalid_endpoint_to_cause_404');
    } catch (e) {
      // Ignored for UI demo, the interceptor logs the error!
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 22: REST API Masterclass'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Dio Interceptors 🕵️‍♂️',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.deepPurple),
            ),
            const SizedBox(height: 8),
            const Text(
              'Interceptors act as "middleware" between your app and the internet. They allow you to globally attach headers (like Auth tokens) to every request, log every response, and globally handle errors (like redirecting to login on 401 Unauthorized) without writing boilerplate in every API call!',
              style: TextStyle(fontSize: 14, color: Colors.black87),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                    onPressed: _isLoading ? null : _fetchSuccess,
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Simulate 200 OK'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                    onPressed: _isLoading ? null : _fetchError,
                    icon: const Icon(Icons.error),
                    label: const Text('Simulate 404 Error'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Interceptor Console Log:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _logs.isEmpty
                    ? const Center(child: Text('Waiting for network activity...', style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        itemCount: _logs.length,
                        itemBuilder: (context, index) {
                          final log = _logs[index];
                          final isError = log.contains('❌') || log.contains('404');
                          final isSuccess = log.contains('✅');
                          
                          Color textColor = Colors.white;
                          if (isError) textColor = Colors.redAccent;
                          if (isSuccess) textColor = Colors.greenAccent;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              log,
                              style: TextStyle(color: textColor, fontFamily: 'monospace', fontSize: 12),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
