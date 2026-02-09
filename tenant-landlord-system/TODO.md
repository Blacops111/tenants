# TODO: Make Tenant Dashboard Fully Functional

## Issues Identified
1. setState() called during build in TenantDashboard
2. Incorrect propertyId passed to IssueListScreen (using unitId instead of propertyId)
3. Empty "View Tenancy" button in UnitDetailScreen
4. Empty FABs in UnitListScreen and RentListScreen
5. Add rent history feature

## Steps to Complete
- [x] Fix setState during build in TenantDashboard by using addPostFrameCallback
- [x] Correct navigation in TenantDashboard for Report Issue to use propertyId
- [x] Implement functionality for "View Tenancy" button in UnitDetailScreen
- [x] Implement or remove empty FAB in UnitListScreen (for tenant, perhaps no add unit)
- [x] Implement or remove empty FAB in RentListScreen (for tenant, perhaps no add payment)
- [x] Add rent history feature (possibly integrate into RentListScreen or add new screen)
- [x] Test the dashboard navigation and functionality
