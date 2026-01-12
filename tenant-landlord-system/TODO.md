# TODO: Update Flutter API Base URL to Single Source of Truth

## Tasks
- [x] Create `lib/config/api_config.dart` with ApiConfig class containing baseUrl = 'http://192.168.1.105:5000/api'
- [x] Update `lib/config/constants.dart` to remove baseUrl
- [x] Update `lib/services/auth_service.dart` to use ApiConfig.baseUrl
- [x] Update `lib/services/user_service.dart` to use ApiConfig.baseUrl
- [x] Update `lib/services/unit_service.dart` to use ApiConfig.baseUrl
- [x] Update `lib/services/tenancy_service.dart` to use ApiConfig.baseUrl
- [x] Update `lib/services/rent_service.dart` to use ApiConfig.baseUrl
- [x] Update `lib/services/property_service.dart` to use ApiConfig.baseUrl
- [x] Update `lib/services/issue_service.dart` to use ApiConfig.baseUrl
- [x] Update `lib/utils/api_client.dart` to use ApiConfig.baseUrl
- [x] Update `lib/providers/auth_provider.dart` to use ApiConfig.baseUrl

## Followup Steps
- [ ] Test the app to ensure API calls work with the new base URL
