# Test Patterns

## AAA Pattern (Arrange-Act-Assert)

### Basic Structure
```php
public function testCreateUser(): void
{
    // Arrange: Set up test data and mocks
    $repository = $this->createMock(UserRepository::class);
    $repository->method('save')->willReturn(true);
    $service = new UserService($repository);
    $data = ['email' => 'test@example.com'];

    // Act: Execute the method under test
    $result = $service->createUser($data);

    // Assert: Verify the outcome
    $this->assertInstanceOf(User::class, $result);
    $this->assertEquals('test@example.com', $result->getEmail());
}
```

### When to Add Comments
```php
// NO comments needed - code is self-explanatory
public function testValidatesEmail(): void
{
    $validator = new EmailValidator();

    $result = $validator->validate('invalid-email');

    $this->assertFalse($result);
}

// YES - complex setup needs explanation
public function testCalculatesDiscountWithOverrides(): void
{
    // Arrange: Discount rule: 5% base, but 10% for segment AA
    $baseRule = new DiscountRule(percentage: 500); // 5%
    $overrideRule = new DiscountRule(percentage: 1000, segment: 'AA'); // 10%
    // ... rest of test
}
```

## Test Data Builders

### Builder Pattern
```php
class UserBuilder
{
    private int $id = 1;
    private string $email = 'test@example.com';
    private bool $active = true;

    public function withId(int $id): self
    {
        $this->id = $id;
        return $this;
    }

    public function withEmail(string $email): self
    {
        $this->email = $email;
        return $this;
    }

    public function inactive(): self
    {
        $this->active = false;
        return $this;
    }

    public function build(): User
    {
        return new User($this->id, $this->email, $this->active);
    }
}

// Usage
$user = (new UserBuilder())
    ->withEmail('john@example.com')
    ->build();
```

### Factory Methods
```php
class UserFactory
{
    public static function create(array $overrides = []): User
    {
        return new User(
            $overrides['id'] ?? 1,
            $overrides['email'] ?? 'test@example.com',
            $overrides['active'] ?? true,
        );
    }

    public static function createInactive(): User
    {
        return self::create(['active' => false]);
    }
}

// Usage
$user = UserFactory::create(['email' => 'john@example.com']);
$inactiveUser = UserFactory::createInactive();
```

## Parameterized Tests

### Data Providers
```php
/**
 * @dataProvider emailProvider
 */
public function testEmailValidation(string $email, bool $expected): void
{
    $validator = new EmailValidator();

    $result = $validator->validate($email);

    $this->assertEquals($expected, $result);
}

public static function emailProvider(): array
{
    return [
        'valid email' => ['test@example.com', true],
        'missing @' => ['testexample.com', false],
        'missing domain' => ['test@', false],
        'empty' => ['', false],
    ];
}
```

### Named Data Sets
```php
public static function discountProvider(): array
{
    return [
        'zero rate' => [
            'baseSubtotal' => 10000,
            'rate' => 0,
            'expected' => 0,
        ],
        '5% discount' => [
            'baseSubtotal' => 10000,
            'rate' => 500,
            'expected' => 500,
        ],
        'maximum discount' => [
            'baseSubtotal' => 100000,
            'rate' => 1000,
            'expected' => 10000,
        ],
    ];
}
```

## Setup and Teardown

### setUp Method
```php
class UserServiceTest extends TestCase
{
    private UserRepository $repository;
    private UserService $service;

    protected function setUp(): void
    {
        parent::setUp();

        $this->repository = $this->createMock(UserRepository::class);
        $this->service = new UserService($this->repository);
    }

    public function testCreateUser(): void
    {
        // Use $this->service and $this->repository
    }
}
```

### tearDown Method
```php
protected function tearDown(): void
{
    // Clean up resources if needed
    parent::tearDown();
}
```

## Custom Assertions

### Domain-Specific Assertions
```php
trait MoneyAssertions
{
    protected function assertMoney(int $expected, Money $actual): void
    {
        $this->assertEquals($expected, $actual->getAmount());
    }

    protected function assertMoneyEquals(Money $expected, Money $actual): void
    {
        $this->assertEquals($expected->getAmount(), $actual->getAmount());
        $this->assertEquals($expected->getCurrency(), $actual->getCurrency());
    }
}

// Usage
class PaymentServiceTest extends TestCase
{
    use MoneyAssertions;

    public function testCalculateTotal(): void
    {
        $total = $this->service->calculateTotal();

        $this->assertMoney(10050, $total); // $100.50
    }
}
```

## Testing Exceptions

### Basic Exception Test
```php
public function testThrowsExceptionForInvalidEmail(): void
{
    $this->expectException(ValidationException::class);
    $this->expectExceptionMessage('Invalid email format');

    $service->createUser(['email' => 'invalid']);
}
```

### Try-Catch Pattern (when checking exception details)
```php
public function testExceptionContainsDetails(): void
{
    try {
        $service->createUser(['email' => 'invalid']);
        $this->fail('Expected ValidationException was not thrown');
    } catch (ValidationException $e) {
        $this->assertEquals('email', $e->getField());
        $this->assertEquals('INVALID_FORMAT', $e->getCode());
    }
}
```

## Testing Private Methods

### Don't Test Private Methods Directly
```php
// BAD: Using reflection to test private method
$reflection = new ReflectionClass($service);
$method = $reflection->getMethod('privateMethod');
$method->setAccessible(true);
$result = $method->invoke($service, $args);

// GOOD: Test through public API
$result = $service->publicMethod(); // This calls privateMethod internally
```

### Extract to Separate Class
```php
// If private method is complex, extract it
class DiscountCalculator
{
    public function calculate(int $baseSubtotal, int $rate): int
    {
        // Previously private method
        return (int)(($baseSubtotal * $rate) / 10000);
    }
}

// Now testable
public function testDiscountCalculation(): void
{
    $calculator = new DiscountCalculator();

    $result = $calculator->calculate(10000, 500);

    $this->assertEquals(500, $result);
}
```

## Testing Abstract Classes

```php
class TestableAbstractClass extends AbstractClass
{
    public function concreteMethod(): string
    {
        return 'test implementation';
    }
}

public function testAbstractClass(): void
{
    $instance = new TestableAbstractClass();

    $result = $instance->abstractMethod();

    $this->assertNotNull($result);
}
```

## Integration Test Patterns

### Database Integration (if needed)
```php
class UserRepositoryIntegrationTest extends TestCase
{
    protected function setUp(): void
    {
        // Set up test database
        $this->connection = DriverManager::getConnection([
            'driver' => 'pdo_sqlite',
            'memory' => true,
        ]);

        // Create schema
        $this->schemaManager = $this->connection->createSchemaManager();
        $this->schemaManager->createTable($this->getUsersTable());
    }

    public function testSaveAndFind(): void
    {
        $repository = new UserRepository($this->connection);
        $user = new User(1, 'test@example.com');

        $repository->save($user);
        $found = $repository->find(1);

        $this->assertEquals($user->getEmail(), $found->getEmail());
    }
}
```
