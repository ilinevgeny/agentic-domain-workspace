# Security Guidelines

**These rules apply to ALL projects without exception.**

---

## Secrets Management

### NEVER Hard-Code Secrets

```php
// FORBIDDEN
const API_KEY = 'sk_live_abc123...';
const DB_PASSWORD = 'SuperSecret123';
$token = 'ghp_xxxxxxxxxxxx';

// REQUIRED - use environment variables
$apiKey = $_ENV['API_KEY'];
$dbPassword = getenv('DB_PASSWORD');
```

### Environment Files

| File | Purpose | In Git? |
|------|---------|---------|
| `.env` | Default/example values | Yes (no secrets!) |
| `.env.dist` | Template with placeholders | Yes |
| `.env.local` | Local secrets | **NO** |
| `auth.json` | Composer auth tokens | **NO** |

### Before Committing

```bash
# Check for secrets in your changes
git diff | grep -iE 'password|secret|api.?key|token|credential'
```

---

## Input Validation

### Validate ALL User Input

```php
// Validate type and range
public function processId(mixed $input): int
{
    if (!is_numeric($input)) {
        throw new InvalidArgumentException('ID must be numeric');
    }

    $id = (int)$input;
    if ($id <= 0) {
        throw new InvalidArgumentException('ID must be positive');
    }

    return $id;
}

// Validate against whitelist
public function validateStatus(string $status): void
{
    $allowed = ['pending', 'confirmed', 'cancelled'];
    if (!in_array($status, $allowed, true)) {
        throw new InvalidArgumentException('Invalid status');
    }
}
```

### Sanitize Input

```php
// Sanitize HTML
$clean = htmlspecialchars($input, ENT_QUOTES, 'UTF-8');

// Sanitize for database (use prepared statements!)
$stmt = $pdo->prepare('SELECT * FROM users WHERE id = ?');
$stmt->execute([$userId]);
```

---

## SQL Injection Prevention

### ALWAYS Use Parameterized Queries

```php
// CORRECT - parameterized query
$stmt = $pdo->prepare('SELECT * FROM users WHERE email = :email');
$stmt->execute(['email' => $email]);

// CORRECT - Doctrine DQL
$query = $em->createQuery('SELECT u FROM User u WHERE u.id = :id');
$query->setParameter('id', $userId);

// FORBIDDEN - string concatenation
$sql = "SELECT * FROM users WHERE id = " . $userId;  // SQL INJECTION!
```

---

## XSS Prevention

### Escape Output

```php
// HTML context
echo htmlspecialchars($userInput, ENT_QUOTES, 'UTF-8');

// JavaScript context
echo json_encode($userInput, JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT);

// URL context
echo urlencode($userInput);
```

### For API Responses

```php
// json_encode handles escaping automatically
return new JsonResponse([
    'name' => $user->getName(),  // Properly escaped
]);
```

---

## Authentication & Authorization

### Always Verify Authentication

```php
public function handleRequest(Request $request): Response
{
    $user = $this->authService->getCurrentUser();
    if (!$user) {
        throw new UnauthorizedException('Authentication required');
    }

    // Continue with authenticated user
}
```

### Always Check Permissions

```php
public function deleteUser(int $userId): void
{
    if (!$this->currentUser->hasPermission('user.delete')) {
        throw new ForbiddenException('Insufficient permissions');
    }

    // Proceed with deletion
}

// Also verify ownership for resources
public function updateOrder(int $orderId): void
{
    $order = $this->orderRepository->find($orderId);

    if ($order->getUserId() !== $this->currentUser->getId()) {
        throw new ForbiddenException('Cannot modify another user\'s order');
    }
}
```

---

## Sensitive Data Handling

### Never Log Sensitive Data

```php
// FORBIDDEN
$this->logger->info('Payment processed', [
    'card_number' => $cardNumber,
    'password' => $password,
]);

// CORRECT
$this->logger->info('Payment processed', [
    'card_last4' => substr($cardNumber, -4),
    'user_id' => $userId,
]);
```

### Data to NEVER Log

- Passwords (even hashed)
- Credit card numbers
- Social security numbers
- API keys/tokens
- Session tokens
- Personal identification numbers

---

## Error Messages

### Don't Expose Internal Details

```php
// FORBIDDEN - reveals system info
throw new Exception('MySQL error: ' . $e->getMessage());
throw new Exception('File not found: /var/www/app/config/secrets.php');

// CORRECT - generic message, log details
$this->logger->error('Database error', ['exception' => $e]);
throw new Exception('An error occurred. Please try again.');
```

---

## Rate Limiting

For public endpoints:

```php
public function handleApiRequest(Request $request): Response
{
    $clientId = $request->getClientIp();
    $attempts = $this->rateLimiter->getAttempts($clientId);

    if ($attempts > self::MAX_REQUESTS_PER_MINUTE) {
        throw new TooManyRequestsException('Rate limit exceeded');
    }

    // Process request
}
```

---

## File Uploads

### Validate Uploads

```php
public function handleUpload(UploadedFile $file): void
{
    // Check MIME type
    $allowedTypes = ['application/pdf', 'image/jpeg', 'image/png'];
    if (!in_array($file->getMimeType(), $allowedTypes, true)) {
        throw new InvalidArgumentException('Invalid file type');
    }

    // Check size
    if ($file->getSize() > self::MAX_FILE_SIZE) {
        throw new InvalidArgumentException('File too large');
    }

    // Sanitize filename
    $safeName = preg_replace('/[^a-zA-Z0-9._-]/', '', $file->getClientOriginalName());

    // Store outside web root with random name
    $storedName = bin2hex(random_bytes(16)) . '.' . $file->guessExtension();
}
```

---

## Cryptographic Practices

### Use Secure Random

```php
// CORRECT - cryptographically secure
$token = bin2hex(random_bytes(32));
$apiKey = base64_encode(random_bytes(32));

// FORBIDDEN - not cryptographically secure
$token = md5(uniqid());
$apiKey = sha1(rand());
```

### Timing-Safe Comparison

```php
// CORRECT - prevents timing attacks
if (hash_equals($expectedToken, $providedToken)) {
    // Valid token
}

// FORBIDDEN - vulnerable to timing attacks
if ($expectedToken === $providedToken) {
    // ...
}
```

---

## Dependencies

### Before Adding New Dependencies

1. Check package reputation
2. Review recent commits and maintainers
3. Check for known vulnerabilities
4. **Consult team lead**

### Audit Dependencies

```bash
# PHP/Composer
composer audit

# npm
npm audit
```

---

## Security Checklist for PRs

Before submitting:

- [ ] No secrets or credentials in code
- [ ] All user input validated
- [ ] Parameterized queries used
- [ ] Output escaped appropriately
- [ ] Authentication/authorization checks present
- [ ] Error messages don't expose internals
- [ ] No sensitive data in logs
- [ ] File uploads validated (if applicable)
- [ ] New dependencies reviewed

---

## Incident Response

If you discover a security vulnerability:

1. **DO NOT** commit a fix that reveals the vulnerability
2. Report to team lead privately
3. Assess impact and severity
4. Plan coordinated fix
5. Document the incident

---

## Resources

- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [OWASP Cheat Sheets](https://cheatsheetseries.owasp.org/)
