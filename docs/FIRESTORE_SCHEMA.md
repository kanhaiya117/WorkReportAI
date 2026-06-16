# WorkReport AI - Firestore Schema

## Collections

### users
```json
{
  "id": "string (Firebase Auth UID)",
  "email": "string",
  "name": "string",
  "role": "admin | manager | employee",
  "phone": "string?",
  "companyId": "string?",
  "photoUrl": "string?",
  "isActive": "boolean",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### companies
```json
{
  "id": "string",
  "name": "string",
  "code": "string (6-char alphanumeric)",
  "ownerId": "string (user id)",
  "address": "string?",
  "city": "string?",
  "state": "string?",
  "phone": "string?",
  "email": "string?",
  "logoUrl": "string?",
  "plan": "free | starter | business | pro",
  "employeeCount": "number",
  "createdAt": "timestamp"
}
```

### employees
```json
{
  "id": "string",
  "userId": "string",
  "companyId": "string",
  "name": "string",
  "phone": "string?",
  "email": "string?",
  "designation": "string?",
  "department": "string?",
  "isActive": "boolean",
  "joinedAt": "timestamp",
  "photoUrl": "string?"
}
```

### reports
```json
{
  "id": "string",
  "employeeId": "string",
  "companyId": "string",
  "employeeName": "string",
  "date": "timestamp",
  "rawInput": "string?",
  "language": "en | hi | gu",
  "clientVisits": "number",
  "ordersReceived": "number",
  "totalSales": "number",
  "totalExpenses": "number",
  "workSummary": "string?",
  "pendingFollowUp": "string?",
  "professionalReport": "string?",
  "remarks": "string?",
  "visits": "array",
  "expenseItems": "array",
  "photoUrls": "array",
  "status": "draft | submitted | approved | rejected",
  "submittedAt": "timestamp?",
  "createdAt": "timestamp"
}
```

### attendance
```json
{
  "id": "string",
  "employeeId": "string",
  "companyId": "string",
  "date": "timestamp",
  "checkInTime": "timestamp?",
  "checkOutTime": "timestamp?",
  "checkInLocation": { "lat": "number", "lng": "number" }?,
  "checkOutLocation": { "lat": "number", "lng": "number" }?,
  "status": "checkedIn | checkedOut | absent | onLeave",
  "notes": "string?"
}
```

### visits, expenses, clients, subscriptions, notifications, settings
See Firestore constants in `lib/core/constants/firestore_constants.dart`
