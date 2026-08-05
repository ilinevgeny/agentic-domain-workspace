# Database Schema Design

## Normalization

### First Normal Form (1NF)
- Atomic values (no arrays in columns)
- Each column has unique name
- Each row is unique

### Second Normal Form (2NF)
- Meets 1NF
- No partial dependencies

### Third Normal Form (3NF)
- Meets 2NF
- No transitive dependencies

## Indexing Strategy

### Primary Keys
```sql
CREATE TABLE users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(255) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Foreign Keys
```sql
CREATE TABLE orders (
    id BIGINT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id)
);
```

### Composite Indexes
```sql
CREATE INDEX idx_user_created ON orders(user_id, created_at);
```

## Common Patterns

### Timestamps
Always include:
```sql
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
```

### Soft Deletes
```sql
deleted_at TIMESTAMP NULL
```

### Versioning
```sql
version INT NOT NULL DEFAULT 1
```

## Relationships

### One-to-Many
```sql
users (1) ←→ (N) orders
```

### Many-to-Many (with join table)
```sql
users (N) ←→ user_roles ←→ (N) roles
```

## Performance Considerations

### Index Only What's Queried
- WHERE clauses
- JOIN conditions
- ORDER BY columns

### Avoid Over-Indexing
- Slows down writes
- Increases storage
- Consider trade-offs

### Denormalization (when needed)
- For read-heavy workloads
- When joins become expensive
- Document the decision

## Data Types

### Money
- Use DECIMAL(19,4) or BIGINT (for cents)
- NEVER use FLOAT/DOUBLE

### Dates
- TIMESTAMP for points in time
- DATE for calendar dates
- Store in UTC

### JSON Columns
- For semi-structured data
- Not for relational queries
- Index extracted values if needed
