# Complete Code Review Checklist

## Code Quality

### Readability
- [ ] Code is self-explanatory
- [ ] Complex logic has comments
- [ ] Functions have single responsibility
- [ ] Consistent code style
- [ ] Appropriate abstraction level

### Naming
- [ ] Variables describe their purpose
- [ ] Functions describe their action
- [ ] Classes describe their responsibility
- [ ] No abbreviations (unless standard)
- [ ] Boolean names are predicates (is/has/can)

### Structure
- [ ] No code duplication (DRY)
- [ ] Separation of concerns
- [ ] Appropriate use of design patterns
- [ ] Proper encapsulation
- [ ] Minimal coupling

### Error Handling
- [ ] All exceptions handled appropriately
- [ ] No empty catch blocks
- [ ] Proper error messages
- [ ] Graceful degradation
- [ ] Logging for debugging

## Coding Standards

### Type Safety
- [ ] All parameters have type hints
- [ ] All return types specified
- [ ] No mixed types unless necessary
- [ ] Proper null handling
- [ ] No type coercion bugs

### Documentation
- [ ] Public API documented
- [ ] Complex algorithms explained
- [ ] Edge cases noted
- [ ] Examples provided where helpful
- [ ] No outdated comments

### Formatting
- [ ] Consistent indentation
- [ ] Proper spacing
- [ ] Line length reasonable
- [ ] No trailing whitespace
- [ ] File ends with newline

## Security

### Input Validation
- [ ] All user input validated
- [ ] Sanitization before storage
- [ ] Escaping before output
- [ ] File upload restrictions
- [ ] Size limits enforced

### Authentication & Authorization
- [ ] Auth checks present
- [ ] Permission validation
- [ ] Session management secure
- [ ] Token handling proper
- [ ] Role-based access control

### Data Protection
- [ ] No secrets in code
- [ ] Sensitive data encrypted
- [ ] SQL injection prevented
- [ ] XSS vulnerabilities addressed
- [ ] CSRF protection in place

### Common Vulnerabilities
- [ ] No command injection
- [ ] No path traversal
- [ ] No unvalidated redirects
- [ ] No insecure deserialization
- [ ] No race conditions

## Testing

### Coverage
- [ ] New code has tests
- [ ] Critical paths tested
- [ ] Edge cases covered
- [ ] Error conditions tested
- [ ] Integration points verified

### Test Quality
- [ ] Tests are isolated
- [ ] No external dependencies
- [ ] Tests are deterministic
- [ ] AAA pattern followed
- [ ] Good test names

### Test Types
- [ ] Unit tests for logic
- [ ] Integration tests for flows
- [ ] Edge case tests
- [ ] Error condition tests
- [ ] Performance tests (if needed)

## Performance

### Efficiency
- [ ] No unnecessary loops
- [ ] Database queries optimized
- [ ] No N+1 queries
- [ ] Appropriate data structures
- [ ] Caching used when beneficial

### Resource Usage
- [ ] No memory leaks
- [ ] File handles closed
- [ ] Database connections managed
- [ ] No infinite loops
- [ ] Proper resource cleanup

## Maintainability

### Changeability
- [ ] Easy to modify
- [ ] Loosely coupled
- [ ] Dependencies injected
- [ ] Configuration externalized
- [ ] No hardcoded values

### Debugging
- [ ] Sufficient logging
- [ ] Error messages helpful
- [ ] Stack traces preserved
- [ ] Debug information available
- [ ] Reproducible issues

## Git Practices

### Commits
- [ ] Logical commit structure
- [ ] Good commit messages
- [ ] No unrelated changes
- [ ] No commented code
- [ ] No debug statements

### Branch Management
- [ ] Proper branch naming
- [ ] Based on correct branch
- [ ] No merge conflicts
- [ ] Up to date with base
- [ ] Clean history
