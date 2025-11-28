// import 'dart:convert';
// import 'package:http/http.dart' as http;

// class ApiService {
//   static const baseUrl = "http://192.168.31.229:2000/api";

//   static Future<Map<String, dynamic>?> addTodo({
//     required String token,
//     required String title,
//     required String description,
//     required String priority,
//     required String category,
//     String? dueDate,
//   }) async {
//     final url = Uri.parse("$baseUrl/add_todo");

//     final response = await http.post(
//       url,
//       headers: {
//         "Content-Type": "application/json",
//         "Authorization": "Bearer $token",
//       },
//       body: jsonEncode({
//         "title": title,
//         "description": description,
//         "priority": priority.toLowerCase(),
//         "category": category,
//         "dueDate": dueDate,
//       }),
//     );

//     print("STATUS: ${response.statusCode}");
//     print("BODY: ${response.body}");

//     if (response.statusCode == 201) {
//       return jsonDecode(response.body);
//     }
//     return null;
//   }

//   static Future<List<Map<String, dynamic>>> getTodos({
//     required String token,
//   }) async {
//     final url = Uri.parse("$baseUrl/get_todos");

//     final response = await http.get(
//       url,
//       headers: {
//         "Authorization": "Bearer $token",
//       },
//     );

//     print("GET TODOS STATUS: ${response.statusCode}");
//     print("GET TODOS BODY: ${response.body}");

//     if (response.statusCode == 200) {
//       final jsonData = jsonDecode(response.body);

//       if (jsonData is Map && jsonData.containsKey("todoList")) {
//         return List<Map<String, dynamic>>.from(jsonData["todoList"]);
//       }

//       if (jsonData is List) {
//         return List<Map<String, dynamic>>.from(jsonData);
//       }
//     }

//     return [];
//   }

//   static Future<bool> deleteTodo({
//     required String token,
//     required String todoId,
//   }) async {
//     final url = Uri.parse("$baseUrl/delete_todo/$todoId");

//     final response = await http.delete(
//       url,
//       headers: {
//         "Authorization": "Bearer $token",
//       },
//     );

//     print("DELETE TODO STATUS: ${response.statusCode}");
//     print("DELETE TODO BODY: ${response.body}");

//     return response.statusCode == 200;
//   }

//   static Future<bool> updateTodo({
//     required String token,
//     required String todoId,
//     required String title,
//     required String description,
//     required String priority,
//     required String category,
//     required bool completed,
//     String? dueDate,
//   }) async {
//     final url = Uri.parse("$baseUrl/update_todo/$todoId");

//     final response = await http.put(
//       url,
//       headers: {
//         "Content-Type": "application/json",
//         "Authorization": "Bearer $token",
//       },
//       body: jsonEncode({
//         "title": title,
//         "description": description,
//         "priority": priority.toLowerCase(),
//         "completed": completed,
//         "category": category,
//         "dueDate": dueDate,
//       }),
//     );

//     print("UPDATE TODO STATUS: ${response.statusCode}");
//     print("UPDATE TODO BODY: ${response.body}");

//     return response.statusCode == 200;
//   }
  
// }