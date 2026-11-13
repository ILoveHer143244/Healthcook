// Talks to the Node.js backend. Change baseUrl:
//   Android emulator -> http://10.0.2.2:3000
//   Real phone       -> http://<your PC's IP>:3000
//   Web              -> http://localhost:3000
class ApiClient {
  static const baseUrl = 'http://10.0.2.2:3000/api';
  static String? token; // set after login

  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };
}
