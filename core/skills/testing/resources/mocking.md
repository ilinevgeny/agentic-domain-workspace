# Mocking Strategies

## PHPUnit Mock Objects

### Basic Mock
```php
$mock = $this->createMock(UserRepository::class);
```

### Stub (Method Returns Value)
```php
$mock = $this->createMock(UserRepository::class);
$mock->method('find')
    ->willReturn($user);
```

### Expectation (Verify Call)
```php
$mock = $this->createMock(UserRepository::class);
$mock->expects($this->once())
    ->method('save')
    ->with($this->isInstanceOf(User::class));
```

## Method Call Expectations

### Call Count
```php
$mock->expects($this->once())       // Exactly 1 call
$mock->expects($this->never())      // No calls
$mock->expects($this->exactly(3))   // Exactly 3 calls
$mock->expects($this->atLeast(2))   // At least 2 calls
$mock->expects($this->atMost(5))    // At most 5 calls
```

### Parameter Matching
```php
// Exact value
$mock->method('find')
    ->with(123)
    ->willReturn($user);

// Multiple parameters
$mock->method('create')
    ->with('John', 'john@example.com')
    ->willReturn($user);

// Type constraint
$mock->method('save')
    ->with($this->isInstanceOf(User::class));

// Custom constraint
$mock->method('calculate')
    ->with($this->greaterThan(0))
    ->willReturn(100);

// Callback constraint
$mock->method('validate')
    ->with($this->callback(function ($value) {
        return is_string($value) && strlen($value) > 5;
    }))
    ->willReturn(true);
```

### Return Values

#### Static Return
```php
$mock->method('find')->willReturn($user);
```

#### Return Map
```php
$mock->method('find')
    ->willReturnMap([
        [1, $user1],
        [2, $user2],
    ]);
```

#### Consecutive Calls
```php
$mock->method('getStatus')
    ->willReturnOnConsecutiveCalls('pending', 'processing', 'completed');
```

#### Return Callback
```php
$mock->method('calculate')
    ->willReturnCallback(function ($a, $b) {
        return $a + $b;
    });
```

#### Return Self (Fluent Interface)
```php
$mock->method('setName')->willReturnSelf();
```

### Throwing Exceptions
```php
$mock->method('find')
    ->willThrowException(new NotFoundException('User not found'));
```

## Test Doubles Types

### Dummy
Object passed but never used:
```php
$dummy = $this->createMock(Logger::class);
$service = new UserService($repository, $dummy);
```

### Stub
Returns predefined data:
```php
$stub = $this->createMock(UserRepository::class);
$stub->method('find')->willReturn($user);
```

### Mock
Verifies behavior:
```php
$mock = $this->createMock(EmailService::class);
$mock->expects($this->once())
    ->method('send')
    ->with('user@example.com');
```

### Spy
Records calls for later verification:
```php
$spy = $this->createMock(Logger::class);
$spy->method('log')->willReturnCallback(function ($message) use (&$calls) {
    $calls[] = $message;
});
```

### Fake
Working implementation (simplified):
```php
class FakeUserRepository implements UserRepository {
    private array $users = [];

    public function save(User $user): void {
        $this->users[$user->getId()] = $user;
    }

    public function find(int $id): ?User {
        return $this->users[$id] ?? null;
    }
}
```

## Mock Best Practices

### 1. Mock at Boundaries
```php
// GOOD: Mock repository (boundary)
$repository = $this->createMock(UserRepository::class);

// BAD: Mock domain object
$user = $this->createMock(User::class); // Use real User instead
```

### 2. Don't Over-Mock
```php
// BAD: Too many mocks
$mock1 = $this->createMock(Dependency1::class);
$mock2 = $this->createMock(Dependency2::class);
$mock3 = $this->createMock(Dependency3::class);
// ... service has too many dependencies

// GOOD: Refactor service to have fewer dependencies
```

### 3. Verify Behavior, Not Implementation
```php
// BAD: Testing implementation details
$mock->expects($this->exactly(2))->method('log');

// GOOD: Testing outcome
$this->assertTrue($service->processOrder($order));
```

### 4. Use Meaningful Test Data
```php
// BAD
$mock->method('find')->willReturn($this->createMock(User::class));

// GOOD
$user = new User(123, 'john@example.com');
$mock->method('find')->willReturn($user);
```

## Common Patterns

### Repository Mock
```php
$repository = $this->createMock(UserRepository::class);
$repository->method('find')
    ->with(123)
    ->willReturn($user);

$repository->expects($this->once())
    ->method('save')
    ->with($this->callback(function (User $user) {
        return $user->getEmail() === 'john@example.com';
    }));
```

### Service Mock
```php
$emailService = $this->createMock(EmailService::class);
$emailService->expects($this->once())
    ->method('send')
    ->with(
        'user@example.com',
        'Welcome',
        $this->stringContains('Thank you')
    );
```

### Event Dispatcher Mock
```php
$dispatcher = $this->createMock(EventDispatcherInterface::class);
$dispatcher->expects($this->once())
    ->method('dispatch')
    ->with($this->isInstanceOf(UserCreatedEvent::class));
```

### Clock/Time Mock
```php
$clock = $this->createMock(ClockInterface::class);
$clock->method('now')
    ->willReturn(new DateTimeImmutable('2025-12-25 10:00:00'));
```
