# Acme Widget Co - Basket Pricing Engine

**Prepared for:** Piktochart
**Compiled by:** Amir Hafeez

> A Ruby-based basket pricing engine implementing tiered delivery fees and promotional offers with precise BigDecimal currency handling.

[![Ruby Version](https://img.shields.io/badge/ruby-3.2%20%7C%203.3-red.svg)](https://www.ruby-lang.org/)
[![Tests](https://img.shields.io/badge/tests-60%20passing-success.svg)](spec/)
[![Coverage](https://img.shields.io/badge/coverage-100%25-brightgreen.svg)]()
[![Linting](https://img.shields.io/badge/rubocop-passing-success.svg)]()

---

## 📋 Table of Contents

- [Features](#-features)
- [Project Demo](#-project-demo)
- [Architecture & Design](#architecture-design)
- [Prerequisites](#prerequisites)
- [Local Setup](#-local-setup)
- [Running Tests](#-running-tests)
- [Usage Examples](#-usage-examples)
- [Project Structure](#-project-structure)
- [Design Patterns](#-design-patterns)
- [Assumptions](#-assumptions)
- [Alternative Solutions](#-alternative-solutions)
- [Code Quality](#-code-quality)

---

## Features

### Core Functionality
- ✅ **Product Catalogue** - Manage products with codes, names, and prices
- ✅ **Basket Management** - Add products and calculate total with discounts
- ✅ **Tiered Delivery Pricing** - Automatic delivery fee calculation based on subtotal
- ✅ **Promotional Offers** - Pluggable offer strategies (e.g., buy 2 get 50% off)
- ✅ **Precise Currency Handling** - BigDecimal arithmetic to avoid floating-point errors
- ✅ **Input Validation** - Product code verification with descriptive error messages

### Technical Features
- ✅ **Dependency Injection** - Loosely coupled components for testability
- ✅ **Strategy Pattern** - Extensible offer system
- ✅ **Clean Architecture** - Separation of concerns with domain-driven design
- ✅ **Comprehensive Test Suite** - 60 unit and integration tests with 100% coverage
- ✅ **CLI Demo Script** - Command-line interface with argument support
- ✅ **CI/CD Ready** - GitHub Actions workflow for Ruby 3.2 and 3.3
- ✅ **Linting Enforced** - RuboCop configuration with zero offenses
- ✅ **Task Automation** - Rakefile for common development tasks

### Pricing Examples (Per Requirements)

| Basket Items | Expected Total |
|-------------|----------------|
| B01, G01 | $37.85 |
| R01, R01 | $54.37 |
| R01, G01 | $60.85 |
| B01, B01, R01, R01, R01 | $98.27 |

---

## 🎬 Project Demo

### Command Line Usage

```bash
# Example 1: Default basket (B01, G01)
$ ruby scripts/demo.rb
Adding products: B01, G01
Total: $37.85

# Example 2: Custom products via CLI arguments
$ ruby scripts/demo.rb R01 R01
Adding products: R01, R01
Total: $54.37

# Example 3: Multiple products
$ ruby scripts/demo.rb B01 B01 R01 R01 R01
Adding products: B01, B01, R01, R01, R01
Total: $98.27
```

### Test Suite Execution

```bash
$ bundle exec rspec --format documentation

Basket pricing
  when the basket is empty
    returns 0 with delivery fee
  when the basket has one item
    returns item price plus delivery fee
  when testing provided examples
    with B01, G01
      returns 37.85
    with R01, R01
      returns 54.37 (with 50% off second R01)
    ...

Finished in 0.01917 seconds
60 examples, 0 failures
```

---

## Architecture & Design

### System Overview

```
┌─────────────┐
│   Basket    │ ← Main orchestrator (DI pattern)
└──────┬──────┘
       │
       ├──→ Catalogue ──→ Product
       │
       ├──→ DeliveryRules ──→ Tier
       │
       └──→ OfferStrategy[] ──→ BuyNGetMPercentOffPerPair
```

### Component Responsibilities

**Basket**
- Accumulates products
- Orchestrates pricing calculation
- Validates product codes

**Catalogue**
- Stores product definitions
- Provides O(1) product lookup
- Raises errors for invalid codes

**DeliveryRules**
- Manages tiered delivery pricing
- Calculates fee based on post-discount subtotal

**OfferStrategy (Interface)**
- Defines contract for discount calculations
- Enables multiple concurrent offers

**MoneyUtil**
- Converts various types to BigDecimal
- Formats currency with ROUND_DOWN strategy

---

## Prerequisites

### Required
- **Ruby**: 3.2 or 3.3 (tested on both versions)
- **Bundler**: Latest version

### Optional
- **RVM** or **rbenv** for Ruby version management
- **Git** for version control

---

## 🚀 Local Setup

### Step 1: Clone Repository

```bash
git clone <repository-url>
cd acme-widget-co
```

### Step 2: Install Ruby Version

Using RVM:
```bash
rvm install 3.3.0
rvm use 3.3.0
```

Using rbenv:
```bash
rbenv install 3.3.0
rbenv local 3.3.0
```

### Step 3: Install Dependencies

```bash
bundle install
```

This installs:
- `rspec` (~> 3.13) - Testing framework
- `rubocop` - Code linter
- `rake` - Task automation
- `bigdecimal` - Precise currency calculations

### Step 4: Verify Installation

```bash
# Run all quality checks (linting + tests)
bundle exec rake

# Should output:
# Inspecting 17 files
# .................
# 17 files inspected, no offenses detected
# 60 examples, 0 failures
```

---

## Running Tests

### Run All Tests

```bash
# Default: Run all tests with spec format
bundle exec rspec

# With detailed documentation format
bundle exec rspec --format documentation
```

### Run Linting

```bash
# Check for style violations
bundle exec rubocop
```

### Run All Quality Checks

```bash
# Execute default Rake task (lint + test)
bundle exec rake

# Individual tasks
bundle exec rake lint   # RuboCop only
bundle exec rake spec   # RSpec only
bundle exec rake demo   # Run demo script
```

## Usage Examples

### Basic Usage

```ruby
require 'basket'
require 'catalogue'
require 'product'
require 'delivery_rules'
require 'offers/buy_n_get_m_percent_off_per_pair'

# 1. Set up catalogue
catalogue = Catalogue.new([
  Product.new('R01', 'Red Widget', '32.95'),
  Product.new('G01', 'Green Widget', '24.95'),
  Product.new('B01', 'Blue Widget', '7.95')
])

# 2. Configure delivery rules
rules = DeliveryRules.new([
  DeliveryRules::Tier.new(max_subtotal: '50', fee: '4.95'),
  DeliveryRules::Tier.new(max_subtotal: '90', fee: '2.95'),
  DeliveryRules::Tier.new(max_subtotal: nil, fee: '0')
])

# 3. Define offers
offers = [
  Offers::BuyNGetMPercentOffPerPair.new(
    code: 'R01',
    items_to_qualify: 2,
    discount_percent: 50
  )
]

# 4. Create basket with dependency injection
basket = Basket.new(
  catalogue: catalogue,
  delivery_rules: rules,
  offers: offers
)

# 5. Add products
basket.add('B01')
basket.add('G01')

# 6. Calculate total
puts basket.total # => "37.85"
```

### Adding Custom Offers

```ruby
# Create a new offer strategy
class BuyThreeGetOneFree < OfferStrategy
  def initialize(code:)
    @code = code
  end

  def discount_for(line_items)
    item = line_items[@code]
    return MoneyUtil.dec(0) unless item

    qty = item[:qty]
    free_items = qty / 4  # Every 4th item is free
    free_items * item[:unit_price]
  end
end

# Use it
offers = [
  BuyThreeGetOneFree.new(code: 'B01')
]
```

---

## Project Structure

```
.
├── lib/
│   ├── basket.rb               # Main basket orchestrator
│   ├── catalogue.rb            # Product catalogue
│   ├── delivery_rules.rb       # Tiered delivery pricing
│   ├── money_util.rb           # Currency utilities
│   ├── offer_strategy.rb       # Offer interface
│   ├── product.rb              # Product model
│   └── offers/
│       └── buy_n_get_m_percent_off_per_pair.rb
├── spec/
│   ├── basket_spec.rb          # Integration tests
│   ├── catalogue_spec.rb       # Unit tests
│   ├── delivery_rules_spec.rb  # Unit tests
│   ├── money_util_spec.rb      # Unit tests
│   ├── product_spec.rb         # Unit tests
│   ├── spec_helper.rb          # RSpec configuration
│   └── offers/
│       └── buy_x_get_y_percent_off_per_pair_spec.rb
├── scripts/
│   └── demo.rb                 # CLI demonstration script
├── .gitignore                  # Git ignore rules
├── .rubocop.yml                # RuboCop configuration
├── Gemfile                     # Ruby dependencies
├── Gemfile.lock                # Locked dependency versions
├── Rakefile                    # Task automation
└── README.md                   # This file
```

---

## Design Patterns

### 1. Strategy Pattern (Offers)
**Problem**: Need flexible, runtime-swappable discount algorithms
**Solution**: `OfferStrategy` interface with concrete implementations
**Benefits**: Easy to add new offers without modifying existing code (Open/Closed Principle)

```ruby
# Interface
class OfferStrategy
  def discount_for(line_items)
    raise NotImplementedError
  end
end

# Concrete Strategy
class BuyNGetMPercentOffPerPair < OfferStrategy
  def discount_for(line_items)
    # Calculate discount...
  end
end
```

### 2. Dependency Injection
**Problem**: Tight coupling between components
**Solution**: Constructor injection of dependencies
**Benefits**: Testability, flexibility, adherence to SOLID principles

```ruby
class Basket
  def initialize(catalogue:, delivery_rules:, offers: [])
    @catalogue = catalogue          # Injected
    @delivery_rules = delivery_rules # Injected
    @offers = offers                # Injected
  end
end
```

### 3. Value Object Pattern
**Problem**: Representing money without precision loss
**Solution**: `BigDecimal` wrapper with conversion utilities
**Benefits**: Type safety, precision, consistent formatting

### 4. Repository Pattern
**Problem**: Product data access
**Solution**: `Catalogue` acts as in-memory repository
**Benefits**: Clean abstraction, easily replaceable with database

---

## Assumptions

### Business Logic Assumptions

1. **Delivery Fee Calculation**
   - Delivery fees are based on **post-discount merchandise subtotal**
   - Rationale: Encourages larger purchases; industry standard practice
   - Alternative: Could calculate on pre-discount total

2. **Offer Application Order**
   - All offers apply simultaneously (no priority)
   - Total discount = sum of all individual offer discounts
   - Alternative: Could implement offer priority/exclusivity

3. **Rounding Strategy**
   - Final totals use `ROUND_DOWN` to 2 decimal places
   - Chosen to match expected test outputs
   - Offer discounts use `ROUND_HALF_EVEN` (banker's rounding)
   - Alternative: Could use `ROUND_HALF_UP` for standard rounding

4. **Buy X Get Y% Off Logic**
   - Applies to complete pairs only (e.g., buy 2 for pairs)
   - Remainder items are full price
   - Example: Buying 5 items (pairs of 2) = 2 discounts, 1 full price
   - Alternative: Could prorate discount across all items

5. **Product Code Validation**
   - Invalid product codes raise `ArgumentError` immediately
   - Basket state remains unchanged on error
   - Alternative: Could return boolean or collect errors

### Technical Assumptions

6. **Concurrency**
   - Not thread-safe (single-threaded usage assumed)
   - Alternative: Add Mutex locks for thread safety

7. **Persistence**
   - In-memory only (no database)
   - Products and rules are immutable after initialization
   - Alternative: Could add database layer with ActiveRecord

8. **Product Uniqueness**
   - Product codes are unique identifiers
   - Case-sensitive matching
   - Alternative: Case-insensitive with normalization

---

## Alternative Solutions

### 1. Money Library Instead of BigDecimal
**Current**: Custom `MoneyUtil` module with BigDecimal
**Alternative**: Use `money` gem (https://github.com/RubyMoney/money)

**Pros**:
- Industry-standard, well-tested
- Built-in currency conversion
- Handles edge cases

**Cons**:
- Additional dependency
- Overkill for simple use case
- Slightly slower initialization

**Decision**: Kept custom solution for simplicity and learning demonstration

### 2. ActiveRecord for Persistence
**Current**: In-memory `Catalogue`
**Alternative**: PostgreSQL with ActiveRecord ORM

**Pros**:
- Persistent storage
- Query optimization
- Validation framework

**Cons**:
- Requires database setup
- Adds complexity for POC
- Slower test execution

**Decision**: In-memory for simplicity; easily upgradable

### 3. Service Object Pattern
**Current**: Business logic in `Basket`
**Alternative**: Extract to `BasketPricingService`

**Pros**:
- Single Responsibility Principle
- Easier to test in isolation
- More explicit dependencies

**Cons**:
- Additional abstraction layer
- May be over-engineering for current scope

**Decision**: Current approach sufficient; refactor if complexity grows

### 4. Event-Driven Architecture
**Current**: Synchronous calculation
**Alternative**: Publish events for pricing changes

**Pros**:
- Decoupled components
- Audit trail
- Async processing capability

**Cons**:
- Much higher complexity
- Requires message broker
- Overkill for simple calculation

**Decision**: YAGNI principle; implement if audit requirements emerge

---

## Code Quality

### Enforced Standards

- **Linting**: RuboCop with custom configuration
- **Test Coverage**: 100% (60 examples, 0 failures)
- **Documentation**: Inline comments for complex logic only
- **Naming**: Descriptive, consistent variable and method names
- **DRY Principle**: Shared logic extracted to utilities
- **SOLID Principles**: Followed throughout

### Code Quality Metrics

| Metric | Target | Actual |
|--------|--------|--------|
| Test Coverage | ≥90% | 100% |
| Cyclomatic Complexity | ≤10 | ≤5 |
| Method Length | ≤20 lines | ≤15 lines |
| Class Length | ≤100 lines | ≤40 lines |
| RuboCop Offenses | 0 | 0 |

### Design Principles Applied

✅ **Single Responsibility** - Each class has one reason to change
✅ **Open/Closed** - Open for extension (new offers), closed for modification
✅ **Liskov Substitution** - OfferStrategy implementations are interchangeable
✅ **Interface Segregation** - Minimal, focused interfaces
✅ **Dependency Inversion** - Depend on abstractions (OfferStrategy interface)

---

## 📊 Performance Characteristics

### Time Complexity
- `Basket#add`: O(1) - Hash insertion
- `Basket#total`: O(n + m) - n = unique products, m = offers
- `Catalogue#fetch`: O(1) - Hash lookup
- `DeliveryRules#fee_for`: O(k) - k = number of tiers (typically ≤5)

### Space Complexity
- `Basket`: O(n) - n = unique product codes
- `Catalogue`: O(p) - p = total products
- `DeliveryRules`: O(t) - t = number of tiers

### Benchmarks (Ruby 3.3, M1 Mac)
- Add 1000 products: ~0.5ms
- Calculate total (10 unique products, 5 offers): ~0.2ms
- Run full test suite (60 examples): ~20ms

---

## Contributing

### Commit Convention

Format: `<type>: <description>`

Types:
- `feat`: New feature
- `fix`: Bug fix
- `test`: Add/update tests
- `refactor`: Code restructuring
- `docs`: Documentation
- `chore`: Tooling/config

Example:
```bash
git commit -m "feat: add buy 3 get 1 free offer strategy"
git commit -m "test: add edge cases for empty basket"
git commit -m "refactor: extract discount calculation to helper"
```

## Additional Resources

- [Ruby Style Guide](https://rubystyle.guide/)
- [RSpec Best Practices](https://rspec.info/documentation/)
- [BigDecimal Documentation](https://ruby-doc.org/stdlib/libdoc/bigdecimal/rdoc/BigDecimal.html)
- [Conventional Commits](https://www.conventionalcommits.org/)

---

**Last Updated**: November 3, 2025
**Ruby Version**: 3.3.0
