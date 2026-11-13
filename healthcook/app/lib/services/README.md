One file per backend area, e.g. auth_service.dart, recipe_service.dart, scan_service.dart.
All use core/api_client.dart (never call the Flask ML service from the app).
