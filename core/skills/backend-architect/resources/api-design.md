# API Design Patterns

## RESTful Principles

### Resource Naming
- Use nouns, not verbs: `/users`, not `/getUsers`
- Plural for collections: `/orders`, not `/order`
- Hierarchical relationships: `/users/{id}/orders`

### HTTP Methods
- `GET` - Retrieve (safe, idempotent)
- `POST` - Create (not idempotent)
- `PUT` - Update/Replace (idempotent)
- `PATCH` - Partial update (not idempotent)
- `DELETE` - Remove (idempotent)

## Versioning

### URI Versioning (Recommended)
```
/api/v1/users
/api/v2/users
```

### Header Versioning
```
Accept: application/vnd.company.v1+json
```

## Error Handling

### Standard Error Response
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid email format",
    "field": "email",
    "timestamp": "2025-12-25T10:00:00Z"
  }
}
```

### HTTP Status Codes
- `200 OK` - Success
- `201 Created` - Resource created
- `400 Bad Request` - Validation error
- `401 Unauthorized` - Auth required
- `403 Forbidden` - No permission
- `404 Not Found` - Resource not found
- `500 Internal Server Error` - Server error

## Pagination

### Offset-based
```
GET /api/v1/users?limit=20&offset=40
```

### Cursor-based (for large datasets)
```
GET /api/v1/users?limit=20&cursor=eyJpZCI6MTIzfQ
```

## Response Format

### Collection
```json
{
  "data": [...],
  "meta": {
    "total": 100,
    "page": 1,
    "perPage": 20
  }
}
```

### Single Resource
```json
{
  "data": {
    "id": 1,
    "name": "John Doe"
  }
}
```

## Rate Limiting

### Headers
```
X-RateLimit-Limit: 1000
X-RateLimit-Remaining: 999
X-RateLimit-Reset: 1735128000
```

## Security

- Always validate input
- Use HTTPS
- Implement authentication (JWT, OAuth2)
- Apply rate limiting
- Sanitize output
