# catalog-data-sources Specification

## Purpose
Defines how product catalogs are loaded from a JSON payload, either supplied directly or fetched through an injected closure, so callers get products or a propagated error without any hidden network access.

## Requirements

### Requirement: Local catalog decodes a JSON product array
`LocalCatalog(data:).load()` SHALL decode the data as a top-level JSON array of products with the exact keys `id`, `name` and `priceCents`, and return them in array order.

#### Scenario: Valid array
- **WHEN** the data is `[{"id":"b","name":"B","priceCents":2},{"id":"a","name":"A","priceCents":1}]`
- **THEN** `load()` returns products b then a with those names and prices

#### Scenario: Empty array
- **WHEN** the data is `[]`
- **THEN** `load()` returns an empty list

### Requirement: Local catalog reports decoding failures
`LocalCatalog.load()` SHALL throw the JSON decoding error when the data is malformed, is not a top-level array, or a product lacks a key or has a wrong type.

#### Scenario: Malformed JSON
- **WHEN** the data is not valid JSON
- **THEN** `load()` throws

#### Scenario: Wrong shape
- **WHEN** the data is a JSON object, or an element lacks `priceCents`, or `priceCents` is a string
- **THEN** `load()` throws

### Requirement: No validation beyond decoding
Catalog loading SHALL NOT filter, reject or alter decoded products beyond what Codable decoding does.

#### Scenario: Questionable values pass through
- **WHEN** the data contains a product with an empty name and a negative price
- **THEN** `load()` returns it unchanged

### Requirement: Remote catalog calls its fetch closure once per load
`RemoteCatalog(fetch:).load()` SHALL call the injected closure exactly once per `load()` call, never at construction, and decode the returned data as `LocalCatalog` does.

#### Scenario: Single call per load
- **WHEN** a remote catalog is created and `load()` is called twice
- **THEN** the closure ran 0 times after creation and 2 times in total after both loads

#### Scenario: Decoded result
- **WHEN** the closure returns a valid product array
- **THEN** `load()` returns the products in order

### Requirement: Remote catalog propagates failures
`RemoteCatalog.load()` SHALL rethrow any error thrown by the closure unchanged and SHALL throw a decoding error when the returned data is malformed.

#### Scenario: Transport error
- **WHEN** the closure throws a specific error
- **THEN** `load()` throws that same error

#### Scenario: Bad payload
- **WHEN** the closure returns data that is not a valid product array
- **THEN** `load()` throws a decoding error

### Requirement: No hidden side effects
Catalog implementations SHALL NOT perform network calls, caching or retries of their own.

#### Scenario: No retry on failure
- **WHEN** the closure throws
- **THEN** it has been called exactly once for that `load()`
