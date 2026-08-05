# Common Code Review Issues

## Anti-Patterns

### God Classes
```php
// BAD: Too many responsibilities
class OrderManager {
    public function createOrder() {}
    public function sendEmail() {}
    public function processPayment() {}
    public function generateInvoice() {}
}

// GOOD: Single responsibility
class OrderService {
    public function __construct(
        private EmailService $emailService,
        private PaymentService $paymentService,
        private InvoiceService $invoiceService,
    ) {}
}
```

### Magic Numbers
```php
// BAD
if ($status === 3) {
    // ...
}

// GOOD
private const STATUS_COMPLETED = 3;

if ($status === self::STATUS_COMPLETED) {
    // ...
}
```

### Deep Nesting
```php
// BAD
if ($user) {
    if ($user->isActive()) {
        if ($user->hasPermission('edit')) {
            // ...
        }
    }
}

// GOOD: Early returns
if (!$user) {
    return;
}

if (!$user->isActive()) {
    return;
}

if (!$user->hasPermission('edit')) {
    return;
}

// ...
```

## Security Issues

### SQL Injection
```php
// BAD: Vulnerable to SQL injection
$query = "SELECT * FROM users WHERE email = '" . $email . "'";

// GOOD: Use prepared statements
$query = $connection->prepare('SELECT * FROM users WHERE email = ?');
$query->execute([$email]);
```

### Hardcoded Secrets
```php
// BAD
$apiKey = 'sk_live_abc123xyz789';

// GOOD
$apiKey = $_ENV['API_KEY'];
```

### Unvalidated Input
```php
// BAD
$age = $_POST['age'];

// GOOD
$age = filter_var($_POST['age'], FILTER_VALIDATE_INT);
if ($age === false || $age < 0) {
    throw new ValidationException('Invalid age');
}
```

## Performance Issues

### N+1 Queries
```php
// BAD
foreach ($orders as $order) {
    $user = $userRepository->find($order->getUserId()); // Query per order
}

// GOOD: Eager loading
$orders = $orderRepository->findWithUsers();
foreach ($orders as $order) {
    $user = $order->getUser(); // No additional query
}
```

### Inefficient Loops
```php
// BAD
for ($i = 0; $i < count($items); $i++) { // count() called every iteration
    // ...
}

// GOOD
$count = count($items);
for ($i = 0; $i < $count; $i++) {
    // ...
}

// BEST
foreach ($items as $item) {
    // ...
}
```

## Testing Issues

### Non-Isolated Tests
```php
// BAD: Depends on database
public function testCreateUser(): void
{
    $user = $this->userService->create($data);
    $this->assertDatabaseHas('users', ['email' => $data['email']]);
}

// GOOD: Mocked dependencies
public function testCreateUser(): void
{
    $repository = $this->createMock(UserRepository::class);
    $repository->expects($this->once())
        ->method('save')
        ->with($this->isInstanceOf(User::class));

    $service = new UserService($repository);
    $service->create($data);
}
```

### Missing Edge Cases
```php
// Test only happy path
public function testDivide(): void
{
    $this->assertEquals(2, $calculator->divide(4, 2));
}

// Should also test:
// - Division by zero
// - Negative numbers
// - Float results
// - Very large numbers
```

## Type Safety Issues

### Missing Type Hints
```php
// BAD
public function calculate($a, $b) {
    return $a + $b;
}

// GOOD
public function calculate(int $a, int $b): int {
    return $a + $b;
}
```

### Weak Comparisons
```php
// BAD: Type coercion
if ($value == '0') { // true for 0, '0', false, null
    // ...
}

// GOOD: Strict comparison
if ($value === '0') { // true only for '0'
    // ...
}
```

## Code Smells

### Long Methods
- Methods over 20-30 lines
- Multiple levels of abstraction
- Too many parameters

**Fix**: Extract smaller methods

### Feature Envy
```php
// BAD: Method uses another object's data too much
class Order {
    public function calculateTotal(Customer $customer): int {
        $discount = $customer->getDiscountRate();
        $tier = $customer->getTier();
        $loyaltyPoints = $customer->getLoyaltyPoints();
        // ...
    }
}

// GOOD: Move logic to Customer
class Customer {
    public function calculateDiscount(): int {
        // ...
    }
}
```

### Primitive Obsession
```php
// BAD: Using primitives for domain concepts
public function createBooking(
    string $departure,
    string $arrival,
    int $price,
    string $currency
): void {
    // ...
}

// GOOD: Use value objects
public function createBooking(
    Airport $departure,
    Airport $arrival,
    Money $price
): void {
    // ...
}
```
